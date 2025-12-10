# User-assigned Managed Identity for External DNS
resource "azurerm_user_assigned_identity" "external_dns" {
  count               = var.enable_external_dns ? 1 : 0
  name                = "${var.cluster_name}-external-dns"
  location            = var.location
  resource_group_name = var.resource_group_name

  tags = var.tags
}

# Federated Identity Credential for Workload Identity
resource "azurerm_federated_identity_credential" "external_dns" {
  count               = var.enable_external_dns ? 1 : 0
  name                = "${var.cluster_name}-external-dns-federated"
  resource_group_name = var.resource_group_name
  audience            = ["api://AzureADTokenExchange"]
  issuer              = var.oidc_issuer_url
  parent_id           = azurerm_user_assigned_identity.external_dns[0].id
  subject             = "system:serviceaccount:kube-system:external-dns"
}

