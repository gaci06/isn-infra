output "cuenta" {
  value = azurerm_storage_account.st.name
}

output "cuenta_id" {
  value = azurerm_storage_account.st.id
}

output "pg_servidor_id" {
  value = azurerm_postgresql_flexible_server.db.id
}

output "pg_fqdn" {
  value = azurerm_postgresql_flexible_server.db.fqdn
}

# Se construye con el nombre: así la VM no espera a que PostgreSQL termine
output "pg_host" {
  value = "${var.nombre_pg}.postgres.database.azure.com"
}

output "pg_password" {
  value     = random_password.pg.result
  sensitive = true
}
