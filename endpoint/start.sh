#!/bin/bash
# Deploys the sentiment model to the Vertex AI Endpoint
# Run this before a demo to spin up the endpoint

set -e

PROJECT_ID="gcp-gcpmanupmplaygr-nprd-56436"
REGION="us-central1"
ENDPOINT_ID="5907724904307884032"
MODEL_ID="1532535040922091520"

echo "Starting ops-sentiment-endpoint..."
echo "  Machine: e2-standard-2 (~\$0.067/hr while running)"
echo ""

gcloud ai endpoints deploy-model ${ENDPOINT_ID} \
  --region=${REGION} \
  --project=${PROJECT_ID} \
  --model=${MODEL_ID} \
  --display-name=ops-sentiment-classifier \
  --machine-type=e2-standard-2 \
  --min-replica-count=1 \
  --max-replica-count=1

echo ""
echo "Endpoint is live. Test with:"
echo "  curl -X POST https://${REGION}-aiplatform.googleapis.com/v1/projects/${PROJECT_ID}/locations/${REGION}/endpoints/${ENDPOINT_ID}:predict \\"
echo "    -H \"Authorization: Bearer \$(gcloud auth print-access-token)\" \\"
echo "    -H \"Content-Type: application/json\" \\"
echo "    -d '{\"instances\": [{\"text\": \"Service is running great\"}]}'"
