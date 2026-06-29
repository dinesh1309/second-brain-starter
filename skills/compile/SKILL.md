---
name: compile
description: |
  Knowledge compiler for your Obsidian vault. Reads raw notes from inbox/ and
  sessions/, classifies them by domain, and synthesizes them into compiled
  concept articles in knowledge/graph/<domain>/. Inspired by Karpathy's LLM
  Knowledge Base pattern. Run manually when raw notes have accumulated.
allowed-tools:
  - Read
  - Write
  - Edit
  - Grep
  - Glob
  - Bash
  - Agent
  - AskUserQuestion
  - mcp__smart-connections__search_by_text
  - mcp__smart-connections__search_similar
  - mcp__smart-connections__list_indexed
  - mcp__smart-connections__get_note
---

# /compile — Knowledge Compiler

## Philosophy

Raw captures accumulate in landing zones but never become knowledge. Clippings sit
unread, inbox notes pile up, session notes stay sparse. The compile step turns raw
material into synthesized concept articles — distilled, linked, and findable.

This skill is the missing piece between capture and retrieval. `/discover` finds
cross-domain collisions; `/compile` builds the domain wikis that `/discover` operates on.

## Vault Path

Read the vault path at runtime — never hardcode it:

```bash
cat ~/.claude/vault-path
```

All paths below are relative to that vault root. Do NOT make changes outside it.

## Landing Zones (inputs)

| Zone | What lands here | Typical format |
|---|---|---|
| `inbox/` | Mixed: project briefs, emails, research, TODOs | Varied frontmatter quality |
| `sessions/` | Meeting notes, reflections | Sparse — often just hashtags + bullets |
| `Clippings/` | (Optional) Web articles, if you use the Obsidian Web Clipper | Full YAML frontmatter |

## Domains

Domains are the buckets compiled knowledge gets filed under. They are stored in
`compile-log.md` and grow over time. Start with a small general set:

- `ideas` — concepts, insights, things worth keeping
- `people` — notes about people and relationships
- `projects` — work and project knowledge
- `references` — book notes, article summaries, links
- `learning` — things you're studying or figuring out

These are only a starting point. The LLM proposes new domains as your notes reveal
them; you confirm each via AskUserQuestion. Rename or replace these to fit your life.

## Execution Flow

Run all four phases sequentially. Do NOT skip phases. Do NOT make changes outside
the vault path.

---

### PHASE 1: SCAN

**Step 1.1 — Read compile log**

Read `knowledge/memory/compile-log.md`. Parse the YAML frontmatter `compiled_notes`
list. If the file doesn't exist, treat as empty (first run — create the skeleton
after Phase 4).

**Step 1.2 — Scan landing zones**

Glob all `.md` files in:
- `Clippings/*.md`
- `inbox/*.md` (top-level only, not subdirectories)
- `sessions/*.md` (top-level only, not subdirectories)

For each file:
1. Read the file content
2. Compute a content fingerprint: take the first 200 characters of the body text
   (excluding YAML frontmatter) as the fingerprint. This is simpler than hashing
   and sufficient for change detection.
3. Compare against the compile log:
   - If file path + fingerprint match an entry → **skip** (already compiled, unchanged)
   - If file path matches but fingerprint differs → mark as **updated** (re-compile)
   - If file path is new → mark as **new**

**Step 1.3 — Classify quality**

For each `new` or `updated` file, read the full content and classify:

- **compilable** — has enough substance to contribute to a concept article. Minimum:
  3+ sentences of prose, or a structured list with 5+ items, or a code/architecture
  description. The note contains knowledge, not just action items.
- **task** — action-only note with a pending decision, follow-up, or review (stock
  alerts, draft proposals, job applications, resumes to maintain, RFPs to respond to).
  Has extractable *work* even if not extractable *knowledge*. Route to task-inbox.
  Assign a `task_type`: `decide` | `follow-up` | `review` | `respond`.
- **stub** — too sparse to compile AND no pending action. Navigation-only web clips,
  duplicates, fully resolved items, or under 100 characters of body text. Log as
  `skip` and discard (archive to `archive/skipped/`).

**Step 1.4 — Report scan results**

Print:
```
SCAN COMPLETE
─────────────
Clippings:  N new, M updated, K skipped (already compiled)
inbox:      N new, M updated, K skipped
sessions:   N new, M updated, K skipped

Compilable: N notes
Tasks:      T notes (routed to task-inbox)
Stubs:      M notes (discarded)
```

