# Model Asset Type — AWS/Azure vs GCP Parity Analysis

Field-by-field mapping between AWS/Azure model types (as seen in AI Defense inventory) and their GCP equivalents.

**Source screenshots:** 3 model types from AI Defense inventory
**GCP models:** 3 models in Vertex AI Model Registry + Publisher Models

### Type Mapping

| # | AWS/Azure Model Type | Example | GCP Equivalent | GCP Asset |
|---|---------------------|---------|----------------|-----------|
| 1 | Bedrock imported model | `llama-4-maverick` | Vertex AI uploaded model | `llama-3-1-8b-instruct` |
| 2 | Bedrock foundation model | `Claude Sonnet 4.5` | Vertex AI publisher model | `Gemini 2.5 Flash` |
| 3 | Azure Foundry Referenced Model | `gpt-5.4-nano` | Vertex AI publisher model | `Gemini 2.5 Flash` |

> GCP also has a custom container model (`ops-sentiment-classifier`) — a user-built sklearn model, not an imported foundation model. It has no direct equivalent in the screenshots but is documented for completeness.

---

## 1. Bedrock Imported Model (AWS) → Vertex AI Uploaded Model (GCP)

**AWS:** `llama-4-maverick` — a Llama 4 model imported into Bedrock
**GCP:** `llama-3-1-8b-instruct` — a Llama 3.1 model uploaded to Vertex AI via vLLM container

### Header Fields

| AWS Field | AWS Value | GCP Equivalent Field | GCP Value | Parity |
|-----------|----------|---------------------|-----------|--------|
| Asset Name | `llama-4-maverick` | Display Name | `llama-3-1-8b-instruct` | Yes |
| Type Tag | `Bedrock imported model` | Source Type | `CUSTOM` | Partial — GCP marks all uploaded models as CUSTOM, no "imported" distinction |
| Cloud Tag | `AWS : Bedrock` | Cloud Tag | `GCP : Vertex AI` | Equivalent |
| Region Tag | `us-west-2` | Region | `us-central1` | Equivalent |

### Metadata

| AWS Field | AWS Value | GCP Equivalent Field | GCP Value | Parity |
|-----------|----------|---------------------|-----------|--------|
| Subscription ID | `582260130532` | Project Number | `938599591022` | Yes |
| Subscription Name | QA Account | Project ID | `gcp-gcpmanupmplaygr-nprd-56436` | Yes |

### Asset Details

| AWS Field | AWS Value | GCP Equivalent Field | GCP Value | Parity |
|-----------|----------|---------------------|-----------|--------|
| Imported model name | `llama-4-maverick` | Display Name | `llama-3-1-8b-instruct` | Yes |
| Imported model ARN | `arn:aws:bedrock:us-west-2:582260130532:imported-model/6o6vlohkmzzn` | Resource Name | `projects/938599591022/locations/us-central1/models/7311357050280214528` | Yes — different format |

### Configuration

| AWS Field | AWS Value | GCP Equivalent Field | GCP Value | Parity |
|-----------|----------|---------------------|-----------|--------|
| Creation time | May 27, 2026 | Created | `2026-09-29T12:44:28Z` | Yes |
| Model architecture | `llama` | Upstream Model ID (env var) | `meta-llama/Llama-3.1-8B-Instruct` | Yes — GCP stores this as a container env var `MODEL_ID`, not a top-level field |
| Job ARN | `arn:aws:bedrock:us-west-2:...:model-import-job/ox830rykqpy` | — | N/A | Gap — GCP does not track the upload operation as a linked resource |
| Job name | `import-llama-4-maverick-1779849077` | — | N/A | Gap — no import job reference stored on the model |
| Model data source URI | — | Container Image | `us-docker.pkg.dev/vertex-ai/vertex-vision-model-garden-dockers/pytorch-vllm-serve:...` | Structural difference — GCP references a serving container, not model weights source |

### Additional GCP Fields (no AWS equivalent)

| GCP Field | GCP Value | Notes |
|-----------|-----------|-------|
| Model ID | `7311357050280214528` | Numeric ID (AWS uses short alphanumeric) |
| Version | `1` (default) | GCP supports model versioning |
| Container Image | `us-docker.pkg.dev/.../pytorch-vllm-serve:...` | GCP tracks the serving container |
| Predict Route | `/generate` | Container routing config |
| Health Route | `/ping` | Container health check config |
| Deployment Types | `DEDICATED_RESOURCES` | GCP specifies how the model can be deployed |
| Container Args | vLLM config (tensor parallelism, GPU util, etc.) | Serving configuration stored on the model |

### Summary

