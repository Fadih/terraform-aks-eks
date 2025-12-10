# Role assignment for AGIC to manage Application Gateway
resource "azurerm_role_assignment" "agic" {
  scope                = azurerm_application_gateway.main.id
  role_definition_name = "Contributor"
  principal_id         = var.aks_identity_principal_id
}

