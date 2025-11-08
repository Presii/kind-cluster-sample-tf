variable "kubernetes_context" {
  description = "Contexto de Kubernetes a usar (nombre del cluster Kind)"
  type        = string
  default     = "docker-desktop"
}

variable "app_name" {
  description = "Nombre de la aplicación"
  type        = string
  default     = "mi-app"
}

variable "app_image" {
  description = "Imagen Docker para el deployment"
  type        = string
  default     = "nginx:latest"
}

variable "app_replicas" {
  description = "Número de réplicas para el deployment"
  type        = number
  default     = 2
}

variable "namespaces" {
  description = "Lista de namespaces a crear"
  type        = list(string)
  default     = ["development", "staging", "production"]
}
