terraform {
  required_version = "~> 1.13.5"

  required_providers {
    rabbitmq = {
      source  = "registry.terraform.io/cyrilgdn/rabbitmq"
      version = "~> 1.10"
    }
  }
}

provider "rabbitmq" {
  endpoint = var.rabbitmq_endpoint
  username = var.rabbitmq_username
  password = var.rabbitmq_password
}