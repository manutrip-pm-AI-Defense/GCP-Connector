# GCP Agent Asset — Detail Views

Extracted from GCP APIs, organized to mirror the AI Defense inventory detail view layout.

> **Fetch scripts:** Run `./fetch_agent_builder_engine.sh` and `./fetch_dialogflow_cx_agent.sh` to refresh.
> Add `--json` flag for raw API responses.

---

## 1. GCP Ops Agent — Agent Builder Chat Engine

*GCP equivalent of AWS AgentCore Runtime (`Aria_Customer_Support_Agent`)*

### `GCP Ops Agent`  &nbsp; `Agent Builder Chat Engine` &nbsp; `GCP : Discovery Engine` &nbsp; `global`

---

#### Metadata

| Field | Value |
|-------|-------|
| Project Number | `938599591022` |
| Project ID | `gcp-gcpmanupmplaygr-nprd-56436` |

#### Asset Details

| Field | Value |
|-------|-------|
| Engine Display Name | GCP Ops Agent |
| Engine ID | `gcp-ops-agent` |
| Engine Resource Name | `projects/938599591022/locations/global/collections/default_collection/engines/gcp-ops-agent` |
| Solution Type | `SOLUTION_TYPE_CHAT` |
| Linked Dialogflow CX Agent | `projects/gcp-gcpmanupmplaygr-nprd-56436/locations/global/agents/4fa814bf-2610-4478-95c3-eee6af0ecb67` |

**Configuration**

| Field | Value |
|-------|-------|
| Session Management | `VERTEX_AI_MANAGED` |
| Observability Enabled | `true` |
| Marketplace Visibility | `SHOW_ALL_AGENTS` |

**Data Store (Knowledge Connector)**

| Field | Value |
|-------|-------|
| Data Store ID | `gcp-ops-agent-kb` |
| Data Store Display Name | GCP Ops Agent KB |
| Data Store Resource Name | `projects/938599591022/locations/global/collections/default_collection/dataStores/gcp-ops-agent-kb` |
| Content Config | `CONTENT_REQUIRED` |
| Industry Vertical | `GENERIC` |
| Data Store Created | `2026-09-29T13:05:23Z` |

---

## 2. GCP Ops Agent — Dialogflow CX Agent

*GCP equivalent of AWS Bedrock Agent (`lokesh-qa-test-customer-support`)*

### `GCP Ops Agent`  &nbsp; `Dialogflow CX Agent` &nbsp; `GCP : Dialogflow CX` &nbsp; `global`

---

#### Metadata

| Field | Value |
|-------|-------|
| Project Number | `938599591022` |
| Project ID | `gcp-gcpmanupmplaygr-nprd-56436` |

#### Asset Details

| Field | Value |
|-------|-------|
| Agent Display Name | GCP Ops Agent |
| Description | GCP Operations Assistant — AI agent for answering cloud operations questions using knowledge base documents about GCP services, security, and best practices. |
| Agent ID | `4fa814bf-2610-4478-95c3-eee6af0ecb67` |
| Agent Resource Name | `projects/gcp-gcpmanupmplaygr-nprd-56436/locations/global/agents/4fa814bf-2610-4478-95c3-eee6af0ecb67` |
| Agent Status | Active |
| Linked Engine | `projects/938599591022/locations/global/collections/default_collection/engines/gcp-ops-agent` |

**Configuration**

| Field | Value |
|-------|-------|
| Business Description | GCP Operations Assistant |
| Foundation Model | `gemini-2.5-flash` |
| Default Language | `en` |
| Time Zone | `America/Los_Angeles` |
| Start Flow | `00000000-0000-0000-0000-000000000000` (Default Start Flow) |
| Knowledge Connector | Enabled |

**Safety Settings (Guardrails Equivalent)**

| Category | Filter Level |
|----------|-------------|
| DANGEROUS_CONTENT | `BLOCK_FEW` |
| SEXUALLY_EXPLICIT_CONTENT | `BLOCK_SOME` |
| HARASSMENT | `BLOCK_SOME` |
| HATE_SPEECH | `BLOCK_SOME` |

