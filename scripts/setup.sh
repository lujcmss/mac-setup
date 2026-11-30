#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "$0")/.." && pwd)"

echo "==> Mac Setup"
echo ""

# 1. Ensure Homebrew is available
if ! command -v brew &>/dev/null; then
  echo "==> Installing Homebrew..."
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  eval "$(/opt/homebrew/bin/brew shellenv)"
else
  echo "==> Homebrew already installed"
fi

# 2. Install packages from Brewfile. brew bundle adopts a cask that is
#    already in /Applications (cmux, for one) instead of reinstalling it.
echo "==> Installing brew packages..."
brew bundle --file="$REPO_DIR/Brewfile"

# 3. Install Oh My Zsh if missing
if [ ! -d "$HOME/.oh-my-zsh" ]; then
  echo "==> Installing Oh My Zsh..."
  sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
else
  echo "==> Oh My Zsh already installed"
fi

# 4. Install Powerlevel10k if missing
if [ ! -d "$HOME/powerlevel10k" ]; then
  echo "==> Installing Powerlevel10k..."
  git clone --depth=1 https://github.com/romkatv/powerlevel10k.git ~/powerlevel10k
else
  echo "==> Powerlevel10k already installed"
fi

# 5. Link dotfiles and terminal config: git, zsh, vim, tmux, cmux, Ghostty.
#    Standalone script so a moved repo or a broken link is repaired without
#    re-running the installs above.
"$REPO_DIR/scripts/link-dotfiles.sh"

# 6. Install Claude Code (native installer; auto-upgrades in background)
if ! command -v claude &>/dev/null && [ ! -x "$HOME/.local/bin/claude" ]; then
  echo "==> Installing Claude Code..."
  curl -fsSL https://claude.ai/install.sh | bash
else
  echo "==> Claude Code already installed"
fi

# 7. Link Claude Code config: soul file (CLAUDE.md + rules), settings,
#    statusline, skills, agents. Standalone script so other environments can
#    run it alone.
"$REPO_DIR/scripts/link-claude.sh"

# 8. Authenticate GitHub CLI if needed
if ! gh auth status &>/dev/null; then
  echo ""
  echo "==> GitHub CLI not authenticated. Run: gh auth login"
else
  echo "==> GitHub CLI already authenticated"
fi

echo ""
echo "==> Setup complete! Open cmux (or run \`cmux reload-config\` if it is already running)."
