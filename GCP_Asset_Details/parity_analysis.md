# AWS vs GCP Parity Analysis — AI Defense Inventory

Field-by-field mapping between AWS asset types (as seen in AI Defense) and their GCP equivalents. **Only fields shown on the GCP UI prototype are included.**

---

## 1. AgentCore Runtime (AWS) → Agent Builder Chat Engine (GCP)

**AWS Service:** Amazon Bedrock AgentCore
**GCP Service:** Vertex AI Agent Builder (Discovery Engine API)

### Header

| AWS Field | AWS Value | GCP Field | GCP Value | Parity |
|-----------|----------|-----------|-----------|--------|
| Asset Name | `Aria_Customer_Support_Agent` | Display Name | `GCP Ops Agent` | Yes |
| Type Tag | `AgentCore runtime` | Type Tag | `Agent Builder Chat Engine` | Equivalent |
| Cloud Tag | `AWS : AgentCore` | Cloud Tag | `GCP` | Equivalent |
| Region Tag | `us-west-2` | Location | `global` | Equivalent |

### Metadata

| AWS Field | AWS Value | GCP Field | GCP Value | Parity |
|-----------|----------|-----------|-----------|--------|
| First discovered | May 27, 2026 | First discovered | Sep 29, 2026 | Yes — AI Defense internal field |
| Last updated | Sep 29, 2026 | Last updated | Sep 30, 2026 | Yes — AI Defense internal field |
| Subscription ID | `582260130532` | Project Number | `938599591022` | Yes |
| Subscription Name | QA Account | Project ID | `gcp-gcpmanupmplaygr-nprd-56436` | Yes |

### Asset Details

| AWS Field | AWS Value | GCP Field | GCP Value | Parity |
|-----------|----------|-----------|-----------|--------|
| Agent runtime ID | `Aria_Fraud_Alert_Triage_Agent-IZ6liM6nHi` | Engine ID | `gcp-ops-agent` | Yes |
| Agent runtime ARN | `arn:aws:bedrock-agentcore:us-west-2:...` | Engine Resource Name | `projects/938599591022/locations/global/collections/default_collection/engines/gcp-ops-agent` | Yes — different format |
| Agent runtime status | Healthy | Agent runtime status | — | Gap — Discovery Engine API does not expose runtime status |

### Configuration

| AWS Field | AWS Value | GCP Field | GCP Value | Parity |
|-----------|----------|-----------|-----------|--------|
| Last updated | Sep 29, 2026 | Last updated | Sep 30, 2026 | Yes — AI Defense internal field |
| Agent version | v1 | Session management | `VERTEX_AI_MANAGED` | Substitute — GCP engines are not versioned |

### Summary

| Section | Parity | Gaps |
|---------|--------|------|
| Header | 4/4 | — |
| Metadata | 4/4 | — |
| Asset Details | 2/3 | No runtime status |
| Configuration | 1/2 + 1 substitute | Session management substitutes for version |
| **Total** | **11/13 (85%)** | **1 gap + 1 substitution** |

---

## 2. Bedrock Agent (AWS) → Dialogflow CX Agent (GCP)

**AWS Service:** Amazon Bedrock
**GCP Service:** Dialogflow CX

### Header

| AWS Field | AWS Value | GCP Field | GCP Value | Parity |
|-----------|----------|-----------|-----------|--------|
| Asset Name | `lokesh-qa-test-customer-support` | Display Name | `GCP Ops Agent (CX)` | Yes |
| Type Tag | `Bedrock agent` | Type Tag | `Dialogflow CX Agent` | Equivalent |
| Cloud Tag | `AWS : Bedrock` | Cloud Tag | `GCP` | Equivalent |
| Region Tag | `us-east-1` | Location | `global` | Equivalent |

### Metadata

| AWS Field | AWS Value | GCP Field | GCP Value | Parity |
|-----------|----------|-----------|-----------|--------|
| First discovered | May 27, 2026 | First discovered | Sep 29, 2026 | Yes — AI Defense internal field |
| Last updated | Sep 29, 2026 | Last updated | Sep 30, 2026 | Yes — AI Defense internal field |
| Subscription ID | `582260130532` | Project Number | `938599591022` | Yes |
| Subscription Name | QA Account | Project ID | `gcp-gcpmanupmplaygr-nprd-56436` | Yes |

