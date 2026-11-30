# Endpoint Gap Fields — Derivation Analysis

Can the gap fields identified in the endpoint parity analysis be derived from alternative GCP APIs?

---

## Summary

| # | Gap Field | Derivable? | Source | Status Change |
|---|-----------|-----------|--------|---------------|
| 1 | Description | **Yes — field exists** | Vertex AI Endpoints API (`description` field) | Gap → **On Parity** |
| 2 | Endpoint health status | **Yes — from monitoring** | Cloud Monitoring API (`prediction/online/*` metrics) | Gap → **Derivable** |
| 3 | Lifecycle state (Running) | **Yes — from deployed models** | Vertex AI Endpoints API (`deployedModels` array length) | Gap → **Derivable** |
| 4 | Parent workspace/account | **No** | Structural difference — GCP is project-scoped | Remains **Structural Gap** |
| 5 | Authentication mode | **No** | Structural — always IAM on GCP | Remains **Structural Gap** |
| 6 | Endpoint config name | **Partial — inline data** | `deployedModels[].dedicatedResources` (when deployed) | Gap → **Partial** |
| 7 | Model name/version on endpoint | **Yes — when deployed** | `deployedModels[].model` resource path + Model Registry API | Gap → **Derivable** |

**Result: 4 of 7 gaps are closeable or derivable. 1 is partially closeable. 2 are structural differences that cannot be bridged.**

---

## 1. Description — CLOSEABLE (Field Exists)

**Gap:** Azure ML endpoints have a `description` field ("House price prediction endpoint"). We originally reported this as unavailable on GCP.

**Finding:** The `description` field **does exist** on Vertex AI Endpoints. It was simply never set during creation. We confirmed this by successfully setting descriptions on both endpoints:

```bash
# PATCH request to set description
curl -X PATCH \
  "https://REGION-aiplatform.googleapis.com/v1/projects/PROJECT/locations/REGION/endpoints/ENDPOINT_ID?updateMask=description" \
  -H "Authorization: Bearer $TOKEN" \
  -d '{"description": "Sentiment analysis endpoint for GCP ops"}'
```

**Verified results:**
- `ops-sentiment-endpoint` → `"Sentiment analysis endpoint for GCP ops"`
- `llama-3-1-endpoint` → `"Llama 3.1 8B Instruct open-source LLM endpoint"`

**For AI Defense:** This field is now returned by the standard Endpoints API — no additional API call needed. AI Defense can read it directly from the endpoint resource.

---

## 2. Endpoint Health Status — DERIVABLE (Cloud Monitoring)

**Gap:** AWS and Azure expose `Endpoint status: Healthy` as a top-level field. Vertex AI Endpoints have no equivalent field.

**Finding:** Health can be derived by combining two data sources:

### Source A: Deployed Models Array (Endpoint API)

| Condition | Derived Status |
|-----------|---------------|
| `deployedModels` array has entries | Model deployed — endpoint is serving |
| `deployedModels` array is empty | No model deployed — endpoint is idle |
| Endpoint resource exists | Endpoint created |
| Endpoint resource gone | Endpoint deleted |

### Source B: Cloud Monitoring Metrics (when model is deployed)

| Metric | What It Tells You | Labels |
|--------|-------------------|--------|
| `prediction/online/replicas` | Active serving replicas (>0 = running) | `deployed_model_id`, `endpoint_display_name` |
| `prediction/online/error_count` | Prediction errors (high = unhealthy) | `deployed_model_id`, `endpoint_display_name` |
| `prediction/online/response_count` | Response codes (200 = healthy, 5xx = failing) | `deployed_model_id`, `response_code` |
| `prediction/online/machine_count` | Serving machines (>0 = running) | `deployed_model_id`, `endpoint_display_name` |
| `prediction/online/target_replicas` | Expected replicas (compare with actual) | `deployed_model_id`, `endpoint_display_name` |

### Derivation Logic

