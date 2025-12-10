output "aws_lb_controller_iam_role_arn" {
  description = "IAM role ARN for AWS Load Balancer Controller"
  value       = aws_iam_role.aws_lb_controller.arn
}

output "alb_dns_name" {
  description = "DNS name of the ALB for hello-world application"
  value       = try(kubernetes_ingress_v1.hello_world.status[0].load_balancer[0].ingress[0].hostname, null)
}

output "hello_world_ingress_name" {
  description = "Name of the hello-world ingress"
  value       = kubernetes_ingress_v1.hello_world.metadata[0].name
}

output "certificate_arn" {
  description = "ARN of the ACM certificate used for HTTPS"
  value       = var.enable_https && var.certificate_arn != "" ? var.certificate_arn : null
}

output "external_dns_iam_role_arn" {
  description = "IAM role ARN for External DNS"
  value       = var.enable_external_dns ? aws_iam_role.external_dns[0].arn : null
}

