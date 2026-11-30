#!/usr/bin/env bash
# Sourced by link-dotfiles.sh and link-claude.sh, so "managed path" means the
# same thing for both: a symlink at the destination pointing into this repo.
# Usage: link_init "<what is being linked>" "$@", one `link` call per managed
# path, then link_done.

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
LINK_MODE=apply
LINK_PROBLEMS=0

# link_init <label> [--check]: with no flag, links are created. --check
# reports each managed path's state and changes nothing.
link_init() {
  local label="$1"
  shift
  case "$#:${1:-}" in
    0:)
      echo "==> Linking $label..."
      ;;
    1:--check)
      LINK_MODE=check
      ;;
    *)
      echo "usage: $(basename "$0") [--check]" >&2
      exit 2
      ;;
  esac
}

# link <path-in-repo> <destination>: point the destination at the repo. A
# real file or directory already there is moved aside first, because it may
# hold edits the repo does not have yet. -n keeps a re-run from creating a
# link inside an existing directory link.
link() {
  local src="$REPO_DIR/$1" dst="$2"
  if [ ! -e "$src" ]; then
    echo "ERROR: $1 does not exist in $REPO_DIR" >&2
    exit 1
  fi

  if [ "$LINK_MODE" = check ]; then
    if [ -L "$dst" ] && [ "$(readlink "$dst")" = "$src" ]; then
      echo "ok      $dst"
      return
    fi
    LINK_PROBLEMS=$((LINK_PROBLEMS + 1))
    if [ -L "$dst" ]; then
      echo "STALE   $dst -> $(readlink "$dst")"
    elif [ -e "$dst" ]; then
      echo "PLAIN   $dst"
    else
      echo "MISSING $dst"
    fi
    return
  fi

  mkdir -p "$(dirname "$dst")"
  if [ -e "$dst" ] && [ ! -L "$dst" ]; then
    mv "$dst" "$dst.pre-MacSetup.bak"
    echo "    Backed up existing $(basename "$dst") to $(basename "$dst").pre-MacSetup.bak"
  fi
  ln -sfn "$src" "$dst"
}

# link_done: a --check run exits non-zero when any managed path is off, so
# callers can branch on it.
link_done() {
  if [ "$LINK_PROBLEMS" -gt 0 ]; then
    exit 1
  fi
}
