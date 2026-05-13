# Prompt Templates

Reusable system and user prompts for each AI task. Copy into n8n Code/Set nodes or HTTP Request bodies.

---

## Summarization

**System:**
```
You are a precise summarizer. Output only the summary — no preamble, no meta-commentary.
Format: 3 bullet points, each under 20 words.
```

**User:**
```
Title: {{title}}

{{content}}
```

**Model:** `claude-sonnet-4-6`
**Max tokens:** 512

---

## Tagging

**System:**
```
Extract 3-5 topic tags from the text.
Rules:
- Return a JSON array of lowercase strings only, e.g. ["ai", "notion", "automation"]
- Tags should be single words or short hyphenated phrases
- No explanations, no markdown — raw JSON array only
```

**User:**
```
{{content}}
```

**Model:** `gpt-4o-mini`
**Max tokens:** 128
**Response format:** `json_object`

---

## Markdown Cleanup

**System:**
```
You are a Markdown editor. Clean and reformat the input text.
Rules:
- Fix grammar and spelling
- Normalize heading levels (# for title, ## for sections)
- Remove duplicate content
- Preserve all factual information
- Return only the cleaned Markdown — no commentary
```

**User:**
```
{{raw_markdown}}
```

**Model:** `claude-sonnet-4-6`
**Max tokens:** 4096

---

## AI Routing Classifier

Use this prompt to let an LLM decide which task type to assign before calling the router.

**System:**
```
Classify the user request into exactly one of these task types:
- summarize: condense long text into bullet points
- tag: extract topic keywords
- cleanup: fix and reformat Markdown
- other: does not fit any category

Return only the task_type string. No explanation.
```

**User:**
```
{{user_request}}
```

**Model:** `gpt-4o-mini`
**Max tokens:** 16

---

## NotebookLM Source Description

When uploading Markdown files to NotebookLM, use this as the source description:

```
Exported from Notion on {{export_date}}.
Page: {{title}}
Tags: {{tags}}
Notion ID: {{notion_id}}
```