If zero compilable AND zero task notes, stop here and report:
> "No new compilable or actionable notes found. All notes either previously processed or too sparse."

---

### PHASE 2: MATCH & PLAN

**Step 2.1 — Classify domains**

For each compilable note, determine the primary domain by reading the note content,
tags, and context. Use the domain list from compile-log.md (or the starter list on
first run).

Rules:
- Match to the most specific domain that fits
- If a note spans two domains equally, flag it for user decision in Phase 3
- If no existing domain fits, propose a new domain name

**Step 2.2 — Find merge candidates**

For each compilable note, search for existing compiled articles it could merge into:

```
mcp__smart-connections__search_by_text(
  query: "<one-line summary of the note's core concept>",
  limit: 5,
  threshold: 0.5
)
```

Filter results to only `knowledge/graph/` paths. Score:
- similarity ≥ 0.75 → **strong merge candidate** (auto-suggest MERGE)
- similarity 0.60–0.74 → **weak merge candidate** (present both options to user)
- similarity < 0.60 → **no match** (suggest CREATE)

If Smart Connections MCP is unavailable, fall back to Grep-based keyword matching:
search for the note's key terms in `knowledge/graph/**/*.md` titles and content.
Warn the user: "Semantic matching unavailable, using keyword fallback."

**Step 2.3 — Cluster related source notes**

Check if multiple compilable notes from this run discuss the same topic. Use
semantic similarity between the source notes themselves:
- If 2+ notes are about the same concept (similarity ≥ 0.70), group them
  into a single compilation unit → one article from multiple sources.

**Step 2.4 — Build compilation plan**

For each note, produce one of:
- `CREATE <domain>/<Proposed Article Title>.md` — new concept article (compilable)
- `MERGE into <domain>/<Existing Article>.md` — add insights to existing article (compilable)
- `TASK <task_type>` — route to `knowledge/memory/task-inbox.md` as tracked action
- `SKIP (stub)` — logged and discarded to `archive/skipped/`

---

### PHASE 3: REVIEW

**Step 3.1 — Present the plan**

Use `AskUserQuestion` to present the full compilation plan:

```
COMPILATION PLAN
────────────────
1. CREATE learning/Spaced Repetition - how memory consolidates.md
   Source: inbox/Article on spaced repetition.md
   Domain: learning

2. MERGE into ideas/Habit Formation.md
   Source: inbox/Notes on building a morning routine.md
   Match: knowledge/graph/ideas/Habit Formation.md (0.78)

3. CREATE projects/Home Renovation Plan.md
   Sources: inbox/Kitchen quotes.md, inbox/Contractor call notes.md
   Domain: projects (clustered — 2 notes)

4. SKIP inbox/TODO - Call the plumber.md (action-only)
5. SKIP sessions/quick-call-notes.md (stub)

Actions: [approve all / select individually / abort]
```

**Step 3.2 — Process user decisions**

User can:
- **Approve all** — proceed with entire plan
- **Select individually** — yes/no per item, with option to reassign domain
- **Abort** — stop, no writes

For ambiguous domain classifications (flagged in Step 2.1), ask:
> "This note could be [domain-a] or [domain-b]. Which domain?"

---

### PHASE 4: COMPILE

**Step 4.1 — Create new articles**

For each approved CREATE action, write a new file:

Path: `knowledge/graph/<domain>/<Concept Title>.md`

Create the domain subdirectory if it doesn't exist.

Template:
```markdown
---
title: "<Concept Title>"
date: YYYY-MM-DD
tags:
  - "#compiled"
  - "#<domain>"
type: compiled
domain: <domain>
sources:
  - "<relative path to source 1>"
  - "<relative path to source 2>"
last_compiled: YYYY-MM-DD
---

# <Concept Title>

> [!info] Compiled by /compile from N source notes

## Summary

<2-3 sentence synthesis of the concept. Not a copy-paste — a distilled understanding
that captures the essence across all source notes.>

## Key Insights

- <Insight 1 — attributed with [[source]] wikilink>
- <Insight 2>
- <Insight 3>

## Details

<Prose explanation. Synthesized from all source notes. Structure based on what
the content warrants — could be chronological, compare/contrast, how-to, or
concept breakdown. Use wikilinks to related vault notes.>

## Open Questions

- <Questions raised by the source material that aren't yet answered>

## Sources

- [[<Source note 1 filename without .md>]] — <one-line what this source contributed>
- [[<Source note 2 filename without .md>]] — <one-line what this source contributed>
```