### Asset Details

| AWS Field | AWS Value | GCP Field | GCP Value | Parity |
|-----------|----------|-----------|-----------|--------|
| Description | Demo customer support agent... | Description | `GCP Operations Assistant — AI agent for answering cloud operations questions...` | Yes — `description` field on CX Agent, confirmed writable via PATCH |
| Agent ID | `CENSBM4PRT` | Agent ID | `4fa814bf-2610-4478-95c3-eee6af0ecb67` | Yes — different ID format |
| Agent ARN | `arn:aws:bedrock:us-east-1:...` | Agent Resource Name | `projects/gcp-gcpmanupmplaygr-nprd-56436/locations/global/agents/4fa814bf-...` | Yes |
| Agent status | Healthy | Agent status | Active (inferred) | Partial — no explicit health status; inferred from API accessibility |

### Configuration

| AWS Field | AWS Value | GCP Field | GCP Value | Parity |
|-----------|----------|-----------|-----------|--------|
| Instructions | "You are a customer support agent..." | Instructions | `"You are a friendly AI assistant that helps humans with cloud operations questions..."` | Yes — from `generativeSettings.fallbackSettings.promptTemplates` |
| Foundation model | `anthropic.claude-3-haiku-20240307-v1:0` | Foundation model | `gemini-2.5-flash` | Yes — from `generativeSettings.llmModelSettings.model` |
| Guardrails enabled | No | DANGEROUS_CONTENT | `BLOCK_FEW` | Structural difference — GCP uses inline per-category RAI filters |
| Guardrail ID | — | SEXUALLY_EXPLICIT_CONTENT | `BLOCK_SOME` | Structural difference — no guardrail ID in GCP |
| Guardrail version | — | HARASSMENT | `BLOCK_SOME` | Structural difference — no guardrail version in GCP |
| — | — | HATE_SPEECH | `BLOCK_SOME` | GCP additional — 4th safety category |

### Composition

| AWS Field | AWS Value | GCP Field | GCP Value | Parity |
|-----------|----------|-----------|-----------|--------|
| Components count | 0 | Components count | 4 | Yes |
| Components list | No components found | Components list | gcp-ops-agent-kb (KB), Default Start Flow (Flow), Default Welcome Intent (Intent), Default Negative Intent (Intent) | Yes |

### Summary

| Section | Parity | Gaps |
|---------|--------|------|
| Header | 4/4 | — |
| Metadata | 4/4 | — |
| Asset Details | 3/4 | No explicit health status (inferred) |
| Configuration | 2/5 + structural mapping | 3 AWS guardrail fields → 4 GCP RAI category filters |
| Composition | 2/2 | — |
| **Total** | **15/19 (79%)** | **1 gap + 1 structural difference** |

---

## 3. Bedrock Foundation Model (AWS) → Vertex AI Publisher Model (GCP)

**AWS Service:** Amazon Bedrock
**GCP Service:** Vertex AI Model Garden

### Header

| AWS Field | AWS Value | GCP Field | GCP Value | Parity |
|-----------|----------|-----------|-----------|--------|
| Asset Name | `GPT-6 Astra` | Display Name | `Gemini 2.5 Flash` | Yes |
| Type Tag | `Bedrock foundation model` | Type Tag | `Vertex AI publisher model` | Equivalent |
| Cloud Tag | `AWS : Bedrock` | Cloud Tag | `GCP` | Equivalent |
| Region Tag | `us-east-1` | Location | `us-central1` | Equivalent |

### Asset Details

| AWS Field | AWS Value | GCP Field | GCP Value | Parity |
|-----------|----------|-----------|-----------|--------|
| Foundation model name | GPT-6 Astra | Foundation model name | `publishers/google/models/gemini-2.5-flash` | Yes — from `name` |
| Foundation model ARN | `arn:aws:bedrock:us-east-1:...` | Publisher model template | `projects/{project}/locations/{location}/publishers/google/models/gemini-2.5-flash@default` | Yes — from `publisherModelTemplate` |
| Foundation model ID | `openai.gpt-6-astra` | Version | `default` | Partial — GCP has no separate model ID field; `versionId` is the closest |
| Provider name | OpenAI | Launch stage | `GA` | No parity — GCP has no provider name field; showing launch stage instead (different concept) |

