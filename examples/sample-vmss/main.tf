# Example: a Linux virtual machine scale set with networking and governance,
# built from the modules in this repository.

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

variable "location" {
  description = "Azure region for resource deployment."
  type        = string
  default     = "eastus"
}

variable "resource_group_name" {
  description = "Name of the resource group created by this example."
  type        = string
  default     = "rg-iacbymo-example"
}

variable "admin_username" {
  description = "Administrator username for SSH login."
  type        = string
  default     = "azureuser"
}

variable "ssh_public_key" {
  description = "SSH public key (ssh-rsa format, at least 2048 bits) used to authenticate to the instances."
  type        = string
}

locals {
  tags = {
    project     = "IaCbyMo"
    environment = "example"
    managed_by  = "terraform"
  }
}

resource "azurerm_resource_group" "example" {
  name     = var.resource_group_name
  location = var.location

  tags = local.tags
}

module "networking" {
  source = "../../modules/networking"

  location            = azurerm_resource_group.example.location
  resource_group_name = azurerm_resource_group.example.name
  vnet_name           = "vnet-app"
  subnet_name         = "subnet-app"
  nsg_name            = "nsg-app"
  address_space       = ["10.10.0.0/16"]
  subnet_prefixes     = ["10.10.1.0/24"]
  tags                = local.tags
}

module "compute" {
  source = "../../modules/compute"

  location            = azurerm_resource_group.example.location
  resource_group_name = azurerm_resource_group.example.name
  vmss_name           = "vmss-app"
  subnet_id           = module.networking.subnet_id
  instance_count      = 3
  sku                 = "Standard_DS2_v2"
  admin_username      = var.admin_username
  ssh_public_key      = var.ssh_public_key
  tags                = local.tags
}

module "governance" {
  source = "../../modules/governance"

  resource_group_id = azurerm_resource_group.example.id

  depends_on = [module.compute]
}

output "vmss_name" {
  description = "Name of the deployed virtual machine scale set."
  value       = module.compute.vmss_name
}

output "subnet_id" {
  description = "ID of the subnet used by the scale set."
  value       = module.networking.subnet_id
}
