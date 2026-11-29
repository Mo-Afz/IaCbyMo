variable "location" {
  description = "Azure region for resource deployment."
  type        = string
  default     = "eastus"
}

variable "resource_group_name" {
  description = "Name of the resource group."
  type        = string
  default     = "rg-IaCbyMo"
}

variable "vnet_name" {
  description = "Name of the virtual network."
  type        = string
  default     = "vnet-main"
}

variable "address_space" {
  description = "Address space of the virtual network, in CIDR notation."
  type        = list(string)
  default     = ["10.0.0.0/16"]
}

variable "subnet_name" {
  description = "Name of the subnet."
  type        = string
  default     = "subnet-main"
}

variable "subnet_prefixes" {
  description = "Address prefixes of the subnet, in CIDR notation."
  type        = list(string)
  default     = ["10.0.1.0/24"]
}

variable "nsg_name" {
  description = "Name of the network security group."
  type        = string
  default     = "nsg-ssh"
}

variable "ssh_source_prefix" {
  description = "Source address prefix allowed to reach port 22. Use a service tag such as VirtualNetwork, or a CIDR range such as 203.0.113.0/24."
  type        = string
  default     = "VirtualNetwork"
}

variable "vmss_name" {
  description = "Name of the virtual machine scale set."
  type        = string
  default     = "vmss-main"
}

variable "admin_username" {
  description = "Administrator username for SSH login."
  type        = string
  default     = "azureuser"
}

variable "ssh_public_key" {
  description = "SSH public key (ssh-rsa format, at least 2048 bits) used to authenticate to the scale set instances."
  type        = string
}

variable "instance_count" {
  description = "Number of scale set instances."
  type        = number
  default     = 2
}

variable "sku" {
  description = "Virtual machine size for the scale set instances."
  type        = string
  default     = "Standard_DS1_v2"
}

variable "enable_premium" {
  description = "Use Premium_LRS for the OS disk instead of Standard_LRS. The selected SKU must support premium storage."
  type        = bool
  default     = false
}

variable "zones" {
  description = "Availability zones for the scale set. Set to an empty list for regions without availability zones."
  type        = list(string)
  default     = ["1", "2", "3"]
}

variable "tags" {
  description = "Tags applied to all resources. The governance module denies resources that have no tags."
  type        = map(string)
  default = {
    project    = "IaCbyMo"
    managed_by = "terraform"
  }
}
