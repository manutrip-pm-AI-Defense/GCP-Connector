# GCP Ops Assistant

AI-powered GCP operations assistant with three core components:
1. **Tools** — GCP infrastructure inspection via function-calling
2. **MCP Server** — Exposes tools via Model Context Protocol
3. **Knowledge Base** — Vertex AI Search (Agent Builder) — discoverable by AI Defense

## Architecture

```
User ──▶ Streamlit UI ──▶ Google ADK Agent (Gemini 3.5 Flash)
              │                    │
              │                    ├─▶ Tool: search_knowledge_base (Vertex AI Search)
              │                    ├─▶ Tool: list_cloud_run_services (gcloud CLI)
              │                    ├─▶ Tool: check_recent_errors (Cloud Logging)
              │                    ├─▶ Tool: list_storage_buckets (gcloud CLI)
              │                    └─▶ Tool: list_enabled_apis (gcloud CLI)
              │
              └──▶ MCP Server (mcp_server.py) ──▶ Same tools via MCP protocol
```

## AWS Bedrock KB vs GCP Vertex AI Search (side-by-side)

| Component | AWS (your existing setup) | GCP (this agent) |
|-----------|--------------------------|-------------------|
| **Managed RAG service** | Amazon Bedrock Knowledge Base | Vertex AI Search (Agent Builder) |
| **Vector store** | OpenSearch Serverless | Managed by Agent Builder |
| **Embedding model** | Titan embed-text-v2:0 | Google text-embedding-005 |
| **Document source** | S3 | Cloud Storage |
| **AI Defense discovery** | AWS connector → KB ARN | GCP connector → Data Store ID |

## Setup

### 1. Enable the Discovery Engine API

```bash
gcloud services enable discoveryengine.googleapis.com \
  --project=gcp-gcpmanupmplaygr-nprd-56436
```

### 2. Create a Vertex AI Search data store

```bash
# Create the data store (unstructured, with extractive answers)
gcloud alpha discovery-engine data-stores create gcp-ops-kb \
  --project=gcp-gcpmanupmplaygr-nprd-56436 \
  --location=global \
  --display-name="GCP Ops Knowledge Base" \
  --industry-vertical=GENERIC \
  --content-config=CONTENT_REQUIRED
```

**Or via the Console:**
1. Go to **Agent Builder** > **Data Stores** > **Create Data Store**
2. Select **Cloud Storage** as the source
3. Name it `gcp-ops-kb`
4. Choose **Unstructured documents**

### 3. Create a Search App (Engine)

```bash
gcloud alpha discovery-engine engines create gcp-ops-search \
  --project=gcp-gcpmanupmplaygr-nprd-56436 \
  --location=global \
  --display-name="GCP Ops Search" \
  --industry-vertical=GENERIC \
  --data-store-ids=gcp-ops-kb \
  --solution-type=SOLUTION_TYPE_SEARCH
```

### 4. Install dependencies and seed the knowledge base

```bash
python -m venv venv
source venv/bin/activate
pip install -r requirements.txt

# Uploads docs to GCS and triggers import into the data store
python seed_kb.py
```

### 5. Run locally

```bash
# Streamlit app
streamlit run app.py

# MCP server (for Claude Desktop / Claude Code)
python mcp_server.py
```

### 6. Connect MCP to Claude Desktop

Add to `~/.claude/claude_desktop_config.json`:

```json
{
  "mcpServers": {
    "gcp-ops": {
      "command": "python",
      "args": ["/path/to/gcp-ops-assistant/mcp_server.py"]
    }
  }
}
```

### 7. Deploy to Cloud Run

```bash
gcloud run deploy gcp-ops-assistant \
  --source . \
  --region us-west1 \
  --project gcp-gcpmanupmplaygr-nprd-56436 \
  --allow-unauthenticated
```

## Components Detail

### Knowledge Base (Vertex AI Search)
- **Service:** Vertex AI Agent Builder Data Store
- **Data Store ID:** `gcp-ops-kb`
- 10 GCP best-practice articles ingested from Cloud Storage
- Automatic chunking, embedding, and indexing by Agent Builder
- Searched via Discovery Engine API with extractive answers
- **Discoverable by AI Defense** as a managed AI asset (unlike raw Firestore)

### Tools (Google ADK Function-Calling)
| Tool | Description |
|------|-------------|
| `search_knowledge_base` | Search Vertex AI Search data store |
| `list_cloud_run_services` | List deployed Cloud Run services |
| `check_recent_errors` | Query Cloud Logging for errors |
| `list_storage_buckets` | List Cloud Storage buckets |
| `list_enabled_apis` | List enabled GCP APIs |

### MCP Server
- Built with `mcp[cli]` Python SDK
- Wraps all 5 tools as MCP tools
- Exposes project info as an MCP resource
- Runnable standalone or as a subprocess for MCP clients

## AI Defense Integration

Once deployed, Cisco AI Defense discovers these AI assets via the GCP connector:

| Asset Type | Resource | How AI Defense Sees It |
|-----------|----------|----------------------|
| **Knowledge Base** | Vertex AI Search Data Store `gcp-ops-kb` | Discovered as an AI knowledge base (like Bedrock KB on AWS) |
| **Model Usage** | Gemini 3.5 Flash via Vertex AI | Discovered as an AI model endpoint |
| **Application** | Cloud Run `gcp-ops-assistant` | Discovered as an AI application hosting the agent |
| **MCP Server** | Cloud Run (same service or separate) | Part of the application inventory |

This mirrors how your existing AWS setup surfaces `ai-defense-demo-product-kb` (Bedrock KB + OpenSearch Serverless) in the AI Inventory.
