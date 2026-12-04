resource "azurerm_virtual_network" "this" {
  for_each = var.virtual_networks

  name                = each.value.name
  location            = each.value.location
  resource_group_name = each.value.resource_group_name
  address_space       = each.value.address_space
}

output "ids" {
  value = { for key, virtual_network in azurerm_virtual_network.this : key => virtual_network.id }
}

output "names" {
  value = { for key, virtual_network in azurerm_virtual_network.this : key => virtual_network.name }
}
