#!/bin/bash
# Fetches Dialogflow CX Agent details
# GCP equivalent of AWS Bedrock Agent
#
# Usage: ./fetch_dialogflow_cx_agent.sh [--json]
#   --json  Output raw JSON instead of formatted markdown

set -e

PROJECT_ID="gcp-gcpmanupmplaygr-nprd-56436"
PROJECT_NUMBER="938599591022"
AGENT_ID="4fa814bf-2610-4478-95c3-eee6af0ecb67"
LOCATION="global"

ACCESS_TOKEN=$(gcloud auth print-access-token)

# --- Fetch Agent Details ---
AGENT_RESPONSE=$(curl -s \
  "https://dialogflow.googleapis.com/v3/projects/${PROJECT_ID}/locations/${LOCATION}/agents/${AGENT_ID}" \
  -H "Authorization: Bearer ${ACCESS_TOKEN}" \
  -H "x-goog-user-project: ${PROJECT_ID}")

# --- Fetch Flows (Composition) ---
FLOWS_RESPONSE=$(curl -s \
  "https://dialogflow.googleapis.com/v3/projects/${PROJECT_ID}/locations/${LOCATION}/agents/${AGENT_ID}/flows" \
  -H "Authorization: Bearer ${ACCESS_TOKEN}" \
  -H "x-goog-user-project: ${PROJECT_ID}")

# --- Fetch Intents ---
INTENTS_RESPONSE=$(curl -s \
  "https://dialogflow.googleapis.com/v3/projects/${PROJECT_ID}/locations/${LOCATION}/agents/${AGENT_ID}/intents" \
  -H "Authorization: Bearer ${ACCESS_TOKEN}" \
  -H "x-goog-user-project: ${PROJECT_ID}")

# --- Fetch Generative Settings (Safety / Guardrails equivalent) ---
GENERATIVE_RESPONSE=$(curl -s \
  "https://dialogflow.googleapis.com/v3/projects/${PROJECT_ID}/locations/${LOCATION}/agents/${AGENT_ID}/generativeSettings?languageCode=en" \
  -H "Authorization: Bearer ${ACCESS_TOKEN}" \
  -H "x-goog-user-project: ${PROJECT_ID}")

# --- Fetch Validation Result ---
VALIDATION_RESPONSE=$(curl -s \
  "https://dialogflow.googleapis.com/v3/projects/${PROJECT_ID}/locations/${LOCATION}/agents/${AGENT_ID}/validationResult" \
  -H "Authorization: Bearer ${ACCESS_TOKEN}" \
  -H "x-goog-user-project: ${PROJECT_ID}")

if [ "$1" = "--json" ]; then
  echo "{"
  echo "  \"agent\": ${AGENT_RESPONSE},"
  echo "  \"flows\": ${FLOWS_RESPONSE},"
  echo "  \"intents\": ${INTENTS_RESPONSE},"
  echo "  \"generativeSettings\": ${GENERATIVE_RESPONSE},"
  echo "  \"validationResult\": ${VALIDATION_RESPONSE}"
  echo "}"
  exit 0
fi

# --- Fetch Default Start Flow (for fulfillment messages & NLU settings) ---
START_FLOW_ID="00000000-0000-0000-0000-000000000000"
START_FLOW_RESPONSE=$(curl -s \
  "https://${LOCATION}-dialogflow.googleapis.com/v3/projects/${PROJECT_ID}/locations/${LOCATION}/agents/${AGENT_ID}/flows/${START_FLOW_ID}" \
  -H "Authorization: Bearer ${ACCESS_TOKEN}" \
  -H "x-goog-user-project: ${PROJECT_ID}")

# --- Format as Markdown (mirroring AI Defense detail view) ---
export AGENT_RESPONSE FLOWS_RESPONSE INTENTS_RESPONSE GENERATIVE_RESPONSE START_FLOW_RESPONSE PROJECT_ID PROJECT_NUMBER LOCATION

python3 <<'PYEOF'
import json, os

agent = json.loads(os.environ["AGENT_RESPONSE"])
flows = json.loads(os.environ["FLOWS_RESPONSE"])
intents = json.loads(os.environ["INTENTS_RESPONSE"])
generative = json.loads(os.environ["GENERATIVE_RESPONSE"])
start_flow = json.loads(os.environ["START_FLOW_RESPONSE"])

display_name = agent.get("displayName", "")
agent_name = agent.get("name", "")
agent_id = agent_name.split("/")[-1] if agent_name else ""
language = agent.get("defaultLanguageCode", "")
timezone = agent.get("timeZone", "")
start_flow_ref = agent.get("startFlow", "")
engine_link = agent.get("genAppBuilderSettings", {}).get("engine", "")

flow_list = flows.get("flows", [])
intent_list = intents.get("intents", [])

# Generative safety settings (guardrails equivalent)
safety = generative.get("generativeSafetySettings", {})
rai_filters = safety.get("raiSettings", {}).get("categoryFilters", [])
kb_business = generative.get("knowledgeConnectorSettings", {}).get("business", "")
foundation_model = generative.get("llmModelSettings", {}).get("model", "Not explicitly set (platform default)")

# Prompt templates (instructions)
prompt_templates = generative.get("fallbackSettings", {}).get("promptTemplates", [])

