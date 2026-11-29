variable "location" {
  description = "Azure region for the networking resources."
  type        = string
}

variable "resource_group_name" {
  description = "Name of the existing resource group that holds the networking resources."
  type        = string
}

variable "vnet_name" {
  description = "Name of the virtual network."
  type        = string
}

variable "address_space" {
  description = "Address space of the virtual network, in CIDR notation."
  type        = list(string)
  default     = ["10.0.0.0/16"]
}

variable "subnet_name" {
  description = "Name of the subnet."
  type        = string
}

variable "subnet_prefixes" {
  description = "Address prefixes of the subnet, in CIDR notation."
  type        = list(string)
  default     = ["10.0.1.0/24"]
}

variable "nsg_name" {
  description = "Name of the network security group."
  type        = string
}

variable "ssh_source_prefix" {
  description = "Source address prefix allowed to reach port 22. Use a service tag such as VirtualNetwork, or a CIDR range."
  type        = string
  default     = "VirtualNetwork"
}

variable "tags" {
  description = "Tags applied to the resources that support them."
  type        = map(string)
  default     = {}
}