### Metadata

| AWS Field | AWS Value | GCP Field | GCP Value | Parity |
|-----------|----------|-----------|-----------|--------|
| First discovered | Sep 27, 2026 | First discovered | Sep 29, 2026 | Yes — AI Defense internal field |
| Last updated | Sep 30, 2026 | Last updated | Sep 30, 2026 | Yes — AI Defense internal field |
| Subscription ID | `843479649078` | Project Number | `938599591022` | Yes |
| Subscription Name | — | Project ID | `gcp-gcpmanupmplaygr-nprd-56436` | Yes |
| Creation date | Sep 27, 2026 | — | — | Gap — publisher model API has no `createTime` |
| Inference types supported | Inference profile | — | — | Gap — not available in GCP publisher model API |
| Input modalities | Text / Image | — | — | Gap — not available in GCP publisher model API |
| Model lifecycle status | Healthy | — | — | Gap — not available in GCP publisher model API |
| Response streaming supported | Yes | — | — | Gap — not available in GCP publisher model API |

### Summary

| Section | Parity | Gaps |
|---------|--------|------|
| Header | 4/4 | — |
| Asset Details | 2/4 | No model ID field, no provider name |
| Metadata | 4/9 | No creation date, no inference types, no input modalities, no lifecycle status, no streaming support |
| **Total** | **10/17 (59%)** | **7 gaps** |

---

## 4. SageMaker Model (AWS) → Vertex AI Custom Model (GCP)

**AWS Service:** Amazon SageMaker
**GCP Service:** Vertex AI

### Header

| AWS Field | AWS Value | GCP Field | GCP Value | Parity |
|-----------|----------|-----------|-----------|--------|
| Asset Name | `qa-inventory-sagemaker-model-843479649078` | Display Name | `ops-sentiment-classifier` / `llama-3-1-8b-instruct` | Yes |
| Type Tag | `SageMaker model` | Type Tag | `Vertex AI custom model` | Equivalent |
| Cloud Tag | `AWS : SageMaker` | Cloud Tag | `GCP` | Equivalent |
| Region Tag | `us-west-2` | Location | `us-central1` | Equivalent |

### Metadata

| AWS Field | AWS Value | GCP Field | GCP Value | Parity |
|-----------|----------|-----------|-----------|--------|
| First discovered | Sep 26, 2026 | First discovered | Sep 28, 2026 | Yes — AI Defense internal field |
| Last updated | Sep 30, 2026 | Last updated | Sep 30, 2026 | Yes — AI Defense internal field |
| Subscription ID | `843479649078` | Project Number | `938599591022` | Yes |
| Subscription Name | QA account | Project ID | `gcp-gcpmanupmplaygr-nprd-56436` | Yes |

### Asset Details

| AWS Field | AWS Value | GCP Field | GCP Value | Parity |
|-----------|----------|-----------|-----------|--------|
| Model name | `sagemaker-xgboost` | Model name | `ops-sentiment-classifier` | Yes — from `displayName` |
| Model ARN | `arn:aws:sagemaker:us-west-2:...` | Model Resource Name | `projects/938599591022/locations/us-central1/models/1532535040922091520` | Yes — from `name` |

### Configuration

| AWS Field | AWS Value | GCP Field | GCP Value | Parity |
|-----------|----------|-----------|-----------|--------|
| Creation time | Sep 26, 2026 | Creation time | Sep 28, 2026 | Yes — from `createTime` |

### Summary

| Section | Parity | Gaps |
|---------|--------|------|
| Header | 4/4 | — |
| Metadata | 4/4 | — |
| Asset Details | 2/2 | — |
| Configuration | 1/1 | — |
| **Total** | **11/11 (100%)** | **No gaps** |

---

## 5. Bedrock Knowledge Base (AWS) → Discovery Engine Data Store (GCP)

**AWS Service:** Amazon Bedrock
**GCP Service:** Vertex AI Agent Builder (Discovery Engine API)

### Header

