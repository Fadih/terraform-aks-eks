output "vnet_id" {
  description = "ID of the Virtual Network"
  value       = azurerm_virtual_network.main.id
}

output "aks_subnet_id" {
  description = "ID of the AKS subnet"
  value       = azurerm_subnet.aks.id
}

output "network_security_group_id" {
  description = "ID of the Network Security Group"
  value       = azurerm_network_security_group.aks.id
}

output "app_gateway_subnet_id" {
  description = "ID of the Application Gateway subnet"
  value       = azurerm_subnet.app_gateway.id
}

output "vnet_name" {
  description = "Name of the Virtual Network"
  value       = azurerm_virtual_network.main.name
}

output "dns_zone_name" {
  description = "Name of the DNS zone"
  value       = var.dns_zone_name != "" ? azurerm_dns_zone.main[0].name : ""
}

output "dns_zone_id" {
  description = "Resource ID of the DNS zone"
  value       = var.dns_zone_name != "" ? azurerm_dns_zone.main[0].id : ""
}

output "dns_zone_resource_group" {
  description = "Resource group name of the DNS zone"
  value       = var.dns_zone_name != "" ? azurerm_dns_zone.main[0].resource_group_name : ""
}

output "dns_zone_name_servers" {
  description = "Name servers for the DNS zone"
  value       = var.dns_zone_name != "" ? azurerm_dns_zone.main[0].name_servers : []
}

