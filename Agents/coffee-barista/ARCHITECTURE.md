# Coffee Barista Agent - Architecture Documentation

## Overview

This is an **AI Agent** built using Google's Agent Development Kit (ADK). The agent uses tool-calling and multi-step reasoning to provide intelligent coffee recommendations through conversational interactions.

## System Type: AI Agent vs RAG

### What This System Is

**Agentic System** - An autonomous AI agent that:
- Makes decisions about when to retrieve information
- Uses tools strategically based on user queries
- Reasons across multiple conversation turns
- Follows complex instructions and constraints

### What This System Is NOT

**Traditional RAG** - This is NOT a passive retrieval-augmented generation system that:
- Always retrieves context before responding
- Follows a fixed embed → search → stuff → generate pipeline
- Cannot make autonomous decisions about tool use

### Comparison Table

| Feature | Traditional RAG | AI Agent (Our System) |
|---------|----------------|----------------------|
| **Decision Making** | None (fixed pipeline) | Autonomous - agent decides when to use tools |
| **Tool Use** | Single retrieval step | Multiple tools, strategically called |
| **Query Understanding** | Semantic similarity only | Deep reasoning about intent |
| **Multi-turn** | Limited context | Full conversation history with state |
| **Flexibility** | Fixed workflow | Adaptive based on situation |

---

## High-Level Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                         USER                                 │
│                  (Web Browser / Client)                      │
└────────────────────────┬────────────────────────────────────┘
                         │ HTTPS
                         ↓
┌─────────────────────────────────────────────────────────────┐
│                   CLOUD RUN SERVICE                          │
│              https://coffee-barista-*.run.app                │
│                                                              │
│  ┌────────────────────────────────────────────────────┐    │
│  │            Streamlit Application                    │    │
│  │                  (app.py)                           │    │
│  │                                                     │    │
│  │  • Handles HTTP requests                           │    │
│  │  • Manages chat UI/UX                              │    │
│  │  • Maintains session state                         │    │
│  │  • Displays menu sidebar                           │    │
│  └─────────────────┬──────────────────────────────────┘    │
│                    │                                         │
│                    ↓                                         │
│  ┌────────────────────────────────────────────────────┐    │
│  │         Google ADK InMemoryRunner                   │    │
│  │           (Orchestration Layer)                     │    │
│  │                                                     │    │
│  │  • Manages agent lifecycle                         │    │
│  │  • Handles async execution                         │    │
│  │  • Coordinates tool calls                          │    │
│  │  • Maintains conversation context                  │    │
│  └─────────────────┬──────────────────────────────────┘    │
│                    │                                         │
│                    ↓                                         │
│  ┌────────────────────────────────────────────────────┐    │
│  │            Barista AI Agent                         │    │
│  │         (LlmAgent - agent.py)                       │    │
│  │                                                     │    │
│  │  Model: Gemini 3.5 Flash                           │    │
│  │  Instructions: Barista persona & rules             │    │
│  │  Tools: [get_menu]                                 │    │
│  │                                                     │    │
│  │  Capabilities:                                     │    │
│  │  • Analyzes user intent                            │    │
│  │  • Decides when to call tools                      │    │
│  │  • Multi-step reasoning                            │    │
│  │  • Constraint following                            │    │
│  │  • Conversational responses                        │    │
│  └─────────────────┬──────────────────────────────────┘    │
│                    │                                         │
│                    │ Function/Tool Calling                   │
│                    ↓                                         │
│  ┌────────────────────────────────────────────────────┐    │
│  │               Tool: get_menu()                      │    │
│  │                                                     │    │
│  │  Returns: JSON list of menu items                  │    │
│  │  Source: menu.json file                            │    │
│  └────────────────────────────────────────────────────┘    │
│                                                              │
└─────────────────────────────────────────────────────────────┘
                         │
                         │ (Optional: Future Enhancement)
                         ↓
