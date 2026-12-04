data "azurerm_subnet" "this" {
  for_each = {
    app_gateway = "snet-appgw-${var.environment}"
    workload    = "snet-workload-${var.environment}"
    firewall    = "AzureFirewallSubnet"
    bastion     = "AzureBastionSubnet"
  }

  name                 = each.value
  resource_group_name  = "rg-${var.project_name}-${var.environment}"
  virtual_network_name = "vnet-${var.project_name}-${var.environment}"

  depends_on = [module.subnet]
}

data "azurerm_public_ip" "this" {
  for_each = {
    app_gateway = "pip-appgw-${var.environment}"
    firewall    = "pip-firewall-${var.environment}"
    bastion     = "pip-bastion-${var.environment}"
  }

  name                = each.value
  resource_group_name = "rg-${var.project_name}-${var.environment}"

  depends_on = [module.public_ip]
}

data "azurerm_network_security_group" "this" {
  for_each = {
    workload = "nsg-workload-${var.environment}"
  }

  name                = each.value
  resource_group_name = "rg-${var.project_name}-${var.environment}"

  depends_on = [module.network_security_group]
}

data "azurerm_network_interface" "this" {
  for_each = {
    linux_01 = "vm-${var.environment}-linux-01-nic"
    linux_02 = "vm-${var.environment}-linux-02-nic"
  }

  name                = each.value
  resource_group_name = "rg-${var.project_name}-${var.environment}"

  depends_on = [module.linux_vm]
}

data "azurerm_virtual_network" "this" {
  for_each = {
    main = "vnet-${var.project_name}-${var.environment}"
  }

  name                = each.value
  resource_group_name = "rg-${var.project_name}-${var.environment}"

  depends_on = [module.virtual_network]
}

module "resource_group" {
  source = "../../modules/resource_group"

  resource_groups = {
    main = {
      name     = "rg-${var.project_name}-${var.environment}"
      location = var.location
    }
  }
}

module "virtual_network" {
  source = "../../modules/virtual_network"

  virtual_networks = {
    main = {
      name                = "vnet-${var.project_name}-${var.environment}"
      location            = var.location
      resource_group_name = "rg-${var.project_name}-${var.environment}"
      address_space       = var.vnet_address_space
    }
  }
}

module "subnet" {
  source = "../../modules/subnet"

  subnets = {
    app_gateway = {
      name                 = "snet-appgw-${var.environment}"
      resource_group_name  = "rg-${var.project_name}-${var.environment}"
      virtual_network_name = "vnet-${var.project_name}-${var.environment}"
      address_prefix       = var.app_gateway_subnet_cidr
    }
    workload = {
      name                 = "snet-workload-${var.environment}"
      resource_group_name  = "rg-${var.project_name}-${var.environment}"
      virtual_network_name = "vnet-${var.project_name}-${var.environment}"
      address_prefix       = var.workload_subnet_cidr
    }
    firewall = {
      name                 = "AzureFirewallSubnet"
      resource_group_name  = "rg-${var.project_name}-${var.environment}"
      virtual_network_name = "vnet-${var.project_name}-${var.environment}"
      address_prefix       = var.firewall_subnet_cidr
    }
    bastion = {
      name                 = "AzureBastionSubnet"
      resource_group_name  = "rg-${var.project_name}-${var.environment}"
      virtual_network_name = "vnet-${var.project_name}-${var.environment}"
      address_prefix       = var.bastion_subnet_cidr
    }
  }
}

module "public_ip" {
  source = "../../modules/public_ip"

  public_ips = {
    app_gateway = {
      name                = "pip-appgw-${var.environment}"
      location            = var.location
      resource_group_name = "rg-${var.project_name}-${var.environment}"
    }
    firewall = {
      name                = "pip-firewall-${var.environment}"
      location            = var.location
      resource_group_name = "rg-${var.project_name}-${var.environment}"
    }
    bastion = {
      name                = "pip-bastion-${var.environment}"
      location            = var.location
      resource_group_name = "rg-${var.project_name}-${var.environment}"
    }
  }
}

module "network_security_group" {
  source = "../../modules/network_security_group"

