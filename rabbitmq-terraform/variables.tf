variable "rabbitmq_endpoint" {
  type    = string
  default = "http://rabbitmq:15672"
}

variable "rabbitmq_username" {
  type    = string
  default = "admin"
}

variable "rabbitmq_password" {
  type      = string
  sensitive = true
  default   = "adminpass"
}

variable "vhost" {
  type    = string
  default = "broker-vhost"
}