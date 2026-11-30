#!/bin/bash
# Fetches Discovery Engine Data Store details for all data stores
# GCP equivalent of AWS Bedrock Knowledge Base
#
# Usage: ./fetch_knowledge_bases.sh [--json]
#   --json  Output raw JSON instead of formatted markdown

set -e

PROJECT_ID="gcp-gcpmanupmplaygr-nprd-56436"
PROJECT_NUMBER="938599591022"
LOCATION="global"
COLLECTION="default_collection"

CHAT_DS_ID="gcp-ops-agent-kb"
SEARCH_DS_ID="gcp-ops-kb"

ACCESS_TOKEN=$(gcloud auth print-access-token)

BASE_URL="https://discoveryengine.googleapis.com/v1/projects/${PROJECT_ID}/locations/${LOCATION}/collections/${COLLECTION}"

# --- 1. Fetch data stores ---
CHAT_DS=$(curl -s "${BASE_URL}/dataStores/${CHAT_DS_ID}" \
  -H "Authorization: Bearer ${ACCESS_TOKEN}" \
  -H "x-goog-user-project: ${PROJECT_ID}")

SEARCH_DS=$(curl -s "${BASE_URL}/dataStores/${SEARCH_DS_ID}" \
  -H "Authorization: Bearer ${ACCESS_TOKEN}" \
  -H "x-goog-user-project: ${PROJECT_ID}")

# --- 2. Fetch documents ---
CHAT_DOCS=$(curl -s "${BASE_URL}/dataStores/${CHAT_DS_ID}/branches/default_branch/documents" \
  -H "Authorization: Bearer ${ACCESS_TOKEN}" \
  -H "x-goog-user-project: ${PROJECT_ID}")

SEARCH_DOCS=$(curl -s "${BASE_URL}/dataStores/${SEARCH_DS_ID}/branches/default_branch/documents" \
  -H "Authorization: Bearer ${ACCESS_TOKEN}" \
  -H "x-goog-user-project: ${PROJECT_ID}")

# --- 3. Fetch connected engines ---
ENGINES=$(curl -s "${BASE_URL}/engines" \
  -H "Authorization: Bearer ${ACCESS_TOKEN}" \
  -H "x-goog-user-project: ${PROJECT_ID}")

if [ "$1" = "--json" ]; then
  echo "{"
  echo "  \"chat_data_store\": ${CHAT_DS},"
  echo "  \"search_data_store\": ${SEARCH_DS},"
  echo "  \"chat_documents\": ${CHAT_DOCS},"
  echo "  \"search_documents\": ${SEARCH_DOCS},"
  echo "  \"engines\": ${ENGINES}"
  echo "}"
  exit 0
fi

# --- Format as Markdown ---
export CHAT_DS SEARCH_DS CHAT_DOCS SEARCH_DOCS ENGINES PROJECT_ID PROJECT_NUMBER LOCATION

python3 <<'PYEOF'
import json, os

PROJECT_ID = os.environ["PROJECT_ID"]
PROJECT_NUMBER = os.environ["PROJECT_NUMBER"]
LOCATION = os.environ["LOCATION"]

def print_data_store(ds, docs_json, label):
    display = ds.get("displayName", "")
    name = ds.get("name", "")
    ds_id = name.split("/dataStores/")[-1] if "/dataStores/" in name else ""
    created = ds.get("createTime", "")
    solution = ds.get("solutionTypes", [""])[0] if ds.get("solutionTypes") else ""
    vertical = ds.get("industryVertical", "")
    content_config = ds.get("contentConfig", "")
    billing = ds.get("billingEstimation", {})

    docs = json.loads(docs_json) if isinstance(docs_json, str) else docs_json
    doc_list = docs.get("documents", [])

    print(f"## {label}: {display}")
    print()
    print("| Field | Value |")
    print("|-------|-------|")
    print(f"| **Display Name** | {display} |")
    print(f"| **Data Store ID** | `{ds_id}` |")
    print(f"| **Resource Name** | `{name}` |")
    print(f"| **Location** | `{LOCATION}` |")
    print(f"| **Project** | `{PROJECT_ID}` ({PROJECT_NUMBER}) |")
    print(f"| **Solution Type** | `{solution}` |")
    print(f"| **Industry Vertical** | `{vertical}` |")
    print(f"| **Content Config** | `{content_config}` |")
    print(f"| **Created** | `{created[:19]}Z` |")
    print(f"| **Document Count** | {len(doc_list)} |")

    if billing:
        struct_size = billing.get("structuredDataSize", "0")
        unstruct_size = billing.get("unstructuredDataSize", "0")
        unstruct_update = billing.get("unstructuredDataUpdateTime", "")
        print(f"| **Structured Data Size** | {struct_size} bytes |")
        print(f"| **Unstructured Data Size** | {unstruct_size} bytes |")
        if unstruct_update:
            print(f"| **Last Data Update** | `{unstruct_update[:19]}Z` |")

    if doc_list:
        print()
        print("### Documents")
        print()
        print("| Document ID | Source URI |")
        print("|-------------|-----------|")
        for doc in doc_list:
            doc_id = doc.get("id", "")
            uri = doc.get("content", {}).get("uri", "")
            mime = doc.get("content", {}).get("mimeType", "")
            print(f"| {doc_id} | `{uri}` ({mime}) |")

    print()

chat_ds = json.loads(os.environ["CHAT_DS"])
search_ds = json.loads(os.environ["SEARCH_DS"])
chat_docs = json.loads(os.environ["CHAT_DOCS"])
search_docs = json.loads(os.environ["SEARCH_DOCS"])
engines = json.loads(os.environ["ENGINES"])

print("# GCP Knowledge Base Assets — Detail View")
print()

print_data_store(chat_ds, chat_docs, "Chat Data Store (Agent KB)")
print_data_store(search_ds, search_docs, "Search Data Store")

BASE = f"https://discoveryengine.googleapis.com/v1/projects/{PROJECT_ID}/locations/{LOCATION}/collections/default_collection"

# Print connected engines with derived API URLs
print("## Connected Engines & Derived API URLs")
print()
print("| Engine | Solution Type | Data Store | API URL (derived) | Extra |")
print("|--------|--------------|------------|-------------------|-------|")
for eng in engines.get("engines", []):
    eng_name = eng.get("displayName", "")
    eng_solution = eng.get("solutionType", "")
    eng_ds = ", ".join(eng.get("dataStoreIds", []))
    eng_id = eng.get("name", "").split("/engines/")[-1] if "/engines/" in eng.get("name","") else ""
    api_url = f"`{BASE}/engines/{eng_id}/servingConfigs/default_search:search`"
    extra = ""
    if eng.get("chatEngineMetadata"):
        extra = f"Dialogflow: `{eng['chatEngineMetadata'].get('dialogflowAgent','')}`"
        api_url = f"`{BASE}/engines/{eng_id}/servingConfigs/default_search:answer`"
    elif eng.get("searchEngineConfig"):
        extra = f"Tier: {eng['searchEngineConfig'].get('searchTier','')}"
    print(f"| {eng_name} | `{eng_solution}` | `{eng_ds}` | {api_url} | {extra} |")
print()
PYEOF
