#!/bin/bash
# Fetch Vertex AI RAG Corpus and RAG Files details
# Usage: ./fetch_rag_corpus.sh [--json]

PROJECT_NUMBER="938599591022"
LOCATION="us-west1"
BASE_URL="https://${LOCATION}-aiplatform.googleapis.com/v1beta1/projects/${PROJECT_NUMBER}/locations/${LOCATION}"

TOKEN=$(gcloud auth print-access-token)

CORPUS_RESPONSE=$(curl -s "${BASE_URL}/ragCorpora" \
  -H "Authorization: Bearer ${TOKEN}")

if [ "$1" == "--json" ]; then
    echo "=== RAG Corpora ==="
    echo "$CORPUS_RESPONSE" | python3 -m json.tool
    echo ""

    CORPUS_NAMES=$(echo "$CORPUS_RESPONSE" | python3 -c "
import sys, json
data = json.load(sys.stdin)
for c in data.get('ragCorpora', []):
    print(c['name'])
" 2>/dev/null)

    for CORPUS_NAME in $CORPUS_NAMES; do
        echo "=== RAG Files in ${CORPUS_NAME} ==="
        curl -s "${BASE_URL}/ragCorpora/$(echo $CORPUS_NAME | grep -o '[0-9]*$')/ragFiles" \
          -H "Authorization: Bearer ${TOKEN}" | python3 -m json.tool
        echo ""
    done
    exit 0
fi

# Formatted markdown output
TMPFILE=$(mktemp)
echo "$CORPUS_RESPONSE" > "$TMPFILE"

python3 - "$TMPFILE" <<'PYEOF'
import sys, json
from datetime import datetime

with open(sys.argv[1]) as f:
    data = json.load(f)

corpora = data.get("ragCorpora", [])
if not corpora:
    print("No RAG corpora found.")
    sys.exit(0)

print(f"# Vertex AI RAG Corpora ({len(corpora)} found)\n")

for corpus in corpora:
    name = corpus.get("name", "")
    corpus_id = name.split("/")[-1] if name else "unknown"
    display_name = corpus.get("displayName", "unknown")
    description = corpus.get("description", "N/A")
    create_time = corpus.get("createTime", "N/A")
    update_time = corpus.get("updateTime", "N/A")

    embedding_config = corpus.get("ragEmbeddingModelConfig", {})
    embedding_endpoint = embedding_config.get("vertexPredictionEndpoint", {}).get("endpoint", "N/A")

    vector_db = corpus.get("ragVectorDbConfig", {})
    db_type = "RagManagedDb" if "ragManagedDb" in vector_db else "Unknown"

    status = corpus.get("corpusStatus", {}).get("state", "UNKNOWN")

    print(f"## {display_name}")
    print(f"- **Corpus ID:** {corpus_id}")
    print(f"- **Resource Name:** {name}")
    print(f"- **Description:** {description}")
    print(f"- **Status:** {status}")
    print(f"- **Created:** {create_time}")
    print(f"- **Updated:** {update_time}")
    print(f"- **Embedding Model:** {embedding_endpoint}")
    print(f"- **Vector DB Type:** {db_type}")
    print()
PYEOF

rm -f "$TMPFILE"

# Now list files for each corpus
CORPUS_IDS=$(echo "$CORPUS_RESPONSE" | python3 -c "
import sys, json
data = json.load(sys.stdin)
for c in data.get('ragCorpora', []):
    print(c['name'].split('/')[-1])
" 2>/dev/null)

for CORPUS_ID in $CORPUS_IDS; do
    FILES_RESPONSE=$(curl -s "${BASE_URL}/ragCorpora/${CORPUS_ID}/ragFiles" \
      -H "Authorization: Bearer ${TOKEN}")

    TMPFILE2=$(mktemp)
    echo "$FILES_RESPONSE" > "$TMPFILE2"

    python3 - "$TMPFILE2" "$CORPUS_ID" <<'PYEOF'
import sys, json

with open(sys.argv[1]) as f:
    data = json.load(f)

corpus_id = sys.argv[2]
files = data.get("ragFiles", [])
print(f"### RAG Files in corpus {corpus_id} ({len(files)} files)\n")

for f in files:
    name = f.get("name", "")
    file_id = name.split("/")[-1] if name else "unknown"
    display_name = f.get("displayName", "unknown")
    create_time = f.get("createTime", "N/A")
    status = f.get("fileStatus", {}).get("state", "UNKNOWN")
    gcs_uris = f.get("gcsSource", {}).get("uris", [])
    gcs_path = gcs_uris[0] if gcs_uris else "N/A"

    print(f"- **{display_name}**")
    print(f"  - File ID: {file_id}")
    print(f"  - Resource Name: {name}")
    print(f"  - Status: {status}")
    print(f"  - GCS Source: {gcs_path}")
    print(f"  - Created: {create_time}")
    print()
PYEOF

    rm -f "$TMPFILE2"
done
