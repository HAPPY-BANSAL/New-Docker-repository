variable "virtual_networks" {
  description = "Virtual networks keyed by deployment name."
  type = map(object({
    name                = string
    location            = string
    resource_group_name = string
    address_space       = list(string)
  }))
}
