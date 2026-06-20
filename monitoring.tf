# LOG ANALYTICS WORKSPACE

resource "azurerm_log_analytics_workspace" "law" {
  name                = "law-${var.project_name}-${var.environment}"
  location            = azurerm_resource_group.rg_primary.location
  resource_group_name = azurerm_resource_group.rg_primary.name
  sku                 = "PerGB2018"
  retention_in_days   = 90
  tags                = var.tags
}


resource "azurerm_application_insights" "appi" {
  name                = "appi-${var.project_name}-${var.environment}"
  location            = azurerm_resource_group.rg_primary.location
  resource_group_name = azurerm_resource_group.rg_primary.name
  workspace_id        = azurerm_log_analytics_workspace.law.id
  application_type    = "web"
  tags                = var.tags
}

resource "azurerm_monitor_diagnostic_setting" "diag_appgw" {
  name                       = "diag-appgw-${var.project_name}"
  target_resource_id        = azurerm_application_gateway.appgw.id
  log_analytics_workspace_id = azurerm_log_analytics_workspace.law.id

  enabled_log {
    category = "ApplicationGatewayAccessLog"
  }
  enabled_log {
    category = "ApplicationGatewayFirewallLog"
  }
  metric {
    category = "AllMetrics"
  }
}

resource "azurerm_monitor_diagnostic_setting" "diag_sql" {
  name                       = "diag-sqldb-${var.project_name}"
  target_resource_id        = azurerm_mssql_database.vendasdb.id
  log_analytics_workspace_id = azurerm_log_analytics_workspace.law.id

  enabled_log {
    category = "SQLInsights"
  }
  enabled_log {
    category = "Errors"
  }
  metric {
    category = "Basic"
  }
}

resource "azurerm_monitor_action_group" "ag_ops" {
  name                = "ag-ops-${var.project_name}"
  resource_group_name = azurerm_resource_group.rg_primary.name
  short_name          = "opsalerts"
  tags                = var.tags

  email_receiver {
    name          = "EquipeOperacoes"
    email_address = var.alert_email_address
  }
}


resource "azurerm_monitor_metric_alert" "alert_cpu" {
  name                = "alert-cpu-alta-${var.project_name}"
  resource_group_name = azurerm_resource_group.rg_primary.name
  scopes              = [azurerm_linux_virtual_machine_scale_set.vmss.id]
  description         = "CPU média da VMSS acima de 80% por 5 minutos"
  severity            = 2
  frequency           = "PT5M"
  window_size         = "PT5M"

  criteria {
    metric_namespace = "Microsoft.Compute/virtualMachineScaleSets"
    metric_name       = "Percentage CPU"
    aggregation       = "Average"
    operator          = "GreaterThan"
    threshold         = 80
  }

  action {
    action_group_id = azurerm_monitor_action_group.ag_ops.id
  }

  tags = var.tags
}

resource "azurerm_monitor_metric_alert" "alert_latency" {
  name                = "alert-latencia-appgw-${var.project_name}"
  resource_group_name = azurerm_resource_group.rg_primary.name
  scopes              = [azurerm_application_gateway.appgw.id]
  description         = "Latência média de resposta acima de 500ms"
  severity            = 2
  frequency           = "PT5M"
  window_size         = "PT5M"

  criteria {
    metric_namespace = "Microsoft.Network/applicationGateways"
    metric_name       = "ApplicationGatewayTotalTime"
    aggregation       = "Average"
    operator          = "GreaterThan"
    threshold         = 500
  }

  action {
    action_group_id = azurerm_monitor_action_group.ag_ops.id
  }

  tags = var.tags
}

resource "azurerm_monitor_metric_alert" "alert_5xx" {
  name                = "alert-criticos-5xx-${var.project_name}"
  resource_group_name = azurerm_resource_group.rg_primary.name
  scopes              = [azurerm_application_gateway.appgw.id]
  description         = "Taxa de respostas HTTP 5xx acima de 1% — possível indisponibilidade do backend"
  severity            = 0
  frequency           = "PT1M"
  window_size         = "PT5M"

  criteria {
    metric_namespace = "Microsoft.Network/applicationGateways"
    metric_name       = "ResponseStatus"
    aggregation       = "Total"
    operator          = "GreaterThan"
    threshold         = 1

    dimension {
      name     = "HttpStatusGroup"
      operator = "Include"
      values   = ["5xx"]
    }
  }

  action {
    action_group_id = azurerm_monitor_action_group.ag_ops.id
  }

  tags = var.tags
}

resource "azurerm_monitor_metric_alert" "alert_sql_dtu" {
  name                = "alert-sql-cpu-alta-${var.project_name}"
  resource_group_name = azurerm_resource_group.rg_primary.name
  scopes              = [azurerm_mssql_database.vendasdb.id]
  description         = "Uso de CPU do Azure SQL Database acima de 90%"
  severity            = 1
  frequency           = "PT5M"
  window_size         = "PT15M"

  criteria {
    metric_namespace = "Microsoft.Sql/servers/databases"
    metric_name       = "cpu_percent"
    aggregation       = "Average"
    operator          = "GreaterThan"
    threshold         = 90
  }

  action {
    action_group_id = azurerm_monitor_action_group.ag_ops.id
  }

  tags = var.tags
}
