output "app_url" {
  description = "Local API URL"
  value       = "http://localhost:${var.host_port}"
}

output "container_names" {
  description = "Names of deployed containers"
  value       = docker_container.api[*].name
}

output "network_name" {
  description = "Docker network name"
  value       = docker_network.lab.name
}
