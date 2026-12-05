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
  count   = var.replicas
  name    = "${var.prefix}-api-${count.index}"
  image   = docker_image.api.image_id
  restart = var.restart_policy

  memory = 1024
  cpus   = "0.5"

  ports {
    internal = 8000
    external = var.host_port + count.index
    ip       = "127.0.0.1"
  }

  networks_advanced {
    name = docker_network.lab.name
  }

  dynamic "labels" {
    for_each = local.tags
    content {
      label = labels.key
      value = labels.value
    }
  }
}
