# Ingress for Hello World Application
resource "kubernetes_ingress_v1" "hello_world" {
  metadata {
    name      = "hello-world-ingress"
    namespace = var.hello_world_namespace
    annotations = merge(
      {
        "kubernetes.io/ingress.class" = "azure/application-gateway"
        "appgw.ingress.kubernetes.io/backend-protocol" = "http"
      },
      var.enable_external_dns && var.external_dns_record_name != "" ? {
        "external-dns.alpha.kubernetes.io/hostname" = var.external_dns_record_name
      } : {}
    )
  }

  spec {
    # Note: ingress_class_name is not used for AGIC - it uses annotations instead
    # ingress_class_name = "azure-application-gateway"

    rule {
      http {
        path {
          path      = "/"
          path_type = "Prefix"

          backend {
            service {
              name = var.hello_world_service_name
              port {
                number = 80
              }
            }
          }
        }
      }
    }
  }
}

