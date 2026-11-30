#!/bin/bash
# Deploys Llama 3.1 8B to the Vertex AI Endpoint
# Run before a demo — takes ~10 min to spin up, costs ~$1.50/hr while running

set -e

PROJECT_ID="gcp-gcpmanupmplaygr-nprd-56436"
REGION="us-central1"
ENDPOINT_ID="1274083837697064960"
MODEL_ID="7311357050280214528"

echo "Starting Llama 3.1 8B endpoint..."
echo "  Machine: g2-standard-12 + NVIDIA L4 GPU (~\$1.50/hr)"
echo "  This takes ~10 minutes."
echo ""

ACCESS_TOKEN=$(gcloud auth print-access-token)

curl -s -X POST \
  "https://${REGION}-aiplatform.googleapis.com/v1/projects/${PROJECT_ID}/locations/${REGION}/endpoints/${ENDPOINT_ID}:deployModel" \
  -H "Authorization: Bearer ${ACCESS_TOKEN}" \
  -H "Content-Type: application/json" \
  -H "x-goog-user-project: ${PROJECT_ID}" \
  -d "{
    \"deployedModel\": {
      \"model\": \"projects/${PROJECT_ID}/locations/${REGION}/models/${MODEL_ID}\",
      \"displayName\": \"llama-3-1-8b-instruct\",
      \"dedicatedResources\": {
        \"machineSpec\": {
          \"machineType\": \"g2-standard-12\",
          \"acceleratorType\": \"NVIDIA_L4\",
          \"acceleratorCount\": 1
        },
        \"minReplicaCount\": 1,
        \"maxReplicaCount\": 1
      }
    }
  }" | python3 -c "
import sys, json
d = json.load(sys.stdin)
op = d.get('name', '')
print(f'Deploy operation started: {op}')
print('Waiting for deployment...')
"

echo ""
echo "Deployment in progress. Check status with:"
echo "  gcloud ai endpoints describe ${ENDPOINT_ID} --region=${REGION} --format='value(deployedModels[0].id)'"
echo ""
echo "Test with:"
echo '  curl -X POST \'
echo "    \"https://${REGION}-aiplatform.googleapis.com/v1/projects/${PROJECT_ID}/locations/${REGION}/endpoints/${ENDPOINT_ID}:predict\" \\"
echo '    -H "Authorization: Bearer $(gcloud auth print-access-token)" \'
echo '    -H "Content-Type: application/json" \'
echo '    -d '"'"'{"instances": [{"@requestFormat": "chatCompletions", "messages": [{"role": "user", "content": "Hello!"}], "max_tokens": 50}]}'"'"
