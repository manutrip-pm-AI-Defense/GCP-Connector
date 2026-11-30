# GCP Asset Discovery Spec — AI Defense Inventory

Spec-driven development reference for discovering and normalizing GCP AI assets into the AI Defense inventory.

**Version:** 1.0
**Last updated:** 2026-10-03
**Project:** `gcp-gcpmanupmplaygr-nprd-56436`
**Scope:** 9 asset types across 5 GCP services

---

## Common Fields

These fields appear on every asset type and follow the same pattern.

### AI Defense Scanner Fields

| Field | Type | Source | Notes |
|-------|------|--------|-------|
| `firstDiscovered` | `string (ISO 8601)` | AI Defense scanner | Timestamp of first scan that found this asset |
| `lastUpdated` | `string (ISO 8601)` | AI Defense scanner | Timestamp of most recent scan that observed this asset |

### GCP Project Fields

| Field | Type | Source | Notes |
|-------|------|--------|-------|
| `projectNumber` | `string` | `resourcemanager.projects.get` | Numeric project identifier |
| `projectId` | `string` | `resourcemanager.projects.get` | Human-readable project ID |

### Extraction: ID from Resource Path

Many GCP resources expose only a full resource `name` path. The short ID must be extracted.

```
Pattern: projects/{project}/locations/{location}/.../{ resourceId }
Extract: last path segment → resourceId
```

---

## 1. Agent Builder Chat Engine

### Discovery

| Property | Value |
|----------|-------|
| **GCP Service** | Vertex AI Agent Builder (Discovery Engine API) |
| **API** | `discoveryengine.googleapis.com` |
| **Endpoint** | `GET https://discoveryengine.googleapis.com/v1/projects/{project}/locations/{location}/collections/default_collection/engines` |
| **Auth Scope** | `https://www.googleapis.com/auth/cloud-platform` |
| **Pagination** | `pageToken` / `nextPageToken`, default page size 100 |
| **Filter** | Filter by `chatEngineConfig` presence to identify chat engines |

### Raw API Response (relevant fields)

```json
{
  "name": "projects/{project}/locations/{location}/collections/default_collection/engines/{engineId}",
  "displayName": "string",
  "chatEngineConfig": {
    "dialogflowAgentToLink": "string"
  },
  "updateTime": "string (RFC 3339)"
}
```

### Field Mapping

| AI Defense Field | Type | Required | GCP Source | Transform |
|-----------------|------|----------|-----------|-----------|
| `engineId` | `string` | Yes | `name` | Extract last path segment |
| `engineResourceName` | `string` | Yes | `name` | Direct |
| `agentRuntimeStatus` | `string \| null` | No | — | No direct API field. Set to `null` |
| `sessionManagement` | `string` | Yes | `chatEngineConfig` | If `chatEngineConfig` exists → `"VERTEX_AI_MANAGED"` |

### Notes

- Discovery Engine API does not expose a runtime health/status field.
- The `chatEngineConfig.dialogflowAgentToLink` field links this engine to a Dialogflow CX Agent — use for relationship mapping.

---

## 2. Dialogflow CX Agent

### Discovery

| Property | Value |
|----------|-------|
| **GCP Service** | Dialogflow CX |
| **API** | `dialogflow.googleapis.com` |
| **Endpoint** | `GET https://{location}-dialogflow.googleapis.com/v3/projects/{project}/locations/{location}/agents` |
| **Auth Scope** | `https://www.googleapis.com/auth/cloud-platform` |
| **Pagination** | `pageToken` / `nextPageToken` |
| **Sub-resources** | Flows: `GET .../agents/{agentId}/flows` |
| | Intents: `GET .../agents/{agentId}/intents` |
| | Generative settings: `GET .../agents/{agentId}/generativeSettings?languageCode=en` |

### Raw API Response (relevant fields)

```json
{
  "name": "projects/{project}/locations/{location}/agents/{agentId}",
  "displayName": "string",
  "description": "string",
  "generativeSettings": {
    "llmModelSettings": {
      "model": "string"
    },
    "fallbackSettings": {
      "promptTemplates": [
        { "text": "string" }
      ]
    },
    "safetySettings": [
      {
        "category": "HARM_CATEGORY_DANGEROUS_CONTENT | HARM_CATEGORY_SEXUALLY_EXPLICIT | HARM_CATEGORY_HARASSMENT | HARM_CATEGORY_HATE_SPEECH",
        "threshold": "BLOCK_NONE | BLOCK_FEW | BLOCK_SOME | BLOCK_MOST"
      }
    ]
  }
}
```

