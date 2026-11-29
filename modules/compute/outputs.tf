output "vmss_id" {
  description = "ID of the virtual machine scale set."
  value       = azurerm_linux_virtual_machine_scale_set.vmss.id
}

output "vmss_name" {
  description = "Name of the virtual machine scale set."
  value       = azurerm_linux_virtual_machine_scale_set.vmss.name
}
