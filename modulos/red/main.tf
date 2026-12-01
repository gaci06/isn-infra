resource "azurerm_virtual_network" "vnet" {
  name                = "vnet-${var.nombre}"
  address_space       = ["10.0.0.0/16"]
  location            = var.ubicacion
  resource_group_name = var.grupo_recursos
  tags                = var.etiquetas
}

resource "azurerm_subnet" "app" {
  name                 = "snet-app"
  resource_group_name  = var.grupo_recursos
  virtual_network_name = azurerm_virtual_network.vnet.name
  address_prefixes     = ["10.0.1.0/24"]
}

resource "azurerm_network_security_group" "app" {
  name                = "nsg-app"
  location            = var.ubicacion
  resource_group_name = var.grupo_recursos
  tags                = var.etiquetas

  security_rule {
    name                       = "ssh-desde-el-grupo"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "22"
    source_address_prefixes    = var.ips_permitidas
    destination_address_prefix = "*"
  }

  security_rule {
    name                       = "web-desde-el-grupo"
    priority                   = 110
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "80"
    source_address_prefixes    = var.ips_permitidas
    destination_address_prefix = "*"
  }
}

resource "azurerm_subnet_network_security_group_association" "app" {
  subnet_id                 = azurerm_subnet.app.id
  network_security_group_id = azurerm_network_security_group.app.id
}
