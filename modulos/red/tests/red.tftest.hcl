# Azure de mentira: nada sale de tu ordenador y no hacen falta credenciales
mock_provider "azurerm" {}

variables {
  nombre         = "test"
  grupo_recursos = "rg-test"
  ubicacion      = "westeurope"
  etiquetas      = { curso = "isn" }
  ips_permitidas = ["203.0.113.10", "203.0.113.20"]
}

run "ssh_solo_desde_las_ips_permitidas" {
  command = plan

  assert {
    condition     = length(azurerm_network_security_group.app.security_rule) == 1
    error_message = "El NSG debe tener una sola regla de entrada."
  }

  assert {
    condition = alltrue([
      for r in azurerm_network_security_group.app.security_rule :
      toset(r.source_address_prefixes) == toset(var.ips_permitidas)
    ])
    error_message = "La regla de SSH solo puede admitir las IP de ips_permitidas."
  }

  assert {
    condition = alltrue([
      for r in azurerm_network_security_group.app.security_rule :
      r.destination_port_range == "22"
    ])
    error_message = "El único puerto abierto debe ser el 22."
  }
}

run "nombre_de_la_red" {
  command = plan

  assert {
    condition     = azurerm_virtual_network.vnet.name == "vnet-test"
    error_message = "La red debe llamarse vnet-NOMBRE."
  }
}

run "rechaza_ip_no_valida" {
  command = plan

  variables {
    ips_permitidas = ["*"]
  }

  expect_failures = [var.ips_permitidas]
}

run "rechaza_toda_internet" {
  command = plan

  variables {
    ips_permitidas = ["0.0.0.0"]
  }

  expect_failures = [var.ips_permitidas]
}
