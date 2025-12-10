# ConfigMap for Hello World HTML content
resource "kubernetes_config_map_v1" "hello_world_html" {
  metadata {
    name      = "hello-world-html"
    namespace = "default"
  }

  data = {
    "index.html" = <<-HTML
      <!DOCTYPE html>
      <html>
      <head>
        <title>Hello World Azure</title>
        <style>
          body {
            font-family: Arial, sans-serif;
            display: flex;
            justify-content: center;
            align-items: center;
            height: 100vh;
            margin: 0;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
          }
          h1 {
            font-size: 4em;
            text-shadow: 2px 2px 4px rgba(0,0,0,0.3);
          }
        </style>
      </head>
      <body>
        <h1>Hello Azure World!</h1>
      </body>
      </html>
    HTML
  }
}

# Hello World Application (Bitnami Nginx) Helm Release
resource "helm_release" "hello_world" {
  name       = "hello-world-app"
  repository = "https://charts.bitnami.com/bitnami"
  chart      = "nginx"
  version    = "15.4.3"
  namespace  = "default"

  depends_on = [kubernetes_config_map_v1.hello_world_html]

  # Service configuration - Keep as ClusterIP since Application Gateway will route traffic
  set {
    name  = "service.type"
    value = "ClusterIP"
  }

  set {
    name  = "service.port"
    value = "80"
  }

  # Use nginx-unprivileged image
  set {
    name  = "image.registry"
    value = "docker.io"
  }

  set {
    name  = "image.repository"
    value = "nginxinc/nginx-unprivileged"
  }

  set {
    name  = "image.tag"
    value = "alpine"
  }

  set {
    name  = "image.pullPolicy"
    value = "IfNotPresent"
  }

  # Configure security context for non-root user
  set {
    name  = "containerSecurityContext.runAsUser"
    value = "101"
  }

  set {
    name  = "containerSecurityContext.runAsNonRoot"
    value = "true"
  }

  set {
    name  = "replicaCount"
    value = "1"
  }

  set {
    name  = "resources.requests.memory"
    value = "128Mi"
  }

  set {
    name  = "resources.requests.cpu"
    value = "100m"
  }

  set {
    name  = "resources.limits.memory"
    value = "256Mi"
  }

  set {
    name  = "resources.limits.cpu"
    value = "200m"
  }

  # Mount custom HTML from ConfigMap
  values = [
    yamlencode({
      extraVolumes = [
        {
          name = "html-content"
          configMap = {
            name = kubernetes_config_map_v1.hello_world_html.metadata[0].name
          }
        }
      ]
      extraVolumeMounts = [
        {
          name      = "html-content"
          mountPath = "/usr/share/nginx/html"
          readOnly  = true
        }
      ]
    })
  ]
}

