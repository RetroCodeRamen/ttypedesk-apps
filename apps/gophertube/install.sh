#!/usr/bin/env bash
set -uo pipefail

BIN_DIR="$HOME/.local/bin"

echo "== TTYPE Desk App Store: installing GopherTube =="

if ! command -v mpv >/dev/null 2>&1 || ! command -v chafa >/dev/null 2>&1; then
  echo "-- Installing runtime dependencies (mpv, chafa) --"
  echo "-- This runs as a normal command in this window, so you'll be prompted for your sudo password right here if it's needed. --"
  if command -v apt-get >/dev/null 2>&1; then
    sudo apt-get update && sudo apt-get install -y mpv chafa
  elif command -v dnf >/dev/null 2>&1; then
    sudo dnf install -y mpv chafa
  elif command -v pacman >/dev/null 2>&1; then
    sudo pacman -Sy --noconfirm mpv chafa
  elif command -v zypper >/dev/null 2>&1; then
    sudo zypper install -y mpv chafa
  elif command -v apk >/dev/null 2>&1; then
    sudo apk add mpv chafa
  else
    echo "WARN: no known package manager found — install mpv and chafa yourself, then re-run this install."
  fi
fi

mkdir -p "$BIN_DIR"
if ! command -v yt-dlp >/dev/null 2>&1 && [ ! -x "$BIN_DIR/yt-dlp" ]; then
  echo "-- Installing yt-dlp (standalone binary, per-user — distro packages are often stale) --"
  if ! curl -fsSL -o "$BIN_DIR/yt-dlp" "https://github.com/yt-dlp/yt-dlp/releases/latest/download/yt-dlp"; then
    echo "ERROR: failed to download yt-dlp"
    exit 1
  fi
  chmod +x "$BIN_DIR/yt-dlp"
fi

echo "-- Installing GopherTube (official install script, prebuilt binary to /usr/local/bin) --"
if ! curl -sSL https://raw.githubusercontent.com/KrishnaSSH/GopherTube/main/install.sh | sudo bash; then
  echo "ERROR: GopherTube install script failed"
  exit 1
fi

export PATH="$BIN_DIR:$PATH"
if ! command -v gophertube >/dev/null 2>&1; then
  echo "ERROR: gophertube not found on PATH after install"
  exit 1
fi

echo "== Done. You can close this window. =="
