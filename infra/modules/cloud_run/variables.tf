variable "project_id" {
  type        = string
  description = "GCP project ID"
}

variable "region" {
  type        = string
  description = "GCP region"
}

variable "service_name" {
  type        = string
  description = "Cloud Run service name"
}

variable "image" {
  type        = string
  description = "Full Docker image URL (e.g. REGION-docker.pkg.dev/PROJECT/REPO/IMAGE:TAG)"
}

variable "min_instance_count" {
  type        = number
  default     = 0
  description = "Minimum number of instances"
}

variable "max_instance_count" {
  type        = number
  default     = 3
  description = "Maximum number of instances"
}

variable "cpu" {
  type        = string
  default     = "2"
  description = "CPU allocation (e.g. '1', '2', '4')"
}

variable "memory" {
  type        = string
  default     = "4Gi"
  description = "Memory allocation (e.g. '512Mi', '1Gi', '4Gi')"
}

variable "request_timeout" {
  type        = number
  default     = 300
  description = "Request timeout in seconds"
}

variable "allow_public_access" {
  type        = bool
  default     = false
  description = "Whether to allow unauthenticated (public) access"
}

variable "env_vars" {
  type        = map(string)
  default     = {}
  description = "Environment variables to set on the container"
}
