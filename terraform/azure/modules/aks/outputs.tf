output "cluster_id" {
  description = "AKS cluster ID"
  value       = azurerm_kubernetes_cluster.main.id
}

output "cluster_name" {
  description = "AKS cluster name"
  value       = azurerm_kubernetes_cluster.main.name
}

output "cluster_endpoint" {
  description = "AKS cluster endpoint"
  value       = azurerm_kubernetes_cluster.main.fqdn
}

output "cluster_ca_certificate" {
  description = "Base64 encoded public CA certificate"
  value       = azurerm_kubernetes_cluster.main.kube_config.0.cluster_ca_certificate
}

output "client_certificate" {
  description = "Base64 encoded public certificate used by clients"
  value       = azurerm_kubernetes_cluster.main.kube_config.0.client_certificate
}

output "client_key" {
  description = "Base64 encoded private key used by clients"
  value       = azurerm_kubernetes_cluster.main.kube_config.0.client_key
}

output "kube_config" {
  description = "Raw Kubernetes config"
  value       = azurerm_kubernetes_cluster.main.kube_config_raw
  sensitive   = true
}

output "identity_principal_id" {
  description = "Principal ID of the AKS cluster identity (for AGIC)"
  value       = azurerm_kubernetes_cluster.main.identity[0].principal_id
}

output "identity_client_id" {
  description = "Client ID of the AKS cluster identity (for AGIC) - same as principal_id for SystemAssigned"
  value       = azurerm_kubernetes_cluster.main.identity[0].principal_id
}

output "oidc_issuer_url" {
  description = "OIDC issuer URL for workload identity"
  value       = azurerm_kubernetes_cluster.main.oidc_issuer_url
}

