---
name: discover
description: |
  Serendipity Engine for your Obsidian vault. Discovers cross-domain patterns between
  notes saved at different times, generates synthesis insights, and grows the
  knowledge graph with spark notes. Run manually when you want creative collisions.
allowed-tools:
  - Read
  - Write
  - Edit
  - Grep
  - Glob
  - Bash
  - Agent
  - AskUserQuestion
  - mcp__smart-connections__search_similar
  - mcp__smart-connections__list_indexed
  - mcp__smart-connections__get_note
---

# /discover — Serendipity Engine

## Philosophy: Bisociation

Arthur Koestler's insight: creativity happens when two unrelated frames of reference
collide. Your vault spans many topics saved at different times, and the connections
between them are where insights live — but right now they're invisible.

This skill finds them, articulates them, and grows the graph.

## Vault Path

Read the vault path at runtime — never hardcode it:

```bash
cat ~/.claude/vault-path
```

All paths below are relative to that vault root. Do NOT make changes outside it.

## Execution Flow

Run all three phases sequentially. Do NOT skip phases. Do NOT make changes outside
the vault path.

---

### PHASE 1: DISCOVERY

**Step 1.1 — Get the indexed note inventory**

Call `mcp__smart-connections__list_indexed` (no args) to get all indexed notes.
Store this as the full inventory.

Filter OUT these paths (not useful for collisions):
- `template/` (templates, not knowledge)
- `00-home/` (navigation files)
- `.obsidian/` or any dotfiles
- Any file < 200 characters of content (too short to have meaningful embeddings)

**Step 1.2 — Sample 25 notes**

From the filtered inventory, select 25 notes using this strategy:
- **10 recently modified** — use `Glob` with `**/*.md` sorted by mtime, take the 10 most recent from the filtered set
- **15 random from the rest** — pick randomly from the remaining inventory. Spread across different folders to maximize domain diversity. Aim for at least 3 different top-level folders represented.

