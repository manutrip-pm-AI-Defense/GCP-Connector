# Endpoint Asset Type — AWS/Azure vs GCP Parity Analysis

Field-by-field mapping between AWS/Azure endpoint types (as seen in AI Defense inventory) and their GCP equivalents.

**Source screenshots:** 4 endpoint types from AI Defense inventory
**GCP endpoints:** 2 Vertex AI Endpoints

### Type Mapping

| # | AWS/Azure Endpoint Type | Example | GCP Equivalent | GCP Asset |
|---|------------------------|---------|----------------|-----------|
| 1 | Azure ML Online Endpoint | `sklearn-house-price-endpoint` | Vertex AI Endpoint (custom model) | `ops-sentiment-endpoint` |
| 2 | Azure CognitiveServices Model Deployment (embedding) | `text-embedding-3-large` | Vertex AI Endpoint (open-source) | `llama-3-1-endpoint` |
| 3 | Azure CognitiveServices Model Deployment (LLM) | `gpt-5-mini-1` | Vertex AI Endpoint (open-source) | `llama-3-1-endpoint` |
| 4 | AWS SageMaker Endpoint | `ai-defense-demo-inference` | Vertex AI Endpoint (custom model) | `ops-sentiment-endpoint` |

> In AWS/Azure, different services create structurally different endpoint types (SageMaker vs Azure ML vs CognitiveServices). In GCP, **all model serving goes through a single Vertex AI Endpoints API**, regardless of model type. This simplifies the API surface but means less type-specific metadata.

---

## 1. Azure ML Online Endpoint → Vertex AI Endpoint (Custom Model)

**Azure:** `sklearn-house-price-endpoint` — ML model deployed via Azure ML
**GCP:** `ops-sentiment-endpoint` — sklearn model deployed via Vertex AI

### Header Fields

| Azure Field | Azure Value | GCP Equivalent Field | GCP Value | Parity |
|-------------|-----------|---------------------|-----------|--------|
| Asset Name | `sklearn-house-price-endpoint` | Display Name | `ops-sentiment-endpoint` | Yes |
| Type Tag | `ML online endpoint` | Type | `Vertex AI Endpoint` | Equivalent |
| Cloud Tag | `Azure : MachineLearning` | Cloud Tag | `GCP : Vertex AI` | Equivalent |
| Region Tag | `eastus` | Region | `us-central1` | Equivalent |

### Metadata

| Azure Field | Azure Value | GCP Equivalent Field | GCP Value | Parity |
|-------------|-----------|---------------------|-----------|--------|
| Subscription ID | `0cb5cb40-8e2d-421e-a4f1-580388da5bfe` | Project Number | `938599591022` | Yes |
| Subscription Name | `Manu_Azure_Account` | Project ID | `gcp-gcpmanupmplaygr-nprd-56436` | Yes |

### Asset Details

| Azure Field | Azure Value | GCP Equivalent Field | GCP Value | Parity |
|-------------|-----------|---------------------|-----------|--------|
| Description | House price prediction endpoint | Description | `Sentiment analysis endpoint for GCP ops` | Yes — field exists, was simply unset. Now set via PATCH |
| Endpoint name | `sklearn-house-price-endpoint` | Display Name | `ops-sentiment-endpoint` | Yes |
| Endpoint status | Healthy | Deployed Models count + Cloud Monitoring | `0 (stopped)` / `replicas > 0 = Healthy` | Derivable — Cloud Monitoring exposes `prediction/online/replicas`, `error_count`, `response_count` per endpoint. Combined with `deployedModels` array: `deployed + replicas > 0 + low errors = Healthy` |
| Parent workspace | `azureml-workspace` | — | N/A | Gap — GCP endpoints are project-scoped, not workspace-scoped |
| Authentication mode | Key | Authentication | IAM-based (Bearer token) | Structural difference — Azure uses API keys, GCP uses IAM/OAuth |
| Scoring URI | `https://sklearn-house-price-endpoint.eastus.inference.ml.azure.com/score` | Predict URL | `https://us-central1-aiplatform.googleapis.com/v1/projects/.../endpoints/5907724904307884032:predict` | Yes — different URL format |
| Lifecycle state | Running | Deployed Models array | `deployedModels.length > 0 = Running` | Derivable — `deployedModels` array length maps to lifecycle: >0 = Running, 0 = Stopped |
| Creation time | Sep 11, 2026 | Created | `2026-09-28T13:10:49Z` | Yes |
| Last modified date | Sep 14, 2026 | Last Updated | `2026-09-28T14:30:51Z` | Yes |
| ARM resource ID | `/subscriptions/.../onlineEndpoints/sklearn-house-price-endpoint` | Resource Name | `projects/938599591022/locations/us-central1/endpoints/5907724904307884032` | Yes — different format |

