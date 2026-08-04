#!/usr/bin/env bash
set -euo pipefail

# deploy.sh
#
# Deploy the NestJS backend to Cloud Run with a clear dev/prod split.
#
# Usage:
#   scripts/deploy.sh dev
#   scripts/deploy.sh prod
#
# Each environment uses its own Firebase project and its own Cloud Run
# service account. There are no Firebase credentials stored in .env files.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

ENVIRONMENT="${1:-}"

# Required Google Cloud defaults. Override via environment variables if needed.
GOOGLE_CLOUD_REGION="${GOOGLE_CLOUD_REGION:-us-central1}"

# ---------------------------------------------------------------------------
# Environment-specific defaults
# ---------------------------------------------------------------------------

case "$ENVIRONMENT" in
  dev|development)
    DEFAULT_PROJECT_ID="atomico-studio-template-dev"
    DEFAULT_SERVICE_NAME="atomico-backend-dev"
    DEFAULT_SERVICE_ACCOUNT_NAME="atomico-backend"
    ;;
  prod|production)
    DEFAULT_PROJECT_ID="atomico-studio-template"
    DEFAULT_SERVICE_NAME="atomico-backend"
    DEFAULT_SERVICE_ACCOUNT_NAME="atomico-backend"
    ;;
  *)
    echo "Usage: scripts/deploy.sh <dev|prod>"
    echo ""
    echo "Examples:"
    echo "  scripts/deploy.sh dev"
    echo "  scripts/deploy.sh prod"
    echo ""
    echo "Override defaults with environment variables:"
    echo "  GOOGLE_CLOUD_REGION           (default: us-central1)"
    echo "  GOOGLE_CLOUD_PROJECT            overrides the Firebase project for the env"
    echo "  BACKEND_SERVICE_NAME            overrides the Cloud Run service name"
    echo "  BACKEND_SERVICE_ACCOUNT         overrides the full Cloud Run service account email"
    exit 1
    ;;
esac

PROJECT_ID="${GOOGLE_CLOUD_PROJECT:-$DEFAULT_PROJECT_ID}"
SERVICE_NAME="${BACKEND_SERVICE_NAME:-$DEFAULT_SERVICE_NAME}"

# Service account email: prefer a full email if provided, otherwise build
# <account-name>@<project-id>.iam.gserviceaccount.com.
if [ -n "${BACKEND_SERVICE_ACCOUNT:-}" ]; then
  SERVICE_ACCOUNT="$BACKEND_SERVICE_ACCOUNT"
else
  SERVICE_ACCOUNT="${DEFAULT_SERVICE_ACCOUNT_NAME}@${PROJECT_ID}.iam.gserviceaccount.com"
fi

IMAGE="gcr.io/${PROJECT_ID}/atomico-backend"

echo "Deploying to Cloud Run"
echo "  Environment: $ENVIRONMENT"
echo "  Project:     $PROJECT_ID"
echo "  Region:      $GOOGLE_CLOUD_REGION"
echo "  Service:     $SERVICE_NAME"
echo "  Image:       $IMAGE"
echo "  SA:          $SERVICE_ACCOUNT"
echo ""

# ---------------------------------------------------------------------------
# Build, push and deploy
# ---------------------------------------------------------------------------

cd "$ROOT_DIR"

npm run build

gcloud builds submit \
  --project="$PROJECT_ID" \
  --tag="$IMAGE"

gcloud run deploy "$SERVICE_NAME" \
  --project="$PROJECT_ID" \
  --image="$IMAGE" \
  --region="$GOOGLE_CLOUD_REGION" \
  --platform=managed \
  --service-account="$SERVICE_ACCOUNT" \
  --allow-unauthenticated \
  --clear-env-vars \
  --clear-secrets

echo ""
echo "Deployment complete."
echo ""
echo "Service URL:"
gcloud run services describe "$SERVICE_NAME" \
  --project="$PROJECT_ID" \
  --region="$GOOGLE_CLOUD_REGION" \
  --platform=managed \
  --format='value(status.url)'

echo ""
echo "Remember to update the matching app env file with the deployed URL:"
echo "  dev:  app/env/development.json"
echo "  prod: app/env/production.json"
