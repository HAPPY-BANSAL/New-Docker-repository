resource "azurerm_resource_group" "this" {
  for_each = var.resource_groups

  name     = each.value.name
  location = each.value.location
}

output "ids" {
  value = { for key, resource_group in azurerm_resource_group.this : key => resource_group.id }
}

output "names" {
  value = { for key, resource_group in azurerm_resource_group.this : key => resource_group.name }
}
