variable "application_gateways" {
  description = "Application Gateways keyed by purpose."
  type = map(object({
    name                 = string
    location             = string
    resource_group_name  = string
    subnet_id            = string
    public_ip_id         = string
    backend_ip_addresses = list(string)
  }))
}
