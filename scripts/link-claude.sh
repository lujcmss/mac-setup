#!/usr/bin/env bash
# Link Claude Code config from this repo into the Claude config directory.
# Standalone on purpose: a non-Mac environment (Linux box, cloud sandbox) can
# clone the repo and run just this. setup.sh calls it as step 7.
# --check reports each managed path's state and changes nothing.
set -euo pipefail

source "$(dirname "$0")/lib/link.sh"
CLAUDE_HOME="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
link_init "Claude Code config into $CLAUDE_HOME" "$@"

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

link_done