Log which notes were sampled (you'll need this for the digest).

**Step 1.3 — Find similar notes for each sample**

For each of the 25 sampled notes, call:
```
mcp__smart-connections__search_similar(notePath: "<relative path>", limit: 10, threshold: 0.35)
```

This yields up to 250 candidate pairs. Each pair has:
- `noteA`: the sampled note
- `noteB`: the similar note returned
- `raw_similarity`: the score from Smart Connections (0–1)

**Step 1.4 — Deduplicate pairs**

Remove duplicate pairs (A,B) == (B,A). Keep the one with the higher score.

**Step 1.5 — Read the collision log**

Read `knowledge/memory/collision-log.md`. Parse the YAML frontmatter `surfaced_pairs` list.
If the file doesn't exist yet, treat as empty (first run).

**Step 1.6 — Apply collision filter**

Remove pairs that match ANY of these:
1. `raw_similarity > 0.85` — too similar (likely same topic, consider merging instead)
2. `raw_similarity < 0.35` — noise
3. Both notes are in the exact same subfolder (e.g., both in `trading/sessions/`)
4. Pair already exists in the collision log
5. noteA already contains `[[noteB title]]` or vice versa (already wikilinked — use Grep to check)

**Step 1.7 — Score remaining pairs**

For each surviving pair, compute:

```
folder_a = top-level folder of noteA (e.g., "knowledge", "trading", "inbox")
folder_b = top-level folder of noteB

cross_domain = 1.3  if folder_a != folder_b
               1.0  if folder_a == folder_b but different subfolder
               0.7  if exact same subfolder (should have been filtered, but safety net)

# Get file modification dates from the Glob results or stat
days_apart = abs(mtime_a - mtime_b) in days
temporal = 1.0 + min(days_apart / 365.0, 0.3)

collision_score = raw_similarity × cross_domain × temporal
```

**Step 1.8 — Select top 5**

Sort by `collision_score` descending. Take the top 5.

If fewer than 3 pairs survive filtering, report this to the user:
> "Only N collision candidates found this run. The vault may need more diverse notes,
> or try running again for a different sample."

---

### PHASE 2: SYNTHESIS

For each of the top 5 pairs:

**Step 2.1 — Read both notes**

Use `Read` tool to read the full content of both notes.

**Step 2.2 — Generate collision insight**

For each pair, write a 2-3 sentence insight that:
1. Names the cross-domain pattern (what connects these two ideas?)
2. Articulates the non-obvious bridge (why is this surprising or useful?)
3. Suggests an implication or question (what could you do with this connection?)

**Voice:**
- Direct, practitioner tone (match the voice of the vault owner's own notes)
- Specific, not vague. Name the actual concepts from both notes.
- No filler. Every sentence earns its place.

**Example (illustrative — yours will be drawn from your own notes):**
> Both a cooking recipe and a project plan are ordered sequences where one early
> mistake cascades: skip the prep step and the whole dish suffers, just as a missed
> dependency stalls every later task. The shared pattern: front-loaded preparation
> de-risks everything downstream, and the order of steps matters more than the speed.

---

### PHASE 3: OUTPUT

**Step 3.1 — Create the digest note**

Write to: `<vault>/inbox/Collisions — YYYY-MM-DD.md` (vault root from `cat ~/.claude/vault-path`)

Use this template:

```markdown
---
title: "Collisions — YYYY-MM-DD"
date: YYYY-MM-DD
tags:
  - "#collision"
  - "#serendipity"
type: discovery
collisions_found: <N>
---

# Collisions — YYYY-MM-DD

> [!info] Generated by /discover — Serendipity Engine
> Sampled 25 notes, scored ~250 candidate pairs, surfaced the top cross-domain collisions.

## Collision 1: "<Note A short title>" × "<Note B short title>"
**Score:** <collision_score> (similarity: <raw>, cross-domain: <multiplier>, temporal: <multiplier>)

<2-3 sentence insight>

→ [[<Note A filename without .md>]] → [[<Note B filename without .md>]]

---

## Collision 2: ...
(repeat for each collision)

---

## Notes sampled this run
<bulleted list of the 25 sampled note paths>
```

**Step 3.2 — Interactive promotion**

After creating the digest, present each collision to the user using `AskUserQuestion`:

> "Which collisions should become permanent spark notes in knowledge/graph/?"

Use a multi-select question with each collision as an option. Include a "None — just keep the digest" option.

**Step 3.3 — Create spark notes for promoted collisions**

For each collision the user selects, create a spark note:

Write to: `<vault>/knowledge/graph/Collision - <Note A short> × <Note B short>.md`

Template:
```markdown
---
title: "Collision - <Note A short> × <Note B short>"
date: YYYY-MM-DD
tags:
  - "#collision"
  - "#spark"
  - "#serendipity"
type: collision
parent_a: "<Note A relative path>"
parent_b: "<Note B relative path>"
collision_score: <score>
---

# <Note A short title> × <Note B short title>

<The 2-3 sentence insight from the digest>

## Source Notes
- [[<Note A filename without .md>]]
- [[<Note B filename without .md>]]
```

**Step 3.4 — Update collision log**

Append all surfaced pairs (promoted or not) to `knowledge/memory/collision-log.md`.
Add entries to the `surfaced_pairs` list in the YAML frontmatter.

Each entry format:
```yaml
- note_a: "<relative path>"
  note_b: "<relative path>"
  score: <collision_score>
  date: "YYYY-MM-DD"
  promoted: true/false
```

**Step 3.5 — Report**

Print a summary:
```
Serendipity Engine complete.
- Sampled: 25 notes
- Candidate pairs: <N>
- After filtering: <N>
- Collisions surfaced: <N>
- Spark notes created: <N>
- Digest: inbox/Collisions — YYYY-MM-DD.md

New graph edges: <list of wikilinks added>
```

---

## Edge Cases

| Situation | Action |
|---|---|
| Smart Connections MCP unavailable | Stop immediately. Tell user: "Smart Connections MCP not available. Open Obsidian with the vault and ensure the Smart Connections plugin is running." |
| `list_indexed` returns < 20 notes | Warn: "Not enough indexed notes for meaningful collisions. Ensure Smart Connections has finished indexing." Proceed with what's available. |
| `search_similar` returns empty for a note | Skip that note, continue with remaining samples. |
| All pairs filtered out | Report honestly. Suggest running again or checking if vault needs more diverse content. |
| Collision log doesn't exist | Create it fresh (first run). |
| Note referenced in collision log no longer exists | Ignore stale entries, don't error. |
| User promotes zero collisions | That's fine. Digest still exists for reference. |

## What This Skill Does NOT Do

- Does NOT modify existing notes (only creates new ones)
- Does NOT delete notes
- Does NOT run on a schedule (manual only)
- Does NOT change Smart Connections settings
- Does NOT touch notes outside the vault (path from `cat ~/.claude/vault-path`)
