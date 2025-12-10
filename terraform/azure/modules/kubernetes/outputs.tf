output "ingress_name" {
  description = "Name of the hello-world ingress"
  value       = kubernetes_ingress_v1.hello_world.metadata[0].name
}

output "external_dns_identity_client_id" {
  description = "Client ID of the External DNS managed identity"
  value       = var.enable_external_dns ? azurerm_user_assigned_identity.external_dns[0].client_id : null
}

output "external_dns_identity_principal_id" {
  description = "Principal ID of the External DNS managed identity"
  value       = var.enable_external_dns ? azurerm_user_assigned_identity.external_dns[0].principal_id : null
}

