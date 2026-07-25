#!/usr/bin/env bash
set -uo pipefail

echo "== TTYPE Desk App Store: installing Mail (aerc) =="
echo "-- This runs as a normal command in this window, so you'll be prompted for your sudo password right here if it's needed. --"

if command -v apt-get >/dev/null 2>&1; then
  sudo apt-get update && sudo apt-get install -y aerc
elif command -v dnf >/dev/null 2>&1; then
  sudo dnf install -y aerc
elif command -v pacman >/dev/null 2>&1; then
  sudo pacman -Sy --noconfirm aerc
elif command -v zypper >/dev/null 2>&1; then
  sudo zypper install -y aerc
elif command -v apk >/dev/null 2>&1; then
  sudo apk add aerc
else
  echo "ERROR: no known package manager found (looked for apt-get/dnf/pacman/zypper/apk)."
  echo "Install aerc yourself: https://aerc-mail.org/ (source: https://git.sr.ht/~rjarry/aerc)"
  exit 1
fi

if ! command -v aerc >/dev/null 2>&1; then
  echo "ERROR: aerc still not found on PATH after install."
  exit 1
fi

echo "-- Installed. First run walks you through adding an email account —"
echo "-- TTYPE Desk doesn't store or configure any credentials for you. --"
echo "== Done. You can close this window. =="
