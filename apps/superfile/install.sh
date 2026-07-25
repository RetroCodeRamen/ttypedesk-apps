#!/usr/bin/env bash
set -uo pipefail

echo "== TTYPE Desk App Store: installing Superfile =="
echo "-- Running the official install script (superfile.dev/install.sh) --"
echo "-- This runs as a normal command in this window, so you'll be prompted for your sudo password right here if it's needed. --"

if ! bash -c "$(curl -sLo- https://superfile.dev/install.sh)"; then
  echo "ERROR: Superfile install script failed"
  exit 1
fi

# The installer may have updated ~/.bashrc for future shells without this
# script's own PATH seeing it yet — check the common per-user bin dir too.
export PATH="$HOME/.local/bin:$PATH"
hash -r 2>/dev/null || true

if ! command -v spf >/dev/null 2>&1 && [ ! -x "$HOME/.local/bin/spf" ]; then
  echo "ERROR: spf not found on PATH after install."
  exit 1
fi

echo "== Done. You can close this window. =="
