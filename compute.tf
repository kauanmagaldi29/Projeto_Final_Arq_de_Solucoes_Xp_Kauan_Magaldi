# VIRTUAL MACHINE SCALE SET — vmss-ecommerce-prod


resource "azurerm_linux_virtual_machine_scale_set" "vmss" {
  name                = "vmss-${var.project_name}-${var.environment}"
  resource_group_name = azurerm_resource_group.rg_primary.name
  location            = azurerm_resource_group.rg_primary.location
  sku                 = var.vmss_sku
  instances           = var.vmss_instance_min
  admin_username      = var.vmss_admin_username
  zones               = ["1", "2", "3"]
  zone_balance        = true
  upgrade_mode        = "Rolling"
  tags                = var.tags

  rolling_upgrade_policy {
    max_batch_instance_percent              = 33
    max_unhealthy_instance_percent          = 33
    max_unhealthy_upgraded_instance_percent = 33
    pause_time_between_batches              = "PT30S"
  }

  health_probe_id = azurerm_application_gateway.appgw.probe[0].id

  admin_ssh_key {
    username   = var.vmss_admin_username
    public_key = var.ssh_public_key
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }

  os_disk {
    storage_account_type = "Premium_LRS"
    caching               = "ReadWrite"
  }

  network_interface {
    name    = "nic-${var.project_name}"
    primary = true

    ip_configuration {
      name      = "ipconfig-${var.project_name}"
      primary   = true
      subnet_id = azurerm_subnet.snet_app.id

      application_gateway_backend_address_pool_ids = [
        tolist(azurerm_application_gateway.appgw.backend_address_pool)[0].id
      ]
    }
  }

  identity {
    type = "SystemAssigned"
  }

  # Script de inicialização básico — instala dependências e healthcheck endpoint
  custom_data = base64encode(<<-EOF
    #!/bin/bash
    apt-get update -y
    apt-get install -y nginx
    echo "OK" > /var/www/html/health
    systemctl enable nginx
    systemctl restart nginx
  EOF
  )
}

# AUTOSCALE — Mínimo 3 / Máximo 6 instâncias
resource "azurerm_monitor_autoscale_setting" "vmss_autoscale" {
  name                = "autoscale-${var.project_name}-${var.environment}"
  resource_group_name = azurerm_resource_group.rg_primary.name
  location            = azurerm_resource_group.rg_primary.location
  target_resource_id  = azurerm_linux_virtual_machine_scale_set.vmss.id
  tags                = var.tags

  profile {
    name = "defaultProfile"

    capacity {
      default = var.vmss_instance_min
      minimum = var.vmss_instance_min
      maximum = var.vmss_instance_max
    }

    # Regra de Scale-OUT: CPU média > 70% por 5 minutos
    rule {
      metric_trigger {
        metric_name        = "Percentage CPU"
        metric_resource_id = azurerm_linux_virtual_machine_scale_set.vmss.id
        time_grain         = "PT1M"
        statistic          = "Average"
        time_window        = "PT5M"
        time_aggregation   = "Average"
        operator           = "GreaterThan"
        threshold          = 70
      }
      scale_action {
        direction = "Increase"
        type      = "ChangeCount"
        value     = "1"
        cooldown  = "PT5M"
      }
    }
    rule {
      metric_trigger {
        metric_name        = "Percentage CPU"
        metric_resource_id = azurerm_linux_virtual_machine_scale_set.vmss.id
        time_grain         = "PT1M"
        statistic          = "Average"
        time_window        = "PT10M"
        time_aggregation   = "Average"
        operator           = "LessThan"
        threshold          = 30
      }
      scale_action {
        direction = "Decrease"
        type      = "ChangeCount"
        value     = "1"
        cooldown  = "PT10M"
      }
    }
  }

  notification {
    email {
      send_to_subscription_administrator    = false
      send_to_subscription_co_administrator = false
      custom_emails                          = [var.alert_email_address]
    }
  }
}
