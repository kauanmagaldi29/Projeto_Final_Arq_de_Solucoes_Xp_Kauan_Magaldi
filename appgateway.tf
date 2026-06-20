
# APPLICATION GATEWAY — WAF v2 Load Balancer L7 + WAF

locals {
  appgw_name              = "agw-${var.project_name}-${var.environment}"
  appgw_fe_port_name      = "${local.appgw_name}-feport"
  appgw_fe_ip_config_name = "${local.appgw_name}-feip"
  appgw_be_pool_name      = "${local.appgw_name}-backend-pool"
  appgw_http_setting_name = "${local.appgw_name}-be-htst"
  appgw_listener_name     = "${local.appgw_name}-httplstn"
  appgw_request_rule_name = "${local.appgw_name}-rqrt"
  appgw_probe_name        = "${local.appgw_name}-probe"
}

resource "azurerm_web_application_firewall_policy" "waf_policy" {
  name                = "waf-${var.project_name}-${var.environment}"
  resource_group_name = azurerm_resource_group.rg_primary.name
  location            = azurerm_resource_group.rg_primary.location
  tags                = var.tags

  policy_settings {
    enabled                     = true
    mode                        = "Prevention"
    request_body_check          = true
    file_upload_limit_in_mb     = 100
    max_request_body_size_in_kb = 128
  }

  managed_rules {
    managed_rule_set {
      type    = "OWASP"
      version = "3.2"
    }
  }
}

resource "azurerm_application_gateway" "appgw" {
  name                = local.appgw_name
  resource_group_name = azurerm_resource_group.rg_primary.name
  location            = azurerm_resource_group.rg_primary.location
  zones               = ["1", "2", "3"]
  tags                = var.tags

  sku {
    name = "WAF_v2"
    tier = "WAF_v2"
  }

  autoscale_configuration {
    min_capacity = 2
    max_capacity = 10
  }

  gateway_ip_configuration {
    name      = "${local.appgw_name}-gwip"
    subnet_id = azurerm_subnet.snet_appgw.id
  }

  frontend_port {
    name = local.appgw_fe_port_name
    port = 443
  }

  frontend_ip_configuration {
    name                 = local.appgw_fe_ip_config_name
    public_ip_address_id = azurerm_public_ip.pip_appgw.id
  }

  backend_address_pool {
    name = local.appgw_be_pool_name
  }

  probe {
    name                = local.appgw_probe_name
    protocol            = "Http"
    path                = "/health"
    host                = "127.0.0.1"
    interval            = 30
    timeout             = 10
    unhealthy_threshold = 3
  }

  backend_http_settings {
    name                  = local.appgw_http_setting_name
    cookie_based_affinity = "Disabled"
    port                  = 80
    protocol              = "Http"
    request_timeout       = 30
    probe_name            = local.appgw_probe_name
  }

  ssl_certificate {
    name     = "${local.appgw_name}-cert"
    data     = var.appgw_ssl_certificate_base64
    password = var.appgw_ssl_certificate_password
  }

  http_listener {
    name                           = local.appgw_listener_name
    frontend_ip_configuration_name = local.appgw_fe_ip_config_name
    frontend_port_name             = local.appgw_fe_port_name
    protocol                       = "Https"
    ssl_certificate_name           = "${local.appgw_name}-cert"
  }

  request_routing_rule {
    name                       = local.appgw_request_rule_name
    rule_type                  = "Basic"
    http_listener_name         = local.appgw_listener_name
    backend_address_pool_name  = local.appgw_be_pool_name
    backend_http_settings_name = local.appgw_http_setting_name
    priority                   = 100
  }

  firewall_policy_id = azurerm_web_application_firewall_policy.waf_policy.id

  lifecycle {
    ignore_changes = [
      backend_address_pool,
    ]
  }
}