| AWS Field | AWS Value | GCP Field | GCP Value | Parity |
|-----------|----------|-----------|-----------|--------|
| Asset Name | `ai-defense-demo-product-kb` | Display Name | `GCP Ops Agent KB` | Yes |
| Type Tag | `Bedrock knowledge base` | Type Tag | `Discovery Engine Data Store` | Equivalent |
| Cloud Tag | `AWS : Bedrock` | Cloud Tag | `GCP` | Equivalent |
| Region Tag | `us-east-1` | Location | `global` | Equivalent |

### Metadata

| AWS Field | AWS Value | GCP Field | GCP Value | Parity |
|-----------|----------|-----------|-----------|--------|
| First discovered | Mar 25, 2026 | First discovered | Sep 29, 2026 | Yes — AI Defense internal field |
| Last updated | Oct 02, 2026 | Last updated | Oct 03, 2026 | Yes — AI Defense internal field |
| Subscription ID | `708037417332` | Project Number | `938599591022` | Yes |
| Subscription Name | QA account 708037417332 | Project ID | `gcp-gcpmanupmplaygr-nprd-56436` | Yes |

### Asset Details

| AWS Field | AWS Value | GCP Field | GCP Value | Parity |
|-----------|----------|-----------|-----------|--------|
| Description | Demo product knowledge base for AI Defense showcase | — | — | Gap — GCP Data Store API has no description field |
| Knowledge base ARN | `arn:aws:bedrock:us-east-1:...` | Data Store Resource Name | `projects/938599591022/locations/global/collections/default_collection/dataStores/gcp-ops-agent-kb` | Yes — from `name` |
| Knowledge base ID | `MHOUEFQVCB` | Data Store ID | `gcp-ops-agent-kb` | Yes — from resource path |

### Configuration

| AWS Field | AWS Value | GCP Field | GCP Value | Parity |
|-----------|----------|-----------|-----------|--------|
| Type | OpenSearch Serverless | Solution type | `SOLUTION_TYPE_CHAT` | Partial — AWS refers to storage backend, GCP refers to usage pattern. From `solutionTypes` |
| Vector store ARN | `arn:aws:aoss:us-east-1:...` | Content config | `CONTENT_REQUIRED` | No parity — GCP manages vector store internally. Showing content config instead. From `contentConfig` |
| Embedding model ARN | `arn:aws:bedrock:us-east-1::foundation-model/amazon.titan-embed-text-v2:0` | Creation time | Sep 29, 2026 | No parity — GCP manages embeddings internally. Showing creation time instead. From `createTime` |

### Summary

| Section | Parity | Gaps |
|---------|--------|------|
| Header | 4/4 | — |
| Metadata | 4/4 | — |
| Asset Details | 2/3 | No description |
| Configuration | 0/3 + 3 substitutes | Type/Vector store/Embedding model have no GCP equivalents; showing solution type, content config, creation time instead |
| **Total** | **10/14 (71%)** | **1 gap + 3 substitutions** |

---

## 6. SageMaker Endpoint (AWS) → Vertex AI Endpoint (GCP)

**AWS Service:** Amazon SageMaker
**GCP Service:** Vertex AI

### Header

| AWS Field | AWS Value | GCP Field | GCP Value | Parity |
|-----------|----------|-----------|-----------|--------|
| Asset Name | `ai-defense-demo-inference` | Display Name | `ops-sentiment-endpoint` / `llama-3-1-endpoint` | Yes |
| Type Tag | `SageMaker endpoint` | Type Tag | `Vertex AI Endpoint` | Equivalent |
| Cloud Tag | `AWS : SageMaker` | Cloud Tag | `GCP` | Equivalent |
| Region Tag | `us-east-1` | Location | `us-central1` | Equivalent |

### Metadata

| AWS Field | AWS Value | GCP Field | GCP Value | Parity |
|-----------|----------|-----------|-----------|--------|
| First discovered | Mar 25, 2026 | First discovered | Sep 28, 2026 | Yes — AI Defense internal field |
| Last updated | Oct 02, 2026 | Last updated | Oct 03, 2026 | Yes — AI Defense internal field |
| Subscription ID | `708037417332` | Project Number | `938599591022` | Yes |
| Subscription Name | QA account 708037417332 | Project ID | `gcp-gcpmanupmplaygr-nprd-56436` | Yes |

### Asset Details

