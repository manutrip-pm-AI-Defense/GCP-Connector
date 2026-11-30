"""
Deploy a GCP Operations Assistant as a Vertex AI Reasoning Engine.

This creates a real reasoningEngine resource that AI Defense can discover.
"""

import vertexai
from vertexai import agent_engines

PROJECT_ID = "gcp-gcpmanupmplaygr-nprd-56436"
LOCATION = "us-central1"
DISPLAY_NAME = "gcp-ops-assistant"

STAGING_BUCKET = "gs://gcp-gcpmanupmplaygr-nprd-56436-agent-engine"

vertexai.init(
    project=PROJECT_ID,
    location=LOCATION,
    staging_bucket=STAGING_BUCKET,
)


def get_gcp_service_status(service_name: str) -> dict:
    """Check the status of a GCP service.

    Args:
        service_name: The name of the GCP service to check (e.g., "compute", "storage", "aiplatform").

    Returns:
        A dictionary with the service name and its current status.
    """
    known_services = {
        "compute": "ENABLED",
        "storage": "ENABLED",
        "aiplatform": "ENABLED",
        "dialogflow": "ENABLED",
        "discoveryengine": "ENABLED",
        "logging": "ENABLED",
        "monitoring": "ENABLED",
    }
    status = known_services.get(service_name.lower(), "UNKNOWN")
    return {"service": service_name, "status": status}


def get_ops_recommendation(issue_type: str) -> dict:
    """Get an operations recommendation for a given issue type.

    Args:
        issue_type: The type of operational issue (e.g., "high_latency", "error_rate", "cost_optimization", "security").

    Returns:
        A dictionary with the issue type and recommended action.
    """
    recommendations = {
        "high_latency": "Check endpoint scaling configuration. Consider increasing min replicas or upgrading machine type.",
        "error_rate": "Review Cloud Logging for error patterns. Check model serving container health and resource limits.",
        "cost_optimization": "Review idle endpoints and undeployed models. Consider scheduled scaling for non-production workloads.",
        "security": "Audit IAM bindings on AI resources. Ensure VPC-SC perimeters cover Vertex AI endpoints. Check for public endpoint exposure.",
    }
    recommendation = recommendations.get(
        issue_type.lower(), "No specific recommendation available for this issue type."
    )
    return {"issue_type": issue_type, "recommendation": recommendation}


agent = agent_engines.LangchainAgent(
    model="gemini-2.5-flash",
    tools=[get_gcp_service_status, get_ops_recommendation],
    agent_executor_kwargs={"return_intermediate_steps": True},
    model_kwargs={
        "temperature": 0.1,
        "max_output_tokens": 1024,
    },
)

print(f"Deploying reasoning engine '{DISPLAY_NAME}' to {LOCATION}...")
print("This may take a few minutes...")

remote_agent = agent_engines.create(
    agent_engine=agent,
    display_name=DISPLAY_NAME,
    description="GCP Operations Assistant — AI agent for cloud operations monitoring, service status checks, and operational recommendations.",
    requirements=[
        "google-cloud-aiplatform[adk,langchain]",
        "langchain-google-vertexai",
    ],
)

print(f"\nDeployed successfully!")
print(f"Resource name: {remote_agent.resource_name}")
print(f"Display name: {DISPLAY_NAME}")

response = remote_agent.query(input="What is the status of the aiplatform service?")
print(f"\nTest query response: {response}")
