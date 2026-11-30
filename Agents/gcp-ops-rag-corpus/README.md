# gcp-ops-rag-corpus

Vertex AI RAG Corpus — PRD MVP asset type for AI Defense GCP connector.

## Deployed Resources

### RAG Corpus
- **Resource name:** `projects/938599591022/locations/us-west1/ragCorpora/6917529027641081856`
- **Display name:** `gcp-ops-knowledge-corpus`
- **Location:** us-west1
- **Embedding model:** text-embedding-005
- **Vector DB:** RagManagedDb (serverless)
- **GCS source:** `gs://gcp-gcpmanupmplaygr-nprd-56436-agent-engine/rag-docs/`

### RAG Files (3)
| File | ID | Status |
|------|-----|--------|
| gcp-security-best-practices.txt | 5801013223132017518 | ACTIVE |
| vertex-ai-operations-guide.txt | 5801013222620487799 | ACTIVE |
| incident-response-runbook.txt | 5801013226860593609 | ACTIVE |

## Deploy

```bash
# Deploy corpus and import files
python3 deploy_rag_corpus.py
```

## Fetch API details

```bash
../../GCP_Asset_Details/fetch_rag_corpus.sh         # Formatted markdown
../../GCP_Asset_Details/fetch_rag_corpus.sh --json   # Raw JSON
```
