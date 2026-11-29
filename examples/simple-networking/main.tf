# Example: the networking module on its own.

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
  default     = "rg-iacbymo-network-example"
}

resource "azurerm_resource_group" "example" {
  name     = var.resource_group_name
  location = var.location
}

module "networking" {
  source = "../../modules/networking"

  location            = azurerm_resource_group.example.location
  resource_group_name = azurerm_resource_group.example.name
  vnet_name           = "vnet-example"
  subnet_name         = "subnet-example"
  nsg_name            = "nsg-example"
}

output "vnet_name" {
  description = "Name of the virtual network."
  value       = module.networking.vnet_name
}

output "subnet_id" {
  description = "ID of the subnet."
  value       = module.networking.subnet_id
}