  network_security_groups = {
    workload = {
      name                = "nsg-workload-${var.environment}"
      location            = var.location
      resource_group_name = "rg-${var.project_name}-${var.environment}"
      security_rules = [
        {
          name                       = "AllowHttpFromAppGateway"
          priority                   = 100
          direction                  = "Inbound"
          access                     = "Allow"
          protocol                   = "Tcp"
          source_port_range          = "*"
          destination_port_range     = "80"
          source_address_prefix      = var.app_gateway_subnet_cidr
          destination_address_prefix = "*"
        },
        {
          name                       = "AllowSshFromBastion"
          priority                   = 110
          direction                  = "Inbound"
          access                     = "Allow"
          protocol                   = "Tcp"
          source_port_range          = "*"
          destination_port_range     = "22"
          source_address_prefix      = var.bastion_subnet_cidr
          destination_address_prefix = "*"
        },
        {
          name                       = "DenyOtherVnetInbound"
          priority                   = 4096
          direction                  = "Inbound"
          access                     = "Deny"
          protocol                   = "*"
          source_port_range          = "*"
          destination_port_range     = "*"
          source_address_prefix      = "VirtualNetwork"
          destination_address_prefix = "*"
        }
      ]
    }
  }
}

module "subnet_nsg_association" {
  source = "../../modules/subnet_nsg_association"

  subnet_nsg_associations = {
    workload = {
      subnet_id                 = data.azurerm_subnet.this["workload"].id
      network_security_group_id = data.azurerm_network_security_group.this["workload"].id
    }
  }

  depends_on = [module.network_security_group]
}

module "linux_vm" {
  source = "../../modules/linux_vm"

  virtual_machines = {
    linux_01 = {
      name                = "vm-${var.environment}-linux-01"
      location            = var.location
      resource_group_name = "rg-${var.project_name}-${var.environment}"
      subnet_id           = data.azurerm_subnet.this["workload"].id
      vm_size             = var.vm_size
      admin_username      = var.admin_username
      ssh_public_key      = var.ssh_public_key
    }
    linux_02 = {
      name                = "vm-${var.environment}-linux-02"
      location            = var.location
      resource_group_name = "rg-${var.project_name}-${var.environment}"
      subnet_id           = data.azurerm_subnet.this["workload"].id
      vm_size             = var.vm_size
      admin_username      = var.admin_username
      ssh_public_key      = var.ssh_public_key
    }
  }

  depends_on = [module.subnet_nsg_association]
}

module "storage_account" {
  source = "../../modules/storage_account"

  storage_accounts = {
    primary = {
      name_prefix         = "st${var.project_name}${var.environment}"
      location            = var.location
      resource_group_name = "rg-${var.project_name}-${var.environment}"
    }
  }
}

module "key_vault" {
  source = "../../modules/key_vault"

  key_vaults = {
    primary = {
      name_prefix         = "kv-${var.project_name}-${var.environment}"
      location            = var.location
      resource_group_name = "rg-${var.project_name}-${var.environment}"
    }
  }
}

module "application_gateway" {
  source = "../../modules/application_gateway"

  application_gateways = {
    primary = {
      name                = "agw-${var.environment}"
      location            = var.location
      resource_group_name = "rg-${var.project_name}-${var.environment}"
      subnet_id           = data.azurerm_subnet.this["app_gateway"].id
      public_ip_id        = data.azurerm_public_ip.this["app_gateway"].id
      backend_ip_addresses = [
        data.azurerm_network_interface.this["linux_01"].ip_configuration[0].private_ip_address,
        data.azurerm_network_interface.this["linux_02"].ip_configuration[0].private_ip_address
      ]
    }
  }
}

module "azure_firewall" {
  source = "../../modules/azure_firewall"

  firewalls = {
    primary = {
      name                = "afw-${var.environment}"
      location            = var.location
      resource_group_name = "rg-${var.project_name}-${var.environment}"
      subnet_id           = data.azurerm_subnet.this["firewall"].id
      public_ip_id        = data.azurerm_public_ip.this["firewall"].id
    }
  }
}

module "private_dns" {
  source = "../../modules/private_dns"

  private_dns_zones = {
    primary = {
      name                = var.private_dns_zone_name
      resource_group_name = "rg-${var.project_name}-${var.environment}"
      virtual_network_id  = data.azurerm_virtual_network.this["main"].id
    }
  }
}

module "bastion" {
  source = "../../modules/bastion"

  bastions = {
    primary = {
      name                = "bas-${var.environment}"
      location            = var.location
      resource_group_name = "rg-${var.project_name}-${var.environment}"
      subnet_id           = data.azurerm_subnet.this["bastion"].id
      public_ip_id        = data.azurerm_public_ip.this["bastion"].id
    }
  }
}
