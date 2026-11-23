# La red virtual (vnet) la moviste con "terraform state mv"

# ---------- Red ----------
moved {
  from = azurerm_subnet.app
  to   = module.red.azurerm_subnet.app
}

moved {
  from = azurerm_network_security_group.app
  to   = module.red.azurerm_network_security_group.app
}

moved {
  from = azurerm_subnet_network_security_group_association.app
  to   = module.red.azurerm_subnet_network_security_group_association.app
}

# ---------- VM ----------
moved {
  from = azurerm_public_ip.pip
  to   = module.vm.azurerm_public_ip.pip
}

moved {
  from = azurerm_network_interface.nic
  to   = module.vm.azurerm_network_interface.nic
}

moved {
  from = azurerm_linux_virtual_machine.vm
  to   = module.vm.azurerm_linux_virtual_machine.vm
}

# ---------- Datos ----------
moved {
  from = azurerm_storage_account.st
  to   = module.datos.azurerm_storage_account.st
}

moved {
  from = azurerm_storage_container.datos
  to   = module.datos.azurerm_storage_container.datos
}

moved {
  from = azurerm_role_assignment.yo_blob
  to   = module.datos.azurerm_role_assignment.yo_blob
}

moved {
  from = random_password.pg
  to   = module.datos.random_password.pg
}

moved {
  from = azurerm_postgresql_flexible_server.db
  to   = module.datos.azurerm_postgresql_flexible_server.db
}

moved {
  from = azurerm_postgresql_flexible_server_database.proyecto
  to   = module.datos.azurerm_postgresql_flexible_server_database.proyecto
}

moved {
  from = azurerm_postgresql_flexible_server_configuration.ssl
  to   = module.datos.azurerm_postgresql_flexible_server_configuration.ssl
}

moved {
  from = azurerm_postgresql_flexible_server_firewall_rule.grupo
  to   = module.datos.azurerm_postgresql_flexible_server_firewall_rule.grupo
}
