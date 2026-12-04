variable "storage_accounts" {
  description = "Storage accounts keyed by purpose."
  type = map(object({
    name_prefix         = string
    location            = string
    resource_group_name = string
  }))
}
