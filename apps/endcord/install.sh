#!/usr/bin/env bash
set -uo pipefail

BIN_DIR="$HOME/.local/bin"

echo "== TTYPE Desk App Store: installing Discord (endcord) =="
echo "-- WARNING (from the endcord project itself): using a third-party Discord"
echo "-- client is against Discord's Terms of Service and may get your account"
echo "-- banned. That's your call to make — install continues either way. --"

if ! bash -c "$(curl -fsSL https://raw.githubusercontent.com/sparklost/endcord/main/tools/install.sh)"; then
  echo "ERROR: endcord install script failed"
  exit 1
fi

export PATH="$BIN_DIR:$PATH"
hash -r 2>/dev/null || true
if ! command -v endcord >/dev/null 2>&1 && [ ! -x "$BIN_DIR/endcord" ]; then
  echo "ERROR: endcord not found on PATH after install."
  exit 1
fi

echo "== Done. You can close this window. =="
