
# ---------- Almacenamiento ----------
resource "azurerm_storage_account" "st" {
  name                            = var.nombre_cuenta
  location                        = var.ubicacion
  resource_group_name             = var.grupo_recursos
  account_tier                    = "Standard"
  account_replication_type        = "LRS"
  min_tls_version                 = "TLS1_2"
  allow_nested_items_to_be_public = false
  tags                            = var.etiquetas
}

resource "azurerm_storage_container" "datos" {
  name                  = "datos"
  storage_account_id    = azurerm_storage_account.st.id
  container_access_type = "private"
}

# Tú (la cuenta con la que hiciste az login) puedes leer y escribir blobs
# Las personas de la lista pueden leer y escribir blobs,
# ejecute quien ejecute Terraform
resource "azurerm_role_assignment" "personas_blob" {
  for_each             = toset(var.ids_acceso_blob)
  scope                = azurerm_storage_account.st.id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = each.value
}

# ---------- PostgreSQL ----------
resource "random_password" "pg" {
  length           = 24
  special          = true
  override_special = "-_."
  min_upper        = 2
  min_lower        = 2
  min_numeric      = 2
  min_special      = 1
}

resource "azurerm_postgresql_flexible_server" "db" {
  name                          = var.nombre_pg
  location                      = var.ubicacion
  resource_group_name           = var.grupo_recursos
  version                       = "16"
  sku_name                      = "B_Standard_B1ms"
  storage_mb                    = 32768
  backup_retention_days         = 7
  administrator_login           = var.pg_usuario
  administrator_password        = random_password.pg.result
  public_network_access_enabled = true
  tags                          = var.etiquetas

  lifecycle {
    ignore_changes = [zone]
  }
}

resource "azurerm_postgresql_flexible_server_database" "proyecto" {
  name      = var.pg_bd
  server_id = azurerm_postgresql_flexible_server.db.id
  charset   = "UTF8"
  collation = "en_US.utf8"
}

resource "azurerm_postgresql_flexible_server_configuration" "ssl" {
  name      = "require_secure_transport"
  server_id = azurerm_postgresql_flexible_server.db.id
  value     = "ON"
}

resource "azurerm_postgresql_flexible_server_firewall_rule" "grupo" {
  for_each         = toset(var.ips_permitidas)
  name             = "ip-${replace(each.value, ".", "-")}"
  server_id        = azurerm_postgresql_flexible_server.db.id
  start_ip_address = each.value
  end_ip_address   = each.value
}
