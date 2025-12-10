variable "cluster_name" {
  description = "EKS cluster name"
  type        = string
}

variable "cluster_oidc_issuer_url" {
  description = "EKS cluster OIDC issuer URL for IRSA"
  type        = string
}

variable "aws_region" {
  description = "AWS region"
  type        = string
}

variable "tags" {
  description = "Tags to apply"
  type        = map(string)
  default     = {}
}

variable "aws_lb_controller_iam_role_arn" {
  description = "IAM role ARN for AWS Load Balancer Controller (from kubernetes module)"
  type        = string
  default     = ""
}

variable "vpc_id" {
  description = "VPC ID for AWS Load Balancer Controller"
  type        = string
}

variable "enable_external_dns" {
  description = "Enable External DNS for automatic Route 53 record management"
  type        = bool
  default     = false
}

variable "external_dns_iam_role_arn" {
  description = "IAM role ARN for External DNS (from kubernetes module)"
  type        = string
  default     = ""
}

variable "external_dns_domain_filter" {
  description = "Domain filter for External DNS (only manage records for this domain)"
  type        = string
  default     = ""
}

