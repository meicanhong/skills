#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
TARGET_DIR="${TARGET_DIR:-$HOME/.gemini/config/plugins}"

WITH_PSTACK=0
MODE="symlink"
FORCE=0
DRY_RUN=0

usage() {
  cat <<'EOF'
Usage: ./install.sh [options]

Install Antigravity plugins from this repository into ~/.gemini/config/plugins.
By default, installs pstack-workflow via symlink so `git pull` keeps it up to date.

Options:
  --with-pstack   Also install the bundled pstack plugin
  --copy          Copy plugin directories instead of symlinking
  --force         Replace an existing destination if it already exists
  --dry-run       Print planned actions without changing files
  -h, --help      Show this help message

Environment:
  TARGET_DIR      Override destination plugins directory
                  (default: ~/.gemini/config/plugins)
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --with-pstack) WITH_PSTACK=1 ;;
    --copy) MODE="copy" ;;
    --force) FORCE=1 ;;
    --dry-run) DRY_RUN=1 ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Unknown option: $1" >&2
      usage >&2
      exit 2
      ;;
  esac
  shift
done

run_cmd() {
  if [[ "$DRY_RUN" -eq 1 ]]; then
    printf '[dry-run]'
    printf ' %q' "$@"
    printf '\n'
  else
    "$@"
  fi
}

install_plugin() {
  local name="$1"
  local src="$REPO_ROOT/$name"
  local dest="$TARGET_DIR/$name"

  if [[ ! -d "$src" ]]; then
    echo "Error: source plugin directory not found: $src" >&2
    exit 1
  fi

  run_cmd mkdir -p "$TARGET_DIR"

  if [[ "$MODE" == "symlink" && -L "$dest" ]]; then
    local current_target
    current_target="$(readlink "$dest")"
    if [[ "$current_target" == "$src" ]]; then
      echo "Already installed (up to date): $dest -> $src"
      return 0
    fi
  fi

  if [[ -e "$dest" || -L "$dest" ]]; then
    if [[ "$FORCE" -ne 1 ]]; then
      echo "Error: destination already exists: $dest" >&2
      echo "Re-run with --force to replace it." >&2
      exit 1
    fi
    run_cmd rm -rf "$dest"
  fi

  if [[ "$MODE" == "symlink" ]]; then
    run_cmd ln -s "$src" "$dest"
    if [[ "$DRY_RUN" -eq 0 ]]; then
      echo "Installed (symlink): $dest -> $src"
    fi
  else
    run_cmd cp -R "$src" "$dest"
    if [[ "$DRY_RUN" -eq 0 ]]; then
      echo "Installed (copy): $dest"
    fi
  fi
}

if [[ "$WITH_PSTACK" -eq 1 ]]; then
  install_plugin "pstack"
fi

install_plugin "pstack-workflow"

if [[ "$DRY_RUN" -eq 0 ]]; then
  echo "Done. Start a new Antigravity conversation to activate the plugin."
fi
