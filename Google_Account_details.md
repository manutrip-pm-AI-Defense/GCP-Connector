# Google Cloud Platform Account Details

## Project Information

| Property | Value |
|----------|-------|
| **Project Name** | GCPManuPMPlayground |
| **Project ID** | `gcp-gcpmanupmplaygr-nprd-56436` |
| **Tenant** | PM-Cloud-Tenant-BLR |
| **Lifecycle** | NONPROD |
| **Organization** | Cisco Main |
| **Organization ID** | 134289361963 |

## Contact Information

| Role | Email |
|------|-------|
| **Business Contact** | manutrip@cisco.com |
| **Technical Contact** | manutrip@cisco.com |
| **Security Contact** | manutrip@cisco.com |
| **Requested By** | manutrip |

## Project Details

- **Business Application Name:** ManuGCPEnvironment
- **Data Classification:** CONFIDENTIAL
- **Created Date:** Mon, 28 Sep 2026 03:44:38 UTC
- **Estimated Spend (Qtr):** $30

## Access Links

- **Console URL:** [Direct Access to Project](https://console.cloud.google.com/welcome/new?authuser=0&cloudshell=true&project=gcp-gcpmanupmplaygr-nprd-56436)

## Deployed Services

### Cloud Run Services

- **Coffee Barista Agent** (AI Agent with Firestore Vector Search)
  - **URL:** https://coffee-barista-938599591022.us-west1.run.app/
  - **Region:** us-west1
  - **Latest Revision:** coffee-barista-00008-bnw ✅ **FULLY WORKING**
  - **Tutorial:** [Build Streamlit RAG Agent with Google ADK](https://codelabs.developers.google.com/codelabs/cloud-run/build-streamlit-rag-agent-google-adk-cloud-run)
  - **Authentication:** Unauthenticated access enabled
  - **System Type:** AI Agent (autonomous decision-making with tool-calling)
  - **Tech Stack:**
    - Google ADK 2.2.0 (Agent Development Kit)
    - Streamlit 1.56.0
    - Gemini 3.5 Flash (LLM model)
    - Firestore Vector Search (768-dim embeddings, COSINE distance) ✅
    - Text Embedding Model: text-embedding-005
  - **Features:**
    - ✅ Autonomous AI agent with tool-calling
    - ✅ Firestore vector search for semantic menu matching
    - ✅ Dynamic menu updates (no redeployment needed)
    - ✅ 9 menu items including Matcha Green Tea Latte
  - **Project Location:** `/Users/manutripathi/Documents/Projects/GCP/Agents/coffee-barista/`

### Firestore Databases

- **coffee-menu** ✅ Active in Production
  - **Location:** us-west1
  - **Type:** Firestore Native
  - **Collections:** menu (9 documents with vector embeddings)
  - **Vector Index:** Active (dimension: 768, distance: COSINE)
  - **Embedding Model:** text-embedding-005
  - **Status:** Fully integrated with Coffee Barista Agent
  - **Menu Items:**
    - Americano, Cappuccino, Caramel Macchiato
    - Cold Brew, Espresso, Iced Latte
    - Latte, Matcha Green Tea Latte, Mocha

### GCP Ops Assistant (AI Agent with Tools + MCP + Knowledge Base)

- **Cloud Run Service**
  - **URL:** https://gcp-ops-assistant-938599591022.us-west1.run.app
  - **Region:** us-west1
  - **Authentication:** Cisco-authenticated only (guardrail enforced)
  - **Local Access:** `gcloud run services proxy gcp-ops-assistant --region us-west1 --port 8080` → http://localhost:8080
  - **Tech Stack:**
    - Google ADK 2.2.0
    - Gemini 2.5 Flash (LLM model via Vertex AI)
    - Vertex AI Search / Agent Builder (knowledge base)
    - MCP Server (Model Context Protocol)
    - Streamlit 1.56.0
  - **Tools:**
    - `search_knowledge_base` — Vertex AI Search over GCP best-practices docs
    - `list_cloud_run_services` — List deployed Cloud Run services
    - `check_recent_errors` — Query Cloud Logging for errors
    - `list_storage_buckets` — List Cloud Storage buckets
    - `list_enabled_apis` — List enabled GCP APIs
  - **Project Location:** `/Users/manutripathi/Documents/Projects/GCP/Agents/gcp-ops-assistant/`

- **Vertex AI Search Data Store**
  - **Data Store ID:** `gcp-ops-kb`
  - **Engine ID:** `gcp-ops-search`
  - **Location:** global
  - **Documents:** 10 GCP best-practice articles
  - **Source Bucket:** `gs://gcp-gcpmanupmplaygr-nprd-56436-ops-kb-docs/docs/`
  - **Purpose:** Discoverable by AI Defense as a knowledge base asset

- **MCP Server**
  - **File:** `Agents/gcp-ops-assistant/mcp_server.py`
  - **Protocol:** MCP v2 (MCPServer)
  - **Tools exposed:** 5 tools + 1 resource (`gcp://project/info`)
  - **Run locally:** `python mcp_server.py`

### Vertex AI Endpoint (ML Model Serving)

- **Endpoint Name:** `ops-sentiment-endpoint`
- **Endpoint ID:** `5907724904307884032`
- **Region:** us-central1
- **Model Name:** `ops-sentiment-classifier`
- **Model ID:** `1532535040922091520`
- **Model Type:** scikit-learn sentiment classifier (TF-IDF + Logistic Regression)
- **Container:** `us-central1-docker.pkg.dev/gcp-gcpmanupmplaygr-nprd-56436/vertex-models/sentiment-classifier:v1`
- **Machine Type:** e2-standard-2 (~$0.067/hr when running)
- **Status:** Stopped (model undeployed to save costs)
- **Start/Stop Scripts:**
  - Start: `/Users/manutripathi/Documents/Projects/GCP/endpoint/start.sh`
  - Stop: `/Users/manutripathi/Documents/Projects/GCP/endpoint/stop.sh`
- **Purpose:** Discoverable by AI Defense as an Endpoint asset (like SageMaker/Azure ML endpoints)
- **Project Location:** `/Users/manutripathi/Documents/Projects/GCP/endpoint/`

### Vertex AI Endpoint — Llama 3.1 8B (Open-Source LLM)

- **Endpoint Name:** `llama-3-1-endpoint`
- **Endpoint ID:** `1274083837697064960`
- **Region:** us-central1
- **Model Name:** `llama-3-1-8b-instruct` (Meta)
- **Model ID:** `7311357050280214528`
- **Model Type:** Open-source LLM (Meta Llama 3.1 8B Instruct) served via vLLM
- **Container:** `us-docker.pkg.dev/vertex-ai/vertex-vision-model-garden-dockers/pytorch-vllm-serve:20241016_0916_RC00_maas`
- **Machine Type:** g2-standard-12 + NVIDIA L4 GPU (~$1.50/hr when running)
- **Labels:** `model-type=open-source`, `model-family=llama`, `publisher=meta`
- **Status:** Registered (model + endpoint created), NOT deployed (no charges)
- **Start/Stop Scripts:**
  - One-time setup: `/Users/manutripathi/Documents/Projects/GCP/endpoint/llama/deploy.sh`
  - Start: `/Users/manutripathi/Documents/Projects/GCP/endpoint/llama/start.sh` (~10 min to spin up)
  - Stop: `/Users/manutripathi/Documents/Projects/GCP/endpoint/llama/stop.sh`
- **Purpose:** Discoverable by AI Defense as an open-source model Endpoint (contrasts with first-party Gemini and custom sklearn)
- **Project Location:** `/Users/manutripathi/Documents/Projects/GCP/endpoint/llama/`

### Vertex AI Agent Builder — Chat Agent (Managed Agent)

- **Engine Name:** `gcp-ops-agent`
- **Engine Type:** `SOLUTION_TYPE_CHAT`
- **Dialogflow CX Agent ID:** `4fa814bf-2610-4478-95c3-eee6af0ecb67`
- **Data Store:** `gcp-ops-agent-kb` (same GCP best-practice docs)
- **Location:** global
- **Purpose:** Discoverable by AI Defense as an **Agent** asset (like Bedrock Agents / AgentCore Runtimes)
- **GCP Equivalent of:**
  - **Bedrock Agent** → Dialogflow CX agent (the logic/instructions layer)
  - **AgentCore Runtime** → Agent Builder engine (the execution layer)

### Enabled APIs (added for this project)

- `discoveryengine.googleapis.com` — Vertex AI Search / Agent Builder
- `aiplatform.googleapis.com` — Vertex AI (model endpoints, Gemini)
- `dialogflow.googleapis.com` — Dialogflow CX (managed agents)
- `run.googleapis.com` — Cloud Run
- `firestore.googleapis.com` — Firestore
- `cloudbuild.googleapis.com` — Cloud Build
- `artifactregistry.googleapis.com` — Artifact Registry

### IAM Roles (Service Account: 938599591022-compute@developer.gserviceaccount.com)

- `roles/editor` — Base role
- `roles/aiplatform.user` — Vertex AI model access
- `roles/discoveryengine.viewer` — Vertex AI Search queries

## AI Defense Integration

### What AI Defense Discovers

| Asset | Type | GCP Service | AI Defense Category |
|-------|------|-------------|-------------------|
| `gcp-ops-kb` | Data Store | Vertex AI Search | Knowledge Base |
| `gcp-ops-search` | Search Engine | Vertex AI Agent Builder | Knowledge Base |
| `ops-sentiment-endpoint` | ML Endpoint | Vertex AI Endpoints | Endpoint |
| `ops-sentiment-classifier` | ML Model | Vertex AI Model Registry | Model |
| `llama-3-1-endpoint` | ML Endpoint | Vertex AI Endpoints | Endpoint |
| `llama-3-1-8b-instruct` | Open-Source LLM | Vertex AI Model Registry | Model |
| `gcp-ops-assistant` | Cloud Run Service | Cloud Run | Application |
| `gcp-ops-agent` | Chat Agent Engine | Vertex AI Agent Builder | Agent |
| `GCP Ops Agent` (CX) | Dialogflow CX Agent | Dialogflow CX | Agent |
| Gemini 2.5 Flash | LLM Usage | Vertex AI | Model |

### Cross-Cloud Comparison

| Component | AWS (existing) | Azure (existing) | GCP (this project) |
|-----------|---------------|-------------------|---------------------|
| **Knowledge Base** | Bedrock KB (`MH0UEFGVCB`) | — | Vertex AI Search (`gcp-ops-kb`) |
| **ML Endpoint (Custom)** | SageMaker (`lokesh-qa-demo-inference`) | Azure ML (`sklearn-house-price-endpoint`) | Vertex AI (`ops-sentiment-endpoint`) |
| **ML Endpoint (Open-Source)** | — | — | Vertex AI (`llama-3-1-endpoint`) |
| **Model Deployment** | — | Azure OpenAI (`gpt-5-mini-1`) | Vertex AI (`ops-sentiment-classifier`, `llama-3-1-8b-instruct`) |
| **AI Agent** | Bedrock Agent (`lokesh-qa-test-customer-support`), AgentCore Runtime (`Aria_Customer_Support_Agent`) | — | Agent Builder (`gcp-ops-agent`) + Dialogflow CX |
| **AI Application** | — | — | Cloud Run (`gcp-ops-assistant`) |

## User Attribution

*User attribution details to be added*