```
IF deployedModels.length == 0:
    status = "Idle" (no model deployed)
ELIF replicas > 0 AND error_rate < threshold:
    status = "Healthy"
ELIF replicas > 0 AND error_rate >= threshold:
    status = "Degraded"
ELIF replicas == 0 AND target_replicas > 0:
    status = "Scaling" (starting up)
```

**Limitation:** Metrics only exist when a model is actively deployed. Our endpoints currently have 0 deployed models (cost savings), so no monitoring data is generated. This is expected — an endpoint with no deployed model has no health to report.

**For AI Defense:** Requires a two-step fetch: (1) Endpoint API for `deployedModels` presence, (2) Cloud Monitoring API for granular health. This is more work than the single `status: Healthy` field on AWS/Azure, but the data IS available.

---

## 3. Lifecycle State — DERIVABLE (Endpoint API)

**Gap:** Azure ML endpoints expose `Lifecycle state: Running`. GCP has no equivalent field.

**Finding:** Lifecycle state maps directly to the `deployedModels` array:

| Condition | Derived Lifecycle State | Azure/AWS Equivalent |
|-----------|------------------------|---------------------|
| `deployedModels.length > 0` | **Running** — actively serving predictions | Running |
| `deployedModels.length == 0` | **Stopped** — endpoint exists but idle | *(no equivalent — Azure endpoints always have deployments)* |
| Endpoint resource exists | **Created** | Created |

**For AI Defense:** No additional API call needed — the `deployedModels` array is already in the standard endpoint response. A simple `length > 0` check derives the lifecycle state.

---

## 4. Parent Workspace/Account — STRUCTURAL GAP

**Gap:** Azure ML endpoints live under a `workspace` (e.g., `azureml-workspace`). Azure CognitiveServices deployments live under an `account` (e.g., `manutrip-3484-resource`).

**Finding:** This is a fundamental architectural difference. GCP Vertex AI endpoints are **project-scoped** — they belong directly to a GCP project, not to an intermediate workspace or account resource.

| Azure | GCP |
|-------|-----|
| Subscription → Resource Group → Workspace → Endpoint | Project → Region → Endpoint |

The **Project ID** (`gcp-gcpmanupmplaygr-nprd-56436`) is the closest organizational equivalent, but it's already captured as a metadata field, not a parent resource.

**For AI Defense:** Map the GCP project to the "parent" concept. The hierarchy is flatter, but the ownership boundary is the same.

---

## 5. Authentication Mode — STRUCTURAL GAP

**Gap:** Azure ML endpoints expose `Authentication mode: Key` (with options: Key, Token, AAD).

**Finding:** GCP Vertex AI endpoints always use **IAM-based authentication** (OAuth Bearer tokens). There is no configurable authentication mode per endpoint — it's always IAM. This is a platform-level design choice, not a missing field.

**For AI Defense:** Can be represented as a constant: `Authentication: IAM` for all GCP Vertex AI endpoints. It's not a gap in data — it's that GCP has one auth mechanism (IAM) vs Azure's three (Key/Token/AAD).

---

## 6. Endpoint Config Name — PARTIALLY DERIVABLE

**Gap:** AWS SageMaker has a separate `EndpointConfig` resource (`ai-defense-demo-inference-config`) that defines machine type, scaling, and model associations.

**Finding:** GCP doesn't have a separate config resource. Instead, configuration is **inline** in the `deployedModels` array:

```json
{
  "deployedModels": [{
    "id": "1234",
    "model": "projects/.../models/7311357050280214528",
    "displayName": "llama-3-1-8b-instruct",
    "dedicatedResources": {
      "machineSpec": {
        "machineType": "g2-standard-12",
        "acceleratorType": "NVIDIA_L4",
        "acceleratorCount": 1
      },
      "minReplicaCount": 1,
      "maxReplicaCount": 1
    }
  }]
}
```

**When deployed:** The machine type, accelerator, and scaling config are all available — just at a different path. There's no "config name" because there's no separate config resource.

