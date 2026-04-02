output "repository_url" {
  value       = "${var.region}-docker.pkg.dev/${var.project_id}/${google_artifact_registry_repository.this.repository_id}"
  description = "Base URL of the Artifact Registry repository"
}

output "repository_id" {
  value       = google_artifact_registry_repository.this.repository_id
  description = "Repository ID"
}
