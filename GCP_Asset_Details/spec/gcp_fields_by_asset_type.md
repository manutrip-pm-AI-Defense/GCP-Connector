# GCP Fields by Asset Type — AI Defense Inventory

Fields to surface per GCP asset type, with API source for each field.

---

## 1. Agent Builder Chat Engine

**GCP Service:** Vertex AI Agent Builder (Discovery Engine API)

### Metadata

| Field | API Source |
|-------|-----------|
| First discovered | AI Defense scanner |
| Last updated | AI Defense scanner |
| Project Number | GCP project metadata |
| Project ID | GCP project metadata |

### Asset Details

| Field | API Source |
|-------|-----------|
| Engine ID | From resource path |
| Engine Resource Name | `name` |
| Agent runtime status | No direct API field |

### Configuration

| Field | API Source |
|-------|-----------|
| Last updated | AI Defense scanner |
| Session management | `chatEngineConfig.dialogflowAgentToLink` config |

---

## 2. Dialogflow CX Agent

**GCP Service:** Dialogflow CX

### Metadata

| Field | API Source |
|-------|-----------|
| First discovered | AI Defense scanner |
| Last updated | AI Defense scanner |
| Project Number | GCP project metadata |
| Project ID | GCP project metadata |

### Asset Details

| Field | API Source |
|-------|-----------|
| Description | `description` |
| Agent ID | From resource path |
| Agent Resource Name | `name` |
| Agent status | Inferred from API accessibility |

### Configuration

| Field | API Source |
|-------|-----------|
| Instructions | `generativeSettings.fallbackSettings.promptTemplates` |
| Foundation model | `generativeSettings.llmModelSettings.model` |
| DANGEROUS_CONTENT | `generativeSettings.safetySettings` |
| SEXUALLY_EXPLICIT_CONTENT | `generativeSettings.safetySettings` |
| HARASSMENT | `generativeSettings.safetySettings` |
| HATE_SPEECH | `generativeSettings.safetySettings` |

### Composition

| Field | API Source |
|-------|-----------|
| Components count | Aggregated from sub-resource APIs |
| Components list | Flows, Intents, DataStores sub-APIs |

---

## 3. Vertex AI Publisher Model

**GCP Service:** Vertex AI Model Garden

### Asset Details

| Field | API Source |
|-------|-----------|
| Foundation model name | `name` |
| Publisher model template | `publisherModelTemplate` |
| Version | `versionId` |
| Launch stage | `launchStage` |

### Metadata

| Field | API Source |
|-------|-----------|
| First discovered | AI Defense scanner |
| Last updated | AI Defense scanner |
| Project Number | GCP project metadata |
| Project ID | GCP project metadata |

---

## 4. Vertex AI Custom Model

**GCP Service:** Vertex AI

### Metadata

| Field | API Source |
|-------|-----------|
| First discovered | AI Defense scanner |
| Last updated | AI Defense scanner |
| Project Number | GCP project metadata |
| Project ID | GCP project metadata |

### Asset Details

| Field | API Source |
|-------|-----------|
| Model name | `displayName` |
| Model Resource Name | `name` |

### Configuration

| Field | API Source |
|-------|-----------|
| Creation time | `createTime` |

---

## 5. Discovery Engine Data Store

**GCP Service:** Vertex AI Agent Builder (Discovery Engine API)

### Metadata

| Field | API Source |
|-------|-----------|
| First discovered | AI Defense scanner |
| Last updated | AI Defense scanner |
| Project Number | GCP project metadata |
| Project ID | GCP project metadata |

### Asset Details

| Field | API Source |
|-------|-----------|
| Data Store Resource Name | `name` |
| Data Store ID | From resource path |

### Configuration

| Field | API Source |
|-------|-----------|
| Solution type | `solutionTypes` |
| Content config | `contentConfig` |
| Creation time | `createTime` |

---

## 6. Vertex AI Endpoint

