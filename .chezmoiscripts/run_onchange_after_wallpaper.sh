#!/bin/bash
set -Eeuo pipefail

SCRIPT_NAME="run_onchange_after_wallpaper.sh"
LOG_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/chezmoi-scripts"
LOG_FILE="$LOG_DIR/${SCRIPT_NAME%.sh}.log"
mkdir -p "$LOG_DIR"

exec > >(tee "$LOG_FILE") 2>&1

on_error() {
    local exit_code=$?
    echo ""
    echo "=== RESULT: ERROR ($SCRIPT_NAME) ==="
    echo "exit code: $exit_code"
    echo "line: $1"
    echo "command: $BASH_COMMAND"
    echo "log: $LOG_FILE"
    exit "$exit_code"
}
trap 'on_error $LINENO' ERR

echo "=== $(date '+%F %T') START $SCRIPT_NAME ==="

if [ -d "$HOME/.wallpaper" ]; then
    echo "$HOME/.wallpaper already exists; skipping wallpaper download."
    echo "=== $(date '+%F %T') RESULT: SUCCESS ($SCRIPT_NAME) ==="
    exit 0
fi

URL="https://github.com/Carlavier/fedora-sway/releases/download/wallpaper/default.wallpaper.zip"
TMP_DIR=$(mktemp -d)
trap 'rm -rf "$TMP_DIR"' EXIT

curl -fL --retry 3 -o "$TMP_DIR/default.wallpaper.zip" "$URL"
unzip -q -o "$TMP_DIR/default.wallpaper.zip" -d "$TMP_DIR"

# The archive contains a top-level .wallpaper/ directory.
mv "$TMP_DIR/.wallpaper" "$HOME/.wallpaper"

echo "=== $(date '+%F %T') RESULT: SUCCESS ($SCRIPT_NAME) ==="