### Field Mapping

| AI Defense Field | Type | Required | GCP Source | Transform |
|-----------------|------|----------|-----------|-----------|
| `description` | `string` | No | `description` | Direct |
| `agentId` | `string` | Yes | `name` | Extract last path segment |
| `agentResourceName` | `string` | Yes | `name` | Direct |
| `agentStatus` | `string` | No | — | Inferred. If agent responds to GET → `"Active"` |
| `instructions` | `string` | No | `generativeSettings.fallbackSettings.promptTemplates[0].text` | First template text |
| `foundationModel` | `string` | No | `generativeSettings.llmModelSettings.model` | Direct |
| `dangerousContent` | `string (enum)` | No | `generativeSettings.safetySettings[]` | Filter by `category == "HARM_CATEGORY_DANGEROUS_CONTENT"` → `.threshold` |
| `sexuallyExplicitContent` | `string (enum)` | No | `generativeSettings.safetySettings[]` | Filter by `category == "HARM_CATEGORY_SEXUALLY_EXPLICIT"` → `.threshold` |
| `harassment` | `string (enum)` | No | `generativeSettings.safetySettings[]` | Filter by `category == "HARM_CATEGORY_HARASSMENT"` → `.threshold` |
| `hateSpeech` | `string (enum)` | No | `generativeSettings.safetySettings[]` | Filter by `category == "HARM_CATEGORY_HATE_SPEECH"` → `.threshold` |

### Composition (sub-resource aggregation)

| Component Type | API Call | Count Logic |
|---------------|----------|-------------|
| Knowledge Bases | `GET .../agents/{agentId}/dataStores` | Array length |
| Flows | `GET .../agents/{agentId}/flows` | Array length |
| Intents | `GET .../agents/{agentId}/intents` | Array length |

### Notes

- Generative settings require `languageCode=en` query parameter.
- Safety settings use `HARM_CATEGORY_*` prefixed categories in the API but are displayed without the prefix.
- Agent status has no direct field. Treat a successful GET as `"Active"`.

---

## 3. Vertex AI Publisher Model

### Discovery

| Property | Value |
|----------|-------|
| **GCP Service** | Vertex AI Model Garden |
| **API** | `aiplatform.googleapis.com` |
| **Endpoint** | `GET https://{location}-aiplatform.googleapis.com/v1/publishers/{publisher}/models/{modelId}` |
| **Auth Scope** | `https://www.googleapis.com/auth/cloud-platform` |
| **Pagination** | N/A — publisher models are fetched individually by name |
| **Known limitation** | No list endpoint for all publisher models. Discovery requires a known set of model names to query. |

### Raw API Response (relevant fields)

```json
{
  "name": "publishers/{publisher}/models/{modelId}",
  "versionId": "string",
  "launchStage": "GA | PREVIEW | EXPERIMENTAL",
  "publisherModelTemplate": "projects/{project}/locations/{location}/publishers/{publisher}/models/{modelId}@{version}"
}
```

### Field Mapping

| AI Defense Field | Type | Required | GCP Source | Transform |
|-----------------|------|----------|-----------|-----------|
| `foundationModelName` | `string` | Yes | `name` | Direct |
| `publisherModelTemplate` | `string` | Yes | `publisherModelTemplate` | Direct |
| `version` | `string` | Yes | `versionId` | Direct |
| `launchStage` | `string (enum)` | Yes | `launchStage` | Direct |

### Known API Gaps

These fields are available on AWS Bedrock foundation models but **do not exist** in the GCP Publisher Model API:

| Missing Field | Notes |
|--------------|-------|
| Provider name | Can be parsed from `name` path but is not a standalone field |
| Model ID | No separate model ID field; `versionId` is closest |
| Creation date | No `createTime` on publisher models |
| Inference types supported | Not available |
| Input modalities | Not available |
| Model lifecycle status | Not available |
| Response streaming supported | Not available |

---

## 4. Vertex AI Custom Model

