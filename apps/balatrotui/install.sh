#!/usr/bin/env bash
set -uo pipefail

echo "== TTYPE Desk App Store: installing BalatroTUI =="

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

echo "-- Building and installing BalatroTUI (cargo install, this may take a few minutes) --"
if ! cargo install --locked --git https://github.com/Passeriform/BalatroTUI --bin balatro_tui; then
  echo "ERROR: cargo install failed"
  exit 1
fi

export PATH="$HOME/.cargo/bin:$PATH"
if ! command -v balatro_tui >/dev/null 2>&1; then
  echo "ERROR: balatro_tui not found on PATH after install"
  exit 1
fi

echo "== Done. You can close this window. =="
