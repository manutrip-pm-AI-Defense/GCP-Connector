# GCP Connector

GCP asset discovery, AI agents, and UI prototypes for **Cisco AI Defense** — the inventory and security layer for AI assets across cloud providers.

This repo contains the GCP leg of the multi-cloud connector: discovery scripts that extract AI asset metadata from GCP APIs, a canonical data model that normalizes it alongside AWS and Azure, working agent deployments, and design prototypes for the AI Defense UI.

## Repository Structure

```
├── GCP_Asset_Details/        # Discovery scripts & parity analysis
│   ├── fetch_*.sh            # Shell scripts to extract asset metadata via gcloud/REST
│   ├── spec/                 # Field-level discovery specs by asset type
│   └── *_parity_analysis.md  # Cross-cloud field parity (AWS vs Azure vs GCP)
│
├── Canonical_Data_Model/     # Cloud-agnostic schema for the AI asset inventory
│
├── Agents/                   # Deployed AI agents
│   ├── coffee-barista/       # Barista agent — ADK + Firestore vector search + Streamlit
│   ├── gcp-ops-assistant/    # GCP Ops agent — tools, MCP server, knowledge base
│   ├── gcp-ops-rag-corpus/   # Vertex AI RAG Corpus deployment
│   └── gcp-ops-reasoning-engine/  # Vertex AI Reasoning Engine deployment
│
├── design_prototype/         # Static HTML/CSS prototypes of AI Defense detail views
│   ├── index.html            # AI Inventory list view
│   └── detail-*.html         # Detail pages (models, endpoints, agents, KBs, RAG)
│
├── endpoint/                 # Custom model endpoint (sentiment classifier on Vertex AI)
│   ├── serve.py              # Flask prediction server
│   ├── train_and_export.py   # Model training script
│   └── llama/                # Llama endpoint deploy/start/stop scripts
│
├── agent-engine/             # Vertex AI Agent Engine deployment script
├── OPERATIONS.md             # Day-to-day ops commands
├── magnetic-design-system.md # Cisco Magnetic design system reference
└── Google_Account_details.md # GCP project & org metadata
```

## GCP Asset Types Covered

| Asset Type | Discovery Script | Detail View |
|------------|-----------------|-------------|
| Models | `fetch_models.sh` | `detail-model-*.html` |
| Endpoints | `fetch_endpoints.sh` | `detail-endpoint-*.html` |
| Agents (Dialogflow CX) | `fetch_dialogflow_cx_agent.sh` | `detail-agent-builder.html` |
| Agent Engine | `fetch_agent_builder_engine.sh` | `detail-agent-engine.html` |
| Knowledge Bases | `fetch_knowledge_bases.sh` | `detail-kb-*.html` |
| RAG Corpus | `fetch_rag_corpus.sh` | `detail-rag-corpus.html` |
| Reasoning Engine | `fetch_reasoning_engine.sh` | — |

## Agents

### Coffee Barista Agent
An intelligent coffee shop barista using Google ADK, Gemini 3.5 Flash, and Firestore vector search. Deployed on Cloud Run.

### GCP Ops Assistant
An AI-powered GCP operations assistant with tool-calling (Cloud Run, Logging, Storage inspection), an MCP server for Claude Desktop/Claude Code integration, and a Firestore-backed knowledge base.

See [Agents/README.md](Agents/README.md) for full details.

## Prerequisites

- **gcloud CLI** v586+ authenticated to `gcp-gcpmanupmplaygr-nprd-56436`
- Python 3.14+ (for agent development)
- Google ADK 2.2.0 (for agents)

```bash
gcloud auth login
gcloud config set project gcp-gcpmanupmplaygr-nprd-56436
```

## GCP Project

| Field | Value |
|-------|-------|
| Project Name | GCPManuPMPlayground |
| Project ID | `gcp-gcpmanupmplaygr-nprd-56436` |
| Organization | Cisco Main |
| Lifecycle | NONPROD |
| Data Classification | CONFIDENTIAL |

## Security

- **NONPROD** environment — do not store production data
- Never commit GCP service account keys or credentials
- Use workload identity or environment-based authentication
- Cloud Run services follow internal-only ingress with IAM invoker checks