### Discovery

| Property | Value |
|----------|-------|
| **GCP Service** | Vertex AI |
| **API** | `aiplatform.googleapis.com` |
| **Endpoint** | `GET https://{location}-aiplatform.googleapis.com/v1/projects/{project}/locations/{location}/models` |
| **Auth Scope** | `https://www.googleapis.com/auth/cloud-platform` |
| **Pagination** | `pageToken` / `nextPageToken` |
| **Filter** | Exclude publisher models — filter where `modelSourceInfo.sourceType` is not `MODEL_GARDEN` if only custom models are needed |

### Raw API Response (relevant fields)

```json
{
  "name": "projects/{project}/locations/{location}/models/{modelId}",
  "displayName": "string",
  "createTime": "string (RFC 3339)",
  "updateTime": "string (RFC 3339)",
  "modelSourceInfo": {
    "sourceType": "CUSTOM | MODEL_GARDEN | GENIE"
  }
}
```

### Field Mapping

| AI Defense Field | Type | Required | GCP Source | Transform |
|-----------------|------|----------|-----------|-----------|
| `modelName` | `string` | Yes | `displayName` | Direct |
| `modelResourceName` | `string` | Yes | `name` | Direct |
| `creationTime` | `string (ISO 8601)` | Yes | `createTime` | Direct |

### Notes

- Both custom-trained and uploaded (e.g., Llama via container) models appear in this list.
- Use `modelSourceInfo.sourceType` to distinguish: `CUSTOM` = trained in Vertex AI, `MODEL_GARDEN` = deployed from Model Garden.

---

## 5. Discovery Engine Data Store

### Discovery

| Property | Value |
|----------|-------|
| **GCP Service** | Vertex AI Agent Builder (Discovery Engine API) |
| **API** | `discoveryengine.googleapis.com` |
| **Endpoint** | `GET https://discoveryengine.googleapis.com/v1/projects/{project}/locations/{location}/collections/default_collection/dataStores` |
| **Auth Scope** | `https://www.googleapis.com/auth/cloud-platform` |
| **Pagination** | `pageToken` / `nextPageToken` |

### Raw API Response (relevant fields)

```json
{
  "name": "projects/{project}/locations/{location}/collections/default_collection/dataStores/{dataStoreId}",
  "displayName": "string",
  "solutionTypes": ["SOLUTION_TYPE_CHAT | SOLUTION_TYPE_SEARCH | SOLUTION_TYPE_RECOMMENDATION"],
  "contentConfig": "CONTENT_REQUIRED | NO_CONTENT | PUBLIC_WEBSITE",
  "createTime": "string (RFC 3339)"
}
```

### Field Mapping

| AI Defense Field | Type | Required | GCP Source | Transform |
|-----------------|------|----------|-----------|-----------|
| `dataStoreResourceName` | `string` | Yes | `name` | Direct |
| `dataStoreId` | `string` | Yes | `name` | Extract last path segment |
| `solutionType` | `string (enum)` | Yes | `solutionTypes[0]` | First element of array |
| `contentConfig` | `string (enum)` | Yes | `contentConfig` | Direct |
| `creationTime` | `string (ISO 8601)` | Yes | `createTime` | Direct |

### Notes

- A single data store can have `SOLUTION_TYPE_CHAT` or `SOLUTION_TYPE_SEARCH` — these represent different indexing/retrieval pipelines and should be surfaced as separate assets in AI Defense.
- Data Stores have no `description` field (unlike Dialogflow CX Agents).
- No direct health/status field. Health can be inferred from `billingEstimation.unstructuredDataUpdateTime` or document `indexStatus.indexTime` but these are not surfaced.

---

## 6. Vertex AI Endpoint

### Discovery

| Property | Value |
|----------|-------|
| **GCP Service** | Vertex AI |
| **API** | `aiplatform.googleapis.com` |
| **Endpoint** | `GET https://{location}-aiplatform.googleapis.com/v1/projects/{project}/locations/{location}/endpoints` |
| **Auth Scope** | `https://www.googleapis.com/auth/cloud-platform` |
| **Pagination** | `pageToken` / `nextPageToken` |

### Raw API Response (relevant fields)

