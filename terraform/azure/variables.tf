variable "azure_region" {
  description = "Azure region for resources"
  type        = string
  default     = "eastus"
}

variable "resource_group_name" {
  description = "Name of the Azure Resource Group"
  type        = string
  default     = "fadi-aks-rg"
}

variable "cluster_name" {
  description = "Name of the AKS cluster"
  type        = string
  default     = "aks-cluster-fadi"
}

variable "cluster_version" {
  description = "Kubernetes version for the AKS cluster"
  type        = string
  default     = "1.34"
}

variable "vnet_address_space" {
  description = "Address space for Virtual Network"
  type        = list(string)
  default     = ["10.1.0.0/16"]
}

variable "node_resource_group" {
  description = "Name of the resource group for AKS nodes"
  type        = string
  default     = "fadi-aks-rg-nodes"
}

variable "default_node_pool" {
  description = "Default node pool configuration"
  type = object({
    name                = string
    node_count          = number
    vm_size             = string
    os_disk_size_gb     = number
    enable_auto_scaling = bool
    min_count           = number
    max_count           = number
  })
  default = {
    name                = "default"
    node_count          = 1
    vm_size             = "Standard_B2s"
    os_disk_size_gb     = 50
    enable_auto_scaling = false
    min_count           = 1
    max_count           = 3
  }
}

variable "dns_zone_name" {
  description = "Name of the DNS zone to create (e.g., 'fadi-dev.io'). If empty, DNS zone will not be created."
  type        = string
  default     = "fadi-dev.io"
}

variable "enable_external_dns" {
  description = "Enable External DNS for automatic Azure DNS record management"
  type        = bool
  default     = true
}

variable "external_dns_record_name" {
  description = "DNS record name for your application (e.g., 'app.example.com' or 'hello-world.example.com'). Required if enable_external_dns is true."
  type        = string
  default     = "hello-world.fadi-dev.io"
}

variable "tags" {
  description = "Tags to apply to all resources"
  type        = map(string)
  default = {
    managedBy = "terraform"
    owner     = "fadi"
  }
}

