#!/usr/bin/env bash
set -uo pipefail

echo "== TTYPE Desk App Store: installing DosEmu (emu2) =="

echo "-- Installing build dependencies (a C compiler, make, git) --"
echo "-- This runs as a normal command in this window, so you'll be prompted for your sudo password right here if it's needed. --"
if command -v apt-get >/dev/null 2>&1; then
  sudo apt-get update && sudo apt-get install -y build-essential git
elif command -v dnf >/dev/null 2>&1; then
  sudo dnf install -y gcc make git
elif command -v pacman >/dev/null 2>&1; then
  sudo pacman -Sy --noconfirm base-devel git
elif command -v zypper >/dev/null 2>&1; then
  sudo zypper install -y gcc make git
elif command -v apk >/dev/null 2>&1; then
  sudo apk add build-base git
else
  echo "WARN: no known package manager found — install a C compiler, make, and git yourself."
fi

if ! command -v cc >/dev/null 2>&1 && ! command -v gcc >/dev/null 2>&1; then
  echo "ERROR: no C compiler found after attempted install."
  exit 1
fi
if ! command -v git >/dev/null 2>&1; then
  echo "ERROR: git is required and still missing after attempted install."
  exit 1
fi

TMP="$(mktemp -d)"
echo "-- Cloning emu2 --"
if ! git clone --depth 1 https://github.com/dmsc/emu2.git "$TMP/emu2"; then
  echo "ERROR: git clone failed"
  rm -rf "$TMP"
  exit 1
fi

echo "-- Building --"
if ! make -C "$TMP/emu2"; then
  echo "ERROR: build failed"
  rm -rf "$TMP"
  exit 1
fi

echo "-- Installing (sudo make install) --"
if ! sudo make -C "$TMP/emu2" install; then
  echo "ERROR: make install failed"
  rm -rf "$TMP"
  exit 1
fi
rm -rf "$TMP"

if ! command -v emu2 >/dev/null 2>&1; then
  echo "ERROR: emu2 not found on PATH after install"
  exit 1
fi

echo "-- NOTE: this emulator needs a DOS .exe/.com program you provide yourself —"
echo "--       TTYPE Desk does not download or bundle any DOS software."
echo "== Done. You can close this window. =="
