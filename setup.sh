#!/usr/bin/env bash
# Second Brain Starter — run once on a new machine.
# Usage: cd second-brain-starter && ./setup.sh
#
# What it does, in plain steps:
#  1. Asks where to create your vault (a normal folder of Markdown notes).
#  2. Copies the empty starter vault there (only if the folder is new/empty).
#  3. Saves that path to ~/.claude/vault-path so the assistant always finds it.
#  4. Installs the session hooks (settings.json).
#  5. Links the second-brain skills into Claude Code.
#  6. Links the assistant's instructions (CLAUDE.md).

# Stop immediately if any command fails — safer than limping along.
set -e

# Where this script lives. Everything we copy comes from here.
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
SKILLS_SRC="$SCRIPT_DIR/skills"
SKILLS_DST="$HOME/.claude/skills"

echo "═══════════════════════════════════"
echo "  Second Brain — Setup"
echo "═══════════════════════════════════"
echo ""

# ─── Step 1: Pick the workspace folder (the parent that holds everything) ───

# This is the PARENT folder. It holds your vault AND your project folders,
# side by side. You work inside any project folder; your notes always save
# to the vault. Think of it like a "Coding" or "Work" folder.
DEFAULT_WS="$HOME/SecondBrain"
read -r -p "Where should your workspace folder live? [$DEFAULT_WS]: " WORKSPACE_PATH
# If the person just pressed Enter, use the default.
WORKSPACE_PATH="${WORKSPACE_PATH:-$DEFAULT_WS}"
# Create the parent folder if it doesn't exist yet (fine if it already does).
mkdir -p "$WORKSPACE_PATH"

# The vault is ONE folder inside the workspace. You choose its name.
# Project folders will be its siblings, also inside the workspace.
DEFAULT_VAULT_NAME="vault"
read -r -p "What should your vault folder be named? [$DEFAULT_VAULT_NAME]: " VAULT_NAME
# Pressed Enter? Use "vault". Strip any slashes so it stays a single folder name.
VAULT_NAME="${VAULT_NAME:-$DEFAULT_VAULT_NAME}"
VAULT_NAME="${VAULT_NAME//\//}"
VAULT_PATH="$WORKSPACE_PATH/$VAULT_NAME"

# ─── Step 2: Create the empty vault inside the workspace (only if safe) ───

if [ -d "$VAULT_PATH" ] && [ -n "$(ls -A "$VAULT_PATH" 2>/dev/null)" ]; then
  # Vault folder already exists AND has files — do NOT overwrite anyone's notes.
  echo ""
  echo "NOTE: $VAULT_PATH already exists and is not empty."
  echo "      Skipping vault creation so none of your notes are overwritten."
else
  # Fresh vault — copy the empty starter vault into it.
  # The /. copies the folder's CONTENTS (including hidden .claude) into the target.
  mkdir -p "$VAULT_PATH"
  cp -R "$SCRIPT_DIR/vault-template/." "$VAULT_PATH/"
  echo ""
  echo "Created an empty vault at: $VAULT_PATH"
fi

# ─── Step 3: Save the paths so the assistant can find the vault ───

# These two files let Claude Code find the vault from ANY folder you work in.
# The vault path is absolute, so captures always go to the vault — never into
# whatever project folder you happen to be sitting in.
mkdir -p "$HOME/.claude"
echo "$VAULT_PATH" > "$HOME/.claude/vault-path"
echo "$WORKSPACE_PATH" > "$HOME/.claude/workspace-path"
echo "Workspace → ~/.claude/workspace-path ($WORKSPACE_PATH)"
echo "Vault     → ~/.claude/vault-path ($VAULT_PATH)"

# ─── Step 4: Install the session hooks (settings.json) ───

echo ""
SETTINGS_SRC="$SCRIPT_DIR/settings.json.tmpl"
SETTINGS_DST="$HOME/.claude/settings.json"

if [ -f "$SETTINGS_DST" ]; then
  # Don't clobber existing settings — back them up first, then write ours.
  cp "$SETTINGS_DST" "$SETTINGS_DST.backup"
  echo "Existing settings.json found — backed it up to settings.json.backup"
fi
cp "$SETTINGS_SRC" "$SETTINGS_DST"
echo "Installed session hooks → $SETTINGS_DST"

# ─── Step 5: Link the skills into Claude Code ───

echo ""
mkdir -p "$SKILLS_DST"
linked=0
skipped=0

# Walk each skill folder in this starter and link it into ~/.claude/skills.
for skill in "$SKILLS_SRC"/*/; do
  name=$(basename "$skill")
  # If something is already there (real folder or link), leave it alone.
  if [ -e "$SKILLS_DST/$name" ] || [ -L "$SKILLS_DST/$name" ]; then
    skipped=$((skipped + 1))
    continue
  fi
  # A symlink means: one copy on disk, the skill stays in sync if you edit it here.
  ln -s "${skill%/}" "$SKILLS_DST/$name"
  linked=$((linked + 1))
done
echo "Skills linked: $linked | skipped (already present): $skipped"

# Make sure any helper scripts inside skills can run.
for f in "$SKILLS_SRC"/*/bin/*.sh; do
  [ -f "$f" ] && chmod +x "$f"
done 2>/dev/null || true

# ─── Step 6: Link the assistant's instructions (CLAUDE.md) ───

echo ""
CLAUDE_MD_SRC="$SCRIPT_DIR/CLAUDE.md"
CLAUDE_MD_DST="$HOME/.claude/CLAUDE.md"

if [ -L "$CLAUDE_MD_DST" ] || [ -f "$CLAUDE_MD_DST" ]; then
  echo "NOTE: $CLAUDE_MD_DST already exists — leaving it as-is."
  echo "      To use the starter's version, remove that file and re-run."
else
  ln -s "$CLAUDE_MD_SRC" "$CLAUDE_MD_DST"
  echo "Linked instructions → $CLAUDE_MD_DST"
fi

# ─── Done ───

echo ""
echo "═══════════════════════════════════"
echo "  Setup Complete"
echo "═══════════════════════════════════"
echo "  Workspace: $WORKSPACE_PATH   (put your project folders here)"
echo "  Vault:     $VAULT_PATH"
echo "  Skills:    $SKILLS_DST ($linked linked)"
echo "  Settings:  $SETTINGS_DST"
echo "  CLAUDE.md: $CLAUDE_MD_DST"
echo ""
echo "How this works:"
echo "  • $WORKSPACE_PATH is your home base. Create project folders inside it."
echo "  • The vault is just one of those folders — but every capture saves there,"
echo "    no matter which project folder you're working in."
echo ""
echo "Next steps:"
echo "  1. In Obsidian → 'Open folder as vault' → choose: $VAULT_PATH"
echo "  2. Run 'claude' from $WORKSPACE_PATH (or from any project folder inside it)."
echo "  3. Type /skills in Claude Code to confirm the skills loaded."
