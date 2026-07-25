#!/usr/bin/env bash
set -uo pipefail

echo "== TTYPE Desk App Store: installing Bluetooth Manager (bluetui) =="

if ! command -v bluetoothctl >/dev/null 2>&1; then
  echo "-- bluez not found — installing --"
  echo "-- This runs as a normal command in this window, so you'll be prompted for your sudo password right here if it's needed. --"
  if command -v apt-get >/dev/null 2>&1; then
    sudo apt-get update && sudo apt-get install -y bluez
  elif command -v dnf >/dev/null 2>&1; then
    sudo dnf install -y bluez
  elif command -v pacman >/dev/null 2>&1; then
    sudo pacman -Sy --noconfirm bluez bluez-utils
  elif command -v zypper >/dev/null 2>&1; then
    sudo zypper install -y bluez
  elif command -v apk >/dev/null 2>&1; then
    sudo apk add bluez
  else
    echo "WARN: no known package manager found — install bluez yourself."
  fi
fi

if command -v systemctl >/dev/null 2>&1; then
  sudo systemctl enable --now bluetooth || true
fi

if ! command -v cargo >/dev/null 2>&1; then
  echo "-- Rust/cargo not found — installing via rustup (per-user, no sudo) --"
  if ! curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y; then
    echo "ERROR: rustup install failed"
    exit 1
  fi
fi

# shellcheck disable=SC1091
[ -f "$HOME/.cargo/env" ] && . "$HOME/.cargo/env"
export PATH="$HOME/.cargo/bin:$PATH"

if ! command -v cargo >/dev/null 2>&1; then
  echo "ERROR: cargo still not found on PATH after install"
  exit 1
fi
echo "-- cargo OK: $(command -v cargo) ($(cargo --version)) --"

echo "-- Installing bluetui (cargo install bluetui) --"
if ! cargo install bluetui; then
  echo "ERROR: cargo install bluetui failed"
  exit 1
fi

export PATH="$HOME/.cargo/bin:$PATH"
if ! command -v bluetui >/dev/null 2>&1; then
  echo "ERROR: bluetui not found on PATH after install"
  exit 1
fi

echo "== Done. You can close this window. =="
