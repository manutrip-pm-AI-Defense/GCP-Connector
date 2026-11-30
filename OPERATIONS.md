# Operations Quick Reference

Day-to-day commands for managing the GCP demo environment.

## GCP Ops Assistant (AI Agent)

### Run locally (via Cloud Run proxy)

```bash
gcloud run services proxy gcp-ops-assistant --region us-west1 --port 8080
# Open http://localhost:8080
```

### Run MCP server (for Claude Desktop / Claude Code)

```bash
cd Agents/gcp-ops-assistant
source venv/bin/activate
python mcp_server.py
```

### Redeploy after code changes

```bash
cd Agents/gcp-ops-assistant
gcloud run deploy gcp-ops-assistant \
  --source . \
  --region us-west1 \
  --project gcp-gcpmanupmplaygr-nprd-56436 \
  --memory 1Gi \
  --min-instances 0 \
  --max-instances 1 \
  --set-env-vars="GOOGLE_GENAI_USE_VERTEXAI=TRUE,GOOGLE_CLOUD_PROJECT=gcp-gcpmanupmplaygr-nprd-56436,GOOGLE_CLOUD_LOCATION=us-central1"
```

### Add new documents to the knowledge base

1. Add entries to `Agents/gcp-ops-assistant/knowledge/gcp-docs.json`
2. Run the seed script:
   ```bash
   cd Agents/gcp-ops-assistant
   source venv/bin/activate
   python seed_kb.py
   ```
3. Wait ~2 minutes for Vertex AI Search to re-index

## Vertex AI Endpoint (ML Model)

### Start (before a demo) — ~5 min, ~$0.067/hr while running

```bash
cd endpoint
./start.sh
```

### Stop (after a demo) — saves ~$49/month

```bash
cd endpoint
./stop.sh
```

### Test the endpoint

```bash
curl -X POST \
  "https://us-central1-aiplatform.googleapis.com/v1/projects/gcp-gcpmanupmplaygr-nprd-56436/locations/us-central1/endpoints/5907724904307884032:predict" \
  -H "Authorization: Bearer $(gcloud auth print-access-token)" \
  -H "Content-Type: application/json" \
  -H "x-goog-user-project: gcp-gcpmanupmplaygr-nprd-56436" \
  -d '{"instances": [{"text": "Service is running great"}, {"text": "Error 500 crash"}]}'
```

## Vertex AI Endpoint — Llama 3.1 8B (Open-Source LLM)

### Start (before a demo) — ~10 min, ~$1.50/hr while running

```bash
cd endpoint/llama
./start.sh
```

### Stop (after a demo) — saves ~$1,080/month

```bash
cd endpoint/llama
./stop.sh
```

### Test the endpoint

```bash
curl -X POST \
  "https://us-central1-aiplatform.googleapis.com/v1/projects/gcp-gcpmanupmplaygr-nprd-56436/locations/us-central1/endpoints/1274083837697064960:predict" \
  -H "Authorization: Bearer $(gcloud auth print-access-token)" \
  -H "Content-Type: application/json" \
  -H "x-goog-user-project: gcp-gcpmanupmplaygr-nprd-56436" \
  -d '{"instances": [{"@requestFormat": "chatCompletions", "messages": [{"role": "user", "content": "Hello!"}], "max_tokens": 50}]}'
```

### Check deployment status

```bash
gcloud ai endpoints describe 1274083837697064960 --region=us-central1 --format='value(deployedModels[0].id)'
```

## Coffee Barista Agent

### Access

```bash
# Direct URL (public access)
open https://coffee-barista-938599591022.us-west1.run.app
```

### Add menu items

```bash
cd Agents/coffee-barista
source venv/bin/activate
# Edit menu.json, then:
python seed.py
```

## Cost Management

