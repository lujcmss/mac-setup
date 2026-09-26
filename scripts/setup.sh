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

# 2. Install packages from Brewfile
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

# 5. Symlink git config
echo "==> Linking git config..."
ln -sf "$REPO_DIR/git/.gitconfig" "$HOME/.gitconfig"

# 6. Symlink zsh configs
echo "==> Linking zsh configs..."
ln -sf "$REPO_DIR/zsh/.zshrc" "$HOME/.zshrc"
ln -sf "$REPO_DIR/zsh/.p10k.zsh" "$HOME/.p10k.zsh"

# 7. Symlink vim config
echo "==> Linking vim config..."
ln -sf "$REPO_DIR/vim/.vimrc" "$HOME/.vimrc"

# 8. Symlink tmux config
echo "==> Linking tmux config..."
ln -sf "$REPO_DIR/tmux/.tmux.conf" "$HOME/.tmux.conf"

# 9. Install Claude Code (native installer; auto-upgrades in background)
if ! command -v claude &>/dev/null && [ ! -x "$HOME/.local/bin/claude" ]; then
  echo "==> Installing Claude Code..."
  curl -fsSL https://claude.ai/install.sh | bash
else
  echo "==> Claude Code already installed"
fi

# 10. Link Claude Code config: soul file (CLAUDE.md + rules), settings,
#     statusline, skills, agents. Standalone script so other environments can
#     run it alone.
"$REPO_DIR/scripts/link-claude.sh"

# 11. Symlink cmux config (cmux settings + the Ghostty config it renders with)
# cmux itself comes from the Brewfile (cask "cmux"); brew bundle adopts an app
# that is already in /Applications, so this is safe on a machine that has it.
echo "==> Linking cmux config..."
mkdir -p "$HOME/.config/cmux" "$HOME/.config/ghostty"
for pair in "cmux/cmux.json:$HOME/.config/cmux/cmux.json" "cmux/ghostty/config:$HOME/.config/ghostty/config"; do
  src="$REPO_DIR/${pair%%:*}"
  dst="${pair##*:}"
  if [ -f "$dst" ] && [ ! -L "$dst" ]; then
    mv "$dst" "$dst.pre-mac-setup.bak"
    echo "    Backed up existing $(basename "$dst") to $(basename "$dst").pre-mac-setup.bak"
  fi
  ln -sf "$src" "$dst"
done

# 12. Authenticate GitHub CLI if needed
if ! gh auth status &>/dev/null; then
  echo ""
  echo "==> GitHub CLI not authenticated. Run: gh auth login"
else
  echo "==> GitHub CLI already authenticated"
fi

echo ""
echo "==> Setup complete! Open cmux (or run \`cmux reload-config\` if it is already running)."
