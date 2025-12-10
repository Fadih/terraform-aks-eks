# EKS Cluster Outputs
output "cluster_id" {
  description = "EKS cluster ID"
  value       = module.eks.cluster_id
}

output "cluster_arn" {
  description = "EKS cluster ARN"
  value       = module.eks.cluster_arn
}

output "cluster_endpoint" {
  description = "Endpoint for EKS control plane"
  value       = module.eks.cluster_endpoint
}

output "cluster_name" {
  description = "Kubernetes Cluster Name"
  value       = module.eks.cluster_name
}



output "hello_world_custom_domain_url" {
  description = "Custom domain URL for hello-world application (if DNS is configured)"
  value       = var.external_dns_record_name != "" ? (var.enable_https ? "https://${var.external_dns_record_name}" : "http://${var.external_dns_record_name}") : null
}

output "certificate_arn" {
  description = "ARN of the ACM certificate used for HTTPS"
  value       = module.kubernetes.certificate_arn
}

output "configure_kubectl" {
  description = "Command to configure kubectl"
  value       = "aws eks update-kubeconfig --region ${var.aws_region} --name ${module.eks.cluster_name}"
}

