# Data sources
data "azurerm_client_config" "current" {}

# Provider configurations
provider "azurerm" {
  features {}
  subscription_id = "2bcfe589-26cd-455a-bdd4-b8975088c52f"
}

provider "kubernetes" {
  host                   = "https://${module.aks.cluster_endpoint}"
  client_certificate     = base64decode(module.aks.client_certificate)
  client_key             = base64decode(module.aks.client_key)
  cluster_ca_certificate = base64decode(module.aks.cluster_ca_certificate)
}

provider "helm" {
  kubernetes {
    host                   = "https://${module.aks.cluster_endpoint}"
    client_certificate     = base64decode(module.aks.client_certificate)
    client_key             = base64decode(module.aks.client_key)
    cluster_ca_certificate = base64decode(module.aks.cluster_ca_certificate)
  }
}


# Infrastructure Module (Virtual Network + Network Security Groups + DNS Zone)
module "infra" {
  source = "./modules/infra"

  resource_group_name = var.resource_group_name
  location            = var.azure_region
  vnet_address_space  = var.vnet_address_space
  cluster_name        = var.cluster_name
  dns_zone_name       = var.dns_zone_name

  tags = var.tags
}

# AKS Module
module "aks" {
  depends_on = [module.infra]
  source     = "./modules/aks"

  resource_group_name     = var.resource_group_name
  location                = var.azure_region
  cluster_name            = var.cluster_name
  cluster_version         = var.cluster_version
  node_resource_group     = var.node_resource_group != "" ? var.node_resource_group : "${var.resource_group_name}-nodes"
  vnet_subnet_id          = module.infra.aks_subnet_id
  default_node_pool       = var.default_node_pool

  tags = var.tags
}

# Application Gateway Module
# Note: Created before AKS addon is enabled, but AKS identity is needed for role assignment
module "app_gateway" {
  depends_on = [module.aks, module.infra]
  source     = "./modules/app_gateway"

  cluster_name                = var.cluster_name
  location                    = var.azure_region
  resource_group_name         = var.resource_group_name
  app_gateway_subnet_id       = module.infra.app_gateway_subnet_id
  aks_identity_principal_id   = module.aks.identity_principal_id

  tags = var.tags
}

# Helm Module (Hello World App + External DNS)
# Note: AGIC is now enabled via AKS addon (null_resource above), not via Helm
module "helm" {
  depends_on = [module.aks, module.app_gateway, module.kubernetes, null_resource.enable_agic_addon]
  source     = "./modules/helm"

  cluster_name                  = module.aks.cluster_name
  app_gateway_name              = module.app_gateway.app_gateway_name
  app_gateway_resource_group    = module.app_gateway.app_gateway_resource_group
  app_gateway_subscription_id   = data.azurerm_client_config.current.subscription_id
  aks_identity_client_id        = module.aks.identity_principal_id
  enable_external_dns             = var.enable_external_dns && var.dns_zone_name != ""
  azure_dns_resource_group        = module.infra.dns_zone_resource_group
  azure_tenant_id                 = data.azurerm_client_config.current.tenant_id
  azure_subscription_id           = data.azurerm_client_config.current.subscription_id
  external_dns_identity_client_id  = module.kubernetes.external_dns_identity_client_id
  external_dns_domain_filter       = module.infra.dns_zone_name
}

# Enable Application Gateway Ingress Controller (AGIC) addon
# This is done after both AKS and App Gateway are created
# IMPORTANT: This resource ensures AGIC is always enabled, even after terraform apply
# Terraform may disable AGIC when updating the AKS cluster, so this resource re-enables it
resource "null_resource" "enable_agic_addon" {
  triggers = {
    cluster_id        = module.aks.cluster_id
    app_gateway_id    = module.app_gateway.app_gateway_id
    app_gateway_name  = module.app_gateway.app_gateway_name
    app_gateway_rg    = module.app_gateway.app_gateway_resource_group
    # Include cluster endpoint to trigger when cluster is updated
    cluster_endpoint  = module.aks.cluster_endpoint
  }

  provisioner "local-exec" {
    command = <<-EOT
      set -e
      CLUSTER_NAME="${module.aks.cluster_name}"
      CLUSTER_RG="${var.resource_group_name}"
      APPGW_ID="${module.app_gateway.app_gateway_id}"
      APPGW_NAME="${module.app_gateway.app_gateway_name}"
      
      echo "Checking AGIC addon status for cluster $CLUSTER_NAME..."
      
      # Check if addon is enabled
      ADDON_STATUS=$(az aks show --name "$CLUSTER_NAME" --resource-group "$CLUSTER_RG" \
        --query "addonProfiles.ingressApplicationGateway.enabled" -o tsv 2>/dev/null || echo "false")
      
      if [ "$ADDON_STATUS" = "true" ]; then
        echo "AGIC addon is enabled, verifying configuration..."
        # Verify it's configured correctly with the right App Gateway
        CURRENT_APPGW_ID=$(az aks show --name "$CLUSTER_NAME" --resource-group "$CLUSTER_RG" \
          --query "addonProfiles.ingressApplicationGateway.config.effectiveApplicationGatewayId" -o tsv 2>/dev/null || echo "")
        EXPECTED_APPGW_ID="$APPGW_ID"
        
        if [ "$CURRENT_APPGW_ID" = "$EXPECTED_APPGW_ID" ]; then
          echo "✓ AGIC addon is correctly configured with App Gateway $APPGW_NAME"
        else
          echo "⚠ AGIC addon is enabled but with different App Gateway, updating..."
          az aks enable-addons \
            --addons ingress-appgw \
            --name "$CLUSTER_NAME" \
            --resource-group "$CLUSTER_RG" \
            --appgw-id "$APPGW_ID"
          echo "✓ AGIC addon update completed"
        fi
      else
        echo "✗ AGIC addon is disabled, enabling now..."
        az aks enable-addons \
          --addons ingress-appgw \
          --name "$CLUSTER_NAME" \
          --resource-group "$CLUSTER_RG" \
          --appgw-id "$APPGW_ID"
        echo "✓ AGIC addon enabled for cluster $CLUSTER_NAME with App Gateway $APPGW_NAME"
        
        # Wait a moment for the addon to initialize
        echo "Waiting for AGIC addon to initialize..."
        sleep 10
      fi
    EOT
  }

  depends_on = [
    module.aks,
    module.app_gateway
  ]
}


# Kubernetes Module - Creates ingress and External DNS
module "kubernetes" {
  depends_on = [module.aks, module.infra, null_resource.enable_agic_addon]
  source     = "./modules/kubernetes"

  cluster_name            = module.aks.cluster_name
  location                = var.azure_region
  resource_group_name     = var.resource_group_name
  node_resource_group     = var.node_resource_group != "" ? var.node_resource_group : "${var.resource_group_name}-nodes"
  default_node_pool_name  = var.default_node_pool.name
  oidc_issuer_url         = module.aks.oidc_issuer_url
  hello_world_service_name = "hello-world-app-nginx"
  hello_world_namespace     = "default"
  enable_external_dns      = var.enable_external_dns && var.dns_zone_name != ""
  azure_dns_zone_resource_id = module.infra.dns_zone_id
  external_dns_domain_filter = module.infra.dns_zone_name
  external_dns_record_name   = var.external_dns_record_name
  azure_subscription_id      = data.azurerm_client_config.current.subscription_id

  tags = var.tags
}
