variable "project_id" {
  type        = string
  description = "GCP project ID"
}

variable "region" {
  type        = string
  default     = "asia-northeast1"
  description = "GCP region"
}

variable "repository_id" {
  type        = string
  default     = "langflow"
  description = "Artifact Registry repository ID"
}

variable "service_name" {
  type        = string
  default     = "langflow"
  description = "Cloud Run service name"
}

variable "image_name" {
  type        = string
  default     = "langflow"
  description = "Docker image name (without tag)"
}

variable "image_tag" {
  type        = string
  default     = "latest"
  description = "Docker image tag"
}

variable "min_instance_count" {
  type        = number
  default     = 0
  description = "Minimum number of Cloud Run instances"
}

variable "max_instance_count" {
  type        = number
  default     = 3
  description = "Maximum number of Cloud Run instances"
}

variable "cpu" {
  type        = string
  default     = "2"
  description = "CPU allocation per instance"
}

variable "memory" {
  type        = string
  default     = "4Gi"
  description = "Memory allocation per instance"
}

variable "request_timeout" {
  type        = number
  default     = 300
  description = "Request timeout in seconds"
}

variable "allow_public_access" {
  type        = bool
  default     = false
  description = "Whether to allow unauthenticated access to the service"
}

variable "env_vars" {
  type        = map(string)
  default     = {}
  description = "Environment variables passed to the container"
}
