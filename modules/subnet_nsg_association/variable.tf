variable "subnet_nsg_associations" {
  description = "Subnet-to-NSG associations keyed by subnet role."
  type = map(object({
    subnet_id                 = string
    network_security_group_id = string
  }))
}
