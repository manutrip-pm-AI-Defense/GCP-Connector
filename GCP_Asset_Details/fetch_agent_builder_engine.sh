#!/bin/bash
# Fetches Vertex AI Agent Builder Chat Engine details
# GCP equivalent of AWS AgentCore Runtime
#
# Usage: ./fetch_agent_builder_engine.sh [--json]
#   --json  Output raw JSON instead of formatted markdown

set -e

PROJECT_ID="gcp-gcpmanupmplaygr-nprd-56436"
PROJECT_NUMBER="938599591022"
ENGINE_ID="gcp-ops-agent"
LOCATION="global"

ACCESS_TOKEN=$(gcloud auth print-access-token)

# --- Fetch Engine Details ---
ENGINE_RESPONSE=$(curl -s \
  "https://discoveryengine.googleapis.com/v1/projects/${PROJECT_ID}/locations/${LOCATION}/collections/default_collection/engines/${ENGINE_ID}" \
  -H "Authorization: Bearer ${ACCESS_TOKEN}" \
  -H "x-goog-user-project: ${PROJECT_ID}")

# --- Fetch Linked Data Store Details ---
DATA_STORE_ID=$(echo "$ENGINE_RESPONSE" | python3 -c "import sys,json; print(json.load(sys.stdin).get('dataStoreIds',[''])[0])")

DATA_STORE_RESPONSE=$(curl -s \
  "https://discoveryengine.googleapis.com/v1/projects/${PROJECT_ID}/locations/${LOCATION}/collections/default_collection/dataStores/${DATA_STORE_ID}" \
  -H "Authorization: Bearer ${ACCESS_TOKEN}" \
  -H "x-goog-user-project: ${PROJECT_ID}")

# --- Fetch Linked Dialogflow CX Agent ID ---
DIALOGFLOW_AGENT_PATH=$(echo "$ENGINE_RESPONSE" | python3 -c "import sys,json; print(json.load(sys.stdin).get('chatEngineMetadata',{}).get('dialogflowAgent',''))")

if [ "$1" = "--json" ]; then
  echo "{"
  echo "  \"engine\": ${ENGINE_RESPONSE},"
  echo "  \"dataStore\": ${DATA_STORE_RESPONSE}"
  echo "}"
  exit 0
fi

# --- Format as Markdown (mirroring AI Defense detail view) ---
python3 <<PYEOF
import json

engine = json.loads('''${ENGINE_RESPONSE}''')
data_store = json.loads('''${DATA_STORE_RESPONSE}''')

engine_name = engine.get("name", "")
display_name = engine.get("displayName", "")
solution_type = engine.get("solutionType", "")
data_store_ids = engine.get("dataStoreIds", [])
dialogflow_agent = engine.get("chatEngineMetadata", {}).get("dialogflowAgent", "")
session_policy = engine.get("sessionConfig", {}).get("sessionManagementPolicy", "")
observability = engine.get("observabilityConfig", {}).get("observabilityEnabled", False)
marketplace_visibility = engine.get("marketplaceAgentVisibility", "")

ds_name = data_store.get("name", "")
ds_display_name = data_store.get("displayName", "")
ds_create_time = data_store.get("createTime", "")
ds_content_config = data_store.get("contentConfig", "")
ds_industry = data_store.get("industryVertical", "")
ds_solution_types = data_store.get("solutionTypes", [])

print(f"# {display_name}")
print(f"**Agent Builder Chat Engine** | **GCP : Discovery Engine** | **global**")
print()

print("## Metadata")
print()
print(f"| Field | Value |")
print(f"|-------|-------|")
print(f"| **Engine Resource Name** | \`{engine_name}\` |")
print(f"| **Engine ID** | \`${ENGINE_ID}\` |")
print(f"| **Project ID** | \`${PROJECT_ID}\` |")
print(f"| **Project Number** | \`${PROJECT_NUMBER}\` |")
print(f"| **Location** | \`${LOCATION}\` |")
print(f"| **Data Store Created** | \`{ds_create_time}\` |")
print()

print("## Asset Details")
print()
print(f"| Field | Value |")
print(f"|-------|-------|")
print(f"| **Display Name** | {display_name} |")
print(f"| **Solution Type** | \`{solution_type}\` |")
print(f"| **Session Management** | \`{session_policy}\` |")
print(f"| **Observability Enabled** | {observability} |")
print(f"| **Marketplace Visibility** | \`{marketplace_visibility}\` |")
print(f"| **Linked Dialogflow CX Agent** | \`{dialogflow_agent}\` |")
print()

print("## Data Store (Knowledge Connector)")
print()
print(f"| Field | Value |")
print(f"|-------|-------|")
print(f"| **Data Store Name** | \`{ds_name}\` |")
print(f"| **Data Store ID** | \`{data_store_ids[0] if data_store_ids else 'N/A'}\` |")
print(f"| **Display Name** | {ds_display_name} |")
print(f"| **Content Config** | \`{ds_content_config}\` |")
print(f"| **Industry Vertical** | \`{ds_industry}\` |")
print(f"| **Solution Types** | \`{', '.join(ds_solution_types)}\` |")
PYEOF
