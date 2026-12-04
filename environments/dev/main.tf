locals {
  name_prefix = "${var.project_name}-${var.environment}"

  resource_groups = {
    main = {
      name     = "rg-${local.name_prefix}"
      location = var.location
    }
  }

  virtual_networks = {
    main = {
      name                = "vnet-${local.name_prefix}"
      location            = var.location
      resource_group_name = module.resource_group.names["main"]
      address_space       = var.vnet_address_space
    }
  }

  subnets = {
    app_gateway = {
      name                 = "snet-appgw-${var.environment}"
      resource_group_name  = module.resource_group.names["main"]
      virtual_network_name = module.virtual_network.names["main"]
      address_prefix       = var.app_gateway_subnet_cidr
    }
    workload = {
      name                 = "snet-workload-${var.environment}"
      resource_group_name  = module.resource_group.names["main"]
      virtual_network_name = module.virtual_network.names["main"]
      address_prefix       = var.workload_subnet_cidr
    }
    firewall = {
      name                 = "AzureFirewallSubnet"
      resource_group_name  = module.resource_group.names["main"]
      virtual_network_name = module.virtual_network.names["main"]
      address_prefix       = var.firewall_subnet_cidr
    }
    bastion = {
      name                 = "AzureBastionSubnet"
      resource_group_name  = module.resource_group.names["main"]
      virtual_network_name = module.virtual_network.names["main"]
      address_prefix       = var.bastion_subnet_cidr
    }
  }

  public_ips = {
    app_gateway = {
      name                = "pip-appgw-${var.environment}"
      location            = var.location
      resource_group_name = module.resource_group.names["main"]
    }
    firewall = {
      name                = "pip-firewall-${var.environment}"
      location            = var.location
      resource_group_name = module.resource_group.names["main"]
    }
    bastion = {
      name                = "pip-bastion-${var.environment}"
      location            = var.location
      resource_group_name = module.resource_group.names["main"]
    }
  }

  network_security_groups = {
    workload = {
      name                = "nsg-workload-${var.environment}"
      location            = var.location
      resource_group_name = module.resource_group.names["main"]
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

  subnet_nsg_associations = {
    workload = {
      subnet_id                 = module.subnet.ids["workload"]
      network_security_group_id = module.network_security_group.ids["workload"]
    }
  }

  virtual_machines = {
    linux_01 = {
      name                = "vm-${var.environment}-linux-01"
      location            = var.location
      resource_group_name = module.resource_group.names["main"]
      subnet_id           = module.subnet.ids["workload"]
      vm_size             = var.vm_size
      admin_username      = var.admin_username
      ssh_public_key      = var.ssh_public_key
    }
    linux_02 = {
      name                = "vm-${var.environment}-linux-02"
      location            = var.location
      resource_group_name = module.resource_group.names["main"]
      subnet_id           = module.subnet.ids["workload"]
      vm_size             = var.vm_size
      admin_username      = var.admin_username
      ssh_public_key      = var.ssh_public_key
    }
  }

  storage_accounts = {
    primary = {
      name_prefix         = "st${var.project_name}${var.environment}"
      location            = var.location
      resource_group_name = module.resource_group.names["main"]
    }
  }

  key_vaults = {
    primary = {
      name_prefix         = "kv-${var.project_name}-${var.environment}"
      location            = var.location
      resource_group_name = module.resource_group.names["main"]
    }
  }

  application_gateways = {
    primary = {
      name                 = "agw-${var.environment}"
      location             = var.location
      resource_group_name  = module.resource_group.names["main"]
      subnet_id            = module.subnet.ids["app_gateway"]
      public_ip_id         = module.public_ip.ids["app_gateway"]
      backend_ip_addresses = [
        module.linux_vm.private_ip_addresses["linux_01"],
        module.linux_vm.private_ip_addresses["linux_02"]
      ]
    }
  }

  firewalls = {
    primary = {
      name                = "afw-${var.environment}"
      location            = var.location
      resource_group_name = module.resource_group.names["main"]
      subnet_id           = module.subnet.ids["firewall"]
      public_ip_id        = module.public_ip.ids["firewall"]
    }
  }

  private_dns_zones = {
    primary = {
      name                = var.private_dns_zone_name
      resource_group_name = module.resource_group.names["main"]
      virtual_network_id  = module.virtual_network.ids["main"]
    }
  }

  bastions = {
    primary = {
      name                = "bas-${var.environment}"
      location            = var.location
      resource_group_name = module.resource_group.names["main"]
      subnet_id           = module.subnet.ids["bastion"]
      public_ip_id        = module.public_ip.ids["bastion"]
    }
  }
}

module "resource_group" {
  source          = "../../modules/resource_group"
  resource_groups = local.resource_groups
}

module "virtual_network" {
  source           = "../../modules/virtual_network"
  virtual_networks = local.virtual_networks
}

module "subnet" {
  source  = "../../modules/subnet"
  subnets = local.subnets
}

module "public_ip" {
  source     = "../../modules/public_ip"
  public_ips = local.public_ips
}

module "network_security_group" {
  source                  = "../../modules/network_security_group"
  network_security_groups = local.network_security_groups
}

module "subnet_nsg_association" {
  source                    = "../../modules/subnet_nsg_association"
  subnet_nsg_associations   = local.subnet_nsg_associations
  depends_on                = [module.network_security_group]
}

module "linux_vm" {
  source           = "../../modules/linux_vm"
  virtual_machines = local.virtual_machines
  depends_on       = [module.subnet_nsg_association]
}

module "storage_account" {
  source          = "../../modules/storage_account"
  storage_accounts = local.storage_accounts
}

module "key_vault" {
  source     = "../../modules/key_vault"
  key_vaults = local.key_vaults
}

module "application_gateway" {
  source               = "../../modules/application_gateway"
  application_gateways = local.application_gateways
}

module "azure_firewall" {
  source    = "../../modules/azure_firewall"
  firewalls = local.firewalls
}

module "private_dns" {
  source           = "../../modules/private_dns"
  private_dns_zones = local.private_dns_zones
}

module "bastion" {
  source   = "../../modules/bastion"
  bastions = local.bastions
}
