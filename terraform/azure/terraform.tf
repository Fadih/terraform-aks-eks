terraform {
  required_version = "~> 1.3"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.0"
    }
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 2.38"
    }
    helm = {
      source  = "hashicorp/helm"
      version = "~> 2.11"
    }
    null = {
      source  = "hashicorp/null"
      version = "~> 3.0"
    }
  }

  backend "azurerm" {
    resource_group_name  = "fadi-aks-rg"        # Resource group for storage account
    storage_account_name = "terraformstatefadi"         # Storage account name (must be globally unique, lowercase, alphanumeric)
    container_name       = "tfstate-fadi"                    # Container name for state files
    key                  = "aks-cluster/terraform.tfstate"  # Path to state file
    # Note: State locking is automatic with Azure Storage (no separate table needed like DynamoDB)
  }
}

