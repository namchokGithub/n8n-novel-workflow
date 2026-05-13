# n8n-novel-workflow

AI-powered automation stack: Notion as single source of truth, n8n as orchestration layer, OpenAI/Claude for intelligence, Markdown export for NotebookLM ingestion.

---

## Architecture Overview

```
Notion (data) → n8n (orchestrate) → OpenAI / Claude (process)
                                  → Markdown files → NotebookLM
```

| Layer | Tool | Role |
|-------|------|------|
| Data | Notion | Source of truth for all content and tasks |
| Orchestration | n8n | Workflow automation, scheduling, routing |
| AI | OpenAI / Claude | Summarization, tagging, cleanup, routing |
| Export | Markdown pipeline | Feeds NotebookLM knowledge base |
| Infrastructure | Docker Compose | Local self-hosted runtime |

---

## Setup

### 1. Prerequisites

- Docker + Docker Compose installed
- Notion integration token
- OpenAI and/or Anthropic API keys

### 2. Clone and configure

```bash
git clone <repo-url>
cd n8n-novel-workflow
cp .env.example .env
# Edit .env with your real keys and encryption key
openssl rand -hex 32   # use this output as N8N_ENCRYPTION_KEY
```

### 3. Start n8n

```bash
docker compose up -d
```

n8n UI → http://localhost:5678

### 4. Stop / restart

```bash
docker compose down        # stop (data persists in ./data)
docker compose restart n8n # restart container only
docker compose logs -f n8n # follow logs
```

---

## Workflow Export / Import

### Export from UI

1. Open workflow in n8n
2. Menu (⋮) → **Download**
3. Save `.json` to `workflows/`

### Export via CLI (all workflows)

```bash
bash scripts/export.sh
```

### Import

1. n8n UI → **Workflows** → **Import from file**
2. Select JSON from `workflows/`

Or via API:

```bash
curl -X POST http://localhost:5678/api/v1/workflows \
  -H "X-N8N-API-KEY: <your-api-key>" \
  -H "Content-Type: application/json" \
  -d @workflows/notion-summary.json
```

---

## Workflow Naming Convention

```
<source>-<action>[-<destination>]
```

| Example | Meaning |
|---------|---------|
| `notion-summary` | Fetch Notion pages → generate summary |
| `ai-routing` | Classify task → route to correct AI |
| `export-markdown` | Notion pages → Markdown files |
| `notion-tag-openai` | Notion → tag via OpenAI |

---

## Backup Strategy

### Manual backup

```bash
bash scripts/backup.sh
```

Creates timestamped archive in `backups/` containing:
- n8n SQLite database
- Workflow JSON exports
- Credential metadata (no secrets)

### Restore

```bash
bash scripts/restore.sh backups/n8n-backup-YYYYMMDD-HHMMSS.tar.gz
```

### Automated backup (cron)

```bash
# Run backup daily at 2am
0 2 * * * /path/to/repo/scripts/backup.sh >> /var/log/n8n-backup.log 2>&1
```

---

## PostgreSQL Migration

When SQLite becomes a bottleneck:

1. Stop n8n: `docker compose down`
2. Uncomment PostgreSQL blocks in `docker-compose.yml`
3. Add `POSTGRES_PASSWORD` to `.env`
4. `docker compose up -d`
5. n8n auto-migrates schema on first boot

---

## Directory Reference

```
data/       → n8n runtime data (gitignored, Docker bind mount)
backups/    → timestamped backup archives (gitignored)
workflows/  → workflow JSON exports (version controlled)
docs/       → architecture, diagrams, prompt templates
scripts/    → backup, restore, export utilities
```
