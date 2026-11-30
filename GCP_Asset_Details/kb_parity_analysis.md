# Knowledge Base Asset Type — AWS/Azure vs GCP Parity Analysis

Field-by-field mapping between AWS/Azure knowledge base types and the GCP equivalent.

**Source:** 1 AWS screenshot (AI Defense inventory) + 1 Azure KB (fetched via Azure CLI)
**GCP data stores:** 2 Discovery Engine Data Stores

### Type Mapping

| # | AWS/Azure KB Type | Example | GCP Equivalent | GCP Asset |
|---|------------------|---------|----------------|-----------|
| 1 | AWS Bedrock Knowledge Base | `ai-defense-demo-product-kb` | Discovery Engine Data Store (Chat) | `GCP Ops Agent KB` (`gcp-ops-agent-kb`) |
| 2 | Azure AI Search | `manu-kb-search` | Discovery Engine Data Store (Search) | `GCP Ops Knowledge Base` (`gcp-ops-kb`) |

> **Cross-cloud architectural comparison:** All three clouds now offer purpose-built search/knowledge services, but with different levels of abstraction:
> - **AWS Bedrock KB** — Purpose-built RAG pipeline exposing 3 linked resources: Knowledge Base → Vector Store (OpenSearch Serverless) → Embedding Model (Titan). Most explicit architecture.
> - **Azure AI Search** — Managed search service with configurable indexes, optional vector search, semantic ranking, and skillset-based enrichment. Infrastructure controls exposed (SKU, partitions, replicas).
> - **GCP Discovery Engine** — Fully managed RAG service that abstracts vector storage, embedding, and search algorithm internally. Least infrastructure exposure — upload documents and get search/chat capabilities.

---

## 1. Bedrock Knowledge Base → Discovery Engine Data Store (Chat)

**AWS:** `ai-defense-demo-product-kb` — RAG knowledge base on Bedrock with OpenSearch Serverless backend
**GCP:** `GCP Ops Agent KB` (`gcp-ops-agent-kb`) — Discovery Engine data store used by Agent Builder chat engine

### Header Fields

| AWS Field | AWS Value | GCP Equivalent Field | GCP Value | Parity |
|-----------|----------|---------------------|-----------|--------|
| Asset Name | `ai-defense-demo-product-kb` | Display Name | `GCP Ops Agent KB` | Yes |
| Type Tag | `Bedrock knowledge base` | Solution Type | `SOLUTION_TYPE_CHAT` | Equivalent — GCP uses solution type (CHAT/SEARCH) rather than a generic "knowledge base" label |
| Cloud Tag | `AWS : Bedrock` | Cloud Tag | `GCP : Discovery Engine` | Equivalent |
| Region Tag | `us-east-1` | Location | `global` | Equivalent — GCP Discovery Engine data stores are global by default |

### Metadata

| AWS Field | AWS Value | GCP Equivalent Field | GCP Value | Parity |
|-----------|----------|---------------------|-----------|--------|
| Subscription ID | `631721122055` | Project Number | `938599591022` | Yes |
| Subscription Name | `QA Account - DND` | Project ID | `gcp-gcpmanupmplaygr-nprd-56436` | Yes |

### Asset Details

| AWS Field | AWS Value | GCP Equivalent Field | GCP Value | Parity |
|-----------|----------|---------------------|-----------|--------|
| Description | Demo product knowledge base for AI Defense showcase | — | N/A | Gap — Discovery Engine data stores have no description field |
| Knowledge base ARN | `arn:aws:bedrock:us-east-1:631721122055:knowledge-base/NWL6LDIXLH` | Resource Name | `projects/938599591022/locations/global/collections/default_collection/dataStores/gcp-ops-agent-kb` | Yes — different format |
| Knowledge base ID | `NWL6LDIXLH` | Data Store ID | `gcp-ops-agent-kb` | Yes — GCP uses human-readable slugs, AWS uses random alphanumeric |
| Knowledge base status | Healthy | — | N/A | Gap — no health status field on data stores |

### Configuration

| AWS Field | AWS Value | GCP Equivalent Field | GCP Value | Parity |
|-----------|----------|---------------------|-----------|--------|
| Type | OpenSearch Serverless | — | Google-managed (internal) | Structural difference — GCP manages the vector store internally; no user-visible backend type |
| Vector store ARN | `arn:aws:aoss:us-east-1:631721122055:collection/0rxvztckr6o02n537c0` | — | N/A | Structural difference — GCP has no separate vector store resource |
| Embedding model ARN | `arn:aws:bedrock:us-east-1::foundation-model/amazon.titan-embed-text-v2:0` | — | N/A | Structural difference — GCP handles embedding internally; no configurable embedding model |

