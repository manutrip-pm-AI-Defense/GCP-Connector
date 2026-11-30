# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

This is a Google Cloud Platform (GCP) project workspace for development and experimentation.

**Project Details:**
- **Project Name:** GCPManuPMPlayground
- **Project ID:** gcp-gcpmanupmplaygr-nprd-56436
- **Tenant:** PM-Cloud-Tenant-BLR
- **Organization:** Cisco Main (ID: 134289361963)
- **Lifecycle:** NONPROD
- **Data Classification:** CONFIDENTIAL

## GCP Authentication

✅ **Already configured locally:**
- Account: `manutrip@cisco.com`
- Project: `gcp-gcpmanupmplaygr-nprd-56436`
- gcloud CLI: v586.0.0

To re-authenticate or switch accounts:
```bash
gcloud auth login
gcloud config set project gcp-gcpmanupmplaygr-nprd-56436
```

## Common GCP Commands

```bash
# List all projects
gcloud projects list

# List active services
gcloud services list --enabled

# Deploy to Cloud Run
gcloud run deploy SERVICE_NAME --source .

# View logs
gcloud logging read "resource.type=cloud_run_revision" --limit 50

# List Cloud Storage buckets
gsutil ls

# View IAM policy
gcloud projects get-iam-policy gcp-gcpmanupmplaygr-nprd-56436
```

## Security & Compliance

- This is a **NONPROD** environment with **CONFIDENTIAL** data classification
- Never commit GCP service account keys or credentials to version control
- Use workload identity or environment-based authentication when possible
- Follow Cisco security policies for cloud resource management
