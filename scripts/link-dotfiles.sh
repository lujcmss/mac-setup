#!/usr/bin/env bash
# Link dotfiles and terminal config from this repo into $HOME. Standalone so
# a moved repo or a broken link is repaired without re-running the installs
# in setup.sh, which calls this as step 5.
# --check reports each managed path's state and changes nothing.
set -euo pipefail

source "$(dirname "$0")/lib/link.sh"
link_init "dotfiles into $HOME" "$@"

link git/.gitconfig "$HOME/.gitconfig"
link zsh/.zshrc "$HOME/.zshrc"
link zsh/.p10k.zsh "$HOME/.p10k.zsh"
link vim/.vimrc "$HOME/.vimrc"
link tmux/.tmux.conf "$HOME/.tmux.conf"

# cmux keeps its own settings in cmux.json and renders the terminal with
# libghostty, which reads the Ghostty config path.
link cmux/cmux.json "$HOME/.config/cmux/cmux.json"
link cmux/ghostty/config "$HOME/.config/ghostty/config"

link_done
