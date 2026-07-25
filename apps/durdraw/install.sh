#!/usr/bin/env bash
set -uo pipefail

echo "== TTYPE Desk App Store: installing Durdraw =="

if command -v apt-get >/dev/null 2>&1; then
  echo "-- Installing via apt --"
  echo "-- This runs as a normal command in this window, so you'll be prompted for your sudo password right here if it's needed. --"
  if ! sudo apt-get update || ! sudo apt-get install -y durdraw; then
    echo "ERROR: apt install durdraw failed"
    exit 1
  fi
else
  echo "-- No apt package on this distro — installing from source via pip (per-user, no sudo) --"
  if ! command -v python3 >/dev/null 2>&1; then
    echo "ERROR: python3 is required. Install it, then re-run this install."
    exit 1
  fi
  if ! python3 -m pip --version >/dev/null 2>&1; then
    echo "-- pip not found — installing it --"
    if command -v dnf >/dev/null 2>&1; then
      sudo dnf install -y python3-pip
    elif command -v pacman >/dev/null 2>&1; then
      sudo pacman -Sy --noconfirm python-pip
    elif command -v zypper >/dev/null 2>&1; then
      sudo zypper install -y python3-pip
    elif command -v apk >/dev/null 2>&1; then
      sudo apk add py3-pip
    else
      echo "WARN: no known package manager found — install pip for python3 yourself, then re-run this install."
    fi
  fi
  if ! python3 -m pip install --user --upgrade 'git+https://github.com/cmang/durdraw'; then
    echo "ERROR: pip install of durdraw failed"
    exit 1
  fi
fi

export PATH="$HOME/.local/bin:$PATH"
hash -r 2>/dev/null || true
if ! command -v durdraw >/dev/null 2>&1; then
  echo "ERROR: durdraw not found on PATH after install."
  exit 1
fi

echo "== Done. You can close this window. =="
