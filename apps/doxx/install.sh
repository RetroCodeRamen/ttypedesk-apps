#!/usr/bin/env bash
set -uo pipefail

echo "== TTYPE Desk App Store: installing Word Viewer (doxx) =="

if ! curl -fsSL https://github.com/bgreenwell/doxx/releases/latest/download/doxx-installer.sh | sh; then
  echo "ERROR: doxx install script failed"
  exit 1
fi

export PATH="$HOME/.cargo/bin:$HOME/.local/bin:$PATH"
hash -r 2>/dev/null || true
if ! command -v doxx >/dev/null 2>&1; then
  echo "ERROR: doxx not found on PATH after install."
  exit 1
fi

echo "== Done. You can close this window. =="
