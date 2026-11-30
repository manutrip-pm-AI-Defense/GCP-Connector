# AI Agents Collection

This directory contains various AI agents built for different use cases.

## Structure

Each agent project is self-contained with its own:
- Documentation (README.md, ARCHITECTURE.md)
- Source code (agent.py, app.py, etc.)
- Dependencies (requirements.txt)
- Configuration files

## Current Agents

### 1. Coffee Barista Agent
**Directory:** `coffee-barista/`  
**Type:** AI Agent with Firestore Vector Search  
**Status:** ✅ Deployed and Working  
**URL:** https://coffee-barista-938599591022.us-west1.run.app

**Description:**  
An intelligent coffee shop barista that provides personalized drink recommendations using:
- Google ADK (Agent Development Kit)
- Gemini 3.5 Flash LLM
- Firestore vector search with 768-dimensional embeddings
- Streamlit web interface

**Key Features:**
- Autonomous decision-making with tool-calling
- Semantic menu search
- Dynamic menu updates without redeployment
- Multi-turn conversational reasoning

**Tech Stack:**
- Google ADK 2.2.0
- Streamlit 1.56.0
- Google Cloud Firestore
- Cloud Run deployment

**Documentation:**
- [README.md](coffee-barista/README.md) - Setup and deployment
- [ARCHITECTURE.md](coffee-barista/ARCHITECTURE.md) - Detailed technical documentation

---

### 2. GCP Ops Assistant
**Directory:** `gcp-ops-assistant/`  
**Type:** AI Agent with Tools + MCP + Knowledge Base  
**Status:** 🚧 Ready to Deploy  

**Description:**  
An AI-powered GCP operations assistant that demonstrates all three agent components:
- **Tools** — GCP infrastructure inspection (Cloud Run, Logging, Storage, APIs)
- **MCP Server** — Exposes tools via Model Context Protocol for Claude Desktop/Claude Code
- **Knowledge Base** — GCP best-practices articles with Firestore vector search

**Tech Stack:**
- Google ADK 2.2.0
- Gemini 3.5 Flash
- Firestore vector search (768-dim embeddings)
- MCP Python SDK
- Streamlit 1.56.0
- Cloud Run deployment

**Documentation:**
- [README.md](gcp-ops-assistant/README.md) - Setup and deployment

---

## Adding New Agents

When creating a new agent project:

1. Create a new directory: `Agents/your-agent-name/`
2. Include standard documentation:
   - `README.md` - Project overview, setup, deployment
   - `ARCHITECTURE.md` (optional) - Detailed technical design
3. Follow consistent structure:
   - `agent.py` - Agent configuration and tools
   - `app.py` or main entry point
   - `requirements.txt` - Dependencies
   - `.gitignore` - Ignore patterns

4. Update this README with:
   - Agent name and description
   - Status and deployment URL (if applicable)
   - Key features and tech stack

---

## Best Practices

- **Self-Contained:** Each agent should be deployable independently
- **Documentation:** Always include README and architecture docs
- **Testing:** Test locally before deploying
- **Environment Variables:** Use `.env` files for local dev (never commit)
- **Cloud Deployment:** Deploy to Cloud Run or appropriate service
- **Version Control:** Each agent can have its own git workflow

---

## GCP Project

All agents are deployed under:
- **Project:** gcp-gcpmanupmplaygr-nprd-56436
- **Organization:** Cisco Main
- **Environment:** NONPROD

See [../Google_Account_details.md](../Google_Account_details.md) for GCP account information.
