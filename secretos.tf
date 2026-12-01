data "azurerm_client_config" "actual" {}

# Las dos identidades del pipeline, que creaste a mano en los ejercicios 5 y 10
data "azurerm_user_assigned_identity" "lectura" {
  name                = "id-github-${var.alias}"
  resource_group_name = "rg-tfstate-${var.alias}"
}

data "azurerm_user_assigned_identity" "despliegue" {
  name                = "id-github-despliegue-${var.alias}"
  resource_group_name = "rg-tfstate-${var.alias}"
}

resource "azurerm_key_vault" "kv" {
  name                       = "kv-${var.alias}-lab9"
  location                   = azurerm_resource_group.rg.location
  resource_group_name        = azurerm_resource_group.rg.name
  tenant_id                  = data.azurerm_client_config.actual.tenant_id
  sku_name                   = "standard"
  rbac_authorization_enabled = true
  soft_delete_retention_days = 7
  purge_protection_enabled   = false
  tags                       = local.etiquetas
}

# El pipeline de despliegue escribe el secreto
resource "azurerm_role_assignment" "kv_despliegue" {
  scope                = azurerm_key_vault.kv.id
  role_definition_name = "Key Vault Secrets Officer"
  principal_id         = data.azurerm_user_assigned_identity.despliegue.principal_id
}

# Leen el secreto: la VM, el pipeline de lectura (para el plan) y las personas del grupo
locals {
  lectores_kv = merge(
    {
      vm       = module.vm.principal_id
      pipeline = data.azurerm_user_assigned_identity.lectura.principal_id
    },
    { for id in var.ids_acceso_blob : "persona-${id}" => id }
  )
}

resource "azurerm_role_assignment" "kv_lectores" {
  for_each             = local.lectores_kv
  scope                = azurerm_key_vault.kv.id
  role_definition_name = "Key Vault Secrets User"
  principal_id         = each.value
}

# Los permisos de Key Vault tardan en llegar: espera antes de escribir el secreto
resource "time_sleep" "permisos_kv" {
  depends_on      = [azurerm_role_assignment.kv_despliegue]
  create_duration = "90s"
}

resource "azurerm_key_vault_secret" "pg" {
  name         = "pg-password"
  value        = module.datos.pg_password
  key_vault_id = azurerm_key_vault.kv.id
  depends_on   = [time_sleep.permisos_kv]
}