```json
{
  "name": "projects/{project}/locations/{location}/endpoints/{endpointId}",
  "displayName": "string",
  "description": "string",
  "createTime": "string (RFC 3339)",
  "updateTime": "string (RFC 3339)",
  "deployedModels": [
    {
      "id": "string",
      "model": "projects/{project}/locations/{location}/models/{modelId}",
      "displayName": "string"
    }
  ]
}
```

### Field Mapping

| AI Defense Field | Type | Required | GCP Source | Transform |
|-----------------|------|----------|-----------|-----------|
| `endpointDisplayName` | `string` | Yes | `displayName` | Direct |
| `description` | `string` | No | `description` | Direct |
| `endpointId` | `string` | Yes | `name` | Extract last path segment |
| `endpointResourceName` | `string` | Yes | `name` | Direct |
| `created` | `string (ISO 8601)` | Yes | `createTime` | Direct |
| `lastUpdated` | `string (ISO 8601)` | Yes | `updateTime` | Direct |

### Relationship Mapping

| Relationship | Source | Logic |
|-------------|--------|-------|
| Endpoint → Model | `deployedModels[].model` | Extract model resource name from each deployed model. Link to Vertex AI Custom Model assets. |

### Notes

- GCP uses a single `Vertex AI Endpoint` type for both ML models and LLMs. No type distinction at the resource level.
- No direct endpoint status/health field. AWS SageMaker and Azure ML both expose this.
- `deployedModels` array may be empty if the model has been undeployed.

---

## 7. Vertex AI Reasoning Engine

### Discovery

| Property | Value |
|----------|-------|
| **GCP Service** | Vertex AI (Agent Engine) |
| **API** | `aiplatform.googleapis.com` |
| **Endpoint** | `GET https://{location}-aiplatform.googleapis.com/v1/projects/{project}/locations/{location}/reasoningEngines` |
| **Auth Scope** | `https://www.googleapis.com/auth/cloud-platform` |
| **Pagination** | `pageToken` / `nextPageToken` |
| **PRD asset type** | AI Agents (MVP) |

### Raw API Response (relevant fields)

```json
{
  "name": "projects/{project}/locations/{location}/reasoningEngines/{engineId}",
  "displayName": "string",
  "description": "string",
  "createTime": "string (RFC 3339)",
  "updateTime": "string (RFC 3339)",
  "spec": {
    "agentFramework": "langchain | langgraph | custom",
    "effectiveIdentity": "string (service account email)",
    "packageSpec": {
      "pythonVersion": "string",
      "pickleObjectGcsUri": "string",
      "requirementsGcsUri": "string"
    },
    "classMethods": [
      {
        "name": "query | stream_query",
        "description": "string",
        "api_mode": " | stream"
      }
    ]
  }
}
```

### Field Mapping

| AI Defense Field | Type | Required | GCP Source | Transform |
|-----------------|------|----------|-----------|-----------|
| `description` | `string` | No | `description` | Direct |
| `reasoningEngineId` | `string` | Yes | `name` | Extract last path segment |
| `reasoningEngineResourceName` | `string` | Yes | `name` | Direct |
| `agentFramework` | `string` | Yes | `spec.agentFramework` | Direct |
| `serviceAccount` | `string` | Yes | `spec.effectiveIdentity` | Direct |
| `creationTime` | `string (ISO 8601)` | Yes | `createTime` | Direct |
| `pythonVersion` | `string` | No | `spec.packageSpec.pythonVersion` | Direct |
| `supportedMethods` | `string[]` | Yes | `spec.classMethods[].name` | Map array to list of method names |

### Notes

- This is the **PRD MVP agent type**. Dialogflow CX and Agent Builder are Phase 2.
- Reasoning engines are regional (not global). Must scan each supported region.
- `spec.agentFramework` indicates the framework used: `langchain`, `langgraph`, or custom.
- `spec.effectiveIdentity` is the service account the engine runs as — critical for security auditing.
- `spec.classMethods` describes the callable methods (`query`, `stream_query`) — maps to PRD's "supported query methods."
- Validation targets are created from reasoning engines via `query` or `streamQuery` flows per PRD section 8.1.

---

## 8. Vertex AI RAG Corpus

### Discovery

