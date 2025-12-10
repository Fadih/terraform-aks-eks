# Role assignment for External DNS to manage Azure DNS zones
# Note: We only create this if external_dns is enabled
# The DNS zone resource ID check is handled by ensuring it's provided when enable_external_dns is true
resource "azurerm_role_assignment" "external_dns" {
  count                = var.enable_external_dns ? 1 : 0
  scope                = var.azure_dns_zone_resource_id
  role_definition_name = "DNS Zone Contributor"
  principal_id         = azurerm_user_assigned_identity.external_dns[0].principal_id
}