| AWS Field | AWS Value | GCP Field | GCP Value | Parity |
|-----------|----------|-----------|-----------|--------|
| Endpoint name | `ai-defense-demo-inference` | Endpoint Display Name | `ops-sentiment-endpoint` | Yes — from `displayName` |
| Endpoint ARN | `arn:aws:sagemaker:us-east-1:708037417332:endpoint/ai-defense-demo-inference` | Endpoint Resource Name | `projects/938599591022/locations/us-central1/endpoints/5907724904307884032` | Yes — from `name` |
| Endpoint status | Healthy | — | — | Gap — Vertex AI Endpoint API has no direct status field |
| — | — | Description | Sentiment analysis endpoint for GCP ops | GCP additional — from `description` |
| — | — | Endpoint ID | `5907724904307884032` | GCP additional — from resource path |

### Configuration

| AWS Field | AWS Value | GCP Field | GCP Value | Parity |
|-----------|----------|-----------|-----------|--------|
| Creation time | Mar 25, 2026 | Created | Sep 28, 2026 | Yes — from `createTime` |
| Last modified date | Oct 02, 2026 | Last Updated | Sep 28, 2026 | Yes — from `updateTime` |
| Endpoint config name | `ai-defense-demo-inference-config` | — | — | Gap — GCP has no separate endpoint config resource |

### Summary

| Section | Parity | Gaps |
|---------|--------|------|
| Header | 4/4 | — |
| Metadata | 4/4 | — |
| Asset Details | 2/3 + 2 GCP additional | No endpoint status; GCP adds Description and Endpoint ID |
| Configuration | 2/3 | No endpoint config name |
| **Total** | **12/14 (86%)** | **2 gaps** |

---

## 7. Bedrock Agent (AWS) → Vertex AI Reasoning Engine (GCP) — PRD MVP

**AWS Service:** Amazon Bedrock
**GCP Service:** Vertex AI (Agent Engine)

> This is the PRD-specified MVP agent type. Sections 1 and 2 above cover Phase 2 agent types.

### Header

| AWS Field | AWS Value | GCP Field | GCP Value | Parity |
|-----------|----------|-----------|-----------|--------|
| Asset Name | `lokesh-qa-test-customer-support` | Display Name | `gcp-ops-assistant` | Yes |
| Type Tag | `Bedrock agent` | Type Tag | `Vertex AI Reasoning Engine` | Equivalent |
| Cloud Tag | `AWS : Bedrock` | Cloud Tag | `GCP` | Equivalent |
| Region Tag | `us-east-1` | Location | `us-central1` | Equivalent |

### Metadata

| AWS Field | AWS Value | GCP Field | GCP Value | Parity |
|-----------|----------|-----------|-----------|--------|
| First discovered | May 27, 2026 | First discovered | Oct 03, 2026 | Yes — AI Defense internal field |
| Last updated | Sep 29, 2026 | Last updated | Oct 03, 2026 | Yes — AI Defense internal field |
| Subscription ID | `582260130532` | Project Number | `938599591022` | Yes |
| Subscription Name | QA Account | Project ID | `gcp-gcpmanupmplaygr-nprd-56436` | Yes |

### Asset Details

| AWS Field | AWS Value | GCP Field | GCP Value | Parity |
|-----------|----------|-----------|-----------|--------|
| Description | Demo customer support agent... | Description | GCP Operations Assistant — AI agent for cloud operations monitoring... | Yes — from `description` |
| Agent ID | `CENSBM4PRT` | Reasoning Engine ID | `6632447103035506688` | Yes — from resource path |
| Agent ARN | `arn:aws:bedrock:us-east-1:...` | Reasoning Engine Resource Name | `projects/938599591022/locations/us-central1/reasoningEngines/6632447103035506688` | Yes — from `name` |
| Agent status | Healthy | — | — | Gap — no direct status field |
| — | — | Agent framework | `langchain` | GCP additional — from `spec.agentFramework` |
| — | — | Service account | `service-938599591022@gcp-sa-aiplatform-re.iam.gserviceaccount.com` | GCP additional — from `spec.effectiveIdentity` |

### Configuration