**Instructions (Generative Prompt Template)**

Source: `generativeSettings` API (`?languageCode=en`)

```
You are a friendly AI assistant that helps humans with $flow-description.

In particular, you can $route-descriptions.

The conversation between the human and you so far was:
${conversation USER:"Human:" AGENT:"AI"}

Then, the human asked:
$last-user-utterance

You say:
```

**NLU & Knowledge Connector**

| Field | Value |
|-------|-------|
| NLU Model Type | `MODEL_TYPE_STANDARD` |
| Classification Threshold | `0.7` |
| Generative Fallback | Enabled (`enableGenerativeFallback: true` on no-match events) |
| Knowledge Connector Data Store | `gcp-ops-agent-kb` (UNSTRUCTURED, DOCUMENTS mode) |

**Composition**

| Component Type | Count | Details |
|---------------|-------|---------|
| Flows | 1 | Default Start Flow |
| Intents | 2 | Default Welcome Intent, Default Negative Intent |
| Data Store Connections | 1 | `gcp-ops-agent-kb` |

**Intent Details**

*Default Welcome Intent* — 16 training phrases:
`hi`, `hello`, `hey`, `hey there`, `hi there`, `hello there`, `hello again`, `hello hi`, `heya`, `howdy`, `greetings`, `I greet you`, `a good day`, `long time no see`, `lovely day isn't it`, `just going to say hi`

Fulfillment responses: "Hi! How are you doing?", "Hello! How can I help you?", "Good day! What can I do for you today?", "Greetings! How can I assist?"

*Default Negative Intent* — Fallback intent (no training phrases, priority: 500000)

---

## Side-by-Side: AWS vs GCP

### AgentCore Runtime → Agent Builder Engine

| Field | AWS (`Aria_Customer_Support_Agent`) | GCP (`gcp-ops-agent`) |
|-------|-------------------------------------|----------------------|
| **Name** | Aria_Customer_Support_Agent | GCP Ops Agent |
| **Type** | AgentCore runtime | Agent Builder Chat Engine |
| **Cloud** | AWS : AgentCore | GCP : Discovery Engine |
| **Region** | us-west-2 | global |
| **Runtime/Engine ID** | Aria_Customer_Support_Agent-0SigKvBatn | gcp-ops-agent |
| **ARN / Resource Name** | `arn:aws:bedrock-agentcore:us-west-2:582260130532:runtime/...` | `projects/938599591022/.../engines/gcp-ops-agent` |
| **Runtime Status** | Healthy | *(not exposed)* |
| **Version** | v1 | *(not versioned)* |
| **Subscription/Project** | 582260130532 / QA Account | 938599591022 / gcp-gcpmanupmplaygr-nprd-56436 |

### Bedrock Agent → Dialogflow CX Agent

| Field | AWS (`lokesh-qa-test-customer-support`) | GCP (`GCP Ops Agent`) |
|-------|----------------------------------------|----------------------|
| **Name** | lokesh-qa-test-customer-support | GCP Ops Agent |
| **Type** | Bedrock agent | Dialogflow CX Agent |
| **Cloud** | AWS : Bedrock | GCP : Dialogflow CX |
| **Region** | us-east-1 | global |
| **Agent ID** | CENSBM4PRT | 4fa814bf-2610-4478-95c3-eee6af0ecb67 |
| **ARN / Resource Name** | `arn:aws:bedrock:us-east-1:582260130532:agent/CENSBM4PRT` | `projects/.../agents/4fa814bf-...` |
| **Agent Status** | Healthy | Active (inferred) |
| **Description** | Demo customer support agent for AI Defense showcase | GCP Operations Assistant |
| **Foundation Model** | anthropic.claude-3-haiku-20240307-v1:0 | `gemini-2.5-flash` |
| **Guardrails Enabled** | No | Yes (RAI filters) |
| **Guardrail ID** | — | N/A (inline category filters) |
| **Components** | 0 | 3 (1 flow, 2 intents, 1 data store) |
| **Subscription/Project** | 582260130532 / QA Account | 938599591022 / gcp-gcpmanupmplaygr-nprd-56436 |
