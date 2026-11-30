#!/bin/bash
# Undeploys the sentiment model from the Vertex AI Endpoint
# Run this after a demo to stop charges

set -e

PROJECT_ID="gcp-gcpmanupmplaygr-nprd-56436"
REGION="us-central1"
ENDPOINT_ID="5907724904307884032"

echo "Checking deployed models..."

DEPLOYED_MODEL_ID=$(gcloud ai endpoints describe ${ENDPOINT_ID} \
  --region=${REGION} \
  --project=${PROJECT_ID} \
  --format="value(deployedModels[0].id)" 2>/dev/null)

if [ -z "$DEPLOYED_MODEL_ID" ]; then
  echo "No model deployed — endpoint is already stopped."
  exit 0
fi

echo "Stopping ops-sentiment-endpoint..."
echo "  Undeploying model ID: ${DEPLOYED_MODEL_ID}"
echo ""

gcloud ai endpoints undeploy-model ${ENDPOINT_ID} \
  --region=${REGION} \
  --project=${PROJECT_ID} \
  --deployed-model-id=${DEPLOYED_MODEL_ID}

echo ""
echo "Endpoint stopped. No more charges for the VM."
echo "The endpoint and model remain registered — run start.sh to redeploy."
