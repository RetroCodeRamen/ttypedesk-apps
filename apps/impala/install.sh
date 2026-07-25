#!/usr/bin/env bash
set -uo pipefail

echo "== TTYPE Desk App Store: installing Wifi Settings (impala) =="

if ! command -v iwctl >/dev/null 2>&1; then
  echo "-- iwd not found — installing --"
  echo "-- This runs as a normal command in this window, so you'll be prompted for your sudo password right here if it's needed. --"
  if command -v apt-get >/dev/null 2>&1; then
    sudo apt-get update && sudo apt-get install -y iwd
  elif command -v dnf >/dev/null 2>&1; then
    sudo dnf install -y iwd
  elif command -v pacman >/dev/null 2>&1; then
    sudo pacman -Sy --noconfirm iwd
  elif command -v zypper >/dev/null 2>&1; then
    sudo zypper install -y iwd
  elif command -v apk >/dev/null 2>&1; then
    sudo apk add iwd
  else
    echo "WARN: no known package manager found — install iwd yourself."
  fi
fi

if command -v systemctl >/dev/null 2>&1; then
  sudo systemctl enable --now iwd || true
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

echo "-- Installing impala (cargo install impala) --"
if ! cargo install impala; then
  echo "ERROR: cargo install impala failed"
  exit 1
fi

export PATH="$HOME/.cargo/bin:$PATH"
if ! command -v impala >/dev/null 2>&1; then
  echo "ERROR: impala not found on PATH after install"
  exit 1
fi

echo "-- IMPORTANT: impala talks to iwd directly. If NetworkManager or wpa_supplicant"
echo "--            is also managing your wifi, you may hit conflicts — the upstream"
echo "--            project recommends disabling those first. TTYPE Desk leaves that"
echo "--            choice to you rather than doing it automatically."
echo "== Done. You can close this window. =="
