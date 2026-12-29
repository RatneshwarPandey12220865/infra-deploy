terraform {
  required_version = ">= 1.5"
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0"
    }
  }
}

provider "docker" {}

resource "docker_network" "app" {
  name = "audit-${terraform.workspace}"
}

resource "docker_image" "web" {
  name         = "nginx:${var.nginx_version}"
  keep_locally = true
}

resource "docker_container" "web" {
  name    = "audit-web-${terraform.workspace}"
  image   = docker_image.web.image_id
  restart = "unless-stopped"
  memory  = var.memory_mb
  wait    = true

  networks_advanced {
    name = docker_network.app.name
  }

  ports {
    internal = 80
    external = var.port
  }

  upload {
    file = "/usr/share/nginx/html/index.html"
    content = templatefile("${path.module}/site/index.html.tftpl", {
      environment = terraform.workspace
      release     = var.release
    })
  }

  healthcheck {
    test     = ["CMD", "wget", "-q", "-O", "/dev/null", "http://127.0.0.1/"]
    interval = "10s"
    timeout  = "3s"
    retries  = 3
  }
}

output "url" {
  value = "http://localhost:${var.port}"
}
