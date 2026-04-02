terraform {
  required_version = ">= 1.5"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 6.0"
    }
  }
}

provider "google" {
  project = var.project_id
  region  = var.region
}

module "artifact_registry" {
  source = "./modules/artifact_registry"

  project_id    = var.project_id
  region        = var.region
  repository_id = var.repository_id
  description   = "Docker images for Langflow on Cloud Run"
}

module "cloud_run" {
  source = "./modules/cloud_run"

  project_id          = var.project_id
  region              = var.region
  service_name        = var.service_name
  image               = "${module.artifact_registry.repository_url}/${var.image_name}:${var.image_tag}"
  min_instance_count  = var.min_instance_count
  max_instance_count  = var.max_instance_count
  cpu                 = var.cpu
  memory              = var.memory
  request_timeout     = var.request_timeout
  allow_public_access = var.allow_public_access
  env_vars            = var.env_vars

  depends_on = [module.artifact_registry]
}
