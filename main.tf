terraform {
  required_version = ">= 1.6.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.90"
    }
  }
}

provider "azurerm" {
  features {}
}

resource "azurerm_resource_group" "main" {
  name     = var.resource_group_name
  location = var.location

  tags = var.tags
}

module "networking" {
  source = "./modules/networking"

  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  vnet_name           = var.vnet_name
  subnet_name         = var.subnet_name
  nsg_name            = var.nsg_name
  address_space       = var.address_space
  subnet_prefixes     = var.subnet_prefixes
  ssh_source_prefix   = var.ssh_source_prefix
  tags                = var.tags
}

module "compute" {
  source = "./modules/compute"

  location            = azurerm_resource_group.main.location
  resource_group_name = azurerm_resource_group.main.name
  vmss_name           = var.vmss_name
  subnet_id           = module.networking.subnet_id
  instance_count      = var.instance_count
  admin_username      = var.admin_username
  ssh_public_key      = var.ssh_public_key
  sku                 = var.sku
  enable_premium      = var.enable_premium
  zones               = var.zones
  tags                = var.tags
}

# The governance policies are assigned after the compute layer so that they
# cannot block the initial deployment of the resources they govern.
module "governance" {
  source = "./modules/governance"

  resource_group_id = azurerm_resource_group.main.id

  depends_on = [module.compute]
}