┌─────────────────────────────────────────────────────────────┐
│              FIRESTORE (Optional)                            │
│           Vector Search Database                             │
│                                                              │
│  • Stores menu items with embeddings                        │
│  • Enables semantic search                                  │
│  • Supports dynamic menu updates                            │
│  • No redeployment needed for menu changes                  │
└─────────────────────────────────────────────────────────────┘
```

---

## Component Details

### 1. Streamlit Application (`app.py`)

**Purpose:** Web interface and user interaction layer

**Responsibilities:**
- Render chat interface with message history
- Display menu items in sidebar
- Capture user input
- Call ADK runner for agent responses
- Handle async execution with `asyncio`
- Manage session state (messages, runner, session_id)

**Key Features:**
- Sticky header with coffee shop branding
- Collapsible menu items with tags and allergens
- Chat message display with role-based formatting
- Error handling for agent failures

**Technologies:**
- Streamlit 1.56.0
- Custom CSS for styling
- UUID for session management

---

### 2. ADK Runner (`InMemoryRunner`)

**Purpose:** Agent orchestration and lifecycle management

**Responsibilities:**
- Initialize and manage agent instances
- Execute agent workflows asynchronously
- Coordinate tool calling mechanisms
- Maintain conversation context across turns
- Handle event streaming from agent

**How It Works:**
```python
runner = InMemoryRunner(app=app)
res_events = await runner.run_debug(
    user_query,
    session_id=session_id
)
```

**Output:** Stream of events containing agent responses

---

### 3. Barista AI Agent (`agent.py`)

**Purpose:** Core intelligence layer with reasoning and decision-making

**Configuration:**
```python
LlmAgent(
    name="barista_agent",
    model="gemini-3.5-flash",
    instruction="""...""",  # Persona and rules
    tools=[get_menu]
)
```

**Agent Behavior:**
1. **Receives** user query
2. **Analyzes** intent and context
3. **Decides** if menu data is needed
4. **Calls** `get_menu()` tool if necessary
5. **Reasons** about recommendations
6. **Generates** conversational response

**Constraints (from instructions):**
- Only recommend items from menu
- Ask ONE clarifying question if needed
- Ground recommendations in tags/allergens
- Maintain friendly barista persona
- Professional yet warm tone

**Model:** Gemini 3.5 Flash
- Fast response times
- Good reasoning capabilities
- Function calling support
- Cost-effective

---

### 4. Tool: `get_menu()`

**Purpose:** Retrieve menu data for agent

**Current Implementation:**
```python
def get_menu() -> str:
    with open("menu.json", "r") as f:
        menu_data = json.load(f)
        return json.dumps(menu_data)
```

**Returns:** JSON string with menu items
```json
[
  {
    "name": "Espresso",
    "description": "Rich and bold Italian-style coffee",
    "price": 3.00,
    "tags": ["hot", "strong", "classic"],
    "allergens": []
  },
  ...
]
```

**Future Enhancement:** Could use Firestore vector search for semantic matching

---

### 5. Data Storage (`menu.json`)

**Purpose:** Store coffee menu items

**Schema:**
```json
{
  "name": string,
  "description": string,
  "price": float,
  "tags": string[],
  "allergens": string[]
}
```

**Current Items:**
- Espresso, Americano, Latte, Cappuccino
- Caramel Macchiato, Mocha
- Cold Brew, Iced Latte

---

## Data Flow: User Query to Response

### Example: "What dairy-free drinks do you have?"

```
1. USER INPUT
   ↓
   User types: "What dairy-free drinks do you have?"
   
2. STREAMLIT CAPTURE
   ↓
   app.py captures input via st.chat_input()
   Adds to session message history
   
3. ADK RUNNER INVOCATION
   ↓
   runner.run_debug(prompt, session_id)
   Creates async execution context
   
4. AGENT ANALYSIS
   ↓
   Agent receives query
   Understands: User wants dairy-free options
   Decision: Need menu data to answer
   
5. TOOL CALLING
   ↓
   Agent calls: get_menu()
   Receives: Full menu JSON
   
6. AGENT REASONING
   ↓
   Analyzes menu items
   Filters for allergens != ["dairy"]
   Identifies: Espresso, Americano, Cold Brew
   
7. RESPONSE GENERATION
   ↓
   Composes friendly response:
   "I'd be happy to help you find a delicious dairy-free option.
    We have three wonderful dairy-free drinks:
    - Espresso ($3.00) - Rich and bold...
    - Americano ($3.50) - Espresso diluted...
    - Cold Brew ($4.00) - Smooth, slow-steeped..."
   
8. EVENT STREAMING
   ↓
   Runner streams events back to app
   
9. UI UPDATE
   ↓
   Streamlit displays response in chat
   Adds to message history
