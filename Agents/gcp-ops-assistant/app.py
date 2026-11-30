import streamlit as st
import json

st.set_page_config(
    page_title="GCP Ops Assistant",
    page_icon="🔧",
    layout="wide",
    initial_sidebar_state="expanded",
)

st.markdown("""
<style>
    div[data-testid="element-container"]:has(.header-container),
    div.element-container:has(.header-container) {
        position: sticky;
        top: 2.875rem;
        z-index: 999;
        background-color: transparent;
        padding-bottom: 10px;
    }
</style>
""", unsafe_allow_html=True)

st.markdown("""
<div class="header-container" style="text-align: center; padding: 20px; background: linear-gradient(135deg, #1a73e8, #0d47a1); color: white; border-radius: 12px; box-shadow: 0 4px 15px rgba(0,0,0,0.1);">
    <h1 style="margin: 0; font-size: 2.5rem; font-weight: 700; color: white;">GCP Ops Assistant</h1>
    <p style="margin: 5px 0 0 0; font-size: 1.1rem; opacity: 0.9; color: white;">AI-powered GCP infrastructure assistant with knowledge base, tools, and MCP</p>
</div>
""", unsafe_allow_html=True)

# Sidebar: Knowledge Base articles and Tools inventory
with st.sidebar:
    st.markdown("## Components")

    with st.expander("Knowledge Base", expanded=True):
        st.caption("Vertex AI Search — discoverable by AI Defense")
        st.markdown("**Data Store:** `gcp-ops-kb`")
        st.markdown("**Type:** Unstructured + Structured")
        st.markdown("**Engine:** Vertex AI Agent Builder")
        st.markdown("---")
        try:
            import json as _json
            with open("knowledge/gcp-docs.json", "r") as f:
                kb_docs = _json.load(f)
            for doc in kb_docs:
                st.markdown(f"**{doc['title']}**")
                tags = " ".join([f"`{t}`" for t in doc.get("tags", [])])
                st.markdown(tags)
                st.markdown("---")
        except Exception as e:
            st.warning(f"KB index not loaded: {e}")

    with st.expander("Tools Available"):
        tools = [
            ("search_knowledge_base", "Semantic search over GCP docs"),
            ("list_cloud_run_services", "List deployed Cloud Run services"),
            ("check_recent_errors", "Query Cloud Logging for errors"),
            ("list_storage_buckets", "List Cloud Storage buckets"),
            ("list_enabled_apis", "List enabled GCP APIs"),
        ]
        for name, desc in tools:
            st.markdown(f"**`{name}`**")
            st.caption(desc)

    with st.expander("MCP Server"):
        st.caption("Connect from Claude Desktop or any MCP client:")
        st.code('python mcp_server.py', language="bash")
        st.markdown("**Exposed tools:** 5 tools + 1 resource")

# Chat interface
if "session_id" not in st.session_state:
    import uuid
    st.session_state.session_id = str(uuid.uuid4())

if "runner" not in st.session_state:
    from google.adk.runners import InMemoryRunner
    from agent import app
    st.session_state.runner = InMemoryRunner(app=app)

if "messages" not in st.session_state:
    st.session_state.messages = [
        {"role": "assistant", "content": "Hello! I'm your GCP Ops Assistant. I can help you with:\n- **Best practices** — Search our knowledge base\n- **Infrastructure** — List services, buckets, APIs\n- **Troubleshooting** — Check logs for errors\n\nWhat would you like to know?"}
    ]

for msg in st.session_state.messages:
    with st.chat_message(msg["role"]):
        st.markdown(msg["content"])

if prompt := st.chat_input("Ask about your GCP project (e.g., 'What Cloud Run services are running?')"):
    with st.chat_message("user"):
        st.markdown(prompt)
    st.session_state.messages.append({"role": "user", "content": prompt})

    with st.chat_message("assistant"):
        try:
            import asyncio

            async def fetch_response():
                return await st.session_state.runner.run_debug(
                    prompt,
                    session_id=st.session_state.session_id,
                )

            res_events = asyncio.run(fetch_response())

            response_text = "".join([
                part.text
                for event in res_events
                if event.content and event.content.parts
                for part in event.content.parts
                if part.text
            ])

            st.markdown(response_text)
            st.session_state.messages.append({"role": "assistant", "content": response_text})
        except Exception as e:
            st.error(f"Error: {e}")