| Category | Fields on parity | Gaps |
|----------|-----------------|------|
| Header | 3/4 | No "imported" vs "custom" distinction in source type |
| Metadata | 2/2 | — |
| Asset Details | 2/2 | — |
| Configuration | 2/5 | No import job reference, no job name, model source URI is container not weights |
| **Total** | **9/13** | **4 gaps** |

---

## 2. Bedrock Foundation Model (AWS) → Vertex AI Publisher Model (GCP)

**AWS:** `Claude Sonnet 4.5` — a first-party Anthropic model on Bedrock
**GCP:** `Gemini 2.5 Flash` — a first-party Google model via Vertex AI

### Header Fields

| AWS Field | AWS Value | GCP Equivalent Field | GCP Value | Parity |
|-----------|----------|---------------------|-----------|--------|
| Asset Name | `Claude Sonnet 4.5` | Model Name | `gemini-2.5-flash` | Yes |
| Type Tag | `Bedrock foundation model` | Launch Stage | `GA` | Partial — GCP uses launch stage (GA/PREVIEW) instead of a "foundation model" type tag |
| Cloud Tag | `AWS : Bedrock` | Cloud Tag | `GCP : Vertex AI` | Equivalent |
| Region Tag | `us-west-2` | Region | `us-central1` | Equivalent |

### Metadata

| AWS Field | AWS Value | GCP Equivalent Field | GCP Value | Parity |
|-----------|----------|---------------------|-----------|--------|
| Subscription ID | `582260130532` | Project Number | `938599591022` | Yes |
| Inference types supported | `Inference profile` | — | N/A | Gap — not exposed |
| Input modalities | `Text / Image` | — | N/A | Gap — not exposed via REST API |
| Model lifecycle status | `Healthy` | — | N/A | Gap — not exposed |
| Response streaming supported | `Yes` | — | N/A | Gap — not exposed |

### Asset Details

| AWS Field | AWS Value | GCP Equivalent Field | GCP Value | Parity |
|-----------|----------|---------------------|-----------|--------|
| Foundation model name | `Claude Sonnet 4.5` | Model Name | `gemini-2.5-flash` | Yes |
| Foundation model ARN | `582260130532:arn:aws:bedrock:us-west-2:foundation-model/anthropic.claude-sonnet-4-5-...` | Publisher Model Template | `projects/{project}/locations/{location}/publishers/google/models/gemini-2.5-flash@default` | Yes — different format |
| Foundation model ID | `anthropic.claude-sonnet-4-5-20250929-v1:0` | Version | `default` | Partial — GCP uses "default" alias instead of a versioned model ID |
| Provider name | `Anthropic` | Publisher | `google` (inferred from path) | Yes — derivable from the resource path `publishers/google/...` |

### Summary

| Category | Fields on parity | Gaps |
|----------|-----------------|------|
| Header | 3/4 | No "foundation model" type tag |
| Metadata | 1/5 | No inference types, modalities, lifecycle status, or streaming support |
| Asset Details | 3/4 | No versioned model ID (uses "default" alias) |
| **Total** | **7/13** | **6 gaps** |

> **This is the weakest parity area.** The Vertex AI Publisher Model API (`publishers/google/models/...`) returns minimal metadata compared to Bedrock's foundation model API. AWS Bedrock provides rich, structured metadata for every foundation model (provider, modalities, lifecycle, streaming, inference types). GCP's publisher model endpoint exposes only the name, version alias, launch stage, and supported actions.

---

## 3. Azure Foundry Referenced Model → Vertex AI Publisher Model (GCP)

**Azure:** `gpt-5.4-nano` — a GPT model referenced in Microsoft Foundry
**GCP:** `Gemini 2.5 Flash` — a first-party Google publisher model

### Header Fields

| Azure Field | Azure Value | GCP Equivalent Field | GCP Value | Parity |
|-------------|-----------|---------------------|-----------|--------|
| Asset Name | `gpt-5.4-nano` | Model Name | `gemini-2.5-flash` | Yes |
| Type Tag | `Foundry Referenced Model` | Launch Stage | `GA` | Partial |
| Cloud Tag | `Microsoft Foundry` | Cloud Tag | `GCP : Vertex AI` | Equivalent |
| Region Tag | `eastus` | Region | `us-central1` | Equivalent |

### Asset Details

| Azure Field | Azure Value | GCP Equivalent Field | GCP Value | Parity |
|-------------|-----------|---------------------|-----------|--------|
| Model name | `gpt-5.4-nano` | Model Name | `gemini-2.5-flash` | Yes |
| Provider ID | `/subscriptions/.../referencedModels/.../versions/...` | Publisher Model Template | `projects/{project}/.../publishers/google/models/gemini-2.5-flash@default` | Yes — different format |
| Model version | `2026-03-17` | Version | `default` | Partial — GCP uses alias not date-based version |
| Model format | `OpenAI` | — | N/A | Gap — no model format field |
| Model type | `Foundation` | Launch Stage | `GA` | Partial — launch stage is the closest equivalent |

