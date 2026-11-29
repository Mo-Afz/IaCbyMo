variable "location" {
  description = "Azure region for the scale set."
  type        = string
}

variable "resource_group_name" {
  description = "Name of the existing resource group that holds the scale set."
  type        = string
}

variable "vmss_name" {
  description = "Name of the virtual machine scale set."
  type        = string
}

variable "subnet_id" {
  description = "ID of the subnet that the scale set instances attach to."
  type        = string
}

variable "admin_username" {
  description = "Administrator username for SSH login."
  type        = string
}

variable "ssh_public_key" {
  description = "SSH public key (ssh-rsa format, at least 2048 bits) used to authenticate to the instances."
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
  description = "Tags applied to the scale set."
  type        = map(string)
  default     = {}
}