**Voice for compiled articles:**
- Direct, practitioner tone (match the voice of the vault owner's own notes)
- Specific, not vague. Name actual concepts, tools, people.
- No filler. Every sentence earns its place.
- Synthesize, don't summarize. The compiled article should contain insight the
  source notes don't explicitly state.

**Step 4.2 — Merge into existing articles**

For each approved MERGE action:
1. Read the existing article
2. Add new insights under a new section: `## Update — YYYY-MM-DD`
   Place it after the existing Details section, before Sources.
3. Add the new source path to the `sources:` frontmatter list
4. Update `last_compiled:` date in frontmatter
5. Add any new wikilinks to existing sections where relevant

Never delete or rewrite existing content. Additive only.

**Step 4.3 — Annotate source notes**

For each compiled source note, add to its YAML frontmatter:
```yaml
compiled_to: "[[<Article Title>]]"
compiled_date: YYYY-MM-DD
```

If the source has existing frontmatter, use Edit to add the fields.
If no frontmatter exists, add a minimal frontmatter block:
```yaml
---
compiled_to: "[[<Article Title>]]"
compiled_date: YYYY-MM-DD
---
```

**Step 4.4 — Update domain indexes**

For each domain that received new or updated articles, regenerate
`knowledge/graph/<domain>/_index.md`:

```markdown
---
title: "<Domain Name> — Compiled Index"
date: YYYY-MM-DD
tags:
  - "#index"
  - "#compiled"
type: index
domain: <domain>
article_count: N
---

# <Domain Name>

> [!info] Auto-maintained by /compile. N articles.

| Article | Summary | Sources | Last Updated |
|---|---|---|---|
| [[Article 1]] | One-line summary | 3 | 2026-04-03 |
| [[Article 2]] | One-line summary | 1 | 2026-03-28 |
```

**Step 4.5 — Route task items**

For each note classified as `task`, append a row to `knowledge/memory/task-inbox.md`.
If the file doesn't exist, create it with the skeleton in the "Task Inbox Template"
section below.

Row format (pipe-separated table row):
```
| YYYY-MM-DD | <task_type> | <Short title> | [[<source filename no .md>]] | open | <one-line why/what-to-do> |
```

Rules:
- Date = compile run date
- `task_type` ∈ `decide`, `follow-up`, `review`, `respond`
- Source wikilink points to the archived path so Obsidian resolves it
- Status is always `open` on insert — user updates to `done` / `dropped` manually
- Notes column should capture the *trigger* (e.g., "MMT 5-mo screen candidate — needs verification against playbook" rather than restating the title)

After routing, archive the source note to `archive/compiled/<original-relative-path>`
(same mechanism as compiled sources, Step 4.6). Also add a `task_routed:` field to
the source's frontmatter pointing at the task-inbox entry date + title.

Ask user before routing: "Route N action items to task-inbox.md and archive sources? (Y/n)"

**Step 4.5b — Discard stubs**

For each note classified as `stub`, move it to `archive/skipped/<original-relative-path>`
(mirroring the archive/compiled/ structure). This clears the landing zone without
deletion — user can review and purge later. No frontmatter annotation required.

Ask user before discarding: "Archive N stubs to archive/skipped/? (Y/n)"

**Step 4.6 — Archive compiled source notes**

After annotation, move compiled source notes to `archive/compiled/` to keep
landing zones clean. Preserves the original file with all frontmatter intact.

```
archive/compiled/
  Clippings/          ← mirrors original folder structure
  inbox/
  sessions/
```

For each compiled source note:
1. Create the mirror subdirectory if it doesn't exist (e.g., `archive/compiled/inbox/`)
2. Move the file: original path → `archive/compiled/<original-relative-path>`
3. Update the compile log entry to reflect the archived path

**Rules:**
- Only archive notes with `compiled_to:` in frontmatter AND that were just compiled in this run
- Do NOT archive skipped notes (action-only, stubs, etc.)
- If `archive/compiled/` doesn't exist, create it
- If a file already exists at the archive path (re-compile edge case), overwrite it
- Wikilinks from compiled articles still work because Obsidian resolves by filename, not path
- Ask user before archiving: "Archive N compiled source notes to archive/compiled/? (Y/n)"

**Step 4.7 — Update compile log**


Append all processed notes (compiled, task-routed, AND skipped) to `knowledge/memory/compile-log.md`.

For each note, add an entry to the `compiled_notes` YAML list:
```yaml
- path: "Clippings/Thread by @karpathy.md"
  fingerprint: "LLM Knowledge Bases Something I"
  date: "2026-04-03"
  action: create
  target: "knowledge/graph/ai-tech/LLM Knowledge Bases - Karpathy compile pattern.md"
  quality: compilable
```

For task-routed notes:
```yaml
- path: "archive/compiled/Clippings/Gmail - Model Portfolio Alert - CG Power.md"
  original_path: "Clippings/Gmail - Model Portfolio Alert - CG Power.md"
  fingerprint: "Adding One Stock from Electric"
  date: "2026-04-19"
  action: task
  target: "knowledge/memory/task-inbox.md"
  quality: task
  task_type: decide
```

For skipped stubs:
```yaml
- path: "archive/skipped/Clippings/Welcome to Apache Solr.md"
  original_path: "Clippings/Welcome to Apache Solr.md"
  fingerprint: "There are recent security ann"
  date: "2026-04-19"
  action: skip
  target: null
  quality: stub
```

If new domains were added, append them to the `domains` list in frontmatter.

**Step 4.8 — Report**

Print:
```
COMPILATION COMPLETE
────────────────────
Notes scanned: N (Clippings: A, inbox: B, sessions: C)
Compiled: M
  New articles: X
  Merged into existing: Y
Tasks routed: T → knowledge/memory/task-inbox.md
Stubs discarded: S → archive/skipped/
Archived: M source notes → archive/compiled/
Domains touched: [learning, projects]

New articles:
  knowledge/graph/learning/Spaced Repetition - how memory consolidates.md
  knowledge/graph/projects/Home Renovation Plan.md

Updated articles:
  knowledge/graph/ideas/Habit Formation.md (+1 source)

Domain indexes updated: [ai-tech, consulting]
```

---

## Arguments

| Argument | Effect |
|---|---|
| (none) | Normal run — scan, plan, review, compile |
| `--force` | Ignore compile log, re-process all notes in landing zones |
| `--scan-only` | Run Phase 1 only, report what would be compiled |
| `--domain <name>` | Only compile notes classified into the specified domain |

---

## Edge Cases

| Situation | Action |
|---|---|
| Smart Connections MCP unavailable | Fall back to Grep keyword matching. Warn: "Semantic matching unavailable, using keyword fallback. Results may be less precise." |
| Source note is empty or binary | Skip. Only process `.md` files with body text. |
| Domain classification is ambiguous | Ask user via AskUserQuestion. |
| No compilable notes found | Report honestly and stop. |
| Compile log doesn't exist | Treat as first run, create after Phase 4. |
| Source note was compiled but content changed | Mark as `updated`, re-compile. Add `## Update` section to target article. |
| Target article was deleted by user | Re-create from source (the log says compiled, but target is gone). |
| Multiple notes cluster into one article | Compile together — one article, multiple sources. |
| Very long source note (>500 lines) | Compile normally but summarize aggressively. Compiled article stays concise. |
| New domain needed | LLM proposes name, asks user to confirm, creates subdirectory + index. |
| Note already has `compiled_to:` in frontmatter but isn't in log | Trust the log as source of truth. Re-add to log if missing. |

## Task Inbox Template

If `knowledge/memory/task-inbox.md` does not exist, create it with:

```markdown
---
title: Task Inbox
tags:
  - "#system"
  - "#tasks"
type: log
description: Action items extracted by /compile. Each row = one pending decision/follow-up/review/respond item. Update status column manually.
---

# Task Inbox

Action items routed here by `/compile` when a raw note has pending work but no compilable knowledge. Update the Status column to `done` or `dropped` as items are closed.

| Date | Type | Title | Source | Status | Notes |
|---|---|---|---|---|---|
```

Append new rows below the header. Do not reorder — chronological append-only so it
reads like a log. User can filter/sort in Obsidian via dataview if they want views.

## What This Skill Does NOT Do

- Does NOT delete source notes — archives them to `archive/compiled/` or `archive/skipped/` (preserves originals)
- Does NOT modify source note content (only adds frontmatter annotation, then archives)
- Does NOT compile from `trading/`, `atlas/`, `content/`, or `knowledge/` — only the 3 landing zones
- Does NOT run on a schedule (manual only)
- Does NOT create cross-domain collision insights (that is `/discover`'s job)
- Does NOT skip user approval — every compilation plan is reviewed
- Does NOT touch Smart Connections settings or Obsidian configuration
- Does NOT work outside the vault path
- Does NOT execute tasks — only routes them to task-inbox for user triage
