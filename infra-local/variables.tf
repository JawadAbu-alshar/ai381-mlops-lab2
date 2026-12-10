variable "owner" {
  description = "Resource owner"
  type        = string
  default     = "JawadAbu-alshar"
}

variable "prefix" {
  description = "Resource name prefix"
  type        = string
  default     = "ai381-lab4"
}

variable "image" {
  description = "Lab 3 container image"
  type        = string
  default     = "ghcr.io/jawadabu-alshar/ai381-mlops-lab2"
}

variable "image_tag" {
  description = "Container image tag"
  type        = string
  default     = "3d0d2b7ef14f93b35a007bcc4b8d1a0fd346062f"
}

variable "host_port" {
  description = "API external port"
  type        = number
  default     = 8001
}

variable "replicas" {
  description = "Number of API containers"
  type        = number
  default     = 1
}

variable "restart_policy" {
  description = "Container restart policy"
  type        = string
  default     = "unless-stopped"
}

variable "memory_mb" {
  description = "Container memory limit in MB"
  type        = number
  default     = 768
}

variable "container_port" {
  description = "Internal API port"
  type        = number
  default     = 8000
}

variable "health_path" {
  description = "API health check endpoint"
  type        = string
  default     = "/health"
}
