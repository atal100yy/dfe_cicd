terraform {
  required_version = ">= 1.0"
  
  required_providers {
    azuredevops = {
      source  = "microsoft/azuredevops"
      version = "~> 1.3"
    }
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.0"
    }
  }
}

provider "azuredevops" {
  org_service_url       = var.azdo_org_url
  personal_access_token = var.azdo_pat
}

provider "azurerm" {
  features {}
  subscription_id = var.azure_subscription_id
}