### Asset Relationship Map

| AWS | GCP |
|-----|-----|
| `ai-defense-demo-product-kb` → `ai-defense-demo...` (KB → connected asset, 2-node chain) | `gcp-ops-agent-kb` → `gcp-ops-agent` engine → `4fa814bf...` Dialogflow CX agent (derivable from Engine API: `chatEngineMetadata.dialogflowAgent` and `dataStoreIds`) |

### Additional GCP Fields (no AWS equivalent)

| GCP Field | GCP Value | Notes |
|-----------|-----------|-------|
| Industry Vertical | `GENERIC` | GCP supports industry-specific data stores |
| Content Config | `CONTENT_REQUIRED` | Documents must have content (vs metadata-only) |
| Document Count | 10 | Number of indexed documents |
| Data Source | `gs://gcp-gcpmanupmplaygr-nprd-56436-ops-kb-docs/docs/` | GCS bucket with source documents |
| Structured Data Size | `1069 bytes` | Billing estimation for structured data |
| Unstructured Data Size | `4356 bytes` | Billing estimation for unstructured data |
| Document Processing Config | `digitalParsingConfig` | How documents are parsed (digital, OCR, layout) |
| Connected Engine | `gcp-ops-agent` (SOLUTION_TYPE_CHAT) | Which engine uses this data store |
| Import Operation | `import-documents-16638433649746322611` | Tracks the document import job |

### Summary

| Category | Fields on parity | Gaps |
|----------|-----------------|------|
| Header | 4/4 | — |
| Metadata | 2/2 | — |
| Asset Details | 2/4 | No description, no health status |
| Configuration | 0/3 | Vector store, embedding model, backend type all internal to GCP |
| Relationship map | 1/1 | Derivable via Engine API |
| **Total** | **9/14** | **5 gaps** (2 data gaps + 3 structural) |

---

## 2. Azure AI Search → Discovery Engine Data Store (Search)

**Azure:** `manu-kb-search` — Azure AI Search service with `articles` index (BM25 text search)
**GCP:** `GCP Ops Knowledge Base` (`gcp-ops-kb`) — Discovery Engine data store for search

### Header Fields

| Azure Field | Azure Value | GCP Equivalent Field | GCP Value | Parity |
|-------------|-----------|---------------------|-----------|--------|
| Asset Name | `manu-kb-search` | Display Name | `GCP Ops Knowledge Base` | Yes |
| Type Tag | `AI Search service` (Microsoft.Search) | Type | `Discovery Engine Data Store` | Equivalent — both are managed search services |
| Cloud Tag | `Azure : AI Search` | Cloud Tag | `GCP : Discovery Engine` | Equivalent |
| Region Tag | `eastus` | Location | `global` | Equivalent |

### Metadata

| Azure Field | Azure Value | GCP Equivalent Field | GCP Value | Parity |
|-------------|-----------|---------------------|-----------|--------|
| Subscription ID | `0cb5cb40-8e2d-421e-a4f1-580388da5bfe` | Project Number | `938599591022` | Yes |
| Subscription Name | `pm-sandbox-azure-blr` | Project ID | `gcp-gcpmanupmplaygr-nprd-56436` | Yes |

### Asset Details

| Azure Field | Azure Value | GCP Equivalent Field | GCP Value | Parity |
|-------------|-----------|---------------------|-----------|--------|
| Resource ID | `/subscriptions/.../searchServices/manu-kb-search` | Resource Name | `projects/.../dataStores/gcp-ops-kb` | Yes — different format |
| Endpoint | `https://manu-kb-search.search.windows.net` | — | N/A (accessed via Discovery Engine API) | Gap — GCP data stores have no dedicated endpoint URL |
| Status | `running` | — | N/A | Gap — no status field on GCP data stores |
| Provisioning State | `Succeeded` | — | N/A | Gap — no provisioning state |
| Index name | `articles` | Data Store ID | `gcp-ops-kb` | Yes — both identify the searchable collection |
| Index fields | 5 (id, title, content, category, tags) | Schema | `default_schema` (auto-detected) | Yes — both define document structure |
| Document count | 6 | Document count | 10 | Yes — both expose document counts |
| Similarity algorithm | BM25 | — | N/A (managed internally) | Structural — GCP abstracts search algorithm |

### Configuration

