#!/usr/bin/env bash
set -uo pipefail

echo "== TTYPE Desk App Store: installing Matrix Chat =="

GO_BIN=""
if command -v go >/dev/null 2>&1; then
  GO_BIN="go"
elif [ -x "$HOME/.local/share/ttypedesk-go/bin/go" ]; then
  # TTYPE Desk's own installer bootstraps a per-user Go toolchain here if
  # the system one was too old (or absent) — reuse it rather than
  # bootstrapping a second one just for this.
  GO_BIN="$HOME/.local/share/ttypedesk-go/bin/go"
  export PATH="$HOME/.local/share/ttypedesk-go/bin:$PATH"
else
  echo "ERROR: no Go toolchain found (checked PATH and ~/.local/share/ttypedesk-go)."
  echo "Matrix Chat is built from source — install Go (https://go.dev/dl/), or"
  echo "just re-run TTYPE Desk's own installer (which bootstraps one), then try again."
  exit 1
fi
echo "-- Go OK: $GO_BIN ($("$GO_BIN" version)) --"

echo "-- Building and installing Matrix Chat (go install, this may take a moment) --"
if ! "$GO_BIN" install github.com/RetroCodeRamen/ttypedesk/cmd/matrixchat@latest; then
  echo "ERROR: go install failed"
  exit 1
fi

GOBIN="$("$GO_BIN" env GOBIN)"
if [ -z "$GOBIN" ]; then
  GOBIN="$("$GO_BIN" env GOPATH)/bin"
fi
export PATH="$GOBIN:$PATH"
if ! command -v matrixchat >/dev/null 2>&1; then
  echo "ERROR: matrixchat not found on PATH after install (looked in $GOBIN)"
  echo "Add it to your PATH, e.g.: echo 'export PATH=\"$GOBIN:\$PATH\"' >> ~/.bashrc"
  exit 1
fi

echo "== Done. You can close this window. =="
