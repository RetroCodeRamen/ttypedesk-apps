#!/usr/bin/env bash
set -uo pipefail

echo "== TTYPE Desk App Store: installing Eksell (sc-im) =="

if command -v sc-im >/dev/null 2>&1; then
  echo "-- sc-im already installed, skipping --"
else
  echo "-- This runs as a normal command in this window, so you'll be prompted for your sudo password right here if it's needed. --"
  if command -v apt-get >/dev/null 2>&1; then
    echo "-- Installing via apt --"
    if ! sudo apt-get update || ! sudo apt-get install -y sc-im; then
      echo "ERROR: apt install sc-im failed"
      exit 1
    fi
  else
    echo "-- No apt package assumed on this distro — building from source --"
    if command -v dnf >/dev/null 2>&1; then
      sudo dnf install -y ncurses-devel bison gcc make pkgconf-pkg-config git which
    elif command -v pacman >/dev/null 2>&1; then
      sudo pacman -Sy --noconfirm ncurses bison gcc make pkgconf git which
    elif command -v zypper >/dev/null 2>&1; then
      sudo zypper install -y ncurses-devel bison gcc make pkg-config git which
    elif command -v apk >/dev/null 2>&1; then
      sudo apk add ncurses-dev bison gcc make pkgconf git which build-base
    else
      echo "WARN: no known package manager found — install sc-im's build deps yourself (ncurses, bison, gcc, make, pkg-config, which, git), then re-run this install."
    fi

    WORKDIR="$(mktemp -d)"
    trap 'rm -rf "$WORKDIR"' EXIT
    if ! git clone --depth 1 https://github.com/andmarti1424/sc-im "$WORKDIR/sc-im"; then
      echo "ERROR: git clone failed"
      exit 1
    fi
    if ! make -C "$WORKDIR/sc-im/src" || ! sudo make -C "$WORKDIR/sc-im/src" install; then
      echo "ERROR: sc-im build/install failed"
      exit 1
    fi
  fi
fi

hash -r 2>/dev/null || true
if ! command -v sc-im >/dev/null 2>&1; then
  echo "ERROR: sc-im not found on PATH after install"
  exit 1
fi
echo "-- sc-im installed at: $(command -v sc-im)"

echo "== Done. You can close this window. =="
