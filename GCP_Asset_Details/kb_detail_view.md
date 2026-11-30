# GCP Knowledge Base Assets — Detail Views

Extracted from GCP APIs, organized to mirror the AI Defense inventory detail view layout.

> **Fetch script:** Run `./fetch_knowledge_bases.sh` to refresh. Add `--json` for raw API responses.

---

## 1. GCP Ops Agent KB — Chat Data Store

*GCP equivalent of AWS Bedrock Knowledge Base (`ai-defense-demo-product-kb`)*

### `GCP Ops Agent KB` &nbsp; `Discovery Engine Data Store` &nbsp; `GCP : Discovery Engine` &nbsp; `global`

---

#### Metadata

| Field | Value |
|-------|-------|
| Project Number | `938599591022` |
| Project ID | `gcp-gcpmanupmplaygr-nprd-56436` |

#### Asset Details

| Field | Value |
|-------|-------|
| Data Store Display Name | GCP Ops Agent KB |
| Data Store ID | `gcp-ops-agent-kb` |
| Resource Name | `projects/938599591022/locations/global/collections/default_collection/dataStores/gcp-ops-agent-kb` |
| Solution Type | `SOLUTION_TYPE_CHAT` |
| Industry Vertical | `GENERIC` |
| Content Config | `CONTENT_REQUIRED` |
| Document Count | 10 |

#### Data Source

| Field | Value |
|-------|-------|
| Source Bucket | `gs://gcp-gcpmanupmplaygr-nprd-56436-ops-kb-docs/docs/` |
| Document Format | `text/plain` |
| Import Operation | `import-documents-16638433649746322611` |
| Parsing Config | `digitalParsingConfig` |

#### Documents

| Document ID | Source URI |
|-------------|-----------|
| ai-agent-architecture-on-gcp | `gs://.../docs/ai-agent-architecture-on-gcp.txt` |
| cloud-logging-and-monitoring | `gs://.../docs/cloud-logging-and-monitoring.txt` |
| cloud-run-best-practices | `gs://.../docs/cloud-run-best-practices.txt` |
| cloud-run-service-mesh-with-mcp | `gs://.../docs/cloud-run-service-mesh-with-mcp.txt` |
| cloud-storage-data-protection | `gs://.../docs/cloud-storage-data-protection.txt` |
| firestore-security-rules | `gs://.../docs/firestore-security-rules.txt` |
| iam-least-privilege-principle | `gs://.../docs/iam-least-privilege-principle.txt` |
| secret-manager-usage | `gs://.../docs/secret-manager-usage.txt` |
| vertex-ai-model-deployment | `gs://.../docs/vertex-ai-model-deployment.txt` |
| vpc-network-security | `gs://.../docs/vpc-network-security.txt` |

#### Configuration

| Field | Value |
|-------|-------|
| Created | `2026-09-29T13:05:23Z` |
| Structured Data Size | `1069 bytes` |
| Unstructured Data Size | `4356 bytes` |
| Last Data Update | `2026-09-29T20:03:17Z` |
| Connected Engine | `gcp-ops-agent` (Chat Engine) |
| Connected Agent | `projects/.../agents/4fa814bf-2610-4478-95c3-eee6af0ecb67` (Dialogflow CX) |

#### Derived Fields

| Field | Value | Source |
|-------|-------|--------|
| Search API URL | `https://discoveryengine.googleapis.com/v1/projects/gcp-gcpmanupmplaygr-nprd-56436/locations/global/collections/default_collection/engines/gcp-ops-agent/servingConfigs/default_search:search` | Constructed from engine resource path — confirmed working |
| Chat/Answer API URL | `https://discoveryengine.googleapis.com/v1/.../engines/gcp-ops-agent/servingConfigs/default_search:answer` | Constructed from engine resource path (requires LLM add-on) |
| Health Proxy — Data Freshness | Last data update: `2026-09-29T20:03:17Z` | `billingEstimation.unstructuredDataUpdateTime` |
| Health Proxy — Import Status | Done: `true`, Success: `10`, Failures: `10` | Import operations API |
| Health Proxy — Request Metrics | `engine/request_count` with `response_code` label | Cloud Monitoring (when queries are flowing) |
| LLM (not embedding) | `gemini-2.5-flash` | Connected Dialogflow CX agent `generativeSettings.llmModelSettings.model` |

