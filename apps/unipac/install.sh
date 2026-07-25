#!/usr/bin/env bash
set -uo pipefail

REPO_URL="https://github.com/jesper-olsen/UniPac.git"
SRC_DIR="$HOME/.local/share/ttypedesk-apps/unipac"

echo "== TTYPE Desk App Store: installing Pacman (UniPac) =="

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

if ! command -v git >/dev/null 2>&1; then
  echo "ERROR: git is required. Install it, then re-run this install."
  exit 1
fi

mkdir -p "$(dirname "$SRC_DIR")"
if [ -d "$SRC_DIR/.git" ]; then
  echo "-- Updating existing checkout in $SRC_DIR --"
  if ! git -C "$SRC_DIR" fetch --depth 1 origin main || ! git -C "$SRC_DIR" reset --hard origin/main; then
    echo "ERROR: failed to update $SRC_DIR"
    exit 1
  fi
else
  echo "-- Cloning $REPO_URL into $SRC_DIR --"
  if ! git clone --depth 1 "$REPO_URL" "$SRC_DIR"; then
    echo "ERROR: git clone failed"
    exit 1
  fi
fi

# UniPac loads its sound effects from a relative "Audio/" directory (see
# src/audio.rs), so the binary must always be run with $SRC_DIR as the
# working directory — that's why this builds in place rather than using
# 'cargo install', which would strand the binary away from its assets.
echo "-- Building Pacman (cargo build --release, this may take a minute) --"
if ! (cd "$SRC_DIR" && cargo build --release); then
  echo "ERROR: build failed"
  exit 1
fi

if [ ! -x "$SRC_DIR/target/release/rspacman" ]; then
  echo "ERROR: build succeeded but $SRC_DIR/target/release/rspacman is missing"
  exit 1
fi

echo "== Done. You can close this window. =="
