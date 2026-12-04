resource "azurerm_bastion_host" "this" {
  for_each = var.bastions

  name                = each.value.name
  location            = each.value.location
  resource_group_name = each.value.resource_group_name
  sku                 = "Standard"
  tunneling_enabled   = true
  copy_paste_enabled  = true
  file_copy_enabled   = true
  ip_connect_enabled  = true

  ip_configuration {
    name                 = "bastion-ip-configuration"
    subnet_id            = each.value.subnet_id
    public_ip_address_id = each.value.public_ip_id
  }
}

output "ids" {
  value = { for key, bastion in azurerm_bastion_host.this : key => bastion.id }
}
