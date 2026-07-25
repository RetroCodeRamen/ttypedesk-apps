#!/usr/bin/env bash
set -uo pipefail

echo "== TTYPE Desk App Store: installing Chess (chess-tui) =="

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

echo "-- Installing chess-tui (cargo install chess-tui) --"
if ! cargo install chess-tui; then
  echo "ERROR: cargo install chess-tui failed"
  exit 1
fi

export PATH="$HOME/.cargo/bin:$PATH"
if ! command -v chess-tui >/dev/null 2>&1; then
  echo "ERROR: chess-tui not found on PATH after install"
  exit 1
fi

echo "== Done. You can close this window. =="
