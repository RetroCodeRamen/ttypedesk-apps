#!/usr/bin/env bash
set -uo pipefail

BIN_DIR="$HOME/.local/bin"
REPO="floatpane/matcha"

echo "== TTYPE Desk App Store: installing Matcha Mail =="

case "$(uname -m)" in
  x86_64) ARCH=amd64 ;;
  aarch64 | arm64) ARCH=arm64 ;;
  *)
    echo "ERROR: unsupported architecture $(uname -m)"
    exit 1
    ;;
esac

echo "-- Finding latest release --"
TAG="$(curl -fsSL "https://api.github.com/repos/$REPO/releases/latest" | grep -m1 '"tag_name"' | sed -E 's/.*"tag_name": *"([^"]+)".*/\1/')"
if [ -z "$TAG" ]; then
  echo "ERROR: couldn't determine latest matcha release"
  exit 1
fi
VERSION="${TAG#v}"
URL="https://github.com/$REPO/releases/download/$TAG/matcha_${VERSION}_linux_${ARCH}.tar.gz"

echo "-- Downloading matcha $TAG ($ARCH) --"
TMP="$(mktemp -d)"
if ! curl -fsSL -o "$TMP/matcha.tar.gz" "$URL"; then
  echo "ERROR: failed to download $URL"
  rm -rf "$TMP"
  exit 1
fi

if ! tar -xzf "$TMP/matcha.tar.gz" -C "$TMP" matcha; then
  echo "ERROR: failed to extract matcha binary from archive"
  rm -rf "$TMP"
  exit 1
fi

mkdir -p "$BIN_DIR"
mv "$TMP/matcha" "$BIN_DIR/matcha"
chmod +x "$BIN_DIR/matcha"
rm -rf "$TMP"

export PATH="$BIN_DIR:$PATH"
if ! command -v matcha >/dev/null 2>&1; then
  echo "ERROR: matcha not found on PATH after install"
  exit 1
fi

echo "-- Installed. First run walks you through adding an email account —"
echo "-- TTYPE Desk doesn't store or configure any credentials for you. --"
echo "== Done. You can close this window. =="
