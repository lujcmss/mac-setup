#!/usr/bin/env bash
# Link Claude Code config from this repo into the Claude config directory.
# Standalone on purpose: a non-Mac environment (Linux box, cloud sandbox) can
# clone the repo and run just this. setup.sh calls it as step 10.
set -euo pipefail

REPO_DIR="$(cd "$(dirname "$0")/.." && pwd)"
CLAUDE_HOME="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"

# link <path-in-repo> <destination>: back up a real file or directory at the
# destination, then point it at the repo. -n keeps a re-run from creating a
# link inside an existing directory link.
link() {
  local src="$REPO_DIR/$1" dst="$2"
  if [ -e "$dst" ] && [ ! -L "$dst" ]; then
    mv "$dst" "$dst.pre-mac-setup.bak"
    echo "    Backed up existing $(basename "$dst") to $(basename "$dst").pre-mac-setup.bak"
  fi
  ln -sfn "$src" "$dst"
}

echo "==> Linking Claude Code config into $CLAUDE_HOME..."
mkdir -p "$CLAUDE_HOME/skills" "$CLAUDE_HOME/agents"

# Soul file: user-level CLAUDE.md, which @-imports claude/rules/*.md
link claude/CLAUDE.md "$CLAUDE_HOME/CLAUDE.md"

# Settings and status line
link claude/settings.json "$CLAUDE_HOME/settings.json"
link claude/settings.local.json "$CLAUDE_HOME/settings.local.json"
link claude/statusline-command.sh "$CLAUDE_HOME/statusline-command.sh"

# Skills: one directory link per skill, so skills installed by other tools
# (for example the synced/ tree) are left alone.
for skill in "$REPO_DIR"/claude/skills/*/; do
  link "claude/skills/$(basename "$skill")" "$CLAUDE_HOME/skills/$(basename "$skill")"
done

# Subagents: one file link per agent.
for agent in "$REPO_DIR"/claude/agents/*.md; do
  link "claude/agents/$(basename "$agent")" "$CLAUDE_HOME/agents/$(basename "$agent")"
done

echo "==> Claude Code config linked"
