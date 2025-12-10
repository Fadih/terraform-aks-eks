# External DNS Helm Release for Azure
resource "helm_release" "external_dns" {
  count      = var.enable_external_dns ? 1 : 0
  name       = "external-dns"
  repository = "https://kubernetes-sigs.github.io/external-dns/"
  chart      = "external-dns"
  namespace  = "kube-system"
  version    = "1.14.0"

  set {
    name  = "serviceAccount.create"
    value = "false"
  }

  set {
    name  = "serviceAccount.name"
    value = "external-dns"
  }

  set {
    name  = "rbac.create"
    value = "false"
  }

  set {
    name  = "provider"
    value = "azure"
  }

  set {
    name  = "azure.resourceGroup"
    value = var.azure_dns_resource_group
  }

  set {
    name  = "azure.tenantId"
    value = var.azure_tenant_id
  }

  set {
    name  = "azure.subscriptionId"
    value = var.azure_subscription_id
  }

  set {
    name  = "azure.useManagedIdentityExtension"
    value = "true"
  }

  set {
    name  = "azure.userAssignedIdentityID"
    value = var.external_dns_identity_client_id
  }

  # Additional Azure configuration for managed identity
  set {
    name  = "azure.cloud"
    value = "AzurePublicCloud"
  }

  dynamic "set" {
    for_each = var.external_dns_domain_filter != "" ? [1] : []
    content {
      name  = "domainFilters[0]"
      value = var.external_dns_domain_filter
    }
  }

  set {
    name  = "policy"
    value = "sync"
  }

  set {
    name  = "txtOwnerId"
    value = var.cluster_name
  }

  set {
    name  = "logFormat"
    value = "json"
  }

  set {
    name  = "logLevel"
    value = "info"
  }

  # Mount the azure.json ConfigMap
  set {
    name  = "extraVolumeMounts[0].name"
    value = "azure-config"
  }

  set {
    name  = "extraVolumeMounts[0].mountPath"
    value = "/etc/kubernetes"
  }

  set {
    name  = "extraVolumes[0].name"
    value = "azure-config"
  }

  set {
    name  = "extraVolumes[0].configMap.name"
    value = "external-dns-azure-config"
  }

  depends_on = []
}

