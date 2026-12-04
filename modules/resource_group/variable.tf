variable "resource_groups" {
  description = "Resource groups keyed by deployment name."
  type = map(object({
    name     = string
    location = string
  }))
}
