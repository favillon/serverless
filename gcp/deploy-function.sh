#!/bin/bash
set -euo pipefail

NAME="${1:?usage: deploy-function.sh <name>}"
DIR="$(cd "$(dirname "$0")" && pwd)"

source "$DIR/.env.gcp"

echo "=== Deploying Cloud Run function: $NAME ==="

gcloud functions deploy "$NAME" \
  --gen2 \
  --project="$PROJECT_ID" \
  --runtime=python312 \
  --region="$REGION" \
  --source="$DIR" \
  --entry-point=handler \
  --trigger-http \
  --allow-unauthenticated \
  --service-account="$SERVICE_ACCOUNT" \
  --set-env-vars="FUNCTION_NAME=$NAME,INSTANCE_NAME=$INSTANCE_NAME,DB_USER=$DB_USER,DB_PASSWORD=$DB_PASSWORD,DB_NAME=$DB_NAME" \
  --memory=512MB --timeout=60s --max-instances=10 --min-instances=0 \
  --quiet

URL=$(gcloud functions describe "$NAME" --project="$PROJECT_ID" --region="$REGION" --format="value(serviceConfig.uri)" 2>/dev/null || \
      gcloud functions describe "$NAME" --project="$PROJECT_ID" --region="$REGION" --format="value(url)")

echo ""
echo "=== $NAME deployado ==="
echo "  $NAME → $URL"
