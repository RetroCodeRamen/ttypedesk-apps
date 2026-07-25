#!/usr/bin/env bash
set -uo pipefail

BIN_DIR="$HOME/.local/bin"
REPO="reyamira/pass-cli"

echo "== TTYPE Desk App Store: installing Password Manager (pass-cli) =="

case "$(uname -m)" in
  x86_64) ARCH=x86_64 ;;
  aarch64 | arm64) ARCH=arm64 ;;
  *)
    echo "ERROR: unsupported architecture $(uname -m)"
    exit 1
    ;;
esac

echo "-- Finding latest release --"
TAG="$(curl -fsSL "https://api.github.com/repos/$REPO/releases/latest" | grep -m1 '"tag_name"' | sed -E 's/.*"tag_name": *"([^"]+)".*/\1/')"
if [ -z "$TAG" ]; then
  echo "ERROR: couldn't determine latest pass-cli release"
  exit 1
fi
VERSION="${TAG#v}"
URL="https://github.com/$REPO/releases/download/$TAG/pass-cli_${VERSION}_linux_${ARCH}.tar.gz"

echo "-- Downloading pass-cli $TAG ($ARCH) --"
TMP="$(mktemp -d)"
if ! curl -fsSL -o "$TMP/pass-cli.tar.gz" "$URL"; then
  echo "ERROR: failed to download $URL"
  rm -rf "$TMP"
  exit 1
fi

if ! tar -xzf "$TMP/pass-cli.tar.gz" -C "$TMP" pass-cli; then
  echo "ERROR: failed to extract pass-cli binary from archive"
  rm -rf "$TMP"
  exit 1
fi

mkdir -p "$BIN_DIR"
mv "$TMP/pass-cli" "$BIN_DIR/pass-cli"
chmod +x "$BIN_DIR/pass-cli"
rm -rf "$TMP"

export PATH="$BIN_DIR:$PATH"
if ! command -v pass-cli >/dev/null 2>&1; then
  echo "ERROR: pass-cli not found on PATH after install"
  exit 1
fi

echo "-- Installed. Run 'pass-cli init' to create your vault — TTYPE Desk doesn't"
echo "-- create, store, or configure any vault or master password for you. --"
echo "== Done. You can close this window. =="
