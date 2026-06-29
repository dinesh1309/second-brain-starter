## Portability

All paths are resolved at runtime from config files. Never hardcode the vault path.

- **Vault path:** `cat ~/.claude/vault-path`
- **Setup:** After getting this starter on a new machine, run `./setup.sh` — it asks where to
  create the vault, builds an empty vault there, links the skills, and copies settings.
- **Scripts:** Use `#!/usr/bin/env bash` and `command -v` (not `which`) so they work on macOS
  and Linux/WSL.

When creating skills, hooks, or any config that references the vault, read the path from
`~/.claude/vault-path` at runtime. Never write an absolute path like `/Users/you/...`.

## Obsidian Second Brain

This is a personal knowledge vault (a "second brain"). Markdown notes with YAML frontmatter
and [[wikilinks]], read and edited directly.

Vault path: read from `~/.claude/vault-path` (set by setup.sh).

### Working across folders
The vault lives inside a parent workspace folder, alongside the user's project folders:

```
<workspace>/        ← read from ~/.claude/workspace-path
├── vault/          ← the second brain (read from ~/.claude/vault-path)
├── project-a/      ← the user may be working in here
└── project-b/
```

The user often runs a session from inside a *project* folder, not the vault. That's fine:
always write notes and captures to the **absolute** vault path (`$VAULT_PATH/...`), never to
a path relative to the current folder. A capture started while working on `project-a` still
lands in the vault.

### Skills
/obsidian-markdown, /obsidian-cli, /obsidian-bases, /json-canvas, /defuddle, /compile, /discover

### Vault Structure
- `00-home/top-of-mind.md` — Current context and priorities. Read this first every session.
- `inbox/` — Quick captures, dictations, emails, anything uncertain (the safe catch-all).
- `sessions/` — Meeting notes and transcripts.
- `knowledge/graph/` — Curated, linked knowledge notes.
- `knowledge/memory/` — Long-term context (decision log, compile log).
- `template/` — Note templates.

### How to Access the Vault
- **Creating notes** → use the `Write` tool directly: `$VAULT_PATH/<folder>/<filename>.md`.
- **Editing notes** → use the `Edit` tool on the file directly.
- **Searching notes** → use `Grep` for words/tags/filenames; `Glob` to list a folder.
- **Reading notes** → use the `Read` tool directly.
- Never use a slow MCP create-note / edit-note. Direct file tools are faster.

### Auto-Routing Rules
See `$VAULT_PATH/.claude/CLAUDE.md` for the full routing table.
When in doubt, default to `inbox/` (safe catch-all — the owner curates it later).

### Quick Examples
- User pastes an email → Write to `$VAULT_PATH/inbox/<descriptive title>.md` with an #email tag.
- User says "meeting with X about Y" → Write to `$VAULT_PATH/sessions/<Meeting title and date>.md`.
- User shares a decision → Append to `$VAULT_PATH/knowledge/memory/decision-log.md`.
- User shares a URL → Use /defuddle, save to `$VAULT_PATH/inbox/queue-generated/<title>.md`.

### Retrieval
Before answering questions about people, projects, or past decisions, search the vault
first (Grep). Don't rely only on top-of-mind.md.

### Keeping top-of-mind.md Current
Whenever you learn something that changes the picture, update `$VAULT_PATH/00-home/top-of-mind.md`:
- New project → add to Active Projects.
- Priority shift → update Current Priorities.
- A decision made → add to Recent Decisions (keep the last 5-7, drop stale ones).
- New important person → add to Key People & Context.
Do this silently — the owner reviews it in Obsidian. If the file is missing, don't recreate
it — mention it instead.

### Auto-Capture (End of Every Session)
**TRIGGER:** When the user says "end session", "bye", "done for today", or any session-ending
phrase — FIRST capture, THEN say goodbye. A SessionEnd hook flags missed captures for next time.

Before the session ends, capture anything that **compounds** — knowledge that gets more
valuable over time. Capture if ANY of these are true:
1. **Will I need this again?** (project status, a person's context, how a tool behaves)
2. **Is it a pattern?** (a recurring approach or insight, not a one-time fix)
3. **Does it change how I act?** (a decision, preference, or learning)

**Routing:**
- Technical patterns & insights → `knowledge/graph/`
- Decisions with rationale → append to `knowledge/memory/decision-log.md`
- People context → update `top-of-mind.md` (Key People section)
- Not sure where → `inbox/` (safe catch-all)

**Rules:**
- Do this silently — don't announce "I'm capturing this".
- Skip purely ephemeral work (one-off fixes, file edits with no broader lesson).
- If nothing compounds, capture nothing — don't create empty notes.
- Use prose-as-title: "Learning - grep is faster than reopening every note.md".
- Always include YAML frontmatter with date, tags, and type.
