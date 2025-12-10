variable "aws_region" {
  description = "AWS region for resources"
  type        = string
  default     = "us-east-1"
}

variable "cluster_name" {
  description = "Name of the EKS cluster"
  type        = string
  default     =  "eks-cluster-fadi"
}

variable "cluster_version" {
  description = "Kubernetes version for the EKS cluster"
  type        = string
  default     = "1.34"
}

variable "vpc_cidr" {
  description = "CIDR block for VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "private_subnets" {
  description = "List of private subnet CIDR blocks"
  type        = list(string)
  default     = ["10.0.1.0/24", "10.0.2.0/24"]
}

variable "public_subnets" {
  description = "List of public subnet CIDR blocks"
  type        = list(string)
  default     = ["10.0.101.0/24", "10.0.102.0/24"]
}

variable "tags" {
  description = "Tags to apply to all resources"
  type        = map(string)
  default     = {}
}

variable "enable_https" {
  description = "Enable HTTPS for the ingress (requires domain_name or certificate_arn). When enabled, HTTP is disabled."
  type        = bool
  default     = true
}

variable "domain_name" {
  description = "Domain name for HTTPS certificate. Required if enable_https is true and certificate_arn is not provided."
  type        = string
  default     = "hello-world.k8s.us-east-1.dev.aws.fadi-devops.fadi.com"
}

variable "certificate_arn" {
  description = "ARN of existing ACM certificate to use for HTTPS. If provided, domain_name will be ignored."
  type        = string
  default     = "arn:aws:acm:us-east-1:739929374881:certificate/5dcab07f-9e1f-404f-a59f-a7a7f6ed4742"
}

variable "enable_external_dns" {
  description = "Enable External DNS for automatic Route 53 record management. When enabled, External DNS will automatically create/update DNS records based on ingress annotations."
  type        = bool
  default     = true
}

variable "external_dns_hosted_zone_arns" {
  description = "List of Route 53 hosted zone ARNs that External DNS can manage (e.g., ['arn:aws:route53:::hostedzone/Z1234567890ABC']). Required if enable_external_dns is true."
  type        = list(string)
  default     = ["arn:aws:route53:::hostedzone/Z06432143OZ8FCQSN8BR5"]
}

variable "external_dns_domain_filter" {
  description = "Domain filter for External DNS - only manage records for this domain (e.g., 'example.com'). Optional but recommended."
  type        = string
  default     = "dev.aws.fadi-devops.fadi.com"
}

variable "external_dns_record_name" {
  description = "DNS record name for your application (e.g., 'app.example.com' or 'hello-world.example.com'). Required if enable_external_dns is true."
  type        = string
  default     = "hello-world.k8s.us-east-1.dev.aws.fadi-devops.fadi.com"
}

