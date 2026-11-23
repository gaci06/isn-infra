resource "azurerm_public_ip" "pip" {
  name                = "pip-${var.nombre}"
  location            = var.ubicacion
  resource_group_name = var.grupo_recursos
  allocation_method   = "Static"
  sku                 = "Standard"
  tags                = var.etiquetas
}

resource "azurerm_network_interface" "nic" {
  name                = "nic-${var.nombre}"
  location            = var.ubicacion
  resource_group_name = var.grupo_recursos
  tags                = var.etiquetas

  ip_configuration {
    name                          = "principal"
    subnet_id                     = var.subnet_id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.pip.id
  }
}

resource "azurerm_linux_virtual_machine" "vm" {
  name                  = var.nombre
  location              = var.ubicacion
  resource_group_name   = var.grupo_recursos
  tags                  = var.etiquetas
  size                  = var.tamano
  admin_username        = "azureuser"
  network_interface_ids = [azurerm_network_interface.nic.id]

  # Explícito aunque sea el valor por defecto: así queda en el código y el test lo puede comprobar
  disable_password_authentication = true

  admin_ssh_key {
    username   = "azureuser"
    public_key = var.clave_ssh
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "ubuntu-24_04-lts"
    sku       = "server"
    version   = "latest"
  }

  identity {
    type = "SystemAssigned"
  }

  custom_data = base64encode(var.cloud_init)
}
