output "service_url" {
  value       = module.cloud_run.service_url
  description = "URL of the deployed Langflow Cloud Run service"
}

output "service_account_email" {
  value       = module.cloud_run.service_account_email
  description = "Service account email used by Cloud Run"
}

output "repository_url" {
  value       = module.artifact_registry.repository_url
  description = "Artifact Registry repository URL for pushing images"
}

output "docker_push_command" {
  value       = "docker push ${module.artifact_registry.repository_url}/${var.image_name}:${var.image_tag}"
  description = "Command to push the Docker image to Artifact Registry"
}
