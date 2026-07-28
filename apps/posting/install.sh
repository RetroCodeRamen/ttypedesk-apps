#!/usr/bin/env bash
set -uo pipefail

echo "== TTYPE Desk App Store: installing posting =="

if ! command -v uv >/dev/null 2>&1; then
  echo "-- Installing uv (per-user, no sudo) --"
  curl -LsSf https://astral.sh/uv/install.sh | sh
  export PATH="$HOME/.local/bin:$PATH"
  if ! command -v uv >/dev/null 2>&1; then
    echo "ERROR: uv install failed (uv not found on PATH after install)"
    exit 1
  fi
else
  echo "-- uv already installed, skipping --"
fi

echo "-- Installing posting via uv tool install (also installs Python 3.13 if needed) --"
if ! uv tool install --python 3.13 posting; then
  echo "ERROR: uv tool install posting failed"
  exit 1
fi

POSTING_BIN="$(command -v posting || true)"
if [ -z "$POSTING_BIN" ] && [ -x "$HOME/.local/bin/posting" ]; then
  POSTING_BIN="$HOME/.local/bin/posting"
fi
if [ -z "$POSTING_BIN" ]; then
  echo "ERROR: posting not found on PATH after install"
  exit 1
fi
echo "-- posting installed at: $POSTING_BIN"

echo "== Done. You can close this window. =="
