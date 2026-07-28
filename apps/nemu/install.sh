#!/usr/bin/env bash
set -uo pipefail

echo "== TTYPE Desk App Store: installing nemu (ncurses UI for QEMU) =="

if ! command -v apt-get >/dev/null 2>&1; then
  echo "ERROR: this install currently only automates Debian/Ubuntu (apt)."
  echo "See https://github.com/nemuTUI/nemu/blob/master/README_Build.md and pkg/linux/ for other distros."
  exit 1
fi

echo "-- This runs as a normal command in this window, so you'll be prompted for your sudo password right here if it's needed. --"

echo "-- Ensuring QEMU is installed --"
sudo apt-get update
if ! sudo apt-get install -y qemu-system-x86 qemu-utils; then
  echo "ERROR: apt-get install qemu-system-x86 qemu-utils failed"
  exit 1
fi

echo "-- Installing nemu build dependencies --"
if ! sudo apt-get install -y \
  build-essential cmake ninja-build git \
  libarchive-dev libdbus-1-dev libgraphviz-dev libjson-c-dev \
  libsqlite3-dev libssl-dev libusb-1.0-0-dev libudev-dev \
  libncurses5-dev libncursesw5-dev libxml2-dev; then
  echo "ERROR: apt-get install nemu build dependencies failed"
  exit 1
fi

WORKDIR="$(mktemp -d)"
trap 'rm -rf "$WORKDIR"' EXIT

echo "-- Cloning nemu source --"
if ! git clone --depth 1 https://github.com/nemuTUI/nemu "$WORKDIR/nemu"; then
  echo "ERROR: git clone failed"
  exit 1
fi

echo "-- Building nemu --"
mkdir -p "$WORKDIR/nemu/build"
cd "$WORKDIR/nemu/build"
if ! cmake -G Ninja .. -DNM_WITH_NETWORK_MAP=ON -DNM_WITH_DBUS=ON -DNM_WITH_REMOTE=ON -DNM_WITH_USB=ON; then
  echo "ERROR: cmake configure failed"
  exit 1
fi
if ! cmake --build .; then
  echo "ERROR: build failed"
  exit 1
fi

echo "-- Installing nemu --"
if ! sudo cmake --install .; then
  echo "ERROR: install failed"
  exit 1
fi

hash -r 2>/dev/null || true
if ! command -v nemu >/dev/null 2>&1; then
  echo "ERROR: nemu not found on PATH after install"
  exit 1
fi
echo "-- nemu installed at: $(command -v nemu)"

echo "== Done. You can close this window. =="
