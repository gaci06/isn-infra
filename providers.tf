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
  }
}

provider "azurerm" {
  features {
    storage {
      # No usar el plano de datos: así el plan no pide las claves de la cuenta
      data_plane_available = false
    }
  }
  subscription_id = var.subscription_id
}
