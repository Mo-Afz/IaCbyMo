output "resource_group_name" {
  description = "Name of the resource group."
  value       = azurerm_resource_group.main.name
}

output "vnet_name" {
  description = "Name of the virtual network."
  value       = module.networking.vnet_name
}

output "subnet_id" {
  description = "ID of the subnet used by the scale set."
  value       = module.networking.subnet_id
}

output "nsg_id" {
  description = "ID of the network security group associated with the subnet."
  value       = module.networking.nsg_id
}

output "vmss_name" {
  description = "Name of the deployed virtual machine scale set."
  value       = module.compute.vmss_name
}

output "policy_assignments" {
  description = "Names of the policy assignments applied to the resource group."
  value       = module.governance.policy_assignments
}
