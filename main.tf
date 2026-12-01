locals {
  etiquetas = {
    curso       = "isn"
    lab         = "lab7"
    propietario = var.alias
  }
  pg_usuario = "adminlab"
  pg_bd      = "proyecto"
}

resource "azurerm_resource_group" "rg" {
  name     = "rg-lab7-${var.alias}"
  location = var.location
  tags     = local.etiquetas
}

module "red" {
  source = "./modulos/red"

  nombre         = "lab7"
  grupo_recursos = azurerm_resource_group.rg.name
  ubicacion      = azurerm_resource_group.rg.location
  etiquetas      = local.etiquetas
  ips_permitidas = var.ips_permitidas
}

module "datos" {
  source = "./modulos/datos"

  nombre_cuenta   = "st${var.alias}lab7"
  nombre_pg       = "psql-${var.alias}-lab7"
  pg_usuario      = local.pg_usuario
  pg_bd           = local.pg_bd
  grupo_recursos  = azurerm_resource_group.rg.name
  ubicacion       = azurerm_resource_group.rg.location
  etiquetas       = local.etiquetas
  ips_permitidas  = var.ips_permitidas
  ids_acceso_blob = var.ids_acceso_blob
}

module "vm" {
  source = "./modulos/vm"

  nombre         = "vm-lab7"
  grupo_recursos = azurerm_resource_group.rg.name
  ubicacion      = azurerm_resource_group.rg.location
  etiquetas      = local.etiquetas
  subnet_id      = module.red.subnet_id
  tamano         = var.vm_size
  clave_ssh      = var.clave_ssh

  cloud_init = templatefile("cloud-init.yaml.tftpl", {
    pg_host     = module.datos.pg_host
    pg_bd       = local.pg_bd
    pg_usuario  = local.pg_usuario
    pg_password = module.datos.pg_password
    cuenta      = module.datos.cuenta
  })
}
