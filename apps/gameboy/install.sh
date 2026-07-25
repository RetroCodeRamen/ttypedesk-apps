#!/usr/bin/env bash
set -uo pipefail

PHAR_URL="https://raw.githubusercontent.com/gabrielrcouto/php-terminal-gameboy-emulator/master/bin/php-gameboy.phar"
DEST="/usr/local/bin/php-gameboy"

echo "== TTYPE Desk App Store: installing GameBoy (php-terminal-gameboy-emulator) =="

if ! command -v php >/dev/null 2>&1; then
  echo "-- PHP CLI not found — installing --"
  echo "-- This runs as a normal command in this window, so you'll be prompted for your sudo password right here if it's needed. --"
  if command -v apt-get >/dev/null 2>&1; then
    sudo apt-get update && sudo apt-get install -y php-cli
  elif command -v dnf >/dev/null 2>&1; then
    sudo dnf install -y php-cli
  elif command -v pacman >/dev/null 2>&1; then
    sudo pacman -Sy --noconfirm php
  elif command -v zypper >/dev/null 2>&1; then
    sudo zypper install -y php
  elif command -v apk >/dev/null 2>&1; then
    sudo apk add php
  else
    echo "WARN: no known package manager found — install PHP CLI yourself, then re-run this install."
  fi
fi

if ! command -v php >/dev/null 2>&1; then
  echo "ERROR: php still not found on PATH after install."
  exit 1
fi
echo "-- PHP OK: $(command -v php) ($(php -v | head -1)) --"

echo "-- Downloading php-gameboy.phar --"
TMP="$(mktemp)"
if ! curl -fsSL -o "$TMP" "$PHAR_URL"; then
  echo "ERROR: failed to download php-gameboy.phar"
  rm -f "$TMP"
  exit 1
fi
chmod +x "$TMP"

echo "-- Installing to $DEST --"
echo "-- This runs as a normal command in this window, so you'll be prompted for your sudo password right here if it's needed. --"
if ! sudo mv "$TMP" "$DEST"; then
  echo "ERROR: failed to install to $DEST"
  rm -f "$TMP"
  exit 1
fi

echo "-- NOTE: this emulator needs a ROM file you provide yourself — TTYPE Desk does not"
echo "--       download or bundle any ROMs. See the project README's legal note."

echo "== Done. You can close this window. =="