#### Gaps (Not Derivable)

| AWS/Azure Field | AWS/Azure Value | GCP Status |
|-----------------|----------------|------------|
| Description | "Demo product knowledge base for AI Defense showcase" | No field exists — confirmed via PATCH: `"Unknown name 'description'"` |
| Vector store type | OpenSearch Serverless | Google-managed internally — no API exposes it |
| Vector store ARN | `arn:aws:aoss:...collection/0rxvztckr6o02n537c0` | No separate vector store resource |
| Embedding model | `amazon.titan-embed-text-v2:0` | Internal embedding — not visible or configurable |

---

## 2. GCP Ops Knowledge Base — Search Data Store

*Additional GCP knowledge base — standalone search data store (no direct screenshot equivalent)*

### `GCP Ops Knowledge Base` &nbsp; `Discovery Engine Data Store` &nbsp; `GCP : Discovery Engine` &nbsp; `global`

---

#### Metadata

| Field | Value |
|-------|-------|
| Project Number | `938599591022` |
| Project ID | `gcp-gcpmanupmplaygr-nprd-56436` |

#### Asset Details

| Field | Value |
|-------|-------|
| Data Store Display Name | GCP Ops Knowledge Base |
| Data Store ID | `gcp-ops-kb` |
| Resource Name | `projects/938599591022/locations/global/collections/default_collection/dataStores/gcp-ops-kb` |
| Solution Type | `SOLUTION_TYPE_SEARCH` |
| Industry Vertical | `GENERIC` |
| Content Config | `CONTENT_REQUIRED` |
| Document Count | 10 |

#### Configuration

| Field | Value |
|-------|-------|
| Created | `2026-09-28T10:41:42Z` |
| Unstructured Data Size | `4356 bytes` |
| Last Data Update | `2026-09-29T20:03:17Z` |
| Connected Engine | `gcp-ops-search` (Search Engine, SEARCH_TIER_STANDARD) |
| Search API URL (derived) | `https://discoveryengine.googleapis.com/v1/.../engines/gcp-ops-search/servingConfigs/default_search:search` |

---

## 3. Azure AI Search — manu-kb-search (Reference)

*Azure knowledge base fetched via Azure CLI for comparison — not a GCP asset*

### `manu-kb-search` &nbsp; `AI Search Service` &nbsp; `Azure : AI Search` &nbsp; `eastus`

---

#### Metadata

| Field | Value |
|-------|-------|
| Subscription ID | `0cb5cb40-8e2d-421e-a4f1-580388da5bfe` |
| Subscription Name | `pm-sandbox-azure-blr` |
| Resource Group | `azureml-rg` |

#### Asset Details

| Field | Value |
|-------|-------|
| Service Name | manu-kb-search |
| Resource ID | `/subscriptions/0cb5cb40-.../providers/Microsoft.Search/searchServices/manu-kb-search` |
| Endpoint | `https://manu-kb-search.search.windows.net` |
| Status | `running` |
| Provisioning State | `Succeeded` |
| Index Name | `articles` |
| Document Count | 6 |
| Index Fields | 5 (id, title, content, category, tags) |

#### Configuration

| Field | Value |
|-------|-------|
| SKU | `basic` |
| Partition Count | 1 |
| Replica Count | 1 |
| Semantic Search | `free` (enabled) |
| Knowledge Retrieval | `free` |
| Similarity | BM25 (text search) |
| Vector Search | Not configured |
| Auth Mode | AAD or API Key |
| Public Network | Enabled (IP-restricted: `171.76.87.174`) |
| Created | `2026-09-30T05:10:21Z` |

#### Index Schema

| Field | Type | Searchable | Filterable | Key |
|-------|------|-----------|-----------|-----|
| id | Edm.String | Yes | Yes | Yes |
| title | Edm.String | Yes | Yes | No |
| content | Edm.String | Yes | Yes | No |
| category | Edm.String | Yes | Yes | No |
| tags | Collection(Edm.String) | Yes | Yes | No |

#### Sample Documents

| ID | Title | Category | Tags |
|----|-------|----------|------|
| 5 | Gradient Boosting for Regression | machine-learning | sklearn, gradient-boosting, regression |
| 2 | Azure ML Managed Online Endpoints | azure-ml | endpoints, deployment, real-time |
| 3 | What is Cosmos DB? | azure-databases | cosmos-db, database, nosql |

