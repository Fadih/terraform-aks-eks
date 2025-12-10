variable "cluster_name" {
  description = "Name of the AKS cluster"
  type        = string
}

variable "app_gateway_name" {
  description = "Name of the Application Gateway"
  type        = string
  default     = ""
}

variable "app_gateway_resource_group" {
  description = "Resource group name of the Application Gateway"
  type        = string
  default     = ""
}

variable "app_gateway_subscription_id" {
  description = "Subscription ID for Application Gateway"
  type        = string
  default     = ""
}

variable "aks_identity_id" {
  description = "Identity resource ID for AKS (for AGIC)"
  type        = string
  default     = ""
}

variable "aks_identity_client_id" {
  description = "Identity client ID for AKS (for AGIC)"
  type        = string
  default     = ""
}

variable "enable_external_dns" {
  description = "Enable External DNS for automatic Azure DNS record management"
  type        = bool
  default     = false
}

variable "azure_dns_resource_group" {
  description = "Resource group name where Azure DNS zone is located"
  type        = string
  default     = ""
}

variable "azure_tenant_id" {
  description = "Azure tenant ID"
  type        = string
  default     = ""
}

variable "azure_subscription_id" {
  description = "Azure subscription ID"
  type        = string
  default     = ""
}

variable "external_dns_identity_client_id" {
  description = "Client ID of the managed identity for External DNS"
  type        = string
  default     = ""
}

variable "external_dns_domain_filter" {
  description = "Domain filter for External DNS"
  type        = string
  default     = ""
}

