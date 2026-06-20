# SQL SERVER — PRIMÁRIO (Brazil South)

resource "azurerm_mssql_server" "sql_primary" {
  name                = "sql-${var.project_name}-${var.environment}-${random_string.suffix.result}"
  resource_group_name = azurerm_resource_group.rg_primary.name
  location            = azurerm_resource_group.rg_primary.location
  version             = "12.0"

  administrator_login          = var.sql_admin_login
  administrator_login_password = var.sql_admin_password

  minimum_tls_version          = "1.2"
  public_network_access_enabled = false # Acesso somente via Private Endpoint

  azuread_administrator {
    login_username = var.aad_admin_login_name
    object_id       = var.aad_admin_object_id
    azuread_authentication_only = true
  }

  tags = var.tags
}

resource "azurerm_mssql_database" "vendasdb" {
  name        = "VendasDB"
  server_id   = azurerm_mssql_server.sql_primary.id
  sku_name    = var.sql_database_sku
  max_size_gb = var.sql_database_max_size_gb
  zone_redundant = true

  short_term_retention_policy {
    retention_days = 14
  }

  long_term_retention_policy {
    weekly_retention  = "P4W"
    monthly_retention = "P12M"
    yearly_retention  = "P5Y"
    week_of_year      = 1
  }

  tags = var.tags
}

# SQL SERVER — SECUNDÁRIO / DR (South Central US)
resource "azurerm_mssql_server" "sql_dr" {
  name                = "sql-${var.project_name}-dr-${random_string.suffix.result}"
  resource_group_name = azurerm_resource_group.rg_dr.name
  location            = azurerm_resource_group.rg_dr.location
  version             = "12.0"

  administrator_login          = var.sql_admin_login
  administrator_login_password = var.sql_admin_password

  minimum_tls_version            = "1.2"
  public_network_access_enabled  = false

  azuread_administrator {
    login_username = var.aad_admin_login_name
    object_id       = var.aad_admin_object_id
    azuread_authentication_only = true
  }

  tags = var.tags
}


# AUTO-FAILOVER GROUP — fg-ecommerce-pro
resource "azurerm_mssql_failover_group" "fg" {
  name      = "fg-${var.project_name}-${var.environment}"
  server_id = azurerm_mssql_server.sql_primary.id

  databases = [
    azurerm_mssql_database.vendasdb.id
  ]

  partner_server {
    id = azurerm_mssql_server.sql_dr.id
  }

  read_write_endpoint_failover_policy {
    mode          = "Automatic"
    grace_minutes = 1 # 60 segundos, conforme documentado
  }

  tags = var.tags
}

resource "azurerm_private_dns_zone" "sql_dns_zone" {
  name                = "privatelink.database.windows.net"
  resource_group_name = azurerm_resource_group.rg_primary.name
  tags                = var.tags
}

resource "azurerm_private_dns_zone_virtual_network_link" "sql_dns_link" {
  name                  = "link-${var.project_name}-sqldns"
  resource_group_name  = azurerm_resource_group.rg_primary.name
  private_dns_zone_name = azurerm_private_dns_zone.sql_dns_zone.name
  virtual_network_id    = azurerm_virtual_network.vnet.id
  registration_enabled   = false
}

resource "azurerm_private_endpoint" "pe_sqldb" {
  name                = "pe-sqldb-${var.project_name}"
  location            = azurerm_resource_group.rg_primary.location
  resource_group_name = azurerm_resource_group.rg_primary.name
  subnet_id            = azurerm_subnet.snet_db.id
  tags                 = var.tags

  private_service_connection {
    name                           = "psc-sqldb-${var.project_name}"
    private_connection_resource_id = azurerm_mssql_server.sql_primary.id
    subresource_names              = ["sqlServer"]
    is_manual_connection            = false
  }

  private_dns_zone_group {
    name                 = "default"
    private_dns_zone_ids = [azurerm_private_dns_zone.sql_dns_zone.id]
  }
}

resource "azurerm_role_assignment" "vmss_sql_contributor_reader" {
  scope                = azurerm_mssql_server.sql_primary.id
  role_definition_name = "Reader"
  principal_id         = azurerm_linux_virtual_machine_scale_set.vmss.identity[0].principal_id
}
