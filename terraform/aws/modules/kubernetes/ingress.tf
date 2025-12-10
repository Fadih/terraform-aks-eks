# Null resource to remove finalizer from ingress before destroy
# This prevents the ingress from getting stuck in "Terminating" state
# when the ALB controller is destroyed before the ingress.
# 
# This resource depends on the ingress (via triggers), which means:
# - Creation: ingress is created first, then this null_resource
# - Destruction: this null_resource is destroyed first, and its destroy
#   provisioner runs to remove the finalizer, then the ingress is destroyed
resource "null_resource" "remove_ingress_finalizer" {
  # Store ingress metadata in triggers for the destroy provisioner
  # The reference to ingress.id creates a dependency where null_resource
  # depends on ingress, ensuring proper destroy ordering
  triggers = {
    ingress_id        = kubernetes_ingress_v1.hello_world.id
    ingress_name      = "hello-world-ingress"
    ingress_namespace = var.hello_world_namespace
    cluster_name      = var.cluster_name
    aws_region        = var.aws_region
  }

  # Remove finalizer during destroy
  # This runs when this null_resource is being destroyed, which happens
  # before the ingress is destroyed due to the dependency relationship
  provisioner "local-exec" {
    when    = destroy
    command = <<-EOT
      # Check if kubectl is available and cluster is accessible
      if command -v kubectl >/dev/null 2>&1 && command -v aws >/dev/null 2>&1; then
        # Update kubeconfig
        aws eks update-kubeconfig --region ${self.triggers.aws_region} --name ${self.triggers.cluster_name} >/dev/null 2>&1 || true
        
        # Check if ingress exists
        if kubectl get ingress ${self.triggers.ingress_name} -n ${self.triggers.ingress_namespace} >/dev/null 2>&1; then
          # Check if ingress has finalizers
          FINALIZERS=$(kubectl get ingress ${self.triggers.ingress_name} -n ${self.triggers.ingress_namespace} -o jsonpath='{.metadata.finalizers[*]}' 2>/dev/null || echo "")
          if [ -n "$FINALIZERS" ]; then
            echo "Removing finalizer(s) from ingress ${self.triggers.ingress_name}..."
            kubectl patch ingress ${self.triggers.ingress_name} -n ${self.triggers.ingress_namespace} \
              -p '{"metadata":{"finalizers":[]}}' \
              --type=merge 2>/dev/null || true
            echo "Finalizer removed successfully"
          else
            echo "Ingress ${self.triggers.ingress_name} has no finalizers, skipping"
          fi
        else
          echo "Ingress ${self.triggers.ingress_name} not found, skipping finalizer removal"
        fi
      else
        echo "kubectl or aws CLI not available, skipping finalizer removal"
      fi
    EOT
  }
}

# Ingress for Hello World Application
resource "kubernetes_ingress_v1" "hello_world" {
  metadata {
    name      = "hello-world-ingress"
    namespace = var.hello_world_namespace
    annotations = merge(
      {
        "alb.ingress.kubernetes.io/scheme"      = "internet-facing"
        "alb.ingress.kubernetes.io/target-type" = "ip"
        "alb.ingress.kubernetes.io/healthcheck-path" = "/"
      },
      var.enable_https && var.certificate_arn != "" ? {
        "alb.ingress.kubernetes.io/listen-ports"     = "[{\"HTTPS\": 443}]"
        "alb.ingress.kubernetes.io/certificate-arn"  = var.certificate_arn
      } : {
        "alb.ingress.kubernetes.io/listen-ports" = "[{\"HTTP\": 80}]"
      },
      var.enable_external_dns && var.external_dns_record_name != "" ? {
        "external-dns.alpha.kubernetes.io/hostname" = var.external_dns_record_name
      } : {}
    )
  }

  spec {
    ingress_class_name = "alb"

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

  # Add timeouts to allow more time for deletion
  timeouts {
    delete = "10m"
  }

  depends_on = [kubernetes_service_account.aws_lb_controller]
}