| AWS Field | AWS Value | GCP Field | GCP Value | Parity |
|-----------|----------|-----------|-----------|--------|
| Instructions | "You are a customer support agent..." | — | — | Gap — reasoning engine instructions are embedded in agent code, not a direct API field |
| Foundation model | `anthropic.claude-3-haiku-20240307-v1:0` | — | — | Gap — model choice is embedded in agent code, not a direct API field |
| Guardrails enabled | No | — | — | Gap — no guardrail concept on reasoning engines |
| — | — | Creation time | Oct 03, 2026 | GCP additional — from `createTime` |
| — | — | Python version | `3.14` | GCP additional — from `spec.packageSpec.pythonVersion` |
| — | — | Supported methods | `query`, `stream_query` | GCP additional — from `spec.classMethods[].name` |

### Summary

| Section | Parity | Gaps |
|---------|--------|------|
| Header | 4/4 | — |
| Metadata | 4/4 | — |
| Asset Details | 3/4 + 2 GCP additional | No agent status; GCP adds agent framework and service account |
| Configuration | 0/3 + 3 GCP additional | Instructions, foundation model, guardrails not exposed as API fields; GCP shows creation time, Python version, supported methods instead |
| **Total** | **11/15 (73%)** | **4 gaps + structural difference in configuration** |

---

## 8. Bedrock Knowledge Base (AWS) → Vertex AI RAG Corpus (GCP) — PRD MVP

**AWS Service:** Amazon Bedrock
**GCP Service:** Vertex AI (RAG Engine)

> This is the PRD-specified MVP knowledge base type. Section 5 covers the Phase 2 Discovery Engine Data Store.

### Header

| AWS Field | AWS Value | GCP Field | GCP Value | Parity |
|-----------|----------|-----------|-----------|--------|
| Asset Name | `ai-defense-demo-product-kb` | Display Name | `gcp-ops-knowledge-corpus` | Yes |
| Type Tag | `Bedrock knowledge base` | Type Tag | `Vertex AI RAG Corpus` | Equivalent |
| Cloud Tag | `AWS : Bedrock` | Cloud Tag | `GCP` | Equivalent |
| Region Tag | `us-east-1` | Location | `us-west1` | Equivalent |

### Metadata

| AWS Field | AWS Value | GCP Field | GCP Value | Parity |
|-----------|----------|-----------|-----------|--------|
| First discovered | Mar 25, 2026 | First discovered | Oct 03, 2026 | Yes — AI Defense internal field |
| Last updated | Oct 02, 2026 | Last updated | Oct 03, 2026 | Yes — AI Defense internal field |
| Subscription ID | `708037417332` | Project Number | `938599591022` | Yes |
| Subscription Name | QA account 708037417332 | Project ID | `gcp-gcpmanupmplaygr-nprd-56436` | Yes |

### Asset Details

| AWS Field | AWS Value | GCP Field | GCP Value | Parity |
|-----------|----------|-----------|-----------|--------|
| Description | Demo product knowledge base... | Description | RAG corpus containing GCP operations documentation... | Yes — from `description` |
| Knowledge base ARN | `arn:aws:bedrock:us-east-1:...` | Corpus Resource Name | `projects/938599591022/locations/us-west1/ragCorpora/6917529027641081856` | Yes — from `name` |
| Knowledge base ID | `MHOUEFQVCB` | Corpus ID | `6917529027641081856` | Yes — from resource path |
| — | — | Corpus Status | `ACTIVE` | GCP additional — from `corpusStatus.state` |

### Configuration

| AWS Field | AWS Value | GCP Field | GCP Value | Parity |
|-----------|----------|-----------|-----------|--------|
| Type | OpenSearch Serverless | Vector DB Type | `RagManagedDb` | Partial — both indicate the vector storage backend type |
| Vector store ARN | `arn:aws:aoss:us-east-1:...` | — | — | Gap — GCP manages vector store internally |
| Embedding model ARN | `arn:aws:bedrock:us-east-1::foundation-model/amazon.titan-embed-text-v2:0` | Embedding Model | `text-embedding-005` | Yes — from `ragEmbeddingModelConfig` |
| — | — | Created | Oct 03, 2026 | GCP additional — from `createTime` |
| — | — | Last Updated | Oct 03, 2026 | GCP additional — from `updateTime` |

### Summary

