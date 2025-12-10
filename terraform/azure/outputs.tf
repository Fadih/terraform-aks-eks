# AKS Cluster Outputs
output "cluster_id" {
  description = "AKS cluster ID"
  value       = module.aks.cluster_id
}

output "cluster_name" {
  description = "AKS cluster name"
  value       = module.aks.cluster_name
}

output "cluster_endpoint" {
  description = "Endpoint for AKS control plane"
  value       = module.aks.cluster_endpoint
}

output "configure_kubectl" {
  description = "Command to configure kubectl"
  value       = "az aks get-credentials --resource-group ${var.resource_group_name} --name ${module.aks.cluster_name}"
}

# Application Gateway Outputs
output "app_gateway_public_ip" {
  description = "Public IP address of the Application Gateway"
  value       = module.app_gateway.public_ip_address
}

output "app_gateway_fqdn" {
  description = "FQDN of the Application Gateway public IP"
  value       = module.app_gateway.public_ip_fqdn
}

output "hello_world_url" {
  description = "URL to access hello-world application via Application Gateway"
  value       = module.app_gateway.public_ip_address != "" ? "http://${module.app_gateway.public_ip_address}" : null
}

# DNS Zone Outputs
output "dns_zone_name" {
  description = "Name of the DNS zone"
  value       = module.infra.dns_zone_name
}

# External DNS Outputs

output "hello_world_dns_url" {
  description = "DNS URL to access hello-world application (if External-DNS is enabled)"
  value       = var.enable_external_dns && var.external_dns_record_name != "" ? "http://${var.external_dns_record_name}" : null
}