| Property | Value |
|----------|-------|
| **GCP Service** | Vertex AI (RAG Engine) |
| **API** | `aiplatform.googleapis.com` (v1beta1) |
| **Endpoint** | `GET https://{location}-aiplatform.googleapis.com/v1beta1/projects/{project}/locations/{location}/ragCorpora` |
| **Auth Scope** | `https://www.googleapis.com/auth/cloud-platform` |
| **Pagination** | `pageToken` / `nextPageToken` |
| **PRD asset type** | AI RAG Corpus (MVP) |

### Raw API Response (relevant fields)

```json
{
  "name": "projects/{project}/locations/{location}/ragCorpora/{corpusId}",
  "displayName": "string",
  "description": "string",
  "createTime": "string (RFC 3339)",
  "updateTime": "string (RFC 3339)",
  "ragEmbeddingModelConfig": {
    "vertexPredictionEndpoint": {
      "endpoint": "projects/{project}/locations/{location}/publishers/google/models/text-embedding-005"
    }
  },
  "ragVectorDbConfig": {
    "ragManagedDb": { "knn": {} },
    "ragEmbeddingModelConfig": { ... }
  },
  "corpusStatus": {
    "state": "ACTIVE | CREATING | ERROR"
  }
}
```

### Field Mapping

| AI Defense Field | Type | Required | GCP Source | Transform |
|-----------------|------|----------|-----------|-----------|
| `corpusDisplayName` | `string` | Yes | `displayName` | Direct |
| `corpusId` | `string` | Yes | `name` | Extract last path segment |
| `corpusResourceName` | `string` | Yes | `name` | Direct |
| `description` | `string` | No | `description` | Direct |
| `corpusStatus` | `string (enum)` | Yes | `corpusStatus.state` | Direct |
| `created` | `string (ISO 8601)` | Yes | `createTime` | Direct |
| `lastUpdated` | `string (ISO 8601)` | Yes | `updateTime` | Direct |
| `embeddingModel` | `string` | Yes | `ragEmbeddingModelConfig.vertexPredictionEndpoint.endpoint` | Direct |
| `vectorDbType` | `string` | Yes | `ragVectorDbConfig` | If `ragManagedDb` key present → `"RagManagedDb"` |

### Relationship Mapping

| Relationship | Source | Logic |
|-------------|--------|-------|
| Corpus → RAG Files | List files sub-resource | `GET .../ragCorpora/{corpusId}/ragFiles` returns all files in the corpus |
| Corpus → Embedding Model | `ragEmbeddingModelConfig` | Extract publisher model reference |

### Notes

- RAG API is **v1beta1** — not yet GA. Monitor for breaking changes.
- RAG corpora are regional. Must scan each supported region.
- The `corpusStatus.state` field provides direct health/status — unlike most other GCP AI resources.
- Backend can be Spanner-based or serverless (`ragManagedDb`). New projects in us-central1/us-east1/us-east4 are restricted to serverless.

---

## 9. Vertex AI RAG File

### Discovery

| Property | Value |
|----------|-------|
| **GCP Service** | Vertex AI (RAG Engine) |
| **API** | `aiplatform.googleapis.com` (v1beta1) |
| **Endpoint** | `GET https://{location}-aiplatform.googleapis.com/v1beta1/projects/{project}/locations/{location}/ragCorpora/{corpusId}/ragFiles` |
| **Auth Scope** | `https://www.googleapis.com/auth/cloud-platform` |
| **Pagination** | `pageToken` / `nextPageToken` |
| **PRD asset type** | AI Files (MVP) |
| **Parent resource** | RAG Corpus — must enumerate corpora first, then list files per corpus |

### Raw API Response (relevant fields)

```json
{
  "name": "projects/{project}/locations/{location}/ragCorpora/{corpusId}/ragFiles/{fileId}",
  "displayName": "string",
  "description": "string",
  "createTime": "string (RFC 3339)",
  "updateTime": "string (RFC 3339)",
  "gcsSource": {
    "uris": ["gs://bucket/path/file.txt"]
  },
  "fileStatus": {
    "state": "ACTIVE | INDEXING | ERROR",
    "errorStatus": "string"
  }
}
```

### Field Mapping

