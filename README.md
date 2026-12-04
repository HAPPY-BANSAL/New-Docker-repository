# New-Docker-repository

## Azure Terraform infrastructure

The `environments/dev` configuration deploys a resource group, VNet with
application gateway, workload, firewall, and Bastion subnets, two Ubuntu VMs,
storage account, Key Vault, Application Gateway, NSG and workload-subnet
association, Azure Firewall, private DNS zone and VNet link, and public IPs
for the gateway, firewall, and Bastion.

Each child module contains only `main.tf` and `variable.tf`. Resource modules
take keyed maps and use `for_each`, so instances can be added by extending the
maps in the dev configuration. The dev root configuration contains
`provider.tf`, `main.tf`, `variable.tf`, and `terraform.tfvars`.
Child modules have no output blocks; the root uses Azure data sources to look
up resource IDs and VM addresses needed for module wiring.

### Deploy

1. Authenticate with Azure CLI (`az login`) and select the intended subscription.
2. Add your desired values to `environments/dev/terraform.tfvars`, including
   your SSH **public** key.
3. From `environments/dev`, run:

   ```sh
   terraform init
   terraform plan
   terraform apply
   ```

Storage-account and Key Vault names receive random suffixes to satisfy Azure's
global naming requirements. The firewall is provisioned with its public IP but
has no rules or route-table association; traffic is not routed through it.
The VMs have no public IPs and can be accessed through Bastion.