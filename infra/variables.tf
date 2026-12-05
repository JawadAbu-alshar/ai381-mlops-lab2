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
  default     = "churn-api"
}

variable "image_tag" {
  description = "Container image tag"
  type        = string
  default     = "local"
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
