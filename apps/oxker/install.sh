#!/usr/bin/env bash
set -uo pipefail

echo "== TTYPE Desk App Store: installing Docker Manager (oxker) =="

if ! command -v docker >/dev/null 2>&1; then
  echo "-- Docker not found — installing --"
  echo "-- This runs as a normal command in this window, so you'll be prompted for your sudo password right here if it's needed. --"
  if command -v apt-get >/dev/null 2>&1; then
    sudo apt-get update && sudo apt-get install -y docker.io
  elif command -v dnf >/dev/null 2>&1; then
    sudo dnf install -y docker
  elif command -v pacman >/dev/null 2>&1; then
    sudo pacman -Sy --noconfirm docker
  elif command -v zypper >/dev/null 2>&1; then
    sudo zypper install -y docker
  elif command -v apk >/dev/null 2>&1; then
    sudo apk add docker
  else
    echo "WARN: no known package manager found — install Docker yourself: https://docs.docker.com/engine/install/"
  fi

  if command -v systemctl >/dev/null 2>&1; then
    sudo systemctl enable --now docker || true
  fi
  if command -v docker >/dev/null 2>&1 && getent group docker >/dev/null 2>&1; then
    sudo usermod -aG docker "$USER"
    echo "-- Added $USER to the docker group. Log out and back in (or run: newgrp docker) before oxker can talk to Docker without sudo. --"
  fi
else
  echo "-- Docker already installed, skipping --"
fi

echo "-- Installing oxker (prebuilt binary, arch-detected) --"
if ! curl -fsSL https://raw.githubusercontent.com/mrjackwills/oxker/main/install.sh | bash; then
  echo "ERROR: oxker install.sh failed"
  exit 1
fi

OXKER_BIN="$HOME/.local/bin/oxker"
if [ ! -x "$OXKER_BIN" ]; then
  echo "ERROR: oxker not found at $OXKER_BIN after install"
  exit 1
fi
echo "-- oxker installed at: $OXKER_BIN"

echo "== Done. You can close this window. =="
echo "Note: if you were just added to the docker group, log out and back in before opening Docker Manager."
