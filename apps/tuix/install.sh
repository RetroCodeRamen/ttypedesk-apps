#!/usr/bin/env bash
set -uo pipefail

echo "== TTYPE Desk App Store: installing Monitor Config (tuix) =="

if ! command -v xrandr >/dev/null 2>&1; then
  echo "-- xrandr not found (required, X11 only) — installing --"
  echo "-- This runs as a normal command in this window, so you'll be prompted for your sudo password right here if it's needed. --"
  if command -v apt-get >/dev/null 2>&1; then
    sudo apt-get update && sudo apt-get install -y x11-xserver-utils
  elif command -v dnf >/dev/null 2>&1; then
    sudo dnf install -y xrandr
  elif command -v pacman >/dev/null 2>&1; then
    sudo pacman -Sy --noconfirm xorg-xrandr
  elif command -v zypper >/dev/null 2>&1; then
    sudo zypper install -y xrandr
  elif command -v apk >/dev/null 2>&1; then
    sudo apk add xrandr
  else
    echo "WARN: no known package manager found — install xrandr yourself."
  fi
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

echo "-- Building and installing tuix (cargo install; upstream project is WIP, X11 only, no Wayland yet) --"
if ! cargo install --git https://github.com/pythops/tuix; then
  echo "ERROR: cargo install failed"
  exit 1
fi

export PATH="$HOME/.cargo/bin:$PATH"
if ! command -v tuix >/dev/null 2>&1; then
  echo "ERROR: tuix not found on PATH after install"
  exit 1
fi

echo "== Done. You can close this window. =="
