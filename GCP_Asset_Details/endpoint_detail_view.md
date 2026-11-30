# GCP Endpoint Assets — Detail Views

Extracted from GCP APIs, organized to mirror the AI Defense inventory detail view layout.

> **Fetch script:** Run `./fetch_endpoints.sh` to refresh. Add `--json` for raw API responses.

---

## 1. ops-sentiment-endpoint — Custom ML Endpoint

*GCP equivalent of Azure ML Online Endpoint (`sklearn-house-price-endpoint`) and AWS SageMaker Endpoint (`ai-defense-demo-inference`)*

### `ops-sentiment-endpoint` &nbsp; `Vertex AI Endpoint` &nbsp; `GCP : Vertex AI` &nbsp; `us-central1`

---

#### Metadata

| Field | Value |
|-------|-------|
| Project Number | `938599591022` |
| Project ID | `gcp-gcpmanupmplaygr-nprd-56436` |

#### Asset Details

| Field | Value |
|-------|-------|
| Endpoint Display Name | ops-sentiment-endpoint |
| Description | Sentiment analysis endpoint for GCP ops |
| Endpoint ID | `5907724904307884032` |
| Endpoint Resource Name | `projects/938599591022/locations/us-central1/endpoints/5907724904307884032` |
| Predict URL | `https://us-central1-aiplatform.googleapis.com/v1/projects/938599591022/locations/us-central1/endpoints/5907724904307884032:predict` |
| Deployed Models | 0 (stopped — model undeployed to save costs) |
| Lifecycle State (derived) | Stopped (`deployedModels.length == 0`) |

#### Configuration

| Field | Value |
|-------|-------|
| Created | `2026-09-28T13:10:49Z` |
| Last Updated | `2026-09-28T14:30:51Z` |
| Authentication | IAM-based (Bearer token) |
| Associated Model | `ops-sentiment-classifier` (ID: `1532535040922091520`) — when deployed |
| Machine Type | `e2-standard-2` — when deployed |

#### Derivable Fields (available on AWS/Azure, derivable on GCP)

| Field | AWS/Azure Value | GCP Derivation | Source |
|-------|----------------|---------------|--------|
| Endpoint status | Healthy | `deployedModels.length > 0` + Cloud Monitoring `prediction/online/replicas` + `error_count` → Healthy/Degraded/Idle | Endpoint API + Cloud Monitoring API |
| Health metrics | — | `replicas`, `error_count`, `response_count`, `machine_count` per endpoint | `monitoring.googleapis.com/v3/projects/PROJECT/timeSeries` |

#### Structural Differences (not derivable)

| Field | AWS/Azure Value | GCP Status |
|-------|----------------|------------|
| Parent workspace | azureml-workspace | N/A — project-scoped (Project ID is the equivalent) |
| Authentication mode | Key | Always IAM (no configurable mode) |
| Endpoint config name | ai-defense-demo-inference-config | N/A — config is inline on `deployedModels[].dedicatedResources` |

---

## 2. llama-3-1-endpoint — Open-Source LLM Endpoint

*GCP equivalent of Azure CognitiveServices Model Deployments (`gpt-5-mini-1`, `text-embedding-3-large`)*

### `llama-3-1-endpoint` &nbsp; `Vertex AI Endpoint` &nbsp; `GCP : Vertex AI` &nbsp; `us-central1`

---

#### Metadata

| Field | Value |
|-------|-------|
| Project Number | `938599591022` |
| Project ID | `gcp-gcpmanupmplaygr-nprd-56436` |

#### Asset Details

| Field | Value |
|-------|-------|
| Endpoint Display Name | llama-3-1-endpoint |
| Description | Llama 3.1 8B Instruct open-source LLM endpoint |
| Endpoint ID | `1274083837697064960` |
| Endpoint Resource Name | `projects/938599591022/locations/us-central1/endpoints/1274083837697064960` |
| Predict URL | `https://us-central1-aiplatform.googleapis.com/v1/projects/938599591022/locations/us-central1/endpoints/1274083837697064960:predict` |
| Deployed Models | 0 (stopped — model undeployed to save costs) |
| Lifecycle State (derived) | Stopped (`deployedModels.length == 0`) |
| Labels | `model-type=open-source`, `model-family=llama`, `publisher=meta` |

#### Configuration