### Configuration

| Azure Field | Azure Value | GCP Equivalent Field | GCP Value | Parity |
|-------------|-----------|---------------------|-----------|--------|
| Public network access | Enabled | — | N/A (IAM-controlled) | Structural difference — GCP uses IAM for access control, not network-level toggles on the endpoint |

### Asset Relationship Map

| Azure | GCP |
|-------|-----|
| `azureml-workspace` → `sklearn-house-price-endpoint` | No relationship map when model is undeployed. When deployed: endpoint → model link via `deployedModels` array |

### Summary

| Category | Fields on parity | Gaps |
|----------|-----------------|------|
| Header | 4/4 | — |
| Metadata | 2/2 | — |
| Asset Details | 8/10 | Description now on parity, health status derivable (Cloud Monitoring), lifecycle state derivable (deployedModels). Remaining: no workspace (structural), no auth mode (structural) |
| Configuration | 0/1 | No public network access toggle |
| **Total** | **14/17 (82%)** | **3 remaining gaps** (2 structural + 1 config) |

---

## 2. Azure CognitiveServices Model Deployment → Vertex AI Endpoint (LLM/Embedding)

**Azure:** `gpt-5-mini-1` and `text-embedding-3-large` — model deployments under a CognitiveServices account
**GCP:** `llama-3-1-endpoint` — open-source LLM endpoint on Vertex AI

### Header Fields

| Azure Field | Azure Value | GCP Equivalent Field | GCP Value | Parity |
|-------------|-----------|---------------------|-----------|--------|
| Asset Name | `gpt-5-mini-1` | Display Name | `llama-3-1-endpoint` | Yes |
| Type Tag | `Model deployment` | Type | `Vertex AI Endpoint` | Equivalent |
| Cloud Tag | `Azure : CognitiveServices` | Cloud Tag | `GCP : Vertex AI` | Equivalent |
| Region Tag | `westus3` | Region | `us-central1` | Equivalent |

### Metadata

| Azure Field | Azure Value | GCP Equivalent Field | GCP Value | Parity |
|-------------|-----------|---------------------|-----------|--------|
| Subscription ID | `0cb5cb40-...` | Project Number | `938599591022` | Yes |
| Subscription Name | `Manu_Azure_Account` | Project ID | `gcp-gcpmanupmplaygr-nprd-56436` | Yes |

### Asset Details

| Azure Field | Azure Value | GCP Equivalent Field | GCP Value | Parity |
|-------------|-----------|---------------------|-----------|--------|
| Endpoint name | `gpt-5-mini-1` | Display Name | `llama-3-1-endpoint` | Yes |
| ARM resource ID | `/subscriptions/.../deployments/gpt-5-mini-1` | Resource Name | `projects/938599591022/.../endpoints/1274083837697064960` | Yes — different format |
| Endpoint status | Healthy | Deployed Models + Cloud Monitoring | `deployedModels.length + replicas/error_count` | Derivable — same approach as Azure ML mapping |
| Parent account | `manutrip-3484-resource` | — | N/A | Gap — GCP endpoints are project-scoped, not account-scoped |

