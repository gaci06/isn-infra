mock_provider "azurerm" {
  # Quién ejecuta Terraform, también de mentira (un id con formato válido)
  mock_data "azurerm_client_config" {
    defaults = {
      object_id = "00000000-0000-0000-0000-000000000001"
      tenant_id = "00000000-0000-0000-0000-000000000002"
    }
  }
}

variables {
  nombre_cuenta  = "sttestlab"
  nombre_pg      = "psql-test"
  pg_usuario     = "adminlab"
  pg_bd          = "proyecto"
  grupo_recursos = "rg-test"
  ubicacion      = "westeurope"
  etiquetas      = { curso = "isn" }
  ips_permitidas = ["203.0.113.10"]
}

run "blob_privado" {
  command = plan

  assert {
    condition     = azurerm_storage_account.st.allow_nested_items_to_be_public == false
    error_message = "La cuenta no puede permitir contenedores públicos."
  }

  assert {
    condition     = azurerm_storage_container.datos.container_access_type == "private"
    error_message = "El contenedor datos tiene que ser privado."
  }

  assert {
    condition     = azurerm_storage_account.st.min_tls_version == "TLS1_2"
    error_message = "La cuenta tiene que exigir TLS 1.2."
  }
}

run "postgres_seguro" {
  command = plan

  assert {
    condition     = azurerm_postgresql_flexible_server_configuration.ssl.value == "ON"
    error_message = "PostgreSQL tiene que exigir SSL."
  }

  assert {
    condition = (
      length(azurerm_postgresql_flexible_server_firewall_rule.grupo)
      == length(var.ips_permitidas)
    )
    error_message = "Debe haber una regla por cada IP permitida, y ninguna más."
  }

  assert {
    condition = alltrue([
      for r in azurerm_postgresql_flexible_server_firewall_rule.grupo :
      r.start_ip_address != "0.0.0.0"
    ])
    error_message = "Prohibido abrir PostgreSQL a todos los servicios de Azure (0.0.0.0)."
  }
}

run "dos_ips_dos_reglas" {
  command = plan

  variables {
    ips_permitidas = ["203.0.113.10", "203.0.113.20"]
  }

  assert {
    condition     = length(azurerm_postgresql_flexible_server_firewall_rule.grupo) == 2
    error_message = "Con dos IP debe haber dos reglas."
  }
}