### Metadata

| Azure Field | Azure Value | GCP Equivalent Field | GCP Value | Parity |
|-------------|-----------|---------------------|-----------|--------|
| Subscription ID | `7bb42d27-...` | Project Number | `938599591022` | Yes |
| Subscription Name | `ARIA Customer Support - Azure` | Project ID | `gcp-gcpmanupmplaygr-nprd-56436` | Yes |
| Status | `Healthy` | — | N/A | Gap — not exposed |
| State | `Running` | — | N/A | Gap — not exposed |
| Resource category | `Foundation model` | Launch Stage | `GA` | Partial |

### Asset Relationship Map

| Azure | GCP |
|-------|-----|
| `gpt-5.4-nano` → `aria-customer-su...` → `aria-customer-su...` (model → endpoint chain) | No relationship map — Gemini is a publisher model accessed via API, not deployed to a specific endpoint |

### Summary

| Category | Fields on parity | Gaps |
|----------|-----------------|------|
| Header | 3/4 | No "foundation" type tag |
| Asset Details | 2/5 | No model format, partial version, partial model type |
| Metadata | 2/5 | No health status, no running state, partial resource category |
| Relationship map | 0/1 | No endpoint linkage for publisher models |
| **Total** | **7/15** | **8 gaps** |

---

## Bonus: Custom Container Model (GCP-only)

**GCP:** `ops-sentiment-classifier` — a user-built sklearn model with custom container

This model type has no direct equivalent in the provided screenshots (Bedrock imported models are foundation model imports, not custom-trained models). Included for completeness.

| Field | Value |
|-------|-------|
| Display Name | `ops-sentiment-classifier` |
| Model ID | `1532535040922091520` |
| Resource Name | `projects/938599591022/locations/us-central1/models/1532535040922091520` |
| Source Type | `CUSTOM` |
| Version | `1` (default) |
| Created | `2026-09-28T13:00:44Z` |
| Last Updated | `2026-09-28T13:08:06Z` |
| Container Image | `us-central1-docker.pkg.dev/gcp-gcpmanupmplaygr-nprd-56436/vertex-models/sentiment-classifier:v1` |
| Predict Route | `/predict` |
| Health Route | `/health` |
| Deployment Types | `DEDICATED_RESOURCES` |

---

## Overall Parity Summary

| Model Type Mapping | Parity Score | Key Gaps |
|-------------------|-------------|----------|
| Bedrock imported → Vertex AI uploaded | **9/13 (69%)** | No import job tracking, source type doesn't distinguish imported vs custom |
| Bedrock foundation → Vertex AI publisher | **7/13 (54%)** | Publisher model API returns minimal metadata — no modalities, lifecycle, streaming, inference types |
| Azure Foundry Referenced → Vertex AI publisher | **7/15 (47%)** | Same publisher model gaps + no health/state, no relationship map |

### Key Structural Differences

1. **Publisher model metadata poverty:** The biggest gap across all model types. AWS Bedrock and Azure Foundry expose rich, structured metadata for foundation models (provider, modalities, lifecycle status, streaming, inference types, model format). GCP's publisher model API (`publishers/google/models/...`) returns only name, version alias, launch stage, and a console link. This means AI Defense will have less metadata to surface for GCP foundation models.

2. **Model source differentiation:** AWS Bedrock distinguishes between "foundation model" (curated) and "imported model" (user-uploaded). GCP marks all user-uploaded models as `sourceType: CUSTOM` regardless of whether it's a custom sklearn model or a Meta Llama import. However, the container env var `MODEL_ID` on our Llama model (`meta-llama/Llama-3.1-8B-Instruct`) could help AI Defense identify the upstream model.

3. **Import job tracking:** AWS retains a link between the model and the import job that created it (Job ARN, Job name). GCP's Model Registry does not store the upload operation reference on the model resource.

4. **Versioning:** AWS uses explicit, semantically meaningful model IDs (`anthropic.claude-sonnet-4-5-20250929-v1:0`). Azure uses date-based versions (`2026-03-17`). GCP uses numeric version IDs (`1`) with aliases (`default`).

5. **Relationship maps:** Azure shows model → endpoint deployment chains. GCP custom models can show this via endpoint associations, but publisher models (Gemini) are API-accessed with no dedicated endpoint resource.