```

---

## Deployment Architecture

### Cloud Run Configuration

```
Service: coffee-barista
Region: us-west1
URL: https://coffee-barista-938599591022.us-west1.run.app
```

**Environment Variables:**
```bash
GOOGLE_GENAI_USE_ENTERPRISE=TRUE
GOOGLE_CLOUD_PROJECT=gcp-gcpmanupmplaygr-nprd-56436
GOOGLE_CLOUD_LOCATION=global
```

**Service Account:**
- `barista-agent-sa@gcp-gcpmanupmplaygr-nprd-56436.iam.gserviceaccount.com`
- Roles: AI Platform User, Datastore User (for Firestore)

**Authentication:**
- Unauthenticated access enabled (public)

**Build:**
- Cloud Buildpacks automatically detect Python/Streamlit
- Installs dependencies from `requirements.txt`
- Port: Automatically assigned by Cloud Run

---

## Technology Stack

| Layer | Technology | Version | Purpose |
|-------|-----------|---------|---------|
| **Framework** | Google ADK | 2.2.0 | Agent orchestration |
| **Web Interface** | Streamlit | 1.56.0 | UI/UX |
| **LLM** | Gemini 3.5 Flash | Latest | Agent intelligence |
| **Database** | Firestore | Native | Optional vector search |
| **Hosting** | Cloud Run | Gen 2 | Serverless deployment |
| **Language** | Python | 3.14 | Runtime |

---

## Agentic Capabilities

### What Makes This An Agent?

1. **Autonomous Decision Making**
   - Decides when to call `get_menu()`
   - Can skip tool calling if info already known
   - Chooses when to ask clarifying questions

2. **Multi-Step Reasoning**
   - Understands user preferences (e.g., "dairy-free")
   - Filters menu based on constraints
   - Ranks options by relevance
   - Explains recommendations

3. **Instruction Following**
   - Follows complex barista persona rules
   - Never hallucinates menu items
   - Asks exactly ONE clarifying question
   - Maintains professional tone

4. **Tool Use Strategy**
   - Only calls tools when needed
   - Can chain multiple tool calls (future)
   - Uses tool outputs for reasoning

5. **Context Management**
   - Remembers conversation history
   - References previous exchanges
   - Maintains session state

---

## Future Enhancements

### 1. Firestore Vector Search Integration

**Current:** Static `menu.json` file
**Future:** Dynamic Firestore with semantic search

```
User Query → Embed Query → Vector Search in Firestore
→ Top-K Semantically Similar Items → Agent → Response
```

**Benefits:**
- Semantic understanding of queries
- "Something warm and comforting" → matches description embeddings
- Dynamic menu updates without redeployment
- Scalable to thousands of items

### 2. Multi-Tool Agent

Add more tools:
- `check_inventory()` - Real-time availability
- `get_specials()` - Daily specials and promotions
- `calculate_nutrition()` - Nutritional information
- `place_order()` - Order placement

### 3. Advanced Agent Patterns

- **Multi-Agent System:** Barista + Cashier + Kitchen agents
- **Memory System:** Remember user preferences across sessions
- **Proactive Suggestions:** "Based on your last order..."
- **Contextual Awareness:** Time of day, weather-based recommendations

### 4. Enterprise Features

- **Analytics:** Track popular queries and recommendations
- **A/B Testing:** Test different agent instructions
- **Feedback Loop:** Learn from user satisfaction ratings
- **Personalization:** User profiles and preferences

---

## Security & Privacy

### Current Implementation

- **No Authentication:** Public access (suitable for demo)
- **No PII Storage:** No user data persisted
- **Session Isolation:** Each session has unique ID
- **Secure Communications:** HTTPS via Cloud Run

### Production Considerations

- Add authentication (Firebase Auth, IAP)
- Implement rate limiting
- Add content filtering
- Audit logging for compliance
- Data encryption at rest

---

## Performance Characteristics

### Response Times

- **Agent Processing:** 1-3 seconds (typical)
- **Tool Call Overhead:** ~100ms
- **Total User-to-Response:** 2-4 seconds

### Scalability

- **Cloud Run Auto-scaling:** 0 to N instances
- **Stateless Design:** Each request independent
- **Session in Memory:** Current limitation (not distributed)

### Cost Optimization

- **Gemini 3.5 Flash:** Cost-effective model choice
- **Cloud Run:** Pay per use, scales to zero
- **Efficient Tool Calling:** Only when needed

---

## Comparison: Before and After Firestore

### Current Architecture (Static Menu)

```
User → Agent → Calls get_menu() → Loads menu.json → Returns all items → Agent filters → Response
```

**Limitations:**
- Agent must filter all items
- No semantic understanding
- Static menu (requires redeployment to update)
- Agent does filtering logic

### Future Architecture (Firestore Vector Search)

```
User → Agent → Calls get_menu(query) → Firestore vector search → Returns top-3 semantically similar → Agent → Response
```

**Advantages:**
- Pre-filtered by semantic relevance
- Dynamic menu updates
- Scalable to large menus
- Better matching accuracy
- Agent focuses on reasoning, not filtering

---

## Glossary

**ADK (Agent Development Kit):** Google's framework for building AI agents with tool use and orchestration

**Tool Calling:** LLM capability to invoke external functions and use their results

**LLM Agent:** AI system that can reason, make decisions, and use tools autonomously

**RAG (Retrieval Augmented Generation):** Pattern of retrieving context before LLM generation

**Vector Search:** Semantic search using embedding similarity (cosine distance)

**Agentic System:** AI that exhibits autonomous decision-making and goal-directed behavior

**Instruction Following:** LLM ability to adhere to complex rules and constraints

**Multi-turn Conversation:** Dialog that maintains context across multiple exchanges

---

## References

- [Tutorial Source](https://codelabs.developers.google.com/codelabs/cloud-run/build-streamlit-rag-agent-google-adk-cloud-run)
- [Google ADK Documentation](https://ai.google.dev/adk)
- [Gemini Models](https://ai.google.dev/gemini-api/docs/models)
- [Cloud Run Documentation](https://cloud.google.com/run/docs)
- [Firestore Vector Search](https://cloud.google.com/firestore/docs/vector-search)
