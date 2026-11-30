# gcp-ops-reasoning-engine

Vertex AI Reasoning Engine agent — the PRD MVP agent type for AI Defense GCP connector.

## Deployed Resource

- **Resource name:** `projects/938599591022/locations/us-central1/reasoningEngines/6632447103035506688`
- **Display name:** `gcp-ops-assistant`
- **Framework:** LangChain
- **Location:** us-central1
- **Staging bucket:** `gs://gcp-gcpmanupmplaygr-nprd-56436-agent-engine`

## Tools

- `get_gcp_service_status` — Check GCP service enabled/disabled status
- `get_ops_recommendation` — Get operational recommendations by issue type

## Deploy

```bash
# Activate venv
source ../../agent-engine-venv/bin/activate

# Deploy (creates a new reasoning engine)
python deploy_agent.py
```

## Fetch API details

```bash
../GCP_Asset_Details/fetch_reasoning_engine.sh         # Formatted markdown
../GCP_Asset_Details/fetch_reasoning_engine.sh --json   # Raw JSON
```
