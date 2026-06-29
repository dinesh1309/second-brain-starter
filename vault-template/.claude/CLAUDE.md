# Second Brain — Vault Guide

This file tells your assistant how to work inside *this* vault. It lives in the vault,
so it travels with your notes.

## On Session Start
Read `00-home/top-of-mind.md` to orient yourself on current priorities and context.

## Creating Notes
- Use the `Write` tool directly to create files in this vault. Never use a slow MCP create-note.
- Always include YAML frontmatter: title, date, tags, type.
- Use Obsidian Flavored Markdown: [[wikilinks]], > [!callout] blocks, YAML properties.
- Prose-as-title: name files like a sentence — "Meeting with the design team about onboarding.md".

## Routing
Where each kind of note goes. When unsure, default to `inbox/` — it is the safe catch-all.

| Content type | Folder | Template |
|---|---|---|
| Meeting notes | `sessions/` | `template/meeting-note.md` |
| Emails | `inbox/` | `template/email-capture.md` |
| Dictations / quick captures | `inbox/` | `template/dictation.md` |
| Project updates | `inbox/` | `template/project-note.md` |
| Decisions | `knowledge/memory/decision-log.md` | Append to existing |
| Web articles | `inbox/queue-generated/` | Use /defuddle |
| Curated knowledge | `knowledge/graph/` | `template/knowledge-note.md` |

## Searching — Grep First
This vault uses plain text search (no semantic-search plugin set up yet).

- For exact strings you know (a name, a tag, a filename) → use the `Grep` tool.
- To read a specific note → use the `Read` tool.
- To list notes in a folder → use `Glob` (e.g. `inbox/*.md`).

Before answering a question about your own notes, search the vault first — don't answer
from memory alone. (Want fuzzy "the note about X" recall later? You can add the Smart
Connections Obsidian plugin and switch this section to semantic search.)

## Connecting
- Always search the vault for related notes before creating a new one.
- Link notes with [[wikilinks]] so the graph grows.
- Common tags: #meeting #project #research #insight #decision #action-item #email #dictation

## Knowledge Compiler
When raw notes have piled up in the landing zones and you want them turned into
clean, linked knowledge → use the `/compile` skill.
Landing zones: `inbox/` and `sessions/`.
Compiled articles go to `knowledge/graph/<domain>/`. You approve every change before it writes.

## Serendipity Engine
When you want to find unexpected connections between notes saved at different times,
or grow the knowledge graph → use the `/discover` skill.