### Configuration

| Azure Field | Azure Value | GCP Equivalent Field | GCP Value | Parity |
|-------------|-----------|---------------------|-----------|--------|
| Model name | `gpt-5-mini` | Labels + deployedModels[].model | `model-family=llama` (labels) / `deployedModels[].model` path (when deployed) | Derivable — labels provide quick lookup; `deployedModels[].model` resource path resolves to full model name via Model Registry API |
| Model version | `2025-08-07` | Model Registry API (via deployedModels[].model) | Version on model resource | Derivable — two-step: read model path from endpoint → call Model Registry for version. Not on endpoint directly |
| Creation time | Aug 27, 2026 | Created | `2026-09-29T12:44:33Z` | Yes |
| Last modified date | Aug 27, 2026 | Last Updated | `2026-09-29T12:44:35Z` | Yes |

### Asset Relationship Map

| Azure | GCP |
|-------|-----|
| `gpt-5-mini-1` → `manutrip-3484-r...` → `manutrip-3484` → `text-embedding-...` → `gpt-5-mini` (5-node chain showing account → deployment relationships) | No relationship chain. When deployed: `llama-3-1-endpoint` → `llama-3-1-8b-instruct` (endpoint → model) |

### Summary

| Category | Fields on parity | Gaps |
|----------|-----------------|------|
| Header | 4/4 | — |
| Metadata | 2/2 | — |
| Asset Details | 3/4 | Health status derivable (Cloud Monitoring). Remaining: no parent account (structural) |
| Configuration | 4/4 | Model name derivable (labels + deployedModels path), version derivable (Model Registry API) |
| **Total** | **13/14 (93%)** | **1 remaining gap** (structural — parent account) |

---

## 3. AWS SageMaker Endpoint → Vertex AI Endpoint

**AWS:** `ai-defense-demo-inference` — SageMaker inference endpoint
**GCP:** `ops-sentiment-endpoint` — Vertex AI custom model endpoint

### Header Fields

| AWS Field | AWS Value | GCP Equivalent Field | GCP Value | Parity |
|-----------|----------|---------------------|-----------|--------|
| Asset Name | `ai-defense-demo-inference` | Display Name | `ops-sentiment-endpoint` | Yes |
| Type Tag | `SageMaker endpoint` | Type | `Vertex AI Endpoint` | Equivalent |
| Cloud Tag | `AWS : SageMaker` | Cloud Tag | `GCP : Vertex AI` | Equivalent |
| Region Tag | `us-east-1` | Region | `us-central1` | Equivalent |

### Metadata

| AWS Field | AWS Value | GCP Equivalent Field | GCP Value | Parity |
|-----------|----------|---------------------|-----------|--------|
| Subscription ID | `631721122055` | Project Number | `938599591022` | Yes |
| Subscription Name | `QA Account - DND` | Project ID | `gcp-gcpmanupmplaygr-nprd-56436` | Yes |

### Asset Details

| AWS Field | AWS Value | GCP Equivalent Field | GCP Value | Parity |
|-----------|----------|---------------------|-----------|--------|
| Endpoint name | `ai-defense-demo-inference` | Display Name | `ops-sentiment-endpoint` | Yes |
| Endpoint ARN | `arn:aws:sagemaker:us-east-1:631721122055:endpoint/ai-defense-demo-inference` | Resource Name | `projects/938599591022/locations/us-central1/endpoints/5907724904307884032` | Yes — different format |
| Endpoint status | Healthy | Deployed Models + Cloud Monitoring | `deployedModels.length + replicas/error_count` | Derivable — same approach as other mappings |

### Configuration