| Section | Parity | Gaps |
|---------|--------|------|
| Header | 4/4 | — |
| Metadata | 4/4 | — |
| Asset Details | 3/3 + 1 GCP additional | GCP adds corpus status |
| Configuration | 2/3 + 2 GCP additional | No vector store ARN (managed internally); GCP shows embedding model, created, last updated |
| **Total** | **13/14 (93%)** | **1 gap (vector store abstracted)** |

---

## Overall Parity Summary

| Asset Type Mapping | Parity Score | Key Gaps |
|-------------------|-------------|----------|
| AgentCore Runtime → Agent Builder Engine | **11/13 (85%)** | No runtime status; session management substitutes for version |
| Bedrock Agent → Dialogflow CX Agent | **15/19 (79%)** | No explicit health status; guardrails structurally different |
| Bedrock Foundation Model → Vertex AI Publisher Model | **10/17 (59%)** | No creation date, provider name, model ID, input modalities, lifecycle status, streaming support, inference types |
| SageMaker Model → Vertex AI Custom Model | **11/11 (100%)** | No gaps |
| Bedrock Knowledge Base → Discovery Engine Data Store | **10/14 (71%)** | No description; vector store/embedding model abstracted away |
| SageMaker Endpoint → Vertex AI Endpoint | **12/14 (86%)** | No endpoint status; no endpoint config name |
| Bedrock Agent → Vertex AI Reasoning Engine (MVP) | **11/15 (73%)** | No agent status; instructions/model/guardrails embedded in code, not API fields |
| Bedrock Knowledge Base → Vertex AI RAG Corpus (MVP) | **13/14 (93%)** | Vector store abstracted; GCP adds corpus status + embedding model exposure |

### Structural Differences

1. **Resource Identifiers:** AWS uses ARNs (`arn:aws:bedrock:...`), GCP uses resource paths (`projects/.../agents/...`).

2. **Agent ↔ Runtime Linkage:** In AWS, the Bedrock Agent and AgentCore Runtime are independent resources. In GCP, the Dialogflow CX Agent and Agent Builder Engine are explicitly linked.

3. **Guardrails:** AWS uses a standalone Guardrails resource with ID and version. GCP uses inline RAI category filters with severity levels — no separate guardrail resource.

4. **Foundation Model:** AWS Bedrock exposes rich model metadata (provider, modalities, lifecycle, streaming). GCP publisher model API returns only `name`, `versionId`, `launchStage`, `publisherModelTemplate`.

5. **Versioning:** AWS AgentCore has explicit agent versions. GCP Agent Builder engines don't have a versioning concept.

6. **Knowledge Base Infrastructure:** AWS exposes the underlying vector store (OpenSearch) and embedding model (Titan) as explicit fields. GCP Discovery Engine manages these internally — no equivalent fields in the API.

7. **Description field:** Exists on Dialogflow CX Agents (confirmed writable via PATCH) but NOT on Discovery Engine Data Stores or Agent Builder Engines.

8. **Endpoint Types:** AWS SageMaker has a single endpoint type. Azure separates endpoints into Model Deployment (CognitiveServices — for LLMs) and ML Online Endpoint (MachineLearning — for traditional ML and agents). GCP unifies both under Vertex AI Endpoint — no distinction between LLM and ML endpoints at the resource level.

9. **Endpoint Config:** AWS SageMaker has a separate Endpoint Config resource (`EndpointConfigName`). GCP Vertex AI embeds deployment configuration directly on the endpoint resource — no separate config object.

10. **Reasoning Engine vs Bedrock Agent:** AWS Bedrock agents expose instructions, foundation model, and guardrails as direct API fields. GCP reasoning engines are code-first — the agent logic (model choice, instructions, tool use) is embedded in deployed Python code, not exposed as discrete API fields. GCP instead surfaces framework metadata (`agentFramework`, `classMethods`, `effectiveIdentity`) that AWS does not have.

11. **RAG Corpus vs Bedrock Knowledge Base:** AWS exposes the vector store backend (OpenSearch ARN) as a discrete field. GCP RAG corpora manage the vector store internally (`ragManagedDb`) — no ARN equivalent. However, GCP exposes the embedding model endpoint directly and provides a `corpusStatus.state` field for health monitoring, which AWS knowledge bases lack. RAG files in GCP are explicit child resources of a corpus with their own status; AWS knowledge base documents are a more opaque sub-resource.
