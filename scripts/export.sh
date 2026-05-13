#!/usr/bin/env bash
# Exports all n8n workflows to the workflows/ directory via the REST API.
# Requires N8N_API_KEY to be set (n8n Settings → API → Create API key).
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(dirname "$SCRIPT_DIR")"
WORKFLOWS_DIR="$REPO_ROOT/workflows"

N8N_URL="${N8N_URL:-http://localhost:5678}"
API_KEY="${N8N_API_KEY:-}"

if [ -z "$API_KEY" ]; then
  echo "ERROR: N8N_API_KEY is not set."
  echo "Set it: export N8N_API_KEY=<your-key>"
  echo "Or create a .env with N8N_API_KEY and source it first."
  exit 1
fi

mkdir -p "$WORKFLOWS_DIR"

echo "[export] Fetching workflow list from $N8N_URL..."
WORKFLOWS=$(curl -sf "$N8N_URL/api/v1/workflows" \
  -H "X-N8N-API-KEY: $API_KEY" \
  -H "Accept: application/json")

COUNT=$(echo "$WORKFLOWS" | python3 -c "import sys,json; d=json.load(sys.stdin); print(len(d.get('data', [])))" 2>/dev/null || echo "?")
echo "[export] Found $COUNT workflows"

# Export each workflow individually for cleaner version control
echo "$WORKFLOWS" | python3 - <<'EOF'
import sys, json, os, re

data = json.load(sys.stdin)
workflows_dir = os.environ.get("WORKFLOWS_DIR", "workflows")

for wf in data.get("data", []):
    name = wf.get("name", "unnamed")
    slug = re.sub(r"[^a-z0-9]+", "-", name.lower()).strip("-")
    path = os.path.join(workflows_dir, f"{slug}.json")
    with open(path, "w") as f:
        json.dump(wf, f, indent=2)
    print(f"[export] Saved: {path}")
EOF
WORKFLOWS_DIR="$WORKFLOWS_DIR"

echo "[export] Done. Commit workflows/ to version control."
