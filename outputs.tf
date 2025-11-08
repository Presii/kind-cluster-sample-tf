# Outputs para obtener información de los recursos creados

output "namespaces" {
  description = "Namespaces creados"
  value = {
    for ns in kubernetes_namespace.namespaces : ns.metadata[0].name => {
      name   = ns.metadata[0].name
      labels = ns.metadata[0].labels
    }
  }
}

output "deployments" {
  description = "Información de los deployments"
  value = {
    for k, deployment in kubernetes_deployment.app_deployment : k => {
      name      = deployment.metadata[0].name
      namespace = deployment.metadata[0].namespace
      replicas  = deployment.spec[0].replicas
      labels    = deployment.metadata[0].labels
    }
  }
}

output "services" {
  description = "Servicios creados"
  value = {
    for k, service in kubernetes_service.app_service : k => {
      name         = service.metadata[0].name
      namespace    = service.metadata[0].namespace
      cluster_ip   = service.spec[0].cluster_ip
      ports        = service.spec[0].port
      service_type = service.spec[0].type
    }
  }
}

output "development_nodeport" {
  description = "Servicio NodePort para desarrollo (si existe)"
  value = length(kubernetes_service.app_nodeport) > 0 ? {
    name      = kubernetes_service.app_nodeport[0].metadata[0].name
    namespace = kubernetes_service.app_nodeport[0].metadata[0].namespace
    node_port = kubernetes_service.app_nodeport[0].spec[0].port[0].node_port
    url       = "http://localhost:${kubernetes_service.app_nodeport[0].spec[0].port[0].node_port}"
  } : null
}

output "kubectl_commands" {
  description = "Comandos útiles de kubectl"
  value = {
    get_pods          = "kubectl get pods --all-namespaces -l app=${var.app_name}"
    get_services      = "kubectl get services --all-namespaces -l app=${var.app_name}"
    port_forward_dev  = length(kubernetes_service.app_nodeport) > 0 ? "kubectl port-forward -n development svc/${var.app_name}-service 8080:80" : "N/A"
    logs_dev         = "kubectl logs -n development -l app=${var.app_name} -f"
    describe_deployment = "kubectl describe deployment -n development ${var.app_name}-deployment"
  }
}
