data "azurerm_client_config" "current" {
  for_each = var.key_vaults
}

resource "random_string" "suffix" {
  for_each = var.key_vaults

  length  = 6
  special = false
  upper   = false
  numeric = true
}

resource "azurerm_key_vault" "this" {
  for_each = var.key_vaults

  name                = "${substr(replace(lower(each.value.name_prefix), "-", ""), 0, 18)}${random_string.suffix[each.key].result}"
  location            = each.value.location
  resource_group_name = each.value.resource_group_name
  tenant_id           = data.azurerm_client_config.current[each.key].tenant_id
  sku_name            = "standard"

  enable_rbac_authorization     = true
  soft_delete_retention_days    = 7
  purge_protection_enabled      = true
  public_network_access_enabled = true
}

output "ids" {
  value = { for key, vault in azurerm_key_vault.this : key => vault.id }
}

output "names" {
  value = { for key, vault in azurerm_key_vault.this : key => vault.name }
}