| Azure Field | Azure Value | GCP Equivalent Field | GCP Value | Parity |
|-------------|-----------|---------------------|-----------|--------|
| SKU | `basic` | — | N/A (usage-based) | Structural — Azure has tiers; GCP is fully managed |
| Partition count | 1 | — | N/A (managed) | Structural — Azure exposes infrastructure scaling |
| Replica count | 1 | — | N/A (managed) | Structural — Azure exposes read replicas |
| Semantic search | `free` (enabled) | Solution Type | `SOLUTION_TYPE_SEARCH` | Equivalent — both support semantic search |
| Knowledge retrieval | `free` | Content Config | `CONTENT_REQUIRED` | Equivalent — both support document retrieval |
| Auth mode | AAD or API Key | Auth | IAM | Structural — Azure offers dual auth; GCP is IAM-only |
| Public network | Enabled (IP-restricted) | — | IAM-controlled | Structural |
| Vector search | Not configured | — | N/A (managed internally) | Partial — Azure vector search is explicit opt-in; GCP handles it internally |
| Created | `2026-09-30T05:10:21Z` | Created | `2026-09-28T10:41:42Z` | Yes |

### Data & Ingestion

| Azure Field | Azure Value | GCP Equivalent Field | GCP Value | Parity |
|-------------|-----------|---------------------|-----------|--------|
| Data sources | 0 (push API) | Source | `gs://...ops-kb-docs/docs/` (GCS bucket import) | Different — Azure uses push API; GCP uses bucket import |
| Indexers | 0 (manual push) | Import operation | `import-documents-...` | Different ingestion model — both support manual and automated |
| Skillsets | 0 (no enrichment pipeline) | Document Processing Config | `digitalParsingConfig` | Partial — Azure skillsets are explicit; GCP parsing is always-on |

### Asset Relationship Map

| Azure | GCP |
|-------|-----|
| `manu-kb-search` service → `articles` index (2-level: service → index) | `gcp-ops-kb` data store → `gcp-ops-search` engine (2-level: data store → engine) |

### Summary

| Category | Fields on parity | Gaps |
|----------|-----------------|------|
| Header | 4/4 | — |
| Metadata | 2/2 | — |
| Asset Details | 4/8 | No endpoint URL, no status, no provisioning state, search algorithm hidden |
| Configuration | 2/9 | SKU, partitions, replicas, auth mode are structural; vector search is managed internally |
| Data & Ingestion | 0/3 | Different ingestion patterns |
| Relationship map | 1/1 | Both have 2-level hierarchies |
| **Total** | **13/27** | **14 gaps** (4 data gaps + 7 structural + 3 ingestion) |

---

## Gap Derivation Analysis

| # | Gap Field | Derivable? | Source | Resolution |
|---|-----------|-----------|--------|------------|
| 1 | Description | **No** | Confirmed via PATCH: `"Unknown name 'description' at 'data_store': Cannot find field."` Checked v1, v1alpha, v1beta — field does not exist | True gap — `displayName` is the only text identifier |
| 2 | Health/Status | **Partial — multiple proxies** | (a) `billingEstimation.unstructuredDataUpdateTime` for data freshness (b) Import operations: `done: true`, `successCount: 10` (c) Cloud Monitoring: `engine/request_count` with `response_code` label when queries flow | No single `status: Healthy` field, but operational health IS derivable from combined signals |
| 3 | Vector store | **No — structural** | GCP manages vector storage internally. No API exposes the underlying store | By design: GCP abstracts the RAG backend completely |
| 4 | Embedding model | **No — structural** | Embedding for document indexing is internal and not exposed. The connected Dialogflow CX agent's `llmModelSettings.model: gemini-2.5-flash` is the LLM, NOT the embedding model | GCP uses its own internal embedding; not visible or configurable |
| 5 | Endpoint/API URL | **Yes — constructable** | Search: `discoveryengine.googleapis.com/v1/.../engines/ENGINE_ID/servingConfigs/default_search:search` Chat: `.../:answer`. Confirmed working — search returned results for "cloud run" | Derivable from engine resource path. AI Defense can construct it deterministically |

### Derivation Summary

| Gap Field | Before | After | Change |
|-----------|--------|-------|--------|
| Description | Gap | **Remains Gap** | No field exists on data stores |
| Health/Status | Gap | **Partially Derivable** | Multiple proxy signals available |
| Vector store | Structural gap | **Remains Structural** | By design — fully managed |
| Embedding model | Structural gap | **Remains Structural** | Internal, not exposed |
| Endpoint/API URL | Gap | **Derivable** | Constructable from engine resource path, confirmed working |

---

## Additional Context: Second Data Store

GCP also has `GCP Ops Knowledge Base` (`gcp-ops-kb`) — a `SOLUTION_TYPE_SEARCH` data store used by the search engine. This is functionally similar to the chat data store but optimized for search rather than conversational RAG:

