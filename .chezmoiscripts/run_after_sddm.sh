#!/bin/bash
set -Eeuo pipefail

SCRIPT_NAME="run_after_sddm.sh"
LOG_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/chezmoi-scripts"
LOG_FILE="$LOG_DIR/${SCRIPT_NAME%.sh}.log"
SOURCE="$HOME/.config/sddm/dark-flat"
TARGET="/usr/share/sddm/themes/dark-flat"
CONFIG="/etc/sddm.conf.d/99-custom-theme.conf"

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

if [ ! -d "$SOURCE" ]; then
    echo "missing SDDM theme source: $SOURCE" >&2
    false
fi

sudo mkdir -p "$TARGET" "$(dirname "$CONFIG")"

sudo rsync -a --delete \
    --chown=root:root \
    "$SOURCE/" "$TARGET/"

printf '[Theme]\nCurrent=dark-flat\n' |
    sudo tee "$CONFIG" >/dev/null

echo "=== $(date '+%F %T') RESULT: SUCCESS ($SCRIPT_NAME) ==="
