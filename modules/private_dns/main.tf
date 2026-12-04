resource "azurerm_private_dns_zone" "this" {
  for_each = var.private_dns_zones

  name                = each.value.name
  resource_group_name = each.value.resource_group_name
}

resource "azurerm_private_dns_zone_virtual_network_link" "this" {
  for_each = var.private_dns_zones

  name                  = "${replace(each.value.name, ".", "-")}-vnet-link"
  resource_group_name   = each.value.resource_group_name
  private_dns_zone_name = azurerm_private_dns_zone.this[each.key].name
  virtual_network_id    = each.value.virtual_network_id
  registration_enabled = true
}

output "ids" {
  value = { for key, zone in azurerm_private_dns_zone.this : key => zone.id }
}