| AI Defense Field | Type | Required | GCP Source | Transform |
|-----------------|------|----------|-----------|-----------|
| `fileDisplayName` | `string` | Yes | `displayName` | Direct |
| `fileId` | `string` | Yes | `name` | Extract last path segment |
| `fileResourceName` | `string` | Yes | `name` | Direct |
| `fileStatus` | `string (enum)` | Yes | `fileStatus.state` | Direct |
| `parentCorpus` | `string` | Yes | `name` | Extract corpus segment from resource path |
| `gcsSource` | `string` | No | `gcsSource.uris[0]` | First URI in array |
| `created` | `string (ISO 8601)` | Yes | `createTime` | Direct |
| `lastUpdated` | `string (ISO 8601)` | Yes | `updateTime` | Direct |

### Notes

- RAG files are **child resources** of a RAG corpus. Discovery requires a two-level scan: list corpora → list files per corpus.
- Files are imported via `importRagFiles` (from GCS) or `uploadRagFile` (direct upload). The source is recorded in `gcsSource`.
- `fileStatus.state` provides indexing status — `ACTIVE` means fully indexed and queryable.
- Files can also have inline content sources (not just GCS), but GCS is the most common pattern.

---

## Asset Relationship Graph

```
Vertex AI Reasoning Engine
  └── runs as → Service Account (spec.effectiveIdentity)
  └── uses → Vertex AI Publisher Model (via agent code)
  └── may query → Vertex AI RAG Corpus (via agent code)

Vertex AI RAG Corpus
  └── contains → Vertex AI RAG File(s)
  └── uses → Vertex AI Publisher Model (embedding model)

Dialogflow CX Agent
  └── uses → Agent Builder Chat Engine
                └── backed by → Discovery Engine Data Store(s)
  └── powered by → Vertex AI Publisher Model (via generativeSettings)

Vertex AI Custom Model
  └── deployed to → Vertex AI Endpoint
```

### Relationship Discovery

| Relationship | How to Resolve |
|-------------|---------------|
| Reasoning Engine → Service Account | `spec.effectiveIdentity` contains the service account email |
| Reasoning Engine → RAG Corpus | Embedded in agent code — no direct API link. Requires code inspection |
| RAG Corpus → RAG Files | `GET .../ragCorpora/{corpusId}/ragFiles` lists child files |
| RAG Corpus → Embedding Model | `ragEmbeddingModelConfig.vertexPredictionEndpoint.endpoint` references the model |
| CX Agent → Chat Engine | `chatEngineConfig.dialogflowAgentToLink` on Engine contains the CX Agent resource name |
| Chat Engine → Data Store | `GET .../engines/{engineId}/dataStores` lists linked data stores |
| CX Agent → Publisher Model | `generativeSettings.llmModelSettings.model` contains the model name |
| Custom Model → Endpoint | `deployedModels[].model` on Endpoint references the model resource name |

---

## Authentication

All APIs use OAuth 2.0 with the scope `https://www.googleapis.com/auth/cloud-platform`.

```
Authorization: Bearer {access_token}
```

Obtain via:
- Service account key: `gcloud auth application-default print-access-token`
- Workload identity (recommended for production)
- Metadata server (on GCP compute)

---

## Error Handling

| HTTP Status | Meaning | Action |
|------------|---------|--------|
| `200` | Success | Process response |
| `401` | Token expired | Refresh access token and retry |
| `403` | Permission denied | Log and skip. API may not be enabled or IAM role missing |
| `404` | Resource not found | Asset may have been deleted since last scan. Mark as removed |
| `429` | Rate limited | Exponential backoff with jitter. Discovery Engine: 600 req/min. Vertex AI: 1000 req/min |

---

## Scan Frequency Recommendation

| Asset Type | Volatility | Recommended Interval |
|-----------|-----------|---------------------|
| Publisher Model | Low (rarely changes) | Daily |
| Custom Model | Medium | Every 6 hours |
| Endpoint | Medium (deployments change) | Every 6 hours |
| Data Store | Medium | Every 6 hours |
| Chat Engine | Low | Daily |
| Dialogflow CX Agent | Medium (config updates) | Every 6 hours |
| Reasoning Engine | Medium (agent code updates) | Every 6 hours |
| RAG Corpus | Low (corpus config rarely changes) | Daily |
| RAG File | Medium (files added/removed) | Every 6 hours |
