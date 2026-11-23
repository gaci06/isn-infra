# Azure de mentira: nada sale de tu ordenador y no hacen falta credenciales
mock_provider "azurerm" {}

variables {
  nombre         = "vm-test"
  grupo_recursos = "rg-test"
  ubicacion      = "westeurope"
  etiquetas      = { curso = "isn" }
  tamano         = "Standard_B1s"

  # Id con formato válido: el proveedor comprueba el formato aunque sea de mentira
  subnet_id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-test/providers/Microsoft.Network/virtualNetworks/vnet-test/subnets/snet-app"

  # Clave pública de usar y tirar, generada solo para este test (no da acceso a nada)
  clave_ssh = "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABAQDoOdOmUctgxS5k3ld7PcE6NuwxcM4gDo8tXQvdGbRSab2AFUgMzk+1kwJ5EvIbdOWbNiQjyUs7eiIRPRoQOs90fEizOJB2dKFUyVy1Jbl4AX0FKWYDcRBR+gxTkd0uX+sdcOXEPKYso0IZGfLkbLgF/LT7c8/phjpHX/x4/TebwnWCcGFiE/BUJuV9X6VFOgJF1dAKrnGLSIK/2eyT0G6zspRLBXP404JCg6wZ0sfQZaODrYjK0vKrsokA1usRlD6CVPxq0VyWFTSW7DrEMh0nPC1bsKlreCFk/gu9hKaEeSYejTLTQUwQ6WZ0zdXtsioQKKIP70BjJ6L1PtEdIEgT test@lab"

  # No hace falta un cloud-init de verdad: el módulo solo lo codifica en base64
  cloud_init = "#cloud-config\n"
}

run "sin_contrasena" {
  command = plan

  assert {
    condition     = azurerm_linux_virtual_machine.vm.disable_password_authentication == true
    error_message = "La VM no puede admitir contraseña: solo clave SSH."
  }

  assert {
    condition     = length(azurerm_linux_virtual_machine.vm.admin_ssh_key) == 1
    error_message = "La VM debe tener exactamente una clave SSH."
  }
}

run "con_identidad" {
  command = plan

  assert {
    condition     = azurerm_linux_virtual_machine.vm.identity[0].type == "SystemAssigned"
    error_message = "La VM necesita identidad gestionada (SystemAssigned) para entrar a Blob sin claves."
  }
}
