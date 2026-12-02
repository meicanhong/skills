#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
if [[ -n "${TARGET_DIR:-}" ]]; then
  PLUGINS_DIR="$TARGET_DIR"
  CONFIG_DIR="${CONFIG_DIR:-$(dirname -- "$PLUGINS_DIR")}"
else
  CONFIG_DIR="${CONFIG_DIR:-$HOME/.gemini/config}"
  PLUGINS_DIR="$CONFIG_DIR/plugins"
fi

WITH_PSTACK=0
MODE="symlink"
FORCE=0
RESET_MODELS=0
DRY_RUN=0

usage() {
  cat <<'EOF'
Usage: ./install.sh [options]

Install Antigravity plugins from this repository into ~/.gemini/config/plugins
and seed ~/.gemini/config/pstack-models.md when it does not exist yet.
By default, installs pstack-workflow via symlink so `git pull` keeps it up to date.

Options:
  --with-pstack   Also install the bundled pstack plugin
  --copy          Copy plugin directories instead of symlinking
  --force         Replace an existing plugin destination if it already exists
  --reset-models  Overwrite ~/.gemini/config/pstack-models.md with the recommended template
  --dry-run       Print planned actions without changing files
  -h, --help      Show this help message

Environment:
  CONFIG_DIR      Override Antigravity config root (default: ~/.gemini/config)
  TARGET_DIR      Override destination plugins directory (default: $CONFIG_DIR/plugins)
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --with-pstack) WITH_PSTACK=1 ;;
    --copy) MODE="copy" ;;
    --force) FORCE=1 ;;
    --reset-models) RESET_MODELS=1 ;;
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
  local dest="$PLUGINS_DIR/$name"

  if [[ ! -d "$src" ]]; then
    echo "Error: source plugin directory not found: $src" >&2
    exit 1
  fi

  run_cmd mkdir -p "$PLUGINS_DIR"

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

install_models_template() {
  local src="$REPO_ROOT/pstack-workflow/pstack-models.md"
  local dest="$CONFIG_DIR/pstack-models.md"

  if [[ ! -f "$src" ]]; then
    echo "Error: model template not found: $src" >&2
    exit 1
  fi

  run_cmd mkdir -p "$CONFIG_DIR"

  if [[ -e "$dest" || -L "$dest" ]]; then
    if [[ "$RESET_MODELS" -ne 1 ]]; then
      echo "Keeping existing model config: $dest (pass --reset-models to overwrite)"
      return 0
    fi
  fi

  run_cmd cp "$src" "$dest"
  if [[ "$DRY_RUN" -eq 0 ]]; then
    echo "Installed model config: $dest"
  fi
}

if [[ "$WITH_PSTACK" -eq 1 ]]; then
  install_plugin "pstack"
fi

install_plugin "pstack-workflow"
install_models_template

if [[ "$DRY_RUN" -eq 0 ]]; then
  echo "Done. Start a new Antigravity conversation to activate the plugin."
fi
