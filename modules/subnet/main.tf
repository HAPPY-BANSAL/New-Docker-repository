resource "azurerm_subnet" "this" {
  for_each = var.subnets

  name                 = each.value.name
  resource_group_name  = each.value.resource_group_name
  virtual_network_name = each.value.virtual_network_name
  address_prefixes     = [each.value.address_prefix]
}

output "ids" {
  value = { for key, subnet in azurerm_subnet.this : key => subnet.id }
}

output "names" {
  value = { for key, subnet in azurerm_subnet.this : key => subnet.name }
}
