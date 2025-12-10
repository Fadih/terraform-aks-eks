#!/bin/bash

# Script to set up Azure Storage Account for Terraform state
# This is a one-time setup that needs to be done before using Terraform

set -e

# Configuration - Update these values
RESOURCE_GROUP="fadi-aks-rg"
STORAGE_ACCOUNT_NAME="terraformstatefadi"  # Must be globally unique (lowercase, alphanumeric, 3-24 chars)
LOCATION="eastus"
CONTAINER_NAME="tfstate-fadi"

echo "Setting up Azure Storage Account for Terraform state..."

# Check if logged in
if ! az account show &> /dev/null; then
    echo "Please login to Azure first:"
    echo "  az login"
    exit 1
fi

# Create resource group
echo "Creating resource group: $RESOURCE_GROUP"
az group create \
  --name "$RESOURCE_GROUP" \
  --location "$LOCATION" \
  --output none

# Check if storage account already exists
if az storage account show --name "$STORAGE_ACCOUNT_NAME" --resource-group "$RESOURCE_GROUP" &> /dev/null; then
    echo "Storage account $STORAGE_ACCOUNT_NAME already exists. Skipping creation."
else
    # Create storage account
    echo "Creating storage account: $STORAGE_ACCOUNT_NAME"
    az storage account create \
      --name "$STORAGE_ACCOUNT_NAME" \
      --resource-group "$RESOURCE_GROUP" \
      --location "$LOCATION" \
      --sku Standard_LRS \
      --kind StorageV2 \
      --min-tls-version TLS1_2 \
      --output none
    
    # Enable versioning
    echo "Enabling versioning on storage account..."
    az storage account blob-service-properties update \
      --account-name "$STORAGE_ACCOUNT_NAME" \
      --resource-group "$RESOURCE_GROUP" \
      --enable-versioning \
      --output none
fi

# Create container
echo "Creating container: $CONTAINER_NAME"
az storage container create \
  --name "$CONTAINER_NAME" \
  --account-name "$STORAGE_ACCOUNT_NAME" \
  --auth-mode login \
  --output none

echo ""
echo "✅ Backend setup complete!"
echo ""
echo "Storage Account: $STORAGE_ACCOUNT_NAME"
echo "Resource Group: $RESOURCE_GROUP"
echo "Container: $CONTAINER_NAME"
echo ""
echo "You can now run: terraform init"

