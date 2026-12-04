resource "azurerm_public_ip" "this" {
  for_each = var.public_ips

  name                = each.value.name
  location            = each.value.location
  resource_group_name = each.value.resource_group_name
  allocation_method   = "Static"
  sku                 = "Standard"
}

output "ids" {
  value = { for key, public_ip in azurerm_public_ip.this : key => public_ip.id }
}

output "ip_addresses" {
  value = { for key, public_ip in azurerm_public_ip.this : key => public_ip.ip_address }
}
