# Architecture

## Overview

```
┌─────────────┐     poll/webhook     ┌─────────────┐
│   Notion    │ ──────────────────▶  │    n8n      │
│  (data)     │                      │  (orchestr) │
└─────────────┘                      └──────┬──────┘
                                            │
                          ┌─────────────────┼─────────────────┐
                          ▼                 ▼                 ▼
                   ┌────────────┐  ┌──────────────┐  ┌────────────┐
                   │   Claude   │  │   OpenAI     │  │  Markdown  │
                   │ (Anthropic)│  │  (GPT-4o)    │  │  Export    │
                   └────────────┘  └──────────────┘  └─────┬──────┘
                                                           │
                                                    ┌──────▼──────┐
                                                    │ NotebookLM  │
                                                    │ (knowledge) │
                                                    └─────────────┘
```

---

## Notion — Single Source of Truth

Every piece of content originates in Notion. Pages contain structured properties (title, status, tags, content, summary) that drive all downstream automation. No data is created or stored elsewhere without a Notion origin.

**Key database properties:**

| Property | Type | Purpose |
|----------|------|---------|
| Name | Title | Page identifier |
| Status | Select | Controls export eligibility (Draft / Published) |
| Summarized | Checkbox | Prevents re-processing |
| Summary | Rich text | Written back by AI |
| Tags | Multi-select | Written back by OpenAI |
| Content | Rich text | Source material for AI |
| Date | Date | Used in Markdown filename |

---

## n8n — Orchestration Layer

n8n runs self-hosted via Docker and coordinates all automation. It never stores canonical data — it reads from Notion, calls AI APIs, and writes results back.

**Three core workflows:**

| Workflow | Trigger | Purpose |
|----------|---------|---------|
| `notion-summary` | Hourly cron | Summarize unsummarized pages via Claude |
| `ai-routing` | Webhook POST | Route arbitrary tasks to OpenAI or Claude |
| `export-markdown` | Daily 3am cron | Export published pages as Markdown |

Workflow state is version-controlled as JSON in `workflows/`. Always export after editing in the UI.

---

## AI Routing Concept

The `ai-routing` workflow acts as a dispatcher. Callers POST a payload with `task_type` and `content`. The Switch node routes to the appropriate model:

```
task_type = "summarize"  →  Claude (better at long-form synthesis)
task_type = "tag"        →  OpenAI GPT-4o-mini (fast, cheap, structured output)
task_type = "cleanup"    →  Claude (stronger prose editing)
```

This separation keeps costs predictable and allows swapping models per task without rewiring the whole system.

**Webhook payload:**

```json
{
  "task_type": "summarize",
  "content": "Your text here...",
  "metadata": {}
}
```

---

## Markdown Export Flow

1. `export-markdown` runs at 3am daily
2. Fetches all Notion pages with `Status = Published`
3. Converts each page to a Markdown file with YAML frontmatter (title, date, tags, notion_id)
4. Writes `.md` files to `/home/node/.n8n/exports/` inside the container (mapped to `./data/exports/` on the host)
5. Files are ready for NotebookLM ingestion

**Output file format:**

```
YYYY-MM-DD-page-title-slug.md
```

---

## NotebookLM Ingestion Strategy

NotebookLM ingests static Markdown files as knowledge sources.

**Manual ingestion (current):**

1. Run `bash scripts/export.sh` to trigger the export workflow
2. Open NotebookLM → New notebook → Add sources → Upload files from `data/exports/`
3. Rebuild the notebook index

**Future: Automated ingestion**

NotebookLM does not currently offer a public API. When available, add a node at the end of `export-markdown` to POST files to the ingestion endpoint. The `notion_id` in frontmatter enables deduplication.
