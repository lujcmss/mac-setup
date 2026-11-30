# Mac Setup

Personal Mac development environment — one command to set up a fresh machine with all my dotfiles, tools, and preferences.

## Quick start (fresh Mac)

```bash
curl -fsSL https://raw.githubusercontent.com/lujcmss/MacSetup/main/scripts/bootstrap.sh | bash
```

This single command installs Homebrew, generates an SSH key (pause to add to GitHub), clones this repo, and runs `setup.sh`. The script is re-runnable — if it pauses for SSH key setup, add the key to [GitHub SSH settings](https://github.com/settings/keys) and run it again.

## What's included

### Terminal & Shell
| Path | Contents |
|------|----------|
| `cmux/cmux.json` | cmux file-managed settings (JSONC). Uncomment a key to pin it; commented keys fall back to the Settings window |
| `cmux/ghostty/config` | Terminal look for cmux, read by libghostty from `~/.config/ghostty/config` (MesloLGS NF 13, Gruvbox Dark, block cursor) |
| `zsh/.zshrc` | Oh My Zsh + Powerlevel10k config |
| `zsh/.p10k.zsh` | Powerlevel10k theme settings |
| `tmux/.tmux.conf` | tmux config (mouse support enabled) |

### Editors
| Path | Contents |
|------|----------|
| `vim/.vimrc` | Vim config (syntax, indentation, search, UI, clipboard, mouse) |

### Version Control
| Path | Contents |
|------|----------|
| `git/.gitconfig` | Git user identity and aliases |

### Claude Code
| Path | Contents |
|------|----------|
| `claude/CLAUDE.md` | **Soul file**: base role + one `@` import per rules category. Linked to `~/.claude/CLAUDE.md`, so it loads in every session |
| `claude/rules/*.md` | One file per category: role, communication, engineering, code-review, mac-ops, finance. Project-agnostic by design |
| `claude/skills/*/SKILL.md` | On-demand procedures (`/mac-status`, `/sync-setup`); each linked into `~/.claude/skills/` |
| `claude/agents/*.md` | Reusable subagents (`code-reviewer`); each linked into `~/.claude/agents/` |
| `claude/settings.json` | Global settings (statusLine, effortLevel, theme, dangerous-mode prompt skip) |
| `claude/settings.local.json` | Per-machine bash permission allowlist |
| `claude/statusline-command.sh` | Status line script (dir + git, model + effort, ctx %, rate limits, cost) |

### Package Management
| Path | Contents |
|------|----------|
| `Brewfile` | Homebrew packages: cmux, MesloLGS Nerd Font, gh, tmux, node@22, python@3.11, go |

### Setup Scripts
| Path | Contents |
|------|----------|
| `scripts/bootstrap.sh` | Fresh-Mac entry point (Homebrew → git → SSH → clone → setup) |
| `scripts/setup.sh` | Post-clone: brew bundle, Oh My Zsh, Powerlevel10k, Claude Code, then both link scripts |
| `scripts/link-dotfiles.sh` | Links the git, zsh, vim, tmux, cmux and Ghostty config into `$HOME`. Runs alone to repair links without reinstalling anything |
| `scripts/link-claude.sh` | Links everything under `claude/` into `~/.claude`. Runs alone on any environment (Linux box, cloud sandbox) that only needs the Claude rules |
| `scripts/lib/link.sh` | The `link` helper both link scripts source |

## Setup steps (what `setup.sh` does)

1. Install Homebrew (if missing)
2. Install all brew packages from `Brewfile`. If cmux is already in `/Applications`, `brew bundle` adopts it instead of reinstalling.
3. Install Oh My Zsh (if missing)
4. Install Powerlevel10k (if missing)
5. Run `scripts/link-dotfiles.sh`: links `.gitconfig`, `.zshrc`, `.p10k.zsh`, `.vimrc`, `.tmux.conf`, `~/.config/cmux/cmux.json` and `~/.config/ghostty/config`.
6. Install Claude Code (`curl -fsSL https://claude.ai/install.sh | bash`; auto-upgrades on re-runs)
7. Run `scripts/link-claude.sh`: links `CLAUDE.md`, settings, statusline, every skill and every agent into `~/.claude`.
8. Verify GitHub CLI authentication

### Links

Every managed path is a symlink into this repo. Both link scripts move a real file found at a managed path aside as `*.pre-MacSetup.bak` before linking, so local edits are never overwritten.

Run with `--check`, a link script changes nothing and prints one line per managed path, exiting non-zero unless all are `ok`:

| State | Meaning |
|-------|---------|
| `ok` | Symlink into this repo |
| `STALE` | Symlink pointing somewhere else |
| `PLAIN` | Real file: local edits that are not in the repo |
| `MISSING` | Nothing there |

After moving the repo, re-run both link scripts. Nothing else needs to run again.

## Claude Code rules (the soul file)

`claude/CLAUDE.md` is the single entry point for how Claude works with me across every environment. It states the base role and imports one file per category from `claude/rules/`. Rules are project-agnostic; each project's own `CLAUDE.md` adds its specifics.

- **Add a rule:** edit the matching `claude/rules/<category>.md`, commit, push.
- **Add a category:** create `claude/rules/<name>.md` and add an `@rules/<name>.md` line to `claude/CLAUDE.md`.
- **Add a procedure:** create `claude/skills/<name>/SKILL.md` and run `scripts/link-claude.sh` once to link it.
- **Other environments:** clone the repo to `~/MacSetup` and run `scripts/link-claude.sh`. Nothing else in the bootstrap is required for the rules to load.
- Cowork sessions in the desktop app skip a symlinked `~/.claude/CLAUDE.md`; every other Claude Code entry point (CLI, `claude -p`, IDE) follows the link.

## Updating configs

Most files in this repo are symlinked to their `$HOME` location, so edits made via your editor (or `/config` for Claude Code) flow directly into the repo. To publish changes:

```bash
cd ~/MacSetup
git add -A && git commit -m "Update configs" && git push
```

### cmux

Changes made in the cmux Settings window (`⌘,`) are stored in macOS UserDefaults and are **not** tracked here. To make a setting portable, uncomment it in `cmux/cmux.json` — file-managed keys override the Settings window. Terminal font, theme and cursor live in `cmux/ghostty/config`. Apply edits to either file without restarting:

```bash
cmux reload-config
```
