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
# Environment-specific defaults (project, service name, service account) are read
# from the committed .env.{development,production} files. Override them with
# environment variables or by editing those files.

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
    ENV_FILE="$ROOT_DIR/.env.development"
    NODE_ENV="development"
    DEFAULT_PROJECT_ID="scribe-study-dev"
    DEFAULT_SERVICE_NAME="scribe-backend-dev"
    DEFAULT_SERVICE_ACCOUNT="scribe-backend@scribe-study-dev.iam.gserviceaccount.com"
    ;;
  prod|production)
    ENV_FILE="$ROOT_DIR/.env.production"
    NODE_ENV="production"
    DEFAULT_PROJECT_ID="scribe-study"
    DEFAULT_SERVICE_NAME="scribe-backend"
    DEFAULT_SERVICE_ACCOUNT="scribe-backend@scribe-study.iam.gserviceaccount.com"
    ;;
  *)
    echo "Usage: scripts/deploy.sh <dev|prod>"
    echo ""
    echo "Examples:"
    echo "  scripts/deploy.sh dev"
    echo "  scripts/deploy.sh prod"
    echo ""
    echo "Configuration is read from server/.env.development or server/.env.production."
    echo "Override defaults with environment variables:"
    echo "  GOOGLE_CLOUD_REGION           (default: us-central1)"
    echo "  PROJECT_ID                      overrides the Firebase project for the env"
    echo "  BACKEND_SERVICE_NAME            overrides the Cloud Run service name"
    echo "  BACKEND_SERVICE_ACCOUNT         overrides the full Cloud Run service account email"
    exit 1
    ;;
esac

# Load committed env file values (export so they are available to subshells)
set -a
if [ -f "$ENV_FILE" ]; then
  # shellcheck source=/dev/null
  source "$ENV_FILE"
fi
set +a

PROJECT_ID="${PROJECT_ID:-$DEFAULT_PROJECT_ID}"
SERVICE_NAME="${BACKEND_SERVICE_NAME:-$DEFAULT_SERVICE_NAME}"
SERVICE_ACCOUNT="${BACKEND_SERVICE_ACCOUNT:-$DEFAULT_SERVICE_ACCOUNT}"

IMAGE="gcr.io/${PROJECT_ID}/scribe-backend"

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
  --set-env-vars="NODE_ENV=$NODE_ENV,PROJECT_ID=$PROJECT_ID,FIREBASE_PROJECT_ID=${FIREBASE_PROJECT_ID:-$PROJECT_ID},BACKEND_SERVICE_ACCOUNT=$SERVICE_ACCOUNT" \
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
