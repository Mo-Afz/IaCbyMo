variable "resource_group_id" {
  description = "ID of the resource group that the policies are assigned to."
  type        = string
}

variable "allowed_locations" {
  description = "Azure regions in which resources may be created."
  type        = list(string)
  default     = ["eastus", "eastus2", "centralus", "southcentralus", "westus", "westus2"]
}
