# Registro de contenedores para las imágenes de la aplicación
resource "azurerm_container_registry" "acr" {
  name                = "acr${var.alias}lab9"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  sku                 = "Basic"
  admin_enabled       = false
  tags                = local.etiquetas
}

# La VM descarga imágenes del registro con su identidad
resource "azurerm_role_assignment" "vm_acr" {
  scope                = azurerm_container_registry.acr.id
  role_definition_name = "AcrPull"
  principal_id         = module.vm.principal_id
}
