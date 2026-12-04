variable "private_dns_zones" {
  description = "Private DNS zones and VNet links keyed by purpose."
  type = map(object({
    name                = string
    resource_group_name = string
    virtual_network_id  = string
  }))
}