| Resource | Cost when idle | Cost when active |
|----------|---------------|-----------------|
| Cloud Run (both agents) | $0 (scales to zero) | ~$0 at demo scale |
| Vertex AI Search | $0 (10 docs) | $2.50/1K queries |
| Vertex AI Endpoint (sklearn) | $0 (model undeployed) | ~$0.067/hr ($49/mo) |
| Vertex AI Endpoint (Llama 3.1) | $0 (model undeployed) | ~$1.50/hr ($1,080/mo) |
| GCS buckets | ~$0 (< 1MB) | ~$0 |
| Gemini 2.5 Flash API | $0 idle | ~$0.15/1M tokens |
| **Total when idle** | **~$0/month** | |
| **Total during demo (sklearn only)** | | **< $1 per session** |
| **Total during demo (Llama GPU)** | | **~$1.50/hr** |

### Emergency cost stop

```bash
# Stop the Llama endpoint first (biggest cost — ~$1.50/hr)
cd endpoint/llama && ./stop.sh

# Stop the sklearn endpoint (~$0.067/hr)
cd endpoint && ./stop.sh

# Delete everything if needed
gcloud run services delete gcp-ops-assistant --region us-west1 --quiet
gcloud ai endpoints delete 5907724904307884032 --region us-central1 --quiet
gcloud ai endpoints delete 1274083837697064960 --region us-central1 --quiet
gcloud ai models delete 1532535040922091520 --region us-central1 --quiet
gcloud ai models delete 7311357050280214528 --region us-central1 --quiet
```

## Troubleshooting

### "No API key" error on Cloud Run
The agent needs Vertex AI, not the Gemini API. Ensure these env vars are set:
```bash
gcloud run services update gcp-ops-assistant --region us-west1 \
  --set-env-vars="GOOGLE_GENAI_USE_VERTEXAI=TRUE,GOOGLE_CLOUD_PROJECT=gcp-gcpmanupmplaygr-nprd-56436,GOOGLE_CLOUD_LOCATION=us-central1"
```

### "Publisher model not found" error
The model isn't available in the specified region. Only `gemini-2.5-flash` works in this project via Vertex AI. The model is set in `Agents/gcp-ops-assistant/agent.py`.

### 403 Forbidden on Cloud Run URL
Cisco's security guardrail blocks unauthenticated access. Use the proxy:
```bash
gcloud run services proxy gcp-ops-assistant --region us-west1 --port 8080
```

### Cloud Run guardrail email
The "Cloud Security Guardrail activated" email means the service allows ingress but lacks the `intended_public` label. This is expected — the service requires authentication, which is the correct behavior for Cisco.

## Project Structure

```
GCP/
├── CLAUDE.md                          # Claude Code instructions
├── Google_Account_details.md          # Full project reference
├── OPERATIONS.md                      # This file
├── Agents/
│   ├── README.md                      # Agents index
│   ├── coffee-barista/                # Coffee shop AI agent
│   │   ├── agent.py                   # ADK agent + Firestore vector search
│   │   ├── app.py                     # Streamlit UI
│   │   └── ...
│   └── gcp-ops-assistant/             # GCP ops AI agent
│       ├── agent.py                   # ADK agent + 5 tools (Vertex AI Search, gcloud)
│       ├── app.py                     # Streamlit UI
│       ├── mcp_server.py              # MCP server (MCPServer v2)
│       ├── knowledge/gcp-docs.json    # KB source documents
│       ├── seed_kb.py                 # Seeds Vertex AI Search data store
│       └── Dockerfile                 # Cloud Run container
└── endpoint/
    ├── train_and_export.py            # Trains sklearn sentiment model
    ├── serve.py                       # Flask prediction server
    ├── Dockerfile                     # Vertex AI container
    ├── deploy.sh                      # Full deploy script (sklearn)
    ├── start.sh                       # Redeploy sklearn model to endpoint
    ├── stop.sh                        # Undeploy sklearn model (stop charges)
    └── llama/
        ├── deploy.sh                  # One-time: upload Llama model + create endpoint
        ├── start.sh                   # Deploy Llama to GPU (~10 min, ~$1.50/hr)
        └── stop.sh                    # Undeploy Llama (stop GPU charges)
```
