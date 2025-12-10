# Service Account for External DNS
resource "kubernetes_service_account" "external_dns" {
  count = var.enable_external_dns ? 1 : 0
  metadata {
    name      = "external-dns"
    namespace = "kube-system"
    annotations = {
      "azure.workload.identity/client-id" = azurerm_user_assigned_identity.external_dns[0].client_id
    }
    labels = {
      "app.kubernetes.io/name"       = "external-dns"
      "app.kubernetes.io/component"  = "controller"
      "app.kubernetes.io/managed-by" = "terraform"
      "azure.workload.identity/use"   = "true"
    }
  }
}

# ClusterRole for External DNS
resource "kubernetes_cluster_role" "external_dns" {
  count = var.enable_external_dns ? 1 : 0
  metadata {
    name = "external-dns"
    labels = {
      "app.kubernetes.io/name"       = "external-dns"
      "app.kubernetes.io/managed-by" = "terraform"
    }
  }

  rule {
    api_groups = [""]
    resources  = ["services", "endpoints", "pods"]
    verbs      = ["get", "watch", "list"]
  }

  rule {
    api_groups = ["extensions", "networking.k8s.io"]
    resources  = ["ingresses"]
    verbs      = ["get", "watch", "list"]
  }

  rule {
    api_groups = [""]
    resources  = ["nodes"]
    verbs      = ["list", "watch"]
  }
}

# ClusterRoleBinding for External DNS
resource "kubernetes_cluster_role_binding" "external_dns" {
  count = var.enable_external_dns ? 1 : 0
  metadata {
    name = "external-dns-viewer"
    labels = {
      "app.kubernetes.io/name"       = "external-dns"
      "app.kubernetes.io/managed-by" = "terraform"
    }
  }
  role_ref {
    api_group = "rbac.authorization.k8s.io"
    kind      = "ClusterRole"
    name      = kubernetes_cluster_role.external_dns[0].metadata[0].name
  }
  subject {
    kind      = "ServiceAccount"
    name      = kubernetes_service_account.external_dns[0].metadata[0].name
    namespace = kubernetes_service_account.external_dns[0].metadata[0].namespace
  }
}

# ConfigMap for Azure config file (minimal azure.json for External DNS)
resource "kubernetes_config_map" "external_dns_azure_config" {
  count = var.enable_external_dns ? 1 : 0
  metadata {
    name      = "external-dns-azure-config"
    namespace = "kube-system"
    labels = {
      "app.kubernetes.io/name"       = "external-dns"
      "app.kubernetes.io/managed-by" = "terraform"
    }
  }

  data = {
    "azure.json" = jsonencode({
      cloud                       = "AzurePublicCloud"
      tenantId                    = ""
      subscriptionId              = var.azure_subscription_id
      resourceGroup               = var.azure_dns_zone_resource_id != "" ? split("/", var.azure_dns_zone_resource_id)[4] : var.resource_group_name
      useManagedIdentityExtension = true
      userAssignedIdentityID      = azurerm_user_assigned_identity.external_dns[0].client_id
    })
  }
}

