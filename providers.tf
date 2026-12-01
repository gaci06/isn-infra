terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
    time = {
      source  = "hashicorp/time"
      version = "~> 0.12"
    }
  }
}

provider "azurerm" {
  features {
    storage {
      # No usar el plano de datos: así el plan no pide las claves de la cuenta
      data_plane_available = false
    }
    key_vault {
      # Al borrar el Key Vault, se purga: así puedes volver a crearlo con el mismo nombre
      purge_soft_delete_on_destroy          = true
      purge_soft_deleted_secrets_on_destroy = false
    }
  }
  subscription_id = var.subscription_id
}
