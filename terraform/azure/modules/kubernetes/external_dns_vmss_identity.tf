# Assign external-dns managed identity to the VMSS using Azure CLI
# This approach is safer than managing the VMSS directly since AKS fully manages it
# The VMSS lookup is done at runtime in the provisioner to avoid plan-time dependencies
resource "null_resource" "assign_external_dns_identity_to_vmss" {
  count = var.enable_external_dns ? 1 : 0

  triggers = {
    # Re-run if the identity ID changes
    identity_id = azurerm_user_assigned_identity.external_dns[0].id
    # Re-run if the resource group or node pool name changes
    resource_group      = var.node_resource_group
    default_node_pool_name = var.default_node_pool_name
  }

  provisioner "local-exec" {
    command = <<-EOT
      set -e
      IDENTITY_ID="${azurerm_user_assigned_identity.external_dns[0].id}"
      RG="${var.node_resource_group}"
      NODE_POOL_NAME="${var.default_node_pool_name}"
      
      # Find VMSS matching pattern: aks-{node-pool-name}-*-vmss
      echo "Looking for VMSS in resource group $RG matching pattern aks-$NODE_POOL_NAME-*-vmss"
      VMSS_LIST=$(az vmss list --resource-group "$RG" --query "[?contains(name, 'aks-$NODE_POOL_NAME-') && contains(name, '-vmss')].name" -o tsv)
      
      if [ -z "$VMSS_LIST" ]; then
        echo "No VMSS found matching pattern aks-$NODE_POOL_NAME-*-vmss in resource group $RG"
        exit 1
      fi
      
      # Get the first matching VMSS (there should typically be only one)
      VMSS_NAME=$(echo "$VMSS_LIST" | head -n1)
      echo "Found VMSS: $VMSS_NAME"
      
      # Check if identity is already assigned by querying for it specifically
      ASSIGNED=$(az vmss identity show --name "$VMSS_NAME" --resource-group "$RG" --query "userAssignedIdentities.\"$IDENTITY_ID\"" -o tsv 2>/dev/null || echo "")
      
      if [ -n "$ASSIGNED" ]; then
        echo "Identity $IDENTITY_ID is already assigned to VMSS $VMSS_NAME"
      else
        echo "Assigning identity $IDENTITY_ID to VMSS $VMSS_NAME"
        az vmss identity assign \
          --name "$VMSS_NAME" \
          --resource-group "$RG" \
          --identities "$IDENTITY_ID"
        
        # Update instances if VMSS is in manual upgrade mode
        UPGRADE_POLICY=$(az vmss show --name "$VMSS_NAME" --resource-group "$RG" --query "upgradePolicy.mode" -o tsv 2>/dev/null || echo "Automatic")
        if [ "$UPGRADE_POLICY" = "Manual" ]; then
          echo "VMSS is in manual upgrade mode, updating instances..."
          az vmss update-instances -g "$RG" -n "$VMSS_NAME" --instance-ids "*"
        fi
      fi
    EOT
  }

  depends_on = [
    azurerm_user_assigned_identity.external_dns,
    azurerm_federated_identity_credential.external_dns,
  ]
}

