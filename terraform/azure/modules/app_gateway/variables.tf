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

variable "app_gateway_subnet_id" {
  description = "ID of the Application Gateway subnet"
  type        = string
}

variable "aks_identity_id" {
  description = "User-assigned identity ID for AKS cluster (used by AGIC)"
  type        = string
  default     = ""
}

variable "aks_identity_principal_id" {
  description = "Principal ID of the AKS cluster identity (for AGIC role assignment)"
  type        = string
}

variable "tags" {
  description = "Tags to apply"
  type        = map(string)
  default     = {}
}

