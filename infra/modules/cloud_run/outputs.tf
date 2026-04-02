output "service_url" {
  value       = google_cloud_run_v2_service.this.uri
  description = "URL of the deployed Cloud Run service"
}

output "service_name" {
  value       = google_cloud_run_v2_service.this.name
  description = "Cloud Run service name"
}

output "service_account_email" {
  value       = google_service_account.this.email
  description = "Email of the service account used by the Cloud Run service"
}
