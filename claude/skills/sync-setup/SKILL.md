---
name: sync-setup
description: Sync the mac-setup dotfiles repo — find managed paths that drifted into plain files, pull newer content into the repo, relink, then commit and push. Use when the user asks to sync or resync dotfiles, publish config changes, or when /mac-status reports drift or unpushed changes.
---

# Sync mac-setup

Managed paths are the `ln -sf` targets in `~/mac-setup/scripts/setup.sh` and
`~/mac-setup/scripts/link-claude.sh`.

1. For each managed path that is a plain file, diff it against the repo copy.
   If the live file is a superset or newer, copy it into the repo. If they
   diverged both ways, show the diff and merge by hand. Then relink with
   `ln -sfn`.
2. Show `git -C ~/mac-setup status --short`. Stage only what belongs to the
   change being made. Mention unrelated uncommitted files; do not sweep them
   in.
3. Commit (subject `area: what changed`, body says why) and push in the same
   step. Report the pushed commit hash.
4. A newly managed file is added to `setup.sh` or `link-claude.sh` and the
   README in the same change.
