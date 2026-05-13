#!/usr/bin/env bash
# Restores n8n data from a backup archive.
# Usage: bash scripts/restore.sh <path-to-backup.tar.gz>
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(dirname "$SCRIPT_DIR")"
ARCHIVE="${1:-}"

if [ -z "$ARCHIVE" ]; then
  echo "Usage: $0 <path-to-backup.tar.gz>"
  echo ""
  echo "Available backups:"
  ls -lh "$REPO_ROOT/backups/"*.tar.gz 2>/dev/null || echo "  (none found)"
  exit 1
fi

if [ ! -f "$ARCHIVE" ]; then
  echo "ERROR: Archive not found: $ARCHIVE"
  exit 1
fi

echo "[restore] Archive: $ARCHIVE"
echo "[restore] Target:  $REPO_ROOT/data/"
echo ""
read -r -p "This will overwrite ./data/ — continue? [y/N] " confirm
if [[ ! "$confirm" =~ ^[Yy]$ ]]; then
  echo "[restore] Aborted."
  exit 0
fi

# Stop n8n if running
if docker ps --format '{{.Names}}' | grep -q '^n8n$'; then
  echo "[restore] Stopping n8n container..."
  docker stop n8n
  RESTART_N8N=true
else
  RESTART_N8N=false
fi

# Restore
echo "[restore] Extracting archive..."
rm -rf "$REPO_ROOT/data"
tar -xzf "$ARCHIVE" -C "$REPO_ROOT"
echo "[restore] Data restored to $REPO_ROOT/data/"

# Restart n8n if it was running
if [ "$RESTART_N8N" = true ]; then
  echo "[restore] Restarting n8n..."
  docker start n8n
fi

echo "[restore] Done. n8n data restored from $ARCHIVE"
