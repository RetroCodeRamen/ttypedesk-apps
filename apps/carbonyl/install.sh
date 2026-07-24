#!/usr/bin/env bash
set -uo pipefail
NVM_VERSION="v0.40.1"
export NVM_DIR="$HOME/.nvm"

echo "== TTYPE Desk App Store: installing Internet (carbonyl) =="

if [ ! -s "$NVM_DIR/nvm.sh" ]; then
  echo "-- Installing nvm $NVM_VERSION (per-user, no sudo) --"
  curl -o- "https://raw.githubusercontent.com/nvm-sh/nvm/$NVM_VERSION/install.sh" | bash
  if [ ! -s "$NVM_DIR/nvm.sh" ]; then
    echo "ERROR: nvm install failed (nvm.sh not found at $NVM_DIR/nvm.sh)"
    exit 1
  fi
else
  echo "-- nvm already installed, skipping --"
fi

# shellcheck disable=SC1091
. "$NVM_DIR/nvm.sh"

echo "-- Installing latest Node.js LTS via nvm --"
if ! nvm install --lts; then
  echo "ERROR: nvm install --lts failed"
  exit 1
fi
nvm use --lts >/dev/null

echo "-- node: $(command -v node) ($(node -v))"
echo "-- npm:  $(command -v npm) ($(npm -v))"

echo "-- Installing carbonyl (npm install -g carbonyl) --"
if ! npm install -g carbonyl; then
  echo "ERROR: npm install -g carbonyl failed"
  exit 1
fi

CARBONYL_BIN="$(command -v carbonyl || true)"
if [ -z "$CARBONYL_BIN" ]; then
  echo "ERROR: carbonyl not found on PATH after install"
  exit 1
fi
echo "-- carbonyl installed at: $CARBONYL_BIN"

echo "-- Linking carbonyl into ~/.local/bin so TTYPE Desk can find it --"
mkdir -p "$HOME/.local/bin"
ln -sf "$CARBONYL_BIN" "$HOME/.local/bin/carbonyl"

echo "== Done. You can close this window. =="