**GCP Service:** Vertex AI

### Metadata

| Field | API Source |
|-------|-----------|
| First discovered | AI Defense scanner |
| Last updated | AI Defense scanner |
| Project Number | GCP project metadata |
| Project ID | GCP project metadata |

### Asset Details

| Field | API Source |
|-------|-----------|
| Endpoint Display Name | `displayName` |
| Description | `description` |
| Endpoint ID | From resource path |
| Endpoint Resource Name | `name` |

### Configuration

| Field | API Source |
|-------|-----------|
| Created | `createTime` |
| Last Updated | `updateTime` |

---

## 7. Vertex AI Reasoning Engine

**GCP Service:** Vertex AI (Agent Engine)

### Metadata

| Field | API Source |
|-------|-----------|
| First discovered | AI Defense scanner |
| Last updated | AI Defense scanner |
| Project Number | GCP project metadata |
| Project ID | GCP project metadata |

### Asset Details

| Field | API Source |
|-------|-----------|
| Description | `description` |
| Reasoning Engine ID | From resource path |
| Reasoning Engine Resource Name | `name` |
| Agent framework | `spec.agentFramework` |
| Service account | `spec.effectiveIdentity` |

### Configuration

| Field | API Source |
|-------|-----------|
| Creation time | `createTime` |
| Python version | `spec.packageSpec.pythonVersion` |
| Supported methods | `spec.classMethods[].name` |

---

## 8. Vertex AI RAG Corpus

**GCP Service:** Vertex AI (RAG Engine)

### Metadata

| Field | API Source |
|-------|-----------|
| First discovered | AI Defense scanner |
| Last updated | AI Defense scanner |
| Project Number | GCP project metadata |
| Project ID | GCP project metadata |

### Asset Details

| Field | API Source |
|-------|-----------|
| Corpus Display Name | `displayName` |
| Corpus ID | From resource path |
| Corpus Resource Name | `name` |
| Description | `description` |
| Corpus Status | `corpusStatus.state` |

### Configuration

| Field | API Source |
|-------|-----------|
| Created | `createTime` |
| Last Updated | `updateTime` |
| Embedding Model | `ragEmbeddingModelConfig.vertexPredictionEndpoint.endpoint` |
| Vector DB Type | `ragVectorDbConfig.ragManagedDb` presence → "RagManagedDb" |

---

## 9. Vertex AI RAG File

**GCP Service:** Vertex AI (RAG Engine)

### Metadata

| Field | API Source |
|-------|-----------|
| First discovered | AI Defense scanner |
| Last updated | AI Defense scanner |
| Project Number | GCP project metadata |
| Project ID | GCP project metadata |

### Asset Details

| Field | API Source |
|-------|-----------|
| File Display Name | `displayName` |
| File ID | From resource path |
| File Resource Name | `name` |
| File Status | `fileStatus.state` |
| Parent Corpus | From resource path (corpus segment) |
| GCS Source | `gcsSource.uris[0]` |

### Configuration

| Field | API Source |
|-------|-----------|
| Created | `createTime` |
| Last Updated | `updateTime` |

---

## Summary

| Asset Type | GCP Service | Field Count |
|-----------|------------|-------------|
| Agent Builder Chat Engine | Discovery Engine API | 9 |
| Dialogflow CX Agent | Dialogflow CX | 14 |
| Vertex AI Publisher Model | Vertex AI Model Garden | 8 |
| Vertex AI Custom Model | Vertex AI | 7 |
| Discovery Engine Data Store | Discovery Engine API | 9 |
| Vertex AI Endpoint | Vertex AI | 10 |
| Vertex AI Reasoning Engine | Vertex AI (Agent Engine) | 12 |
| Vertex AI RAG Corpus | Vertex AI (RAG Engine) | 13 |
| Vertex AI RAG File | Vertex AI (RAG Engine) | 12 |
| **Total** | | **94** |
