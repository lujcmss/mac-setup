# Managing the Mac

## Dotfiles and config
- `~/mac-setup` is the source of truth for dotfiles, Claude Code config and
  the Brewfile. Managed paths are symlinks into it: edit the live path (it
  lands in the repo), then commit and push.
- A managed path that has become a plain file has drifted. Copy the newer
  content into the repo, relink, commit and push. `/sync-setup` does this;
  `/mac-status` detects it.
- Terminal is cmux (libghostty). Look: `~/.config/ghostty/config`; app
  settings: `~/.config/cmux/cmux.json`. Apply with `cmux reload-config`.
- New projects live directly under `~/`, named in kebab-case or
  PascalCase (`my-tool`, `BettingGomoku`). Never under
  `~/Documents` (iCloud-synced; can leak secrets) or inside an app's state
  directory.

## Services
- Anything that must outlive a conversation (bots, schedulers, watchers)
  runs as a LaunchAgent in `~/Library/LaunchAgents/`, label
  `com.lujcmss.<name>`, with `KeepAlive` and file logging. Never
  `run_in_background` for a persistent service; killed background tasks
  spam the chat with exit-code notifications.
- Restart: `launchctl kickstart -k gui/$(id -u)/com.lujcmss.<name>`.
- Do not touch a running service the user did not mention.

## Homebrew
- `brew bundle` upgrades outdated formulae by default. Check
  `brew outdated` first; if a LaunchAgent depends on an outdated formula
  (a bot on a brew `node`, a job on a brew `python`), use
  `brew bundle --no-upgrade` or a targeted `brew install` unless upgrading
  is the task.
- Casks already in `/Applications` are adopted by `brew bundle`, not
  reinstalled.

## Automated jobs surfacing in context
- A failure notification, success message or report from a scheduled job
  is ambient context, not a request. No rerun, no commentary, until the
  user brings it up in their own words.