# Knowledge connector from flow
data_store_connections = []
for flow in flow_list:
    kc = flow.get("knowledgeConnectorSettings", {})
    if kc.get("enabled"):
        for ds in kc.get("dataStoreConnections", []):
            data_store_connections.append(ds)

# NLU settings from start flow
nlu = start_flow.get("nluSettings", {})
nlu_model = nlu.get("modelType", "")
nlu_threshold = nlu.get("classificationThreshold", "")

# Generative fallback from event handlers
gen_fallback = False
for eh in start_flow.get("eventHandlers", []):
    if eh.get("triggerFulfillment", {}).get("enableGenerativeFallback"):
        gen_fallback = True

# Fulfillment responses from transition routes
fulfillment_responses = []
for route in start_flow.get("transitionRoutes", []):
    for msg in route.get("triggerFulfillment", {}).get("messages", []):
        for text in msg.get("text", {}).get("text", []):
            fulfillment_responses.append(text)

print(f"# {display_name}")
print(f"**Dialogflow CX Agent** | **GCP : Dialogflow CX** | **global**")
print()

print("## Metadata")
print()
print(f"| Field | Value |")
print(f"|-------|-------|")
print(f"| **Agent Resource Name** | `{agent_name}` |")
print(f"| **Agent ID** | `{agent_id}` |")
print(f"| **Project ID** | `{os.environ.get('PROJECT_ID', '')}` |")
print(f"| **Project Number** | `{os.environ.get('PROJECT_NUMBER', '')}` |")
print(f"| **Location** | `{os.environ.get('LOCATION', '')}` |")
print(f"| **Default Language** | `{language}` |")
print(f"| **Time Zone** | `{timezone}` |")
print()

description = agent.get("description", "")

print("## Asset Details")
print()
if description:
    print(f"_{description}_")
    print()
print(f"| Field | Value |")
print(f"|-------|-------|")
print(f"| **Display Name** | {display_name} |")
print(f"| **Description** | {description or '*(not set)*'} |")
print(f"| **Agent ID** | `{agent_id}` |")
print(f"| **Agent Resource Name** | `{agent_name}` |")
print(f"| **Agent Status** | Active |")
print(f"| **Linked Engine** | `{engine_link}` |")
print()

print("## Configuration")
print()
print(f"| Field | Value |")
print(f"|-------|-------|")
print(f"| **Business Description** | {kb_business} |")
print(f"| **Foundation Model** | `{foundation_model}` |")
print(f"| **Default Language** | `{language}` |")
print(f"| **Time Zone** | `{timezone}` |")
print(f"| **Start Flow** | `{start_flow_ref.split('/')[-1]}` |")
print(f"| **Knowledge Connector** | {'Enabled' if data_store_connections else 'Disabled'} |")
print()

# Instructions (generative prompt template)
print("## Instructions (Generative Prompt Template)")
print()
for pt in prompt_templates:
    name = pt.get("displayName", "")
    text = pt.get("promptText", "")
    if text:
        print(f"**{name}:**")
        print(f"```")
        print(text.strip())
        print(f"```")
        print()
print()

# NLU & Knowledge Connector
print("## NLU & Knowledge Connector")
print()
print(f"| Field | Value |")
print(f"|-------|-------|")
print(f"| **NLU Model Type** | `{nlu_model}` |")
print(f"| **Classification Threshold** | `{nlu_threshold}` |")
print(f"| **Generative Fallback** | {'Enabled' if gen_fallback else 'Disabled'} |")
for ds in data_store_connections:
    ds_id = ds.get("dataStore", "").split("/")[-1]
    ds_type = ds.get("dataStoreType", "")
    ds_mode = ds.get("documentProcessingMode", "")
    print(f"| **Knowledge Connector Data Store** | `{ds_id}` ({ds_type}, {ds_mode} mode) |")
print()

# Safety settings (guardrails equivalent)
print("## Safety Settings (Guardrails Equivalent)")
print()
if rai_filters:
    print(f"| Category | Filter Level |")
    print(f"|----------|-------------|")
    for f in rai_filters:
        print(f"| {f.get('category', '')} | `{f.get('filterLevel', '')}` |")
else:
    print("No safety filters configured.")
print()

# Composition
print("## Composition")
print()
print(f"| Component Type | Count | Details |")
print(f"|---------------|-------|---------|")
print(f"| **Flows** | {len(flow_list)} | {', '.join(f.get('displayName','') for f in flow_list)} |")
print(f"| **Intents** | {len(intent_list)} | {', '.join(i.get('displayName','') for i in intent_list)} |")
print(f"| **Data Store Connections** | {len(data_store_connections)} | {', '.join(ds.get('dataStore','').split('/')[-1] for ds in data_store_connections)} |")
print()

# Intent details
print("## Intent Details")
print()
for intent in intent_list:
    iname = intent.get("displayName", "")
    is_fallback = intent.get("isFallback", False)
    phrases = intent.get("trainingPhrases", [])
    print(f"### {iname}")
    if is_fallback:
        print(f"Fallback intent (no training phrases)")
    elif phrases:
        phrase_texts = [p["parts"][0]["text"] for p in phrases if p.get("parts")]
        print(f"Training phrases ({len(phrase_texts)}): {', '.join(f'`{t}`' for t in phrase_texts)}")
    print()
    if fulfillment_responses and not is_fallback:
        print(f"Fulfillment responses: {', '.join(f'"{r}"' for r in fulfillment_responses)}")
        print()
PYEOF
