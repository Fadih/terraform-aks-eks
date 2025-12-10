# Application Gateway Ingress Controller (AGIC) Helm Release
# NOTE: The AGIC Helm repository is no longer publicly accessible
# 
# To install AGIC, use one of these alternatives:
# 1. AKS Addon (Recommended): az aks enable-addons --addons ingress-appgw --appgw-name <name> --appgw-resource-group <rg> --name <cluster> --resource-group <rg>
# 2. Manual Helm install after finding a working repository
# 3. Use Application Gateway Ingress Controller addon via Terraform azurerm_kubernetes_cluster_addon_profile
#
# For now, AGIC is disabled - you'll need to install it separately
resource "helm_release" "agic" {
  count = 0  # Disabled - repository no longer accessible
  
  # Required arguments (even when count = 0)
  name       = "ingress-azure"
  repository = "https://appgwingress.blob.core.windows.net/ingress-azure-helm-package/"
  chart      = "ingress-azure"
  namespace  = "kube-system"

  set {
    name  = "appgw.name"
    value = var.app_gateway_name
  }

  set {
    name  = "appgw.resourceGroup"
    value = var.app_gateway_resource_group
  }

  set {
    name  = "appgw.subscriptionId"
    value = var.app_gateway_subscription_id
  }

  set {
    name  = "appgw.shared"
    value = "false"
  }

  # Use managed identity - AGIC will use the AKS cluster's SystemAssigned identity
  # The role assignment gives the AKS identity Contributor access to App Gateway
  set {
    name  = "armAuth.type"
    value = "managedIdentity"
  }
  
  set {
    name  = "armAuth.identityClientID"
    value = var.aks_identity_client_id
  }

  set {
    name  = "rbac.enabled"
    value = "true"
  }

  set {
    name  = "verbosityLevel"
    value = "3"
  }
}