| Field | Chat Data Store (`gcp-ops-agent-kb`) | Search Data Store (`gcp-ops-kb`) |
|-------|--------------------------------------|----------------------------------|
| Display Name | GCP Ops Agent KB | GCP Ops Knowledge Base |
| Solution Type | SOLUTION_TYPE_CHAT | SOLUTION_TYPE_SEARCH |
| Connected Engine | `gcp-ops-agent` | `gcp-ops-search` |
| Documents | 10 | 10 |
| Created | Sep 29, 2026 | Sep 28, 2026 |
| Source | Same GCS bucket | Same GCS bucket |

Both map to the AWS Bedrock Knowledge Base concept but serve different use cases.

---

## Overall Parity Summary

### Before Derivation

| KB Type Mapping | Original Score | Key Gaps |
|----------------|---------------|----------|
| AWS Bedrock KB → GCP Discovery Engine Data Store | 9/14 (64%) | No description, no health status, no vector store/embedding model, no API URL |
| Azure AI Search → GCP Discovery Engine Data Store | 13/27 (48%) | No endpoint URL, no status, infrastructure controls hidden |

### After Derivation

| KB Type Mapping | Updated Score | Remaining Gaps |
|----------------|--------------|----------------|
| AWS Bedrock KB → GCP Discovery Engine Data Store | **10/14 (71%)** | Description (true gap), vector store (structural), embedding model (structural) |
| Azure AI Search → GCP Discovery Engine Data Store | **15/27 (56%)** | Description (true gap), infrastructure controls (structural) |

### What Changed

| Gap Field | Resolution | Source |
|-----------|-----------|--------|
| **Endpoint/API URL** | **Derivable** — constructable from engine resource path. Search: `.../engines/ENGINE/servingConfigs/default_search:search`. Confirmed working. | Engine resource path |
| **Health/Status** | **Partially derivable** — no single field, but: data freshness (`billingEstimation.unstructuredDataUpdateTime`), import operations (`done: true, successCount: 10`), Cloud Monitoring (`engine/request_count` with `response_code`) | Data Store API + Operations API + Cloud Monitoring |
| **Description** | **Remains gap** — confirmed: `"Unknown name 'description' at 'data_store': Cannot find field."` | Tested v1, v1alpha, v1beta |
| **Vector store** | **Remains structural** — fully managed internally, no API exposes it | By design |
| **Embedding model** | **Remains structural** — internal, not visible. Connected CX agent's `llmModelSettings.model: gemini-2.5-flash` is the LLM, not the embedding model | Checked generativeSettings |

### Key Structural Differences

1. **Abstraction spectrum:** The three clouds sit on a spectrum from most explicit to most managed:
   - **AWS Bedrock KB** — Exposes full RAG architecture: Knowledge Base → OpenSearch Serverless → Titan Embed as 3 linked resources
   - **Azure AI Search** — Middle ground: managed search service with explicit index schema, configurable vector search, SKU/partition/replica controls
   - **GCP Discovery Engine** — Most abstracted: vector storage, embedding, and search algorithm all internal; upload documents and get search/chat

2. **No description field on GCP:** Confirmed via API — Discovery Engine data stores genuinely don't have a description field. Unlike Vertex AI Endpoints (where `description` existed but was unset), this field does not exist in the schema.

3. **Health requires multi-signal derivation:** AWS has `status: Healthy`. Azure has `status: running`. GCP requires combining: data freshness timestamp + import operation status + Cloud Monitoring request/error counts. The data IS available, but AI Defense must aggregate from 3 sources.

4. **API URL is derivable, not stored:** AWS and Azure store endpoint URLs as fields. GCP's API URL is deterministic from the engine path — AI Defense can construct it without an additional API call.

5. **Azure exposes infrastructure controls:** Azure AI Search surfaces SKU tier, partition count, replica count, and authentication mode — infrastructure details that GCP and AWS abstract away.

6. **GCP has richer document metadata:** GCP exposes document-level details (content URI, MIME type, parsing config, document count, data sizes) that neither AWS nor Azure surface in their KB/search overview.

7. **Engine-data store separation (GCP advantage):** GCP separates the "data store" from the "engine". A data store can connect to multiple engines. This provides a clearer relationship map for AI Defense.

### For AI Defense

A normalized "knowledge base" view across clouds would need to abstract to common fields: **name, API URL, document count, status/health, search type, connected services, and data source**. The infrastructure-specific fields (AWS: vector store ARN, embedding model ARN; Azure: SKU, partitions, replicas; GCP: billing estimation, solution type) are cloud-specific extras.
