variable "public_ips" {
  description = "Public IPs keyed by the resource they serve."
  type = map(object({
    name                = string
    location            = string
    resource_group_name = string
  }))
}
