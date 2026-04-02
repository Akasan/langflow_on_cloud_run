#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
INFRA_DIR="${SCRIPT_DIR}/infra"

# ---------------------------------------------------------------------------
# Usage
# ---------------------------------------------------------------------------
usage() {
  cat <<EOF
Usage: $(basename "$0") <stage> [options]

Stages:
  stage1   Create Artifact Registry and build/push Docker image
  stage2   Deploy Cloud Run service (run after stage1)
  all      Run stage1 then stage2 sequentially

Options:
  -p, --project-id   <PROJECT_ID>   GCP project ID (required)
  -r, --region       <REGION>       GCP region (default: asia-northeast1)
  -t, --image-tag    <TAG>          Docker image tag (default: latest)
      --public                      Allow unauthenticated access to Cloud Run
  -h, --help                        Show this help

Examples:
  # Step 1: create Artifact Registry and push image
  $(basename "$0") stage1 --project-id my-project

  # Step 2: deploy Cloud Run after image is pushed
  $(basename "$0") stage2 --project-id my-project

  # Run both stages at once
  $(basename "$0") all --project-id my-project --image-tag v1.0.0
EOF
  exit 1
}

# ---------------------------------------------------------------------------
# Parse arguments
# ---------------------------------------------------------------------------
STAGE=""
PROJECT_ID=""
REGION="asia-northeast1"
IMAGE_TAG="latest"
ALLOW_PUBLIC="false"

if [[ $# -eq 0 ]]; then
  usage
fi

STAGE="$1"
shift

while [[ $# -gt 0 ]]; do
  case "$1" in
    -p|--project-id)  PROJECT_ID="$2"; shift 2 ;;
    -r|--region)      REGION="$2";     shift 2 ;;
    -t|--image-tag)   IMAGE_TAG="$2";  shift 2 ;;
    --public)         ALLOW_PUBLIC="true"; shift ;;
    -h|--help)        usage ;;
    *) echo "Unknown option: $1"; usage ;;
  esac
done

if [[ -z "${PROJECT_ID}" ]]; then
  echo "Error: --project-id is required"
  usage
fi

# ---------------------------------------------------------------------------
# Helpers
# ---------------------------------------------------------------------------
log()  { echo "[$(date '+%H:%M:%S')] $*"; }
info() { log "INFO  $*"; }
ok()   { log "OK    $*"; }
err()  { log "ERROR $*" >&2; exit 1; }

check_deps() {
  local missing=()
  for cmd in terraform docker gcloud; do
    command -v "$cmd" &>/dev/null || missing+=("$cmd")
  done
  if [[ ${#missing[@]} -gt 0 ]]; then
    err "Missing required commands: ${missing[*]}"
  fi
}

write_tfvars() {
  cat > "${INFRA_DIR}/terraform.tfvars" <<TFVARS
project_id          = "${PROJECT_ID}"
region              = "${REGION}"
image_tag           = "${IMAGE_TAG}"
allow_public_access = ${ALLOW_PUBLIC}
TFVARS
  info "terraform.tfvars written"
}

tf_init() {
  info "Running terraform init..."
  terraform -chdir="${INFRA_DIR}" init -input=false
}

# ---------------------------------------------------------------------------
# Stage 1: Artifact Registry + Docker build/push
# ---------------------------------------------------------------------------
run_stage1() {
  info "=== Stage 1: Create Artifact Registry & push Docker image ==="

  write_tfvars
  tf_init

  info "Applying Artifact Registry module only..."
  terraform -chdir="${INFRA_DIR}" apply \
    -target=module.artifact_registry \
    -input=false \
    -auto-approve

  REPO_URL=$(terraform -chdir="${INFRA_DIR}" output -raw repository_url)
  IMAGE_FULL="${REPO_URL}/langflow:${IMAGE_TAG}"

  info "Configuring Docker auth for Artifact Registry..."
  gcloud auth configure-docker "${REGION}-docker.pkg.dev" --quiet

  info "Building Docker image: ${IMAGE_FULL}"
  docker build -t "${IMAGE_FULL}" "${SCRIPT_DIR}" --platform linux/amd64

  info "Pushing Docker image: ${IMAGE_FULL}"
  docker push "${IMAGE_FULL}"

  ok "Stage 1 complete."
  echo ""
  echo "  Image pushed: ${IMAGE_FULL}"
  echo ""
  echo "  Run stage2 to deploy Cloud Run:"
  echo "    $(basename "$0") stage2 --project-id ${PROJECT_ID} --region ${REGION} --image-tag ${IMAGE_TAG}"
}

# ---------------------------------------------------------------------------
# Stage 2: Cloud Run deploy
# ---------------------------------------------------------------------------
run_stage2() {
  info "=== Stage 2: Deploy Cloud Run service ==="

  write_tfvars
  tf_init

  info "Applying full infrastructure..."
  terraform -chdir="${INFRA_DIR}" apply \
    -input=false \
    -auto-approve

  SERVICE_URL=$(terraform -chdir="${INFRA_DIR}" output -raw service_url)

  ok "Stage 2 complete."
  echo ""
  echo "  Service URL: ${SERVICE_URL}"
}

# ---------------------------------------------------------------------------
# Main
# ---------------------------------------------------------------------------
check_deps

case "${STAGE}" in
  stage1) run_stage1 ;;
  stage2) run_stage2 ;;
  all)
    run_stage1
    echo ""
    run_stage2
    ;;
  *) echo "Unknown stage: ${STAGE}"; usage ;;
esac
