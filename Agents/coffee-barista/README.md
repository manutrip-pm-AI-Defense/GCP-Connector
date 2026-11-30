# ☕ Coffee Barista Agent

An AI Agent (not traditional RAG) built with Google ADK that provides intelligent coffee recommendations through conversational interactions.

**📖 For detailed system architecture, see [ARCHITECTURE.md](ARCHITECTURE.md)**

## Project Structure

```
coffee-barista/
├── agent.py              # ADK agent with LLM configuration
├── app.py                # Streamlit web application
├── menu.json             # Coffee shop menu data
├── requirements.txt      # Python dependencies
├── seed.py               # Script to seed Firestore with menu data
├── add-matcha.py         # Example: Add new menu item to Firestore
└── venv/                 # Virtual environment (excluded from git)
```

## Tech Stack

- **Google ADK 2.2.0** - Agent Development Kit for building AI agents
- **Streamlit 1.56.0** - Web framework for the chat interface
- **Google Cloud Firestore** - NoSQL database with vector search
- **Gemini 3.5 Flash** - LLM model for agent responses

## Deployment

**Current Deployment:**
- URL: https://coffee-barista-938599591022.us-west1.run.app
- Region: us-west1
- Revision: coffee-barista-00006-pzx

**Deploy Command:**
```bash
gcloud run deploy coffee-barista \
  --source . \
  --region us-west1 \
  --no-allow-unauthenticated \
  --service-account "barista-agent-sa@gcp-gcpmanupmplaygr-nprd-56436.iam.gserviceaccount.com" \
  --set-env-vars GOOGLE_GENAI_USE_ENTERPRISE=TRUE,GOOGLE_CLOUD_PROJECT=gcp-gcpmanupmplaygr-nprd-56436,GOOGLE_CLOUD_LOCATION=global
```

**Access (IAM-authenticated):**
```bash
gcloud run services proxy coffee-barista --region=us-west1
# Opens http://localhost:8080 with IAM auth handled automatically
```

## Local Development

1. **Create virtual environment:**
   ```bash
   python3 -m venv venv
   source venv/bin/activate
   ```

2. **Install dependencies:**
   ```bash
   pip install -r requirements.txt
   ```

3. **Set environment variables:**
   ```bash
   export GOOGLE_GENAI_USE_ENTERPRISE=TRUE
   export GOOGLE_CLOUD_PROJECT=gcp-gcpmanupmplaygr-nprd-56436
   export GOOGLE_CLOUD_LOCATION=global
   ```

4. **Run locally:**
   ```bash
   streamlit run app.py
   ```

## Firestore Integration (Optional)

To enable dynamic menu updates with Firestore vector search:

1. **Seed Firestore:**
   ```bash
   python3 seed.py
   ```

2. **Add new items:**
   ```bash
   python3 add-matcha.py
   ```

## Documentation

- **[ARCHITECTURE.md](ARCHITECTURE.md)** - Detailed system architecture, AI Agent vs RAG comparison, data flow diagrams
- **[Tutorial](https://codelabs.developers.google.com/codelabs/cloud-run/build-streamlit-rag-agent-google-adk-cloud-run)** - Original Google Codelab

## System Type

This is an **AI Agent** with autonomous decision-making and tool-calling capabilities, NOT a traditional RAG (Retrieval Augmented Generation) system. The agent:
- ✅ Decides when to retrieve menu data
- ✅ Uses tools strategically based on user queries  
- ✅ Reasons across multiple conversation turns
- ✅ Follows complex instructions and constraints

See [ARCHITECTURE.md](ARCHITECTURE.md) for a detailed comparison between AI Agents and RAG systems.
