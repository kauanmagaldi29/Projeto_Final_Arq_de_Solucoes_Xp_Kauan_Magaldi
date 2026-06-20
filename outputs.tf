# OUTPUTS
output "application_gateway_public_ip" {
  description = "Endereço IP público do Application Gateway (ponto único de entrada)."
  value       = azurerm_public_ip.pip_appgw.ip_address
}

output "vmss_id" {
  description = "ID do Virtual Machine Scale Set."
  value       = azurerm_linux_virtual_machine_scale_set.vmss.id
}

output "vmss_managed_identity_principal_id" {
  description = "Principal ID da Managed Identity da VMSS — use para configurar permissões adicionais."
  value       = azurerm_linux_virtual_machine_scale_set.vmss.identity[0].principal_id
}

output "sql_server_primary_fqdn" {
  description = "FQDN do servidor SQL primário (Brazil South)."
  value       = azurerm_mssql_server.sql_primary.fully_qualified_domain_name
}

output "sql_server_dr_fqdn" {
  description = "FQDN do servidor SQL secundário de DR (South Central US)."
  value       = azurerm_mssql_server.sql_dr.fully_qualified_domain_name
}

output "sql_failover_group_listener" {
  description = "Endpoint de leitura/escrita do Failover Group — usar este FQDN na connection string da aplicação."
  value       = azurerm_mssql_failover_group.fg.id
}

output "key_vault_uri" {
  description = "URI do Azure Key Vault."
  value       = azurerm_key_vault.kv.vault_uri
}

output "log_analytics_workspace_id" {
  description = "ID do Log Analytics Workspace."
  value       = azurerm_log_analytics_workspace.law.id
}

output "application_insights_instrumentation_key" {
  description = "Instrumentation Key do Application Insights (sensível)."
  value       = azurerm_application_insights.appi.instrumentation_key
  sensitive   = true
}

output "resource_group_primary" {
  description = "Nome do Resource Group da região primária."
  value       = azurerm_resource_group.rg_primary.name
}

output "resource_group_dr" {
  description = "Nome do Resource Group da região de DR."
  value       = azurerm_resource_group.rg_dr.name
}
