locals {
  tags = {
    owner  = var.owner
    course = "AI381"
    lab    = "lab4"
  }
}

resource "docker_network" "lab" {
  name = "${var.prefix}-network"

  dynamic "labels" {
    for_each = local.tags
    content {
      label = labels.key
      value = labels.value
    }
  }
}

resource "docker_image" "api" {
  name         = "${var.image}:${var.image_tag}"
  keep_locally = true
}

resource "docker_container" "api" {
  count       = var.replicas
  name        = "${var.prefix}-api-${count.index}"
  image       = docker_image.api.image_id
  restart     = var.restart_policy
  memory      = var.memory_mb
  memory_swap = var.memory_mb
  cpus        = "0.5"

  ports {
    internal = var.container_port
    external = var.host_port + count.index
    ip       = "127.0.0.1"
  }

  networks_advanced {
    name = docker_network.lab.name
  }

  healthcheck {
    test         = ["CMD", "python", "-c", "import urllib.request; urllib.request.urlopen('http://localhost:${var.container_port}${var.health_path}')"]
    interval     = "10s"
    timeout      = "5s"
    start_period = "10s"
    retries      = 3
  }

  dynamic "labels" {
    for_each = local.tags
    content {
      label = labels.key
      value = labels.value
    }
  }
}
