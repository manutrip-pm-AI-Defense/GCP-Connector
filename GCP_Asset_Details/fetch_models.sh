#!/bin/bash
# Fetches Vertex AI Model details for all 3 model types
# GCP equivalents of Bedrock imported model, Bedrock foundation model, Azure Foundry Referenced Model
#
# Usage: ./fetch_models.sh [--json]
#   --json  Output raw JSON instead of formatted markdown

set -e

PROJECT_ID="gcp-gcpmanupmplaygr-nprd-56436"
PROJECT_NUMBER="938599591022"
REGION="us-central1"

SKLEARN_MODEL_ID="1532535040922091520"
LLAMA_MODEL_ID="7311357050280214528"
GEMINI_MODEL="gemini-2.5-flash"

ACCESS_TOKEN=$(gcloud auth print-access-token)

# --- 1. Custom container model (sklearn) ---
SKLEARN_RESPONSE=$(curl -s \
  "https://${REGION}-aiplatform.googleapis.com/v1/projects/${PROJECT_ID}/locations/${REGION}/models/${SKLEARN_MODEL_ID}" \
  -H "Authorization: Bearer ${ACCESS_TOKEN}" \
  -H "x-goog-user-project: ${PROJECT_ID}")

# --- 2. Uploaded open-source model (Llama) ---
LLAMA_RESPONSE=$(curl -s \
  "https://${REGION}-aiplatform.googleapis.com/v1/projects/${PROJECT_ID}/locations/${REGION}/models/${LLAMA_MODEL_ID}" \
  -H "Authorization: Bearer ${ACCESS_TOKEN}" \
  -H "x-goog-user-project: ${PROJECT_ID}")

# --- 3. Publisher model (Gemini) ---
GEMINI_RESPONSE=$(curl -s \
  "https://${REGION}-aiplatform.googleapis.com/v1/publishers/google/models/${GEMINI_MODEL}" \
  -H "Authorization: Bearer ${ACCESS_TOKEN}" \
  -H "x-goog-user-project: ${PROJECT_ID}")

if [ "$1" = "--json" ]; then
  echo "{"
  echo "  \"sklearn\": ${SKLEARN_RESPONSE},"
  echo "  \"llama\": ${LLAMA_RESPONSE},"
  echo "  \"gemini\": ${GEMINI_RESPONSE}"
  echo "}"
  exit 0
fi

# --- Format as Markdown ---
export SKLEARN_RESPONSE LLAMA_RESPONSE GEMINI_RESPONSE PROJECT_ID PROJECT_NUMBER REGION
export SKLEARN_MODEL_ID LLAMA_MODEL_ID GEMINI_MODEL

python3 <<'PYEOF'
import json, os

sklearn = json.loads(os.environ["SKLEARN_RESPONSE"])
llama = json.loads(os.environ["LLAMA_RESPONSE"])
gemini = json.loads(os.environ["GEMINI_RESPONSE"])

def print_registered_model(model, label):
    name = model.get("name", "")
    display = model.get("displayName", "")
    model_id = name.split("/")[-1] if name else ""
    container = model.get("containerSpec", {})
    image = container.get("imageUri", "")
    source = model.get("modelSourceInfo", {}).get("sourceType", "")
    created = model.get("createTime", "")
    updated = model.get("updateTime", "")
    version = model.get("versionId", "")
    aliases = model.get("versionAliases", [])
    deploy_types = model.get("supportedDeploymentResourcesTypes", [])
    predict_route = container.get("predictRoute", "")
    health_route = container.get("healthRoute", "")

    env_vars = container.get("env", [])
    model_id_env = ""
    for e in env_vars:
        if e.get("name") == "MODEL_ID":
            model_id_env = e.get("value", "")

    print(f"## {label}: {display}")
    print()
    print("| Field | Value |")
    print("|-------|-------|")
    print(f"| **Display Name** | {display} |")
    print(f"| **Model ID** | `{model_id}` |")
    print(f"| **Resource Name** | `{name}` |")
    print(f"| **Source Type** | `{source}` |")
    print(f"| **Version** | `{version}` ({', '.join(aliases)}) |")
    print(f"| **Created** | `{created[:19]}Z` |")
    print(f"| **Last Updated** | `{updated[:19]}Z` |")
    print(f"| **Container Image** | `{image}` |")
    if model_id_env:
        print(f"| **Upstream Model ID** | `{model_id_env}` |")
    print(f"| **Predict Route** | `{predict_route}` |")
    print(f"| **Health Route** | `{health_route}` |")
    print(f"| **Deployment Types** | `{', '.join(deploy_types)}` |")
    print()

print("# GCP Model Assets — Detail View")
print()

print_registered_model(sklearn, "Custom Container Model")
print_registered_model(llama, "Uploaded Open-Source Model")

# Gemini publisher model
print("## Publisher Model: Gemini 2.5 Flash")
print()
print("| Field | Value |")
print("|-------|-------|")
print(f"| **Model Name** | `{gemini.get('name', '')}` |")
print(f"| **Version** | `{gemini.get('versionId', '')}` |")
print(f"| **Launch Stage** | `{gemini.get('launchStage', '')}` |")
print(f"| **Publisher** | Google |")
print(f"| **Template** | `{gemini.get('publisherModelTemplate', '')}` |")
print()
print("> Publisher model API returns limited metadata. Unlike AWS Bedrock foundation models,")
print("> Vertex AI does not expose input modalities, lifecycle status, streaming support,")
print("> or inference types via the REST API for publisher models.")
PYEOF