**When undeployed:** No configuration is stored on the endpoint — it was attached to the now-removed deployment.

**For AI Defense:** Can surface the `dedicatedResources` block as the "endpoint configuration" when a model is deployed. There's no single-string config name, but the structured data is richer than just a name.

---

## 7. Model Name/Version on Endpoint — DERIVABLE (When Deployed)

**Gap:** Azure CognitiveServices shows `Model name: gpt-5-mini` and `Model version: 2025-08-07` directly on the deployment.

**Finding:** When a model is deployed to a Vertex AI endpoint, the `deployedModels` array contains:

- `deployedModels[].model` — Full model resource path (e.g., `projects/938599591022/locations/us-central1/models/7311357050280214528`)
- `deployedModels[].displayName` — Model display name

From the model resource path, AI Defense can:
1. Parse the model ID from the path
2. Call the Model Registry API to get full model details (name, version, source type, container info)

Additionally, our Llama endpoint uses **labels** (`model-family=llama`, `publisher=meta`, `model-type=open-source`) to provide quick model metadata without needing a second API call.

**For AI Defense:** Two-step derivation: (1) read `deployedModels[].model` from endpoint, (2) resolve to model name/version via Model Registry API. Labels provide a fast-path alternative.

---

## Updated Parity Scores (After Derivation)

### Before vs After

| Mapping | Original Score | After Derivation | Change |
|---------|---------------|-----------------|--------|
| Azure ML Online Endpoint → Vertex AI | 11/17 (65%) | **14/17 (82%)** | +3 fields |
| Azure CognitiveServices → Vertex AI | 10/14 (71%) | **12/14 (86%)** | +2 fields |
| AWS SageMaker → Vertex AI | 10/12 (83%) | **11/12 (92%)** | +1 field |

### Field-by-Field Score Changes

| Gap Field | Azure ML | Azure CS | AWS SM | Resolution |
|-----------|----------|----------|--------|------------|
| Description | Gap → **Parity** | — | — | Field exists, was just unset |
| Health status | Gap → **Derivable** | Gap → **Derivable** | Gap → **Derivable** | Cloud Monitoring + deployedModels |
| Lifecycle state | Gap → **Derivable** | — | — | deployedModels.length > 0 |
| Parent workspace | Remains **Gap** | Remains **Gap** | — | Structural — project-scoped |
| Auth mode | Remains **Gap** | — | — | Structural — always IAM |
| Config name | — | — | Remains **Gap** | Structural — inline config |
| Model name/version | — | Gap → **Derivable** | — | deployedModels[].model + labels |

---

## Fetch Script Enhancement

The existing `fetch_endpoints.sh` can be enhanced to pull derivable fields. The key additions would be:

1. **Description** — Already returned by the Endpoint API (now set)
2. **Health** — Query `monitoring.googleapis.com/v3/projects/PROJECT/timeSeries` with filter `metric.type = "aiplatform.googleapis.com/prediction/online/replicas"` when `deployedModels.length > 0`
3. **Lifecycle** — Derive from `deployedModels` array length in existing response
4. **Model name** — Resolve `deployedModels[].model` path via Model Registry API when deployed

---

## Conclusion

The majority of endpoint gaps (4 of 7) are **closeable or derivable** through existing GCP APIs — they just require knowing where to look:

- **1 field was a false gap** — `description` exists and was simply never set
- **3 fields are derivable** — health (via Cloud Monitoring), lifecycle state and model name/version (via `deployedModels` array)
- **1 field is partially derivable** — endpoint config data exists inline when deployed
- **2 fields are true structural gaps** — parent workspace hierarchy and authentication mode are fundamental GCP vs AWS/Azure design differences

For AI Defense's GCP connector, the implication is: the raw Endpoint API is sparse, but combining it with Cloud Monitoring metrics and Model Registry lookups covers most of what AWS/Azure expose natively.
