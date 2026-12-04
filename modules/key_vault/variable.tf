variable "key_vaults" {
  description = "Key Vaults keyed by purpose."
  type = map(object({
    name_prefix         = string
    location            = string
    resource_group_name = string
  }))
}
