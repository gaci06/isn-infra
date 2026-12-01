output "ssh" {
  value = "ssh azureuser@${module.vm.ip_publica}"
}

output "ip_vm" {
  value = module.vm.ip_publica
}

output "cuenta_almacenamiento" {
  value = module.datos.cuenta
}

output "pg_servidor" {
  value = module.datos.pg_fqdn
}

output "pg_usuario" {
  value = local.pg_usuario
}

output "pg_password" {
  value     = module.datos.pg_password
  sensitive = true
}

# Los lee el pipeline de la aplicación
output "grupo_recursos" {
  value = azurerm_resource_group.rg.name
}

output "nombre_vm" {
  value = module.vm.nombre
}

output "acr" {
  value = azurerm_container_registry.acr.name
}

output "web" {
  value = "http://${module.vm.ip_publica}"
}
