"""
Deploy a Vertex AI RAG Corpus and upload RAG files via REST API.

This creates real ragCorpora and ragFiles resources that AI Defense can discover.
PRD asset types: AI RAG Corpus + AI Files
"""

import subprocess
import json
import time
import os

PROJECT_ID = "gcp-gcpmanupmplaygr-nprd-56436"
PROJECT_NUMBER = "938599591022"
LOCATION = "us-west1"
BASE_URL = f"https://{LOCATION}-aiplatform.googleapis.com/v1beta1/projects/{PROJECT_NUMBER}/locations/{LOCATION}"

CORPUS_DISPLAY_NAME = "gcp-ops-knowledge-corpus"
CORPUS_DESCRIPTION = "RAG corpus containing GCP operations documentation for the ops assistant agent."

DOCS_DIR = os.path.join(os.path.dirname(os.path.abspath(__file__)), "docs")

def get_access_token():
    result = subprocess.run(
        ["gcloud", "auth", "print-access-token"],
        capture_output=True, text=True
    )
    return result.stdout.strip()

def api_call(method, url, data=None):
    token = get_access_token()
    cmd = ["curl", "-s", "-X", method, url,
           "-H", f"Authorization: Bearer {token}",
           "-H", "Content-Type: application/json"]
    if data:
        cmd.extend(["-d", json.dumps(data)])
    result = subprocess.run(cmd, capture_output=True, text=True)
    return json.loads(result.stdout) if result.stdout else {}

def upload_file(corpus_name, file_path, display_name, description):
    token = get_access_token()
    url = f"https://{LOCATION}-aiplatform.googleapis.com/v1beta1/{corpus_name}/ragFiles:upload"

    upload_config = {
        "ragFile": {
            "displayName": display_name,
            "description": description
        }
    }

    cmd = [
        "curl", "-s", "-X", "POST", url,
        "-H", f"Authorization: Bearer {token}",
        "-F", f"rag_file_upload_config={json.dumps(upload_config)};type=application/json",
        "-F", f"file=@{file_path}"
    ]
    result = subprocess.run(cmd, capture_output=True, text=True)
    return json.loads(result.stdout) if result.stdout else {}

# Step 1: Create RAG Corpus with serverless (rag_managed_db) backend
print(f"Creating RAG corpus '{CORPUS_DISPLAY_NAME}'...")

corpus_body = {
    "displayName": CORPUS_DISPLAY_NAME,
    "description": CORPUS_DESCRIPTION,
    "ragVectorDbConfig": {
        "ragManagedDb": {}
    }
}

response = api_call("POST", f"{BASE_URL}/ragCorpora", corpus_body)
print(f"Create response: {json.dumps(response, indent=2)}")

if "name" not in response:
    print("ERROR: Failed to create corpus")
    exit(1)

operation_name = response["name"]
print(f"Operation: {operation_name}")

# Poll for operation completion
print("Waiting for corpus creation...")
for i in range(30):
    token = get_access_token()
    op_url = f"https://{LOCATION}-aiplatform.googleapis.com/v1beta1/{operation_name}"
    op_result = api_call("GET", op_url)
    if op_result.get("done"):
        print("Corpus creation complete!")
        corpus_response = op_result.get("response", {})
        corpus_name = corpus_response.get("name", "")
        print(f"Corpus resource name: {corpus_name}")
        break
    print(f"  Still creating... ({i+1}/30)")
    time.sleep(10)
else:
    print("Timed out waiting for corpus creation")
    exit(1)

print()

# Step 2: Upload RAG files
files_to_upload = [
    ("gcp-security-best-practices.txt", "gcp-security-best-practices", "GCP security best practices and IAM guidelines."),
    ("vertex-ai-operations-guide.txt", "vertex-ai-operations-guide", "Vertex AI operational monitoring and troubleshooting guide."),
    ("incident-response-runbook.txt", "incident-response-runbook", "Cloud incident response procedures and escalation paths."),
]

print("Uploading RAG files...")
for filename, display_name, description in files_to_upload:
    file_path = os.path.join(DOCS_DIR, filename)
    print(f"  Uploading {filename}...")
    result = upload_file(corpus_name, file_path, display_name, description)
    if "ragFile" in result:
        print(f"    Uploaded: {result['ragFile'].get('name', 'unknown')}")
    elif "error" in result:
        print(f"    Error: {result['error'].get('message', 'unknown error')}")
    else:
        print(f"    Response: {json.dumps(result, indent=2)}")

# Step 3: List files in corpus
print()
print("Listing all files in corpus...")
list_response = api_call("GET", f"https://{LOCATION}-aiplatform.googleapis.com/v1beta1/{corpus_name}/ragFiles")
files = list_response.get("ragFiles", [])
for f in files:
    print(f"  - {f.get('displayName', 'unknown')} ({f.get('name', '')})")

print()
print(f"Done! Corpus '{CORPUS_DISPLAY_NAME}' with {len(files)} files deployed.")
print(f"Corpus resource name: {corpus_name}")