---

## Side-by-Side: AWS/Azure vs GCP

### Bedrock Knowledge Base → Discovery Engine Data Store (Chat)

| Field | AWS (`ai-defense-demo-product-kb`) | GCP (`GCP Ops Agent KB`) |
|-------|-------------------------------------|--------------------------|
| **Name** | ai-defense-demo-product-kb | GCP Ops Agent KB |
| **Type** | Bedrock knowledge base | Discovery Engine Data Store (CHAT) |
| **ID** | `NWL6LDIXLH` | `gcp-ops-agent-kb` |
| **Resource ID** | `arn:aws:bedrock:us-east-1:631721122055:knowledge-base/NWL6LDIXLH` | `projects/938599591022/locations/global/.../dataStores/gcp-ops-agent-kb` |
| **Region** | us-east-1 | global |
| **Description** | Demo product knowledge base for AI Defense showcase | *(no description field)* |
| **Status** | Healthy | *(not exposed — data freshness as proxy)* |
| **Vector store** | OpenSearch Serverless (`arn:aws:aoss:...`) | Google-managed (internal) |
| **Embedding model** | amazon.titan-embed-text-v2:0 | Google-managed (internal) |
| **Document count** | *(not shown)* | 10 documents |
| **Data source** | *(not shown in detail view)* | `gs://...ops-kb-docs/docs/` (GCS bucket) |
| **Created** | *(via First discovered: Mar 24, 2026)* | Sep 29, 2026 |
| **Relationship map** | 2-node chain (KB → connected asset) | Data Store → Engine → Dialogflow CX Agent (3-hop chain) |

### Azure AI Search → Discovery Engine Data Store (Search)

| Field | Azure (`manu-kb-search`) | GCP (`GCP Ops Knowledge Base`) |
|-------|--------------------------|-------------------------------|
| **Name** | manu-kb-search | GCP Ops Knowledge Base |
| **Type** | AI Search service (Microsoft.Search) | Discovery Engine Data Store (SEARCH) |
| **Resource ID** | `/subscriptions/.../searchServices/manu-kb-search` | `projects/.../dataStores/gcp-ops-kb` |
| **Region** | East US | global |
| **Endpoint** | `https://manu-kb-search.search.windows.net` | *(accessed via Discovery Engine API)* |
| **Status** | `running` | *(not exposed)* |
| **Provisioning** | `Succeeded` | *(not exposed)* |
| **Index/Store** | `articles` index (5 fields) | `gcp-ops-kb` data store (`default_schema`) |
| **Document count** | 6 | 10 |
| **Search type** | BM25 text search (semantic available) | Managed search (internal algorithm) |
| **Vector search** | Not configured (opt-in) | Managed internally |
| **SKU** | basic | Fully managed (no tier selection) |
| **Partitions** | 1 | Managed internally |
| **Replicas** | 1 | Managed internally |
| **Auth** | AAD or API Key | IAM |
| **Public network** | Enabled (IP-restricted) | IAM-controlled |
| **Connected engine** | *(standalone service)* | `gcp-ops-search` (SEARCH_TIER_STANDARD) |
| **Created** | Sep 30, 2026 | Sep 28, 2026 |

### Three-Way Comparison: KB Architecture

| Dimension | AWS Bedrock KB | Azure AI Search | GCP Discovery Engine |
|-----------|---------------|-----------------|---------------------|
| **Purpose** | RAG pipeline | Managed search | Managed search/RAG |
| **Search type** | Semantic (vector) | BM25 + optional vector/semantic | Semantic (managed) |
| **Embedding** | Explicit (Titan Embed) | Optional (via skillsets) | Internal (hidden) |
| **Vector store** | Explicit (OpenSearch) | Built-in (opt-in) | Internal (hidden) |
| **Document ingestion** | S3 sync | Push API / indexers | GCS bucket import |
| **Status exposed** | `Healthy` | `running` + `Succeeded` | None (data freshness proxy) |
| **Infrastructure control** | Low (managed) | Medium (SKU, partitions, replicas) | Low (fully managed) |
| **Index schema** | Implicit | Explicit (user-defined fields) | Auto-detected |
| **AI-native** | Yes | Partially (search-first, AI add-on) | Yes |
