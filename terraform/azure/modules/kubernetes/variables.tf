variable "cluster_name" {
  description = "Name of the AKS cluster"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
}

variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
}

variable "hello_world_service_name" {
  description = "Name of hello-world service"
  type        = string
  default     = "hello-world-app-nginx"
}

variable "hello_world_namespace" {
  description = "Namespace for hello-world"
  type        = string
  default     = "default"
}

variable "oidc_issuer_url" {
  description = "OIDC issuer URL from AKS cluster (for workload identity)"
  type        = string
}

variable "tags" {
  description = "Tags to apply"
  type        = map(string)
  default     = {}
}

variable "enable_external_dns" {
  description = "Enable External DNS for automatic Azure DNS record management"
  type        = bool
  default     = false
}

variable "azure_dns_zone_resource_id" {
  description = "Resource ID of the Azure DNS zone that External DNS can manage (e.g., /subscriptions/.../resourceGroups/.../providers/Microsoft.Network/dnsZones/example.com). Required if enable_external_dns is true."
  type        = string
  default     = ""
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

variable "azure_subscription_id" {
  description = "Azure subscription ID for External DNS"
  type        = string
  default     = ""
}

variable "node_resource_group" {
  description = "Name of the resource group for AKS nodes (where VMSS is located)"
  type        = string
  default     = ""
}

variable "default_node_pool_name" {
  description = "Name of the default node pool (used to find VMSS)"
  type        = string
  default     = "default"
}


