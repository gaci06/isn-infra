output "ssh" {
  value = "ssh azureuser@${module.vm.ip_publica}"
}

output "ip_vm" {
  value = module.vm.ip_publicaa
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
