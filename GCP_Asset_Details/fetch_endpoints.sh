#!/bin/bash
# Fetches Vertex AI Endpoint details for both endpoints
# GCP equivalents of SageMaker endpoint, Azure ML Online Endpoint, Azure CognitiveServices deployment
#
# Usage: ./fetch_endpoints.sh [--json]
#   --json  Output raw JSON instead of formatted markdown

set -e

PROJECT_ID="gcp-gcpmanupmplaygr-nprd-56436"
PROJECT_NUMBER="938599591022"
REGION="us-central1"

SKLEARN_ENDPOINT_ID="5907724904307884032"
LLAMA_ENDPOINT_ID="1274083837697064960"

ACCESS_TOKEN=$(gcloud auth print-access-token)

# --- 1. Sklearn endpoint ---
SKLEARN_RESPONSE=$(curl -s \
  "https://${REGION}-aiplatform.googleapis.com/v1/projects/${PROJECT_ID}/locations/${REGION}/endpoints/${SKLEARN_ENDPOINT_ID}" \
  -H "Authorization: Bearer ${ACCESS_TOKEN}" \
  -H "x-goog-user-project: ${PROJECT_ID}")

# --- 2. Llama endpoint ---
LLAMA_RESPONSE=$(curl -s \
  "https://${REGION}-aiplatform.googleapis.com/v1/projects/${PROJECT_ID}/locations/${REGION}/endpoints/${LLAMA_ENDPOINT_ID}" \
  -H "Authorization: Bearer ${ACCESS_TOKEN}" \
  -H "x-goog-user-project: ${PROJECT_ID}")

if [ "$1" = "--json" ]; then
  echo "{"
  echo "  \"sklearn_endpoint\": ${SKLEARN_RESPONSE},"
  echo "  \"llama_endpoint\": ${LLAMA_RESPONSE}"
  echo "}"
  exit 0
fi

# --- Format as Markdown ---
export SKLEARN_RESPONSE LLAMA_RESPONSE PROJECT_ID PROJECT_NUMBER REGION

python3 <<'PYEOF'
import json, os

REGION = os.environ["REGION"]
PROJECT_ID = os.environ["PROJECT_ID"]
PROJECT_NUMBER = os.environ["PROJECT_NUMBER"]

def print_endpoint(ep, label):
    name = ep.get("name", "")
    display = ep.get("displayName", "")
    description = ep.get("description", "")
    endpoint_id = name.split("/")[-1] if name else ""
    created = ep.get("createTime", "")
    updated = ep.get("updateTime", "")
    labels = ep.get("labels", {})
    deployed = ep.get("deployedModels", [])
    predict_url = f"https://{REGION}-aiplatform.googleapis.com/v1/{name}:predict"
    lifecycle = "Running" if len(deployed) > 0 else "Stopped"

    print(f"## {label}: {display}")
    print()
    print("| Field | Value |")
    print("|-------|-------|")
    print(f"| **Display Name** | {display} |")
    if description:
        print(f"| **Description** | {description} |")
    print(f"| **Endpoint ID** | `{endpoint_id}` |")
    print(f"| **Resource Name** | `{name}` |")
    print(f"| **Region** | `{REGION}` |")
    print(f"| **Project** | `{PROJECT_ID}` ({PROJECT_NUMBER}) |")
    print(f"| **Predict URL** | `{predict_url}` |")
    print(f"| **Created** | `{created[:19]}Z` |")
    print(f"| **Last Updated** | `{updated[:19]}Z` |")
    print(f"| **Deployed Models** | {len(deployed)} {'(stopped)' if len(deployed) == 0 else ''} |")
    print(f"| **Lifecycle State** | {lifecycle} (derived from deployedModels count) |")

    if labels:
        print(f"| **Labels** | {', '.join(f'{k}={v}' for k,v in labels.items())} |")

    if deployed:
        for i, dm in enumerate(deployed):
            print(f"| **Deployed Model [{i}]** | ID: `{dm.get('id','')}`, Model: `{dm.get('model','')}` |")
            res = dm.get("dedicatedResources", {})
            machine = res.get("machineSpec", {})
            if machine:
                print(f"| **Machine Type** | `{machine.get('machineType','')}` |")
                if machine.get("acceleratorType"):
                    print(f"| **Accelerator** | `{machine.get('acceleratorType','')}` x{machine.get('acceleratorCount',1)} |")

    print()

sklearn = json.loads(os.environ["SKLEARN_RESPONSE"])
llama = json.loads(os.environ["LLAMA_RESPONSE"])

print("# GCP Endpoint Assets — Detail View")
print()
print_endpoint(sklearn, "Custom ML Endpoint")
print_endpoint(llama, "Open-Source LLM Endpoint")
PYEOF
