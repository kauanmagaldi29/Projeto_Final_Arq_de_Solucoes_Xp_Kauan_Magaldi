# MAIN — Resource Group e recursos transversais


# Sufixo aleatório para garantir nomes globalmente únicos
resource "random_string" "suffix" {
  length  = 5
  special = false
  upper   = false
  numeric = true
}

resource "azurerm_resource_group" "rg_primary" {
  name     = "rg-${var.project_name}-${var.environment}"
  location = var.location_primary
  tags     = var.tags
}

resource "azurerm_resource_group" "rg_dr" {
  name     = "rg-${var.project_name}-dr"
  location = var.location_dr
  tags     = var.tags
}
