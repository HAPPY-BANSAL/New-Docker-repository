variable "virtual_machines" {
  description = "Linux VMs keyed by instance name."
  type = map(object({
    name                = string
    location            = string
    resource_group_name = string
    subnet_id           = string
    vm_size             = string
    admin_username      = string
    ssh_public_key      = string
  }))
}
