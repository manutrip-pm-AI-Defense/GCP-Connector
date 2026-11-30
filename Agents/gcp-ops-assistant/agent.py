import json
import subprocess
from google.adk.agents import LlmAgent
from google.cloud import discoveryengine_v1 as discoveryengine

PROJECT_ID = "gcp-gcpmanupmplaygr-nprd-56436"
LOCATION = "global"
ENGINE_ID = "gcp-ops-search"

SERVING_CONFIG = (
    f"projects/{PROJECT_ID}/locations/{LOCATION}"
    f"/collections/default_collection/engines/{ENGINE_ID}"
    f"/servingConfigs/default_search"
)


# --- Tool 1: Knowledge Base Search (Vertex AI Search) ---

def search_knowledge_base(query: str) -> str:
    """Searches the GCP best-practices knowledge base using Vertex AI Search.

    Use this tool when the user asks about GCP best practices, security guidelines,
    architecture recommendations, or how-to questions about Google Cloud services.

    Args:
        query: The user's question or topic to search for.

    Returns:
        str: JSON string with the most relevant knowledge base articles.
    """
    try:
        client = discoveryengine.SearchServiceClient()

        request = discoveryengine.SearchRequest(
            serving_config=SERVING_CONFIG,
            query=query,
            page_size=3,
            content_search_spec=discoveryengine.SearchRequest.ContentSearchSpec(
                snippet_spec=discoveryengine.SearchRequest.ContentSearchSpec.SnippetSpec(
                    return_snippet=True,
                ),
            ),
        )

        response = client.search(request=request)

        articles = []
        for result in response.results:
            doc = result.document
            derived = dict(doc.derived_struct_data) if doc.derived_struct_data else {}
            snippet = ""
            snippets = derived.get("snippets", [])
            if snippets and snippets[0].get("snippet_status") == "SUCCESS":
                snippet = snippets[0].get("snippet", "")

            articles.append({
                "title": derived.get("title", doc.id),
                "link": derived.get("link", ""),
                "snippet": snippet,
            })

        return json.dumps(articles)
    except Exception as e:
        return json.dumps({"error": f"Knowledge base search failed: {str(e)}"})


# --- Tool 2: List GCP Services ---

def list_cloud_run_services() -> str:
    """Lists all Cloud Run services deployed in the current GCP project.

    Use this tool when the user wants to see what services are running,
    check deployment status, or get an overview of their Cloud Run workloads.

    Returns:
        str: JSON string with service names, regions, URLs, and last deployment times.
    """
    try:
        result = subprocess.run(
            ["gcloud", "run", "services", "list",
             "--project", PROJECT_ID,
             "--format", "json(metadata.name,status.url,metadata.creationTimestamp,status.conditions)"],
            capture_output=True, text=True, timeout=30,
        )
        if result.returncode != 0:
            return json.dumps({"error": result.stderr.strip()})

        services = json.loads(result.stdout) if result.stdout.strip() else []
        summary = []
        for svc in services:
            meta = svc.get("metadata", {})
            status = svc.get("status", {})
            conditions = status.get("conditions", [])
            ready = any(c.get("type") == "Ready" and c.get("status") == "True" for c in conditions)
            summary.append({
                "name": meta.get("name"),
                "url": status.get("url"),
                "created": meta.get("creationTimestamp"),
                "ready": ready,
            })
        return json.dumps(summary)
    except Exception as e:
        return json.dumps({"error": str(e)})


# --- Tool 3: Check Recent Logs ---

def check_recent_errors(service_name: str = "", hours: int = 1) -> str:
    """Checks Cloud Logging for recent errors and warnings in the GCP project.

    Use this tool when the user wants to investigate issues, check for errors,
    or monitor the health of their deployed services.

    Args:
        service_name: Optional Cloud Run service name to filter logs.
                      If empty, checks all project logs.
        hours: How many hours back to search. Defaults to 1.

    Returns:
        str: JSON string with recent error log entries.
    """
    try:
        log_filter = f'severity>=WARNING AND timestamp>="-{hours}h"'
        if service_name:
            log_filter += f' AND resource.labels.service_name="{service_name}"'

        result = subprocess.run(
            ["gcloud", "logging", "read", log_filter,
             "--project", PROJECT_ID,
             "--limit", "10",
             "--format", "json(timestamp,severity,textPayload,jsonPayload.message)"],
            capture_output=True, text=True, timeout=30,
        )
        if result.returncode != 0:
            return json.dumps({"error": result.stderr.strip()})

        logs = json.loads(result.stdout) if result.stdout.strip() else []
        if not logs:
            return json.dumps({"message": f"No errors found in the last {hours} hour(s)."})
        return json.dumps(logs)
    except Exception as e:
        return json.dumps({"error": str(e)})


# --- Tool 4: List Storage Buckets ---

def list_storage_buckets() -> str:
    """Lists all Cloud Storage buckets in the current GCP project.

    Use this tool when the user asks about storage, data, or wants to see
    what buckets exist in their project.

    Returns:
        str: JSON string with bucket names and metadata.
    """
    try:
        result = subprocess.run(
            ["gcloud", "storage", "buckets", "list",
             "--project", PROJECT_ID,
             "--format", "json(name,location,storageClass,timeCreated)"],
            capture_output=True, text=True, timeout=30,
        )
        if result.returncode != 0:
            return json.dumps({"error": result.stderr.strip()})

        buckets = json.loads(result.stdout) if result.stdout.strip() else []
        return json.dumps(buckets)
    except Exception as e:
        return json.dumps({"error": str(e)})


# --- Tool 5: List Enabled APIs ---

def list_enabled_apis() -> str:
    """Lists all enabled Google Cloud APIs in the current project.

    Use this tool when the user wants to know what GCP services are active,
    verify that a specific API is enabled, or audit their project setup.

    Returns:
        str: JSON string with enabled API names and titles.
    """
    try:
        result = subprocess.run(
            ["gcloud", "services", "list", "--enabled",
             "--project", PROJECT_ID,
             "--format", "json(config.name,config.title)"],
            capture_output=True, text=True, timeout=30,
        )
        if result.returncode != 0:
            return json.dumps({"error": result.stderr.strip()})

        apis = json.loads(result.stdout) if result.stdout.strip() else []
        summary = [{"name": a["config"]["name"], "title": a["config"]["title"]} for a in apis]
        return json.dumps(summary)
    except Exception as e:
        return json.dumps({"error": str(e)})


ALL_TOOLS = [
    search_knowledge_base,
    list_cloud_run_services,
    check_recent_errors,
    list_storage_buckets,
    list_enabled_apis,
]

ops_agent = LlmAgent(
    name="gcp_ops_agent",
    model="gemini-2.5-flash",
    instruction="""You are a GCP Operations Assistant for project gcp-gcpmanupmplaygr-nprd-56436.
You help users understand their Google Cloud infrastructure, troubleshoot issues,
and follow GCP best practices.

Rules:
1. Always search the knowledge base FIRST when asked about best practices or how-to questions.
2. Use the infrastructure tools to provide real, current data about the user's project.
3. When reporting issues from logs, summarize the key errors and suggest remediation steps.
4. Be concise and actionable in your responses.
5. If you don't have enough information to answer, say so and suggest what tool to use.
6. For security-related questions, always reference the knowledge base for approved guidelines.
""",
    tools=ALL_TOOLS,
)

from google.adk.apps import App

app = App(
    name="gcp_ops_assistant",
    root_agent=ops_agent,
)
