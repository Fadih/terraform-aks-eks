# Azure DNS Zone
resource "azurerm_dns_zone" "main" {
  count               = var.dns_zone_name != "" ? 1 : 0
  name                = var.dns_zone_name
  resource_group_name = var.resource_group_name

  tags = var.tags
}

