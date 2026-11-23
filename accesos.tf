# Lo que conecta unos módulos con otros vive en la raíz

# La VM lee y escribe blobs con su identidad
resource "azurerm_role_assignment" "vm_blob" {
  scope                = module.datos.cuenta_id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = module.vm.principal_id
}

# La VM entra en PostgreSQL con su IP pública, y solo ella
resource "azurerm_postgresql_flexible_server_firewall_rule" "vm" {
  name             = "vm-lab7"
  server_id        = module.datos.pg_servidor_id
  start_ip_address = module.vm.ip_publica
  end_ip_address   = module.vm.ip_publica
}
