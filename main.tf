# Crear múltiples namespaces
resource "kubernetes_namespace" "namespaces" {
  for_each = toset(var.namespaces)
  
  metadata {
    name = each.key
    labels = {
      "environment" = each.key
      "managed-by"  = "terraform"
    }
  }
}

# ConfigMap con configuración de la aplicación
resource "kubernetes_config_map" "app_config" {
  for_each = toset(var.namespaces)
  
  metadata {
    name      = "${var.app_name}-config"
    namespace = kubernetes_namespace.namespaces[each.key].metadata[0].name
  }

  data = {
    "environment" = each.key
    "app_name"    = var.app_name
    "config.yml" = yamlencode({
      app = {
        name        = var.app_name
        environment = each.key
        debug       = each.key == "development" ? true : false
      }
    })
  }
}

# Deployment de la aplicación en cada namespace
resource "kubernetes_deployment" "app_deployment" {
  for_each = toset(var.namespaces)
  
  metadata {
    name      = "${var.app_name}-deployment"
    namespace = kubernetes_namespace.namespaces[each.key].metadata[0].name
    labels = {
      app         = var.app_name
      environment = each.key
    }
  }

  spec {
    replicas = each.key == "production" ? var.app_replicas + 1 : var.app_replicas

    selector {
      match_labels = {
        app         = var.app_name
        environment = each.key
      }
    }

    template {
      metadata {
        labels = {
          app         = var.app_name
          environment = each.key
        }
      }

      spec {
        container {
          image = var.app_image
          name  = var.app_name
          
          port {
            container_port = 80
          }

          env {
            name = "ENVIRONMENT"
            value_from {
              config_map_key_ref {
                name = kubernetes_config_map.app_config[each.key].metadata[0].name
                key  = "environment"
              }
            }
          }

          env {
            name = "APP_NAME"
            value_from {
              config_map_key_ref {
                name = kubernetes_config_map.app_config[each.key].metadata[0].name
                key  = "app_name"
              }
            }
          }

          resources {
            limits = {
              cpu    = each.key == "production" ? "1000m" : "500m"
              memory = each.key == "production" ? "1Gi" : "512Mi"
            }
            requests = {
              cpu    = each.key == "production" ? "500m" : "250m"
              memory = each.key == "production" ? "512Mi" : "256Mi"
            }
          }

          liveness_probe {
            http_get {
              path = "/"
              port = 80
            }
            initial_delay_seconds = 30
            period_seconds        = 10
          }

          readiness_probe {
            http_get {
              path = "/"
              port = 80
            }
            initial_delay_seconds = 5
            period_seconds        = 5
          }
        }
      }
    }
  }
}

# Service para exponer los deployments
resource "kubernetes_service" "app_service" {
  for_each = toset(var.namespaces)
  
  metadata {
    name      = "${var.app_name}-service"
    namespace = kubernetes_namespace.namespaces[each.key].metadata[0].name
    labels = {
      app         = var.app_name
      environment = each.key
    }
  }

  spec {
    selector = {
      app         = var.app_name
      environment = each.key
    }

    port {
      name        = "http"
      port        = 80
      target_port = 80
      protocol    = "TCP"
    }

    type = "ClusterIP"
  }
}

# Service adicional tipo NodePort para desarrollo (solo en development)
resource "kubernetes_service" "app_nodeport" {
  count = contains(var.namespaces, "development") ? 1 : 0
  
  metadata {
    name      = "${var.app_name}-nodeport"
    namespace = "development"
    labels = {
      app         = var.app_name
      environment = "development"
    }
  }

  spec {
    selector = {
      app         = var.app_name
      environment = "development"
    }

    port {
      name        = "http"
      port        = 80
      target_port = 80
      node_port   = 30081
      protocol    = "TCP"
    }

    type = "NodePort"
  }

  depends_on = [kubernetes_deployment.app_deployment]
}
