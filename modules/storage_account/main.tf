resource "random_string" "suffix" {
  for_each = var.storage_accounts

  length  = 6
  special = false
  upper   = false
  numeric = true
}

resource "azurerm_storage_account" "this" {
  for_each = var.storage_accounts

  name                     = "${substr(replace(lower(each.value.name_prefix), "-", ""), 0, 18)}${random_string.suffix[each.key].result}"
  location                 = each.value.location
  resource_group_name      = each.value.resource_group_name
  account_tier             = "Standard"
  account_replication_type = "LRS"
  account_kind             = "StorageV2"
  min_tls_version          = "TLS1_2"

  allow_nested_items_to_be_public = false
}

output "ids" {
  value = { for key, account in azurerm_storage_account.this : key => account.id }
}

output "names" {
  value = { for key, account in azurerm_storage_account.this : key => account.name }
}