| AWS Field | AWS Value | GCP Equivalent Field | GCP Value | Parity |
|-----------|----------|---------------------|-----------|--------|
| Creation time | Mar 24, 2026 | Created | `2026-09-28T13:10:49Z` | Yes |
| Last modified date | Sep 30, 2026 | Last Updated | `2026-09-28T14:30:51Z` | Yes |
| Endpoint config name | `ai-defense-demo-inference-config` | — | N/A | Gap — GCP has no separate endpoint configuration resource. Config (machine type, scaling) is set per deployed model inside the endpoint |

### Summary

| Category | Fields on parity | Gaps |
|----------|-----------------|------|
| Header | 4/4 | — |
| Metadata | 2/2 | — |
| Asset Details | 3/3 | Health status now derivable (Cloud Monitoring) |
| Configuration | 2/3 | No endpoint config name (config is inline on deployed models — partial) |
| **Total** | **11/12 (92%)** | **1 remaining gap** (structural — inline config vs separate resource) |

---

## Overall Parity Summary

> See [endpoint_gap_derivation.md](endpoint_gap_derivation.md) for full derivation analysis of each gap field.

### Before Derivation Analysis

| Endpoint Type Mapping | Original Score | Key Gaps |
|----------------------|---------------|----------|
| Azure ML Online Endpoint → Vertex AI Endpoint | 11/17 (65%) | No description, health status, workspace, lifecycle state, auth mode |
| Azure CognitiveServices Deployment → Vertex AI Endpoint | 10/14 (71%) | No health status, parent account, model name/version on endpoint |
| AWS SageMaker Endpoint → Vertex AI Endpoint | 10/12 (83%) | No health status, no endpoint config resource |

### After Derivation Analysis

| Endpoint Type Mapping | Updated Score | Remaining Gaps |
|----------------------|--------------|----------------|
| Azure ML Online Endpoint → Vertex AI Endpoint | **14/17 (82%)** | Parent workspace (structural), auth mode (structural), public network access |
| Azure CognitiveServices Deployment → Vertex AI Endpoint | **13/14 (93%)** | Parent account (structural) |
| AWS SageMaker Endpoint → Vertex AI Endpoint | **11/12 (92%)** | Endpoint config name (structural — inline config) |

### What Changed

| Gap Field | Resolution | API Source |
|-----------|-----------|------------|
| **Description** | **Closed** — field exists on Vertex AI Endpoints, was simply never set | Endpoint API (`description` field via PATCH) |
| **Health status** | **Derivable** — no single field, but metrics + deployed models state give same info | Cloud Monitoring (`prediction/online/replicas`, `error_count`, `response_count`) |
| **Lifecycle state** | **Derivable** — mapped from deployed models array | Endpoint API (`deployedModels.length > 0 = Running`) |
| **Model name/version** | **Derivable** — from deployed model resource path + labels | Endpoint API (`deployedModels[].model`) → Model Registry API |

### Remaining Structural Differences

1. **Unified endpoint API:** GCP uses a single Vertex AI Endpoints API for all model types. AWS/Azure have separate services with type-specific fields. Simpler API surface, fewer type-specific metadata fields.

2. **Health status requires derivation:** AWS/Azure expose a single `status: Healthy` field. GCP requires combining `deployedModels` array presence with Cloud Monitoring metrics (`replicas`, `error_count`, `response_count`). The data IS available, but AI Defense must fetch from two APIs.

3. **Configuration is inline, not a separate resource:** AWS SageMaker has a separate `EndpointConfig` resource. GCP embeds config in the `deployedModels` array — richer data, but only present when a model is actively deployed.

4. **Parent hierarchy is flatter:** Azure has workspace/account intermediate resources. GCP endpoints are project-scoped directly. The Project ID is the closest equivalent.

5. **Authentication is always IAM:** Azure offers Key/Token/AAD per endpoint. GCP uses IAM universally — a constant, not a gap in data.

6. **Labels as metadata enrichment:** GCP labels (`model-type=open-source`, `model-family=llama`, `publisher=meta`) complement the API-level gaps by providing custom metadata that helps AI Defense categorize endpoints.
