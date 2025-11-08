# Backend local para almacenar el estado de Terraform
terraform {
  backend "local" {
    path = "terraform.tfstate"
  }
}