| Field | Value |
|-------|-------|
| Created | `2026-09-29T12:44:33Z` |
| Last Updated | `2026-09-29T12:44:35Z` |
| Authentication | IAM-based (Bearer token) |
| Associated Model | `llama-3-1-8b-instruct` (ID: `7311357050280214528`) — when deployed |
| Machine Type | `g2-standard-12` + NVIDIA L4 GPU — when deployed |

#### Derivable Fields

| Field | Azure Value | GCP Derivation | Source |
|-------|------------|---------------|--------|
| Endpoint status | Healthy | `deployedModels.length > 0` + Cloud Monitoring metrics | Endpoint API + Cloud Monitoring API |
| Model name (on endpoint) | gpt-5-mini | Labels (`model-family=llama`) + `deployedModels[].model` path (when deployed) | Endpoint API + Model Registry API |
| Model version (on endpoint) | 2025-08-07 | Resolve `deployedModels[].model` → Model Registry API for version | Two-step derivation |

#### Structural Differences

| Field | Azure Value | GCP Status |
|-------|------------|------------|
| Parent account | manutrip-3484-resource | N/A — project-scoped (Project ID is the equivalent) |

---

## Side-by-Side: AWS/Azure vs GCP

### Azure ML Online Endpoint → Vertex AI Endpoint (Custom)

| Field | Azure (`sklearn-house-price-endpoint`) | GCP (`ops-sentiment-endpoint`) |
|-------|---------------------------------------|-------------------------------|
| **Name** | sklearn-house-price-endpoint | ops-sentiment-endpoint |
| **Type** | ML online endpoint | Vertex AI Endpoint |
| **ID / Resource** | ARM resource ID (long path) | `projects/938599591022/.../endpoints/5907724904307884032` |
| **Status** | Healthy | Derivable (Cloud Monitoring + deployedModels) |
| **Scoring URL** | `https://...eastus.inference.ml.azure.com/score` | `https://us-central1-aiplatform.googleapis.com/v1/.../endpoints/...:predict` |
| **Workspace / Project** | azureml-workspace | gcp-gcpmanupmplaygr-nprd-56436 |
| **Auth** | Key | IAM (Bearer token) |
| **Lifecycle** | Running | Stopped (derived: `deployedModels.length == 0`) |
| **Created** | Sep 11, 2026 | Sep 28, 2026 |
| **Description** | House price prediction endpoint | Sentiment analysis endpoint for GCP ops |
| **Public network** | Enabled | *(IAM-controlled)* |

### Azure CognitiveServices Deployment → Vertex AI Endpoint (LLM)

| Field | Azure (`gpt-5-mini-1`) | GCP (`llama-3-1-endpoint`) |
|-------|------------------------|---------------------------|
| **Name** | gpt-5-mini-1 | llama-3-1-endpoint |
| **Type** | Model deployment | Vertex AI Endpoint |
| **ID / Resource** | ARM resource ID | `projects/938599591022/.../endpoints/1274083837697064960` |
| **Status** | Healthy | Derivable (Cloud Monitoring + deployedModels) |
| **Parent** | manutrip-3484-resource | gcp-gcpmanupmplaygr-nprd-56436 (project) |
| **Model name** | gpt-5-mini | labels: `model-family=llama` + `deployedModels[].model` (when deployed) |
| **Model version** | 2025-08-07 | Derivable via Model Registry API (from `deployedModels[].model` path) |
| **Created** | Aug 27, 2026 | Sep 29, 2026 |
| **Relationship map** | 5-node chain (model → account → deployments) | endpoint → model (when deployed) |

### AWS SageMaker Endpoint → Vertex AI Endpoint (Custom)

| Field | AWS (`ai-defense-demo-inference`) | GCP (`ops-sentiment-endpoint`) |
|-------|-----------------------------------|-------------------------------|
| **Name** | ai-defense-demo-inference | ops-sentiment-endpoint |
| **Type** | SageMaker endpoint | Vertex AI Endpoint |
| **ARN / Resource** | `arn:aws:sagemaker:us-east-1:...:endpoint/ai-defense-demo-inference` | `projects/938599591022/.../endpoints/5907724904307884032` |
| **Status** | Healthy | Derivable (Cloud Monitoring + deployedModels) |
| **Created** | Mar 24, 2026 | Sep 28, 2026 |
| **Last modified** | Sep 30, 2026 | Sep 28, 2026 |
| **Config** | `ai-defense-demo-inference-config` (separate resource) | Inline in `deployedModels` array |
| **Tags** | Environment: demo, Project: ai-defense-de... | *(no tags on this endpoint)* |
