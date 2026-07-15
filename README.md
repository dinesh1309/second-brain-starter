# Second Brain Starter

A ready-to-run personal knowledge vault for **Obsidian** + **Claude Code**. Run one script and
you have an empty, well-organized "second brain" with an AI assistant that already knows how to
capture, file, and connect your notes.

---

## Why this exists

I kept an Obsidian vault for three and a half years. Meeting notes, running notes, canvases,
diagrams. Thousands of notes, and a graph that looked beautiful.

It was write-only. I put things in every day and almost never got anything back out. When I
needed something I half-remembered, I couldn't find it — so I'd start from scratch instead.
Again.

The problem was never capture. I had three and a half years of capture. The problem was that
none of it compounded.

So when Claude Code arrived, I didn't build a better way to take notes. I built the way back
out:

- **Hooks, not discipline.** Notes file themselves as you work. Anything that needs willpower
  every day doesn't happen.
- **`/compile`** turns raw captures into organized knowledge, so the inbox isn't where thinking
  goes to die.
- **`/discover`** collides notes saved months apart — the connection is the whole point, and
  I'd never find it by hand.

Now every project starts from what I already know instead of from zero.

**Why it ships empty.** My wife and a friend had the same problem: starting over every time.
I built this for them, so it contains none of my notes. You need your own brain, not mine.
The setup script builds a fresh, blank vault on your computer, and your notes never leave it.

---

## Getting started (step by step)

You'll do this once. It takes about 10 minutes. You don't need to be a programmer — just follow
each step in order.

### Step 1 — Install the two free apps

1. **Obsidian** — where you read and write your notes.
   Download it from <https://obsidian.md> and install it like any normal app.
2. **Claude Code** — the AI assistant that works inside your vault.
   Follow the install guide at <https://claude.com/claude-code>. It runs in the **Terminal**
   (the app on your computer for typing commands).

> New to the Terminal? On a Mac, open it from Applications → Utilities → Terminal.
> On Windows, use "Git Bash" or WSL. You only need to copy-paste a few commands.

### Step 2 — Get this starter onto your computer

Pick whichever feels easier:

**Option A — Download (no Git needed):**
On this GitHub page, click the green **Code** button → **Download ZIP**. Unzip it. You'll get a
folder called `second-brain-starter`.

**Option B — Clone with Git:**
```bash
git clone https://github.com/dinesh1309/second-brain-starter.git
```

### Step 3 — Run the setup script

In the Terminal, go into the folder and run the setup:
```bash
cd second-brain-starter
./setup.sh
```

It asks two quick questions. Press **Enter** to accept a default, or type your own:
1. **Where should your workspace folder live?** (default `~/SecondBrain`) — the parent folder.
2. **What should your vault folder be named?** (default `vault`) — name it whatever you like.

It then builds your vault *inside* the workspace and connects everything to Claude Code.

> **How the folders are arranged.** The workspace is your home base. Your vault sits inside it,
> next to your project folders:
> ```
> my_ai/               ← your workspace (you choose the name)
> ├── vault/           ← your second brain (you choose this name too) — every note saves here
> ├── my-first-project/   ← make project folders like this, next to the vault
> └── another-project/
> ```
> You can work inside any project folder. Your notes always save to the vault, no matter where
> you're working. Make new project folders simply by creating them inside the workspace.

### Step 4 — Open the vault in Obsidian

Open Obsidian → **Open folder as vault** → choose the **vault folder** you just named, inside
your workspace (e.g. `~/my_ai/vault`). Open *only* the vault folder, not the whole workspace.

### Step 5 — Start your first session

1. In the Terminal, go into your workspace (or any project folder inside it) and start Claude Code:
   ```bash
   cd ~/SecondBrain
   claude
   ```
2. Type `/skills` and press Enter — you should see the second-brain skills listed.
3. Try it: say *"capture a note: I want to learn watercolor painting this year"* and watch it
   file the note into your vault. Then say *"end session"* and it will save anything worth keeping.

That's it. You now have a working second brain.

---

## What you get

- A structured vault: `inbox/`, `sessions/`, `knowledge/`, `template/`, and a
  `00-home/top-of-mind.md` dashboard the assistant reads at the start of every session.
- Clear rules so the assistant knows **where each note goes** and **what's worth remembering**.
- Two automatic helpers: it reads your priorities when a session starts, and reminds you to
  capture what matters when a session ends.
- Seven second-brain skills. The two that matter most: `compile` (turn raw notes into organized
  knowledge) and `discover` (find surprising connections between notes saved months apart).
  Then the plumbing: `defuddle` (save web pages as clean notes), `obsidian-markdown`,
  `obsidian-cli`, `obsidian-bases`, `json-canvas`.

## How the vault is organized

| Folder | What goes here |
|---|---|
| `00-home/top-of-mind.md` | Your current priorities — read first each session. |
| `inbox/` | Quick captures, emails, anything you're unsure about. The safe catch-all. |
| `sessions/` | Meeting notes and transcripts. |
| `knowledge/graph/` | Curated, linked knowledge. |
| `knowledge/memory/` | Long-term context (your decision log, compile log). |
| `template/` | Note templates. |

## Good to know

- **Search is keyword-based** (exact words and tags) — nothing extra to install. If you later
  want fuzzy "the note about X" recall, install the **Smart Connections** Obsidian plugin and
  update the *Searching* section in `<your-vault>/.claude/CLAUDE.md`.
- **Keep the `second-brain-starter` folder.** The skills are linked from it, so don't delete it
  after setup. Editing a skill there updates the live one.
- Re-running `./setup.sh` is safe — it won't overwrite a vault that already has notes in it.

## Requirements

- [Obsidian](https://obsidian.md) (free)
- [Claude Code](https://claude.com/claude-code)
