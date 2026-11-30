"""Seeds the Vertex AI Search data store with GCP best-practice documents.

Steps:
  1. Uploads each doc as a JSON file to a GCS bucket
  2. Imports the documents into the Vertex AI Search data store

Prerequisites (run these first — see README.md):
  - Enable discoveryengine.googleapis.com
  - Create a data store via gcloud
  - Create GCS bucket for source docs
"""

import json
import os
import subprocess
from google.cloud import storage

PROJECT_ID = "gcp-gcpmanupmplaygr-nprd-56436"
LOCATION = "global"
DATA_STORE_ID = "gcp-ops-kb"
GCS_BUCKET = f"{PROJECT_ID}-ops-kb-docs"

# --- Step 1: Upload documents to GCS ---

print("Uploading documents to Cloud Storage...")
gcs_client = storage.Client(project=PROJECT_ID)

try:
    bucket = gcs_client.get_bucket(GCS_BUCKET)
except Exception:
    bucket = gcs_client.create_bucket(GCS_BUCKET, location="US")
    print(f"  Created bucket: gs://{GCS_BUCKET}")

with open("knowledge/gcp-docs.json", "r") as f:
    docs = json.load(f)

for doc in docs:
    doc_id = doc["title"].lower().replace(" ", "-")
    blob = bucket.blob(f"docs/{doc_id}.json")

    # Vertex AI Search expects documents with id, content, and metadata
    search_doc = {
        "id": doc_id,
        "structData": {
            "title": doc["title"],
            "category": doc["category"],
            "tags": doc["tags"],
        },
        "content": {
            "mimeType": "text/plain",
            "uri": f"gs://{GCS_BUCKET}/docs/{doc_id}.txt",
        },
    }

    # Upload the raw text content
    text_blob = bucket.blob(f"docs/{doc_id}.txt")
    text_blob.upload_from_string(
        f"{doc['title']}\n\n{doc['content']}",
        content_type="text/plain",
    )

    # Upload the structured JSON
    blob.upload_from_string(
        json.dumps(search_doc),
        content_type="application/json",
    )
    print(f"  Uploaded: {doc['title']}")

# --- Step 2: Import into Vertex AI Search data store ---

print("\nImporting documents into Vertex AI Search data store...")
result = subprocess.run(
    [
        "gcloud", "alpha", "discovery-engine", "documents", "import",
        "--project", PROJECT_ID,
        "--location", LOCATION,
        "--data-store", DATA_STORE_ID,
        "--source", f"gs://{GCS_BUCKET}/docs/",
        "--input-format", "content",
    ],
    capture_output=True,
    text=True,
)

if result.returncode == 0:
    print("Import started successfully!")
    print(result.stdout)
else:
    print(f"Import via gcloud failed (may need console import): {result.stderr}")
    print("\nAlternative: Import manually from the Agent Builder console:")
    print(f"  1. Go to Agent Builder > Data Stores > {DATA_STORE_ID}")
    print(f"  2. Click 'Import' > 'Cloud Storage'")
    print(f"  3. Select gs://{GCS_BUCKET}/docs/")

print("\nDone! Documents are in GCS and ready for Vertex AI Search.")
