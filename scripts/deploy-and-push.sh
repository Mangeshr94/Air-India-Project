#!/bin/bash
# ==============================================================================
# Air India Salesforce CRM - Automated Deployment & GitHub Setup Script
# ==============================================================================

set -e

echo "=== Step 1: Checking Salesforce CLI Authentication ==="
sf org display || { echo "Please log in using: sf org login web -a AirIndiaOrg -d"; exit 1; }

echo "=== Step 2: Deploying Metadata to Salesforce Org ==="
sf project deploy start --verbose

echo "=== Step 3: Initializing Git and Preparing for Push ==="
if [ ! -d ".git" ]; then
    git init
    git branch -M main
fi

git add .
git commit -m "feat: complete Air India CRM v3.0 metadata & codebase implementation"

echo ""
echo "=============================================================================="
echo "Deployment Complete! To push this directly to your GitHub repository, run:"
echo "  git remote add origin https://github.com/<your-username>/<your-repo-name>.git"
echo "  git push -u origin main"
echo "=============================================================================="