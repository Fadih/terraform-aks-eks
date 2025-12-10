# Public IP for Application Gateway
resource "azurerm_public_ip" "app_gateway" {
  name                = "${var.cluster_name}-appgw-pip"
  location            = var.location
  resource_group_name = var.resource_group_name
  allocation_method   = "Static"
  sku                 = "Standard"
  domain_name_label   = "${var.cluster_name}-appgw"

  tags = var.tags
}

# Application Gateway
resource "azurerm_application_gateway" "main" {
  name                = "${var.cluster_name}-appgw"
  location            = var.location
  resource_group_name = var.resource_group_name

  sku {
    name     = "Standard_v2"
    tier     = "Standard_v2"
    capacity = 2
  }

  ssl_policy {
    policy_type = "Predefined"
    policy_name = "AppGwSslPolicy20220101"
  }

  gateway_ip_configuration {
    name      = "${var.cluster_name}-appgw-ip-config"
    subnet_id = var.app_gateway_subnet_id
  }

  frontend_port {
    name = "http"
    port = 80
  }

  frontend_ip_configuration {
    name                 = "${var.cluster_name}-appgw-frontend-ip"
    public_ip_address_id = azurerm_public_ip.app_gateway.id
  }

  backend_address_pool {
    name = "${var.cluster_name}-backend-pool"
  }

  backend_http_settings {
    name                  = "${var.cluster_name}-backend-http-settings"
    cookie_based_affinity = "Disabled"
    port                  = 80
    protocol              = "Http"
    request_timeout       = 20
  }

  http_listener {
    name                           = "${var.cluster_name}-http-listener"
    frontend_ip_configuration_name = "${var.cluster_name}-appgw-frontend-ip"
    frontend_port_name             = "http"
    protocol                       = "Http"
  }

  request_routing_rule {
    name                       = "${var.cluster_name}-http-rule"
    rule_type                  = "Basic"
    http_listener_name         = "${var.cluster_name}-http-listener"
    backend_address_pool_name  = "${var.cluster_name}-backend-pool"
    backend_http_settings_name = "${var.cluster_name}-backend-http-settings"
    priority                   = 100
  }

  tags = var.tags

  # Ignore changes that AGIC (Application Gateway Ingress Controller) makes
  # AGIC dynamically manages backend pools, HTTP settings, probes, etc.
  # Also ignore tags that AGIC adds (like "managed-by-k8s-ingress")
  lifecycle {
    ignore_changes = [
      backend_address_pool,
      backend_http_settings,
      http_listener,
      probe,
      request_routing_rule,
      url_path_map,
      rewrite_rule_set,
      tags
    ]
  }
}

