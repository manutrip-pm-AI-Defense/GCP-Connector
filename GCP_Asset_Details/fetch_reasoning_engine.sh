#!/bin/bash
# Fetches Vertex AI Reasoning Engine (Agent Engine) details
# GCP MVP agent type per PRD — maps to AI Agents asset category
#
# Usage: ./fetch_reasoning_engine.sh [--json]
#   --json  Output raw JSON instead of formatted markdown

set -e

PROJECT_ID="gcp-gcpmanupmplaygr-nprd-56436"
PROJECT_NUMBER="938599591022"
REASONING_ENGINE_ID="6632447103035506688"
LOCATION="us-central1"

ACCESS_TOKEN=$(gcloud auth print-access-token)

TMPDIR_SCRIPT=$(mktemp -d)
trap "rm -rf $TMPDIR_SCRIPT" EXIT

# --- Fetch Reasoning Engine Details ---
curl -s \
  "https://${LOCATION}-aiplatform.googleapis.com/v1/projects/${PROJECT_NUMBER}/locations/${LOCATION}/reasoningEngines/${REASONING_ENGINE_ID}" \
  -H "Authorization: Bearer ${ACCESS_TOKEN}" \
  > "$TMPDIR_SCRIPT/engine.json"

if [ "$1" = "--json" ]; then
  python3 -m json.tool "$TMPDIR_SCRIPT/engine.json"
  exit 0
fi

# --- List All Reasoning Engines ---
curl -s \
  "https://${LOCATION}-aiplatform.googleapis.com/v1/projects/${PROJECT_NUMBER}/locations/${LOCATION}/reasoningEngines" \
  -H "Authorization: Bearer ${ACCESS_TOKEN}" \
  > "$TMPDIR_SCRIPT/list.json"

# --- Format as Markdown ---
python3 - "$TMPDIR_SCRIPT/engine.json" "$TMPDIR_SCRIPT/list.json" "$PROJECT_NUMBER" "$PROJECT_ID" "$LOCATION" <<'PYEOF'
import json, sys

engine_file, list_file, project_number, project_id, location = sys.argv[1:6]

with open(engine_file) as f:
    engine = json.load(f)
with open(list_file) as f:
    list_data = json.load(f)

name = engine.get("name", "")
display_name = engine.get("displayName", "")
description = engine.get("description", "")
create_time = engine.get("createTime", "")
update_time = engine.get("updateTime", "")

spec = engine.get("spec", {})
agent_framework = spec.get("agentFramework", "")
effective_identity = spec.get("effectiveIdentity", "")
python_version = spec.get("packageSpec", {}).get("pythonVersion", "")
class_methods = [m.get("name", "") for m in spec.get("classMethods", [])]

engine_id = name.split("/")[-1] if name else ""

print(f"# {display_name}")
print(f"**Vertex AI Reasoning Engine** | **GCP** | **{location}**")
print()

print("## Metadata")
print()
print("| Field | Value |")
print("|-------|-------|")
print(f"| **Project Number** | `{project_number}` |")
print(f"| **Project ID** | `{project_id}` |")
print()

print("## Asset Details")
print()
print("| Field | Value |")
print("|-------|-------|")
print(f"| **Description** | {description} |")
print(f"| **Reasoning Engine ID** | `{engine_id}` |")
print(f"| **Reasoning Engine Resource Name** | `{name}` |")
print(f"| **Agent framework** | `{agent_framework}` |")
print(f"| **Service account** | `{effective_identity}` |")
print()

print("## Configuration")
print()
print("| Field | Value |")
print("|-------|-------|")
print(f"| **Creation time** | `{create_time}` |")
print(f"| **Last updated** | `{update_time}` |")
print(f"| **Python version** | `{python_version}` |")
print(f"| **Supported methods** | `{', '.join(class_methods)}` |")
print()

engines = list_data.get("reasoningEngines", [])
print(f"## All Reasoning Engines in {location}")
print()
print("| Display Name | Resource Name | Framework | Created |")
print("|-------------|---------------|-----------|---------|")
for e in engines:
    e_name = e.get("name", "")
    e_display = e.get("displayName", "")
    e_framework = e.get("spec", {}).get("agentFramework", "")
    e_created = e.get("createTime", "")[:10]
    print(f"| {e_display} | `{e_name}` | `{e_framework}` | {e_created} |")
PYEOF
