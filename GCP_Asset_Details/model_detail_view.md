# GCP Model Assets — Detail Views

Extracted from GCP APIs, organized to mirror the AI Defense inventory detail view layout.

> **Fetch script:** Run `./fetch_models.sh` to refresh. Add `--json` for raw API responses.

---

## 1. llama-3-1-8b-instruct — Uploaded Open-Source Model

*GCP equivalent of AWS Bedrock Imported Model (`llama-4-maverick`)*

### `llama-3-1-8b-instruct` &nbsp; `Vertex AI uploaded model` &nbsp; `GCP : Vertex AI` &nbsp; `us-central1`

---

#### Metadata

| Field | Value |
|-------|-------|
| Project Number | `938599591022` |
| Project ID | `gcp-gcpmanupmplaygr-nprd-56436` |

#### Asset Details

| Field | Value |
|-------|-------|
| Model Display Name | llama-3-1-8b-instruct |
| Model ID | `7311357050280214528` |
| Model Resource Name | `projects/938599591022/locations/us-central1/models/7311357050280214528` |
| Source Type | `CUSTOM` |
| Upstream Model ID | `meta-llama/Llama-3.1-8B-Instruct` |

#### Configuration

| Field | Value |
|-------|-------|
| Created | `2026-09-29T12:44:28Z` |
| Last Updated | `2026-09-29T12:44:29Z` |
| Version | `1` (default) |
| Container Image | `us-docker.pkg.dev/vertex-ai/vertex-vision-model-garden-dockers/pytorch-vllm-serve:20241016_0916_RC00_maas` |
| Serving Framework | vLLM |
| Predict Route | `/generate` |
| Health Route | `/ping` |
| Deployment Types | `DEDICATED_RESOURCES` |
| GPU Memory Utilization | 0.95 |
| Max Model Length | 32768 |
| Tensor Parallel Size | 1 |

---

## 2. Gemini 2.5 Flash — Publisher Model

*GCP equivalent of AWS Bedrock Foundation Model (`Claude Sonnet 4.5`) and Azure Foundry Referenced Model (`gpt-5.4-nano`)*

### `Gemini 2.5 Flash` &nbsp; `Vertex AI publisher model` &nbsp; `GCP : Vertex AI` &nbsp; `us-central1`

---

#### Metadata

| Field | Value |
|-------|-------|
| Project Number | `938599591022` |
| Project ID | `gcp-gcpmanupmplaygr-nprd-56436` |

#### Asset Details

| Field | Value |
|-------|-------|
| Model Name | `publishers/google/models/gemini-2.5-flash` |
| Publisher | Google |
| Version | `default` |
| Launch Stage | `GA` |
| Publisher Model Template | `projects/{project}/locations/{location}/publishers/google/models/gemini-2.5-flash@default` |

#### Fields NOT Available (available on AWS/Azure)

| Field | AWS Bedrock Value | Azure Foundry Value | GCP Status |
|-------|-------------------|--------------------|----|
| Input modalities | Text / Image | — | Not exposed via API |
| Model lifecycle status | Healthy | Healthy | Not exposed via API |
| Response streaming | Yes | — | Not exposed via API |
| Inference types | Inference profile | — | Not exposed via API |
| Model format | — | OpenAI | Not exposed via API |
| State | — | Running | Not exposed via API |
| LLM security leaderboard | #20 of 132 (92.2) | — | Not exposed via API |

---

## 3. ops-sentiment-classifier — Custom Container Model

*No direct AWS/Azure equivalent in provided screenshots — custom-trained sklearn model*

### `ops-sentiment-classifier` &nbsp; `Vertex AI custom model` &nbsp; `GCP : Vertex AI` &nbsp; `us-central1`

---

#### Metadata

| Field | Value |
|-------|-------|
| Project Number | `938599591022` |
| Project ID | `gcp-gcpmanupmplaygr-nprd-56436` |

#### Asset Details

| Field | Value |
|-------|-------|
| Model Display Name | ops-sentiment-classifier |
| Model ID | `1532535040922091520` |
| Model Resource Name | `projects/938599591022/locations/us-central1/models/1532535040922091520` |
| Source Type | `CUSTOM` |

#### Configuration

| Field | Value |
|-------|-------|
| Created | `2026-09-28T13:00:44Z` |
| Last Updated | `2026-09-28T13:08:06Z` |
| Version | `1` (default) |
| Container Image | `us-central1-docker.pkg.dev/gcp-gcpmanupmplaygr-nprd-56436/vertex-models/sentiment-classifier:v1` |
| Predict Route | `/predict` |
| Health Route | `/health` |
| Deployment Types | `DEDICATED_RESOURCES` |

---

## Side-by-Side: AWS/Azure vs GCP

### Bedrock Imported Model → Vertex AI Uploaded Model

| Field | AWS (`llama-4-maverick`) | GCP (`llama-3-1-8b-instruct`) |
|-------|--------------------------|-------------------------------|
| **Name** | llama-4-maverick | llama-3-1-8b-instruct |
| **Type** | Bedrock imported model | Vertex AI uploaded model (CUSTOM) |
| **ID** | `6o6vlohkmzzn` | `7311357050280214528` |
| **ARN / Resource Name** | `arn:aws:bedrock:us-west-2:...:imported-model/6o6vlohkmzzn` | `projects/938599591022/locations/us-central1/models/7311357050280214528` |
| **Model architecture** | `llama` | `meta-llama/Llama-3.1-8B-Instruct` (env var) |
| **Creation time** | May 27, 2026 | Sep 29, 2026 |
| **Import job** | `import-llama-4-maverick-1779849077` | *(not tracked)* |
| **Model data source** | — | Container: `pytorch-vllm-serve` + GCS weights |

### Bedrock Foundation Model → Vertex AI Publisher Model

| Field | AWS (`Claude Sonnet 4.5`) | GCP (`Gemini 2.5 Flash`) |
|-------|---------------------------|--------------------------|
| **Name** | Claude Sonnet 4.5 | gemini-2.5-flash |
| **Type** | Bedrock foundation model | Vertex AI publisher model |
| **Model ID** | `anthropic.claude-sonnet-4-5-20250929-v1:0` | `default` |
| **ARN / Resource Name** | `arn:aws:bedrock:us-west-2:foundation-model/...` | `publishers/google/models/gemini-2.5-flash` |
| **Provider** | Anthropic | Google |
| **Input modalities** | Text / Image | *(not exposed)* |
| **Lifecycle status** | Healthy | *(not exposed)* |
| **Streaming** | Yes | *(not exposed)* |
| **Inference types** | Inference profile | *(not exposed)* |
| **LLM leaderboard** | #20/132 (score 92.2) | *(not available)* |

### Azure Foundry Referenced Model → Vertex AI Publisher Model

| Field | Azure (`gpt-5.4-nano`) | GCP (`Gemini 2.5 Flash`) |
|-------|------------------------|--------------------------|
| **Name** | gpt-5.4-nano | gemini-2.5-flash |
| **Type** | Foundry Referenced Model | Vertex AI publisher model |
| **Provider ID / Resource** | `/subscriptions/.../referencedModels/...` | `publishers/google/models/gemini-2.5-flash` |
| **Version** | 2026-03-17 | default |
| **Model format** | OpenAI | *(not exposed)* |
| **Model type** | Foundation | GA |
| **Status** | Healthy | *(not exposed)* |
| **State** | Running | *(not exposed)* |
| **Resource category** | Foundation model | *(not exposed)* |
| **Relationship map** | gpt-5.4-nano → endpoint chain | *(no endpoint linkage)* |
