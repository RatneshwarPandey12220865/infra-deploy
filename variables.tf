variable "release" {
  type    = string
  default = "v1"
}

variable "nginx_version" {
  type    = string
  default = "1.27-alpine"
}

variable "port" {
  type    = number
  default = 8081
}

variable "memory_mb" {
  type    = number
  default = 128
}
