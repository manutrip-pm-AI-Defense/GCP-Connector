#!/bin/bash
set -e

PROJECT_ID="gcp-gcpmanupmplaygr-nprd-56436"
REGION="us-central1"
REPO="vertex-models"
IMAGE_NAME="sentiment-classifier"
IMAGE_TAG="v1"
MODEL_NAME="ops-sentiment-classifier"
ENDPOINT_NAME="ops-sentiment-endpoint"

FULL_IMAGE="us-central1-docker.pkg.dev/${PROJECT_ID}/${REPO}/${IMAGE_NAME}:${IMAGE_TAG}"

echo "=== Step 1: Train model ==="
python3 train_and_export.py

echo ""
echo "=== Step 2: Create Artifact Registry repo ==="
gcloud artifacts repositories create ${REPO} \
  --repository-format=docker \
  --location=${REGION} \
  --project=${PROJECT_ID} \
  --quiet 2>/dev/null || echo "  Repo already exists"

echo ""
echo "=== Step 3: Build and push container ==="
gcloud builds submit \
  --tag ${FULL_IMAGE} \
  --project ${PROJECT_ID} \
  --region ${REGION}

echo ""
echo "=== Step 4: Upload model to Vertex AI ==="
MODEL_ID=$(gcloud ai models upload \
  --region=${REGION} \
  --project=${PROJECT_ID} \
  --display-name=${MODEL_NAME} \
  --container-image-uri=${FULL_IMAGE} \
  --container-predict-route=/predict \
  --container-health-route=/health \
  --format="value(name)" 2>&1 | grep -oE '[0-9]+$')

echo "  Model ID: ${MODEL_ID}"

echo ""
echo "=== Step 5: Create endpoint ==="
ENDPOINT_ID=$(gcloud ai endpoints create \
  --region=${REGION} \
  --project=${PROJECT_ID} \
  --display-name=${ENDPOINT_NAME} \
  --format="value(name)" 2>&1 | grep -oE '[0-9]+$')

echo "  Endpoint ID: ${ENDPOINT_ID}"

echo ""
echo "=== Step 6: Deploy model to endpoint ==="
gcloud ai endpoints deploy-model ${ENDPOINT_ID} \
  --region=${REGION} \
  --project=${PROJECT_ID} \
  --model=${MODEL_ID} \
  --display-name=${MODEL_NAME} \
  --machine-type=e2-standard-2 \
  --min-replica-count=1 \
  --max-replica-count=1

echo ""
echo "=== DONE ==="
echo "Endpoint: ${ENDPOINT_NAME}"
echo "Endpoint ID: ${ENDPOINT_ID}"
echo "Model: ${MODEL_NAME}"
