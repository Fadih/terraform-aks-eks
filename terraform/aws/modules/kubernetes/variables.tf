variable "cluster_name" {
  description = "EKS cluster name"
  type        = string
}

variable "cluster_oidc_issuer_url" {
  description = "EKS cluster OIDC issuer URL"
  type        = string
}

variable "aws_region" {
  description = "AWS region"
  type        = string
}

variable "vpc_id" {
  description = "VPC ID for ALB"
  type        = string
}

variable "hello_world_service_name" {
  description = "Name of hello-world service"
  type        = string
  default     = ""
}

variable "hello_world_namespace" {
  description = "Namespace for hello-world"
  type        = string
  default     = "default"
}

variable "tags" {
  description = "Tags to apply"
  type        = map(string)
  default     = {}
}

variable "domain_name" {
  description = "Domain name for HTTPS certificate (optional). If not provided, HTTPS will be disabled."
  type        = string
  default     = ""
}

variable "certificate_arn" {
  description = "ARN of existing ACM certificate to use (optional). If provided, domain_name will be ignored."
  type        = string
  default     = ""
}

variable "enable_https" {
  description = "Enable HTTPS for the ingress. When enabled, HTTP is disabled."
  type        = bool
  default     = true
}

variable "enable_external_dns" {
  description = "Enable External DNS for automatic Route 53 record management"
  type        = bool
  default     = false
}

variable "external_dns_hosted_zone_arns" {
  description = "List of Route 53 hosted zone ARNs that External DNS can manage"
  type        = list(string)
  default     = []
}

variable "external_dns_domain_filter" {
  description = "Domain filter for External DNS (only manage records for this domain)"
  type        = string
  default     = ""
}

variable "external_dns_record_name" {
  description = "DNS record name for External DNS (e.g., 'app.example.com'). Required if enable_external_dns is true."
  type        = string
  default     = ""
}

