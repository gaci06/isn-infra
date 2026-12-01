output "ip_publica" {
  value = azurerm_public_ip.pip.ip_address
}

output "principal_id" {
  description = "Id de la identidad gestionada de la VM, para darle roles"
  value       = azurerm_linux_virtual_machine.vm.identity[0].principal_id
}

output "nombre" {
  value = azurerm_linux_virtual_machine.vm.name
}
