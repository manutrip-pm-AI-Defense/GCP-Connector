from mcp.server.mcpserver import MCPServer
from agent import (
    search_knowledge_base,
    list_cloud_run_services,
    check_recent_errors,
    list_storage_buckets,
    list_enabled_apis,
)

mcp = MCPServer(
    "GCP Ops Assistant",
    description="MCP server exposing GCP operations tools and a knowledge base",
)


@mcp.tool()
def search_kb(query: str) -> str:
    """Search the GCP best-practices knowledge base.

    Args:
        query: Topic or question to search for (e.g. "Cloud Run security", "IAM best practices").
    """
    return search_knowledge_base(query)


@mcp.tool()
def get_cloud_run_services() -> str:
    """List all Cloud Run services in the GCP project with their status and URLs."""
    return list_cloud_run_services()


@mcp.tool()
def get_recent_errors(service_name: str = "", hours: int = 1) -> str:
    """Check Cloud Logging for recent errors and warnings.

    Args:
        service_name: Optional Cloud Run service name to filter. Leave empty for all.
        hours: How many hours back to look. Defaults to 1.
    """
    return check_recent_errors(service_name, hours)


@mcp.tool()
def get_storage_buckets() -> str:
    """List all Cloud Storage buckets in the GCP project."""
    return list_storage_buckets()


@mcp.tool()
def get_enabled_apis() -> str:
    """List all enabled Google Cloud APIs in the project."""
    return list_enabled_apis()


@mcp.resource("gcp://project/info")
def project_info() -> str:
    """Returns basic project metadata."""
    return (
        "Project: gcp-gcpmanupmplaygr-nprd-56436\n"
        "Organization: Cisco Main\n"
        "Environment: NONPROD\n"
        "Data Classification: CONFIDENTIAL"
    )


if __name__ == "__main__":
    mcp.run()
