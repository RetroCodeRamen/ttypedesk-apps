#!/usr/bin/env bash
set -uo pipefail

echo "== TTYPE Desk App Store: installing Captain's Log (caps-log) =="

echo "-- Installing build dependencies (cmake, build tools, boost, libgit2) --"
echo "-- This runs as a normal command in this window, so you'll be prompted for your sudo password right here if it's needed. --"
if command -v apt-get >/dev/null 2>&1; then
  sudo apt-get update && sudo apt-get install -y cmake build-essential libboost-program-options-dev libgit2-dev git
elif command -v dnf >/dev/null 2>&1; then
  sudo dnf install -y cmake gcc-c++ make boost-devel libgit2-devel git
elif command -v pacman >/dev/null 2>&1; then
  sudo pacman -Sy --noconfirm cmake base-devel boost libgit2 git
elif command -v zypper >/dev/null 2>&1; then
  sudo zypper install -y cmake gcc-c++ make boost-devel libgit2-devel git
elif command -v apk >/dev/null 2>&1; then
  sudo apk add cmake build-base boost-dev libgit2-dev git
else
  echo "WARN: no known package manager found — install cmake, a C++ toolchain, boost (program_options), libgit2, and git yourself."
fi

for tool in cmake git; do
  if ! command -v "$tool" >/dev/null 2>&1; then
    echo "ERROR: $tool is required and still missing after attempted install."
    exit 1
  fi
done

TMP="$(mktemp -d)"
echo "-- Cloning caps-log --"
if ! git clone --depth 1 https://github.com/NikolaDucak/caps-log.git "$TMP/caps-log"; then
  echo "ERROR: git clone failed"
  rm -rf "$TMP"
  exit 1
fi

echo "-- Building (cmake + make, this may take a few minutes) --"
if ! (mkdir -p "$TMP/caps-log/build" && cd "$TMP/caps-log/build" && cmake .. && make -j"$(nproc)"); then
  echo "ERROR: build failed"
  rm -rf "$TMP"
  exit 1
fi

echo "-- Installing (sudo make install) --"
if ! sudo make -C "$TMP/caps-log/build" install; then
  echo "ERROR: make install failed"
  rm -rf "$TMP"
  exit 1
fi
rm -rf "$TMP"

if ! command -v caps-log >/dev/null 2>&1; then
  echo "ERROR: caps-log not found on PATH after install"
  exit 1
fi

echo "== Done. You can close this window. =="
