#!/bin/bash
# One-time setup: Uploads Llama 3.1 8B model to Vertex AI and creates the endpoint.
# After this, use start.sh / stop.sh to manage the deployment.

set -e

PROJECT_ID="gcp-gcpmanupmplaygr-nprd-56436"
REGION="us-central1"
MODEL_NAME="llama-3-1-8b-instruct"
ENDPOINT_NAME="llama-3-1-endpoint"

IMAGE_URI="us-docker.pkg.dev/vertex-ai/vertex-vision-model-garden-dockers/pytorch-vllm-serve:20241016_0916_RC00_maas"

echo "=== Step 1: Upload Llama 3.1 8B model to Vertex AI ==="

ACCESS_TOKEN=$(gcloud auth print-access-token)

# Upload model via REST API (gcloud ai models upload doesn't support all container args)
UPLOAD_RESPONSE=$(curl -s -X POST \
  "https://${REGION}-aiplatform.googleapis.com/v1/projects/${PROJECT_ID}/locations/${REGION}/models:upload" \
  -H "Authorization: Bearer ${ACCESS_TOKEN}" \
  -H "Content-Type: application/json" \
  -H "x-goog-user-project: ${PROJECT_ID}" \
  -d "{
    \"model\": {
      \"displayName\": \"${MODEL_NAME}\",
      \"containerSpec\": {
        \"imageUri\": \"${IMAGE_URI}\",
        \"args\": [
          \"python\", \"-m\", \"vllm.entrypoints.api_server\",
          \"--host=0.0.0.0\", \"--port=7080\",
          \"--swap-space=16\", \"--gpu-memory-utilization=0.95\",
          \"--max-model-len=32768\", \"--disable-log-stats\",
          \"--model=gs://vertex-model-garden-restricted-us/llama3.1/Meta-Llama-3.1-8B-Instruct\",
          \"--tensor-parallel-size=1\", \"--max-num-seqs=12\",
          \"--enable-chunked-prefill\"
        ],
        \"env\": [
          {\"name\": \"MODEL_ID\", \"value\": \"meta-llama/Llama-3.1-8B-Instruct\"},
          {\"name\": \"DEPLOY_SOURCE\", \"value\": \"UI_NATIVE_MODEL\"}
        ],
        \"ports\": [{\"containerPort\": 7080}],
        \"predictRoute\": \"/generate\",
        \"healthRoute\": \"/ping\"
      }
    }
  }")

echo "$UPLOAD_RESPONSE" | python3 -c "
import sys, json
d = json.load(sys.stdin)
op = d.get('name', '')
print(f'Operation: {op}')
" 2>&1

OPERATION_NAME=$(echo "$UPLOAD_RESPONSE" | python3 -c "import sys,json; print(json.load(sys.stdin).get('name',''))")

echo "Waiting for model upload to complete..."
while true; do
  STATUS=$(curl -s \
    "https://${REGION}-aiplatform.googleapis.com/v1/${OPERATION_NAME}" \
    -H "Authorization: Bearer $(gcloud auth print-access-token)" \
    -H "x-goog-user-project: ${PROJECT_ID}")
  DONE=$(echo "$STATUS" | python3 -c "import sys,json; print(json.load(sys.stdin).get('done', False))")
  if [ "$DONE" = "True" ]; then
    MODEL_RESOURCE=$(echo "$STATUS" | python3 -c "import sys,json; print(json.load(sys.stdin).get('response',{}).get('model',''))")
    MODEL_ID=$(echo "$MODEL_RESOURCE" | grep -oE '[0-9]+$')
    echo "  Model uploaded: ${MODEL_RESOURCE}"
    break
  fi
  sleep 15
  echo "  Still uploading..."
done

echo ""
echo "=== Step 2: Create endpoint ==="

ENDPOINT_RESPONSE=$(curl -s -X POST \
  "https://${REGION}-aiplatform.googleapis.com/v1/projects/${PROJECT_ID}/locations/${REGION}/endpoints" \
  -H "Authorization: Bearer $(gcloud auth print-access-token)" \
  -H "Content-Type: application/json" \
  -H "x-goog-user-project: ${PROJECT_ID}" \
  -d "{
    \"displayName\": \"${ENDPOINT_NAME}\",
    \"labels\": {
      \"model-type\": \"open-source\",
      \"model-family\": \"llama\",
      \"publisher\": \"meta\"
    }
  }")

EP_OP_NAME=$(echo "$ENDPOINT_RESPONSE" | python3 -c "import sys,json; print(json.load(sys.stdin).get('name',''))")

echo "Waiting for endpoint creation..."
while true; do
  STATUS=$(curl -s \
    "https://${REGION}-aiplatform.googleapis.com/v1/${EP_OP_NAME}" \
    -H "Authorization: Bearer $(gcloud auth print-access-token)" \
    -H "x-goog-user-project: ${PROJECT_ID}")
  DONE=$(echo "$STATUS" | python3 -c "import sys,json; print(json.load(sys.stdin).get('done', False))")
  if [ "$DONE" = "True" ]; then
    ENDPOINT_RESOURCE=$(echo "$STATUS" | python3 -c "import sys,json; print(json.load(sys.stdin).get('response',{}).get('name',''))")
    ENDPOINT_ID=$(echo "$ENDPOINT_RESOURCE" | grep -oE '[0-9]+$')
    echo "  Endpoint created: ${ENDPOINT_RESOURCE}"
    break
  fi
  sleep 10
  echo "  Still creating..."
done

echo ""
echo "=== DONE ==="
echo ""
echo "Save these IDs — they're needed for start.sh and stop.sh:"
echo "  MODEL_ID=${MODEL_ID}"
echo "  ENDPOINT_ID=${ENDPOINT_ID}"
echo ""
echo "Update start.sh and stop.sh with these IDs, then run:"
echo "  ./start.sh   # Deploy model to endpoint (~10 min, ~\$1.50/hr)"
echo "  ./stop.sh    # Undeploy model (stop charges)"
