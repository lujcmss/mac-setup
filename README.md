# Mac Setup

Personal Mac development environment — one command to set up a fresh machine with all my dotfiles, tools, and preferences.

## Quick start (fresh Mac)

```bash
curl -fsSL https://raw.githubusercontent.com/lujcmss/mac-setup/main/scripts/bootstrap.sh | bash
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
| `ssh/` | SSH config templates (key generation handled by bootstrap) |

### Claude Code
| Path | Contents |
|------|----------|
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
| `scripts/setup.sh` | Post-clone: brew bundle, Oh My Zsh, Powerlevel10k, symlink dotfiles |

## Setup steps (what `setup.sh` does)

1. Install Homebrew (if missing)
2. Install all brew packages from `Brewfile`
3. Install Oh My Zsh (if missing)
4. Install Powerlevel10k (if missing)
5. Symlink `.gitconfig`
6. Symlink `.zshrc` and `.p10k.zsh`
7. Symlink `.vimrc`
8. Symlink `.tmux.conf`
9. Install Claude Code (`curl -fsSL https://claude.ai/install.sh | bash`; auto-upgrades on re-runs)
10. Symlink Claude config: `settings.json`, `settings.local.json`, `statusline-command.sh`. Existing real files are backed up as `*.pre-mac-setup.bak` before the symlinks are created.
11. Symlink cmux config: `~/.config/cmux/cmux.json` and `~/.config/ghostty/config`. Existing real files are backed up as `*.pre-mac-setup.bak`. If cmux is already in `/Applications`, `brew bundle` adopts it instead of reinstalling.
12. Verify GitHub CLI authentication

## Updating configs

Most files in this repo are symlinked to their `$HOME` location, so edits made via your editor (or `/config` for Claude Code) flow directly into the repo. To publish changes:

```bash
cd ~/mac-setup
git add -A && git commit -m "Update configs" && git push
```

### cmux

Changes made in the cmux Settings window (`⌘,`) are stored in macOS UserDefaults and are **not** tracked here. To make a setting portable, uncomment it in `cmux/cmux.json` — file-managed keys override the Settings window. Terminal font, theme and cursor live in `cmux/ghostty/config`. Apply edits to either file without restarting:

```bash
cmux reload-config
```
