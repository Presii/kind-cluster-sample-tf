terraform {
  required_version = ">= 1.0"
  
  required_providers {
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 2.23"
    }
  }
}

# Provider de Kubernetes configurado para conectar con cluster Kind
provider "kubernetes" {
  config_path    = "~/.kube/config"
  config_context = var.kubernetes_context
}
