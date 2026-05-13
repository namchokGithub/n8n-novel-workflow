# Flow Diagrams

## notion-summary workflow

```mermaid
flowchart LR
    A([Schedule\nEvery hour]) --> B[Get Notion pages\nSummarized = false]
    B --> C[Build prompt\nper page]
    C --> D[Claude API\nSummarize]
    D --> E[Write summary\nback to Notion]
    E --> F{More pages?}
    F -- yes --> C
    F -- no --> G([Done])
```

---

## ai-routing workflow

```mermaid
flowchart TD
    A([Webhook\nPOST /ai-route]) --> B{task_type?}
    B -- summarize --> C[Claude\nclaude-sonnet-4-6]
    B -- tag --> D[OpenAI\ngpt-4o-mini]
    B -- cleanup --> E[Claude\nclaude-sonnet-4-6]
    B -- unknown --> F([400 No route])
    C --> G[Merge]
    D --> G
    E --> G
    G --> H([Respond JSON])
```

---

## export-markdown workflow

```mermaid
flowchart LR
    A([Schedule\n3am daily]) --> B[Get Notion pages\nStatus = Published]
    B --> C[Convert to\nMarkdown + frontmatter]
    C --> D[Write .md file\nto /data/exports/]
    D --> E{More pages?}
    E -- yes --> C
    E -- no --> F([Upload to\nNotebookLM manually])
```

---

## Overall system data flow

```
Notion DB
  │
  ├── [hourly]   → notion-summary → Claude → Notion (summary written back)
  │
  ├── [on-demand] → ai-routing webhook
  │                    ├── summarize → Claude
  │                    ├── tag       → OpenAI → response JSON
  │                    └── cleanup   → Claude
  │
  └── [daily 3am] → export-markdown → .md files → NotebookLM
```
