variable "cluster_name" {
  description = "Name of the EKS cluster"
  type        = string
}

variable "cluster_version" {
  description = "Kubernetes version for the EKS cluster"
  type        = string
}

variable "eks_cluster_security_group_id" {
  description = "Security group ID for the EKS cluster"
  type        = string
}

variable "vpc" {
  description = "VPC configuration object"
  type = object({
    vpc_id          = string
    private_subnets  = list(string)
  })
}

variable "tags" {
  description = "Tags to apply to all resources"
  type        = map(string)
  default     = {}
}

