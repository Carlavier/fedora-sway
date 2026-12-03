#!/bin/bash
set -Eeuo pipefail

SCRIPT_NAME="run_onchange_after_fievel.sh"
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

# Build dependencies
sudo dnf install -y git cargo rust gcc

# Download Fievel source
REPO="https://github.com/MontyTheSoftwareEngineer/fievel.git"
BUILD_DIR="$HOME/.local/src/fievel"

mkdir -p "$(dirname "$BUILD_DIR")"

if [[ -d "$BUILD_DIR/.git" ]]; then
    git -C "$BUILD_DIR" pull --ff-only
else
    git clone --depth 1 "$REPO" "$BUILD_DIR"
fi

cd "$BUILD_DIR"

# Configure device permissions
sudo groupadd --system --force fievel
sudo usermod -aG input,fievel "$USER"

sudo tee /etc/udev/rules.d/99-fievel-input.rules >/dev/null <<'RULE'
KERNEL=="uinput", GROUP="fievel", MODE:="0660"
RULE

# Load uinput at startup
sudo modprobe uinput
echo "uinput" | sudo tee /etc/modules-load.d/uinput.conf >/dev/null

# Reload device permissions
sudo udevadm control --reload-rules
sudo udevadm trigger

# Build and install Fievel with automatic startup
export PATH="$HOME/.local/bin:$PATH"
./scripts/install-systemd-service.sh

echo "=== $(date '+%F %T') RESULT: SUCCESS ($SCRIPT_NAME) ==="

