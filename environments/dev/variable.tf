variable "subscription_id" {
  description = "Azure subscription ID. Leave null to use the active Azure CLI subscription."
  type        = string
  default     = null
}

variable "project_name" {
  description = "Project identifier used in Azure resource names."
  type        = string
  default     = "azure"
}

variable "environment" {
  description = "Deployment environment."
  type        = string
  default     = "dev"
}

variable "location" {
  description = "Azure region for regional resources."
  type        = string
  default     = "eastus"
}

variable "vnet_address_space" {
  description = "Address space for the virtual network."
  type        = list(string)
  default     = ["10.0.0.0/16"]
}

variable "app_gateway_subnet_cidr" {
  description = "CIDR for the Application Gateway subnet."
  type        = string
  default     = "10.0.1.0/24"
}

variable "workload_subnet_cidr" {
  description = "CIDR for the Linux VM subnet."
  type        = string
  default     = "10.0.2.0/24"
}

variable "firewall_subnet_cidr" {
  description = "CIDR for the Azure Firewall subnet. Azure requires at least /26."
  type        = string
  default     = "10.0.3.0/26"
}

variable "bastion_subnet_cidr" {
  description = "CIDR for the dedicated Azure Bastion subnet. Azure requires at least /26."
  type        = string
  default     = "10.0.4.0/26"
}

variable "vm_size" {
  description = "Azure VM size for both Linux VMs."
  type        = string
  default     = "Standard_B2s"
}

variable "admin_username" {
  description = "Administrator username for both Linux VMs."
  type        = string
  default     = "azureadmin"
}

variable "ssh_public_key" {
  description = "SSH public key used to access both Linux VMs through Bastion."
  type        = string
  default     = ""

  validation {
    condition     = startswith(trimspace(var.ssh_public_key), "ssh-")
    error_message = "Set ssh_public_key to a valid SSH public key line in terraform.tfvars."
  }
}

variable "private_dns_zone_name" {
  description = "Private DNS zone linked to the virtual network."
  type        = string
  default     = "dev.internal"
}
