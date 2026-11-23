terraform {
  backend "azurerm" {
    subscription_id      = "f4b66d82-e93d-4be4-bebc-2f8d71106d49"
    resource_group_name  = "rg-tfstate-ggf"
    storage_account_name = "sttfstateggf"
    container_name       = "tfstate"
    key                  = "lab9.tfstate"
    use_azuread_auth     = true
  }
}
