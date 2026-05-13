#!/usr/bin/env bash
# Creates a timestamped backup of n8n data and workflow exports.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(dirname "$SCRIPT_DIR")"
BACKUP_DIR="$REPO_ROOT/backups"
TIMESTAMP=$(date +"%Y%m%d-%H%M%S")
ARCHIVE="$BACKUP_DIR/n8n-backup-$TIMESTAMP.tar.gz"

mkdir -p "$BACKUP_DIR"

echo "[backup] Starting n8n backup at $TIMESTAMP"

# Export workflows via n8n REST API before archiving
N8N_URL="${N8N_URL:-http://localhost:5678}"
API_KEY="${N8N_API_KEY:-}"
WORKFLOWS_DIR="$REPO_ROOT/workflows"

if [ -n "$API_KEY" ]; then
  echo "[backup] Exporting workflows via API..."
  curl -sf "$N8N_URL/api/v1/workflows" \
    -H "X-N8N-API-KEY: $API_KEY" \
    -o "$WORKFLOWS_DIR/_all-workflows.json" && \
    echo "[backup] Workflows exported to workflows/_all-workflows.json" || \
    echo "[backup] WARNING: Workflow API export failed (continuing)"
else
  echo "[backup] N8N_API_KEY not set — skipping API export (use UI export instead)"
fi

# Archive the data directory
if [ -d "$REPO_ROOT/data" ]; then
  echo "[backup] Archiving data/..."
  tar -czf "$ARCHIVE" -C "$REPO_ROOT" data/
  echo "[backup] Archive created: $ARCHIVE"
  echo "[backup] Size: $(du -sh "$ARCHIVE" | cut -f1)"
else
  echo "[backup] ERROR: data/ directory not found at $REPO_ROOT/data"
  exit 1
fi

# Prune backups older than 30 days
find "$BACKUP_DIR" -name "n8n-backup-*.tar.gz" -mtime +30 -exec rm {} \; && \
  echo "[backup] Pruned backups older than 30 days"

echo "[backup] Done."
