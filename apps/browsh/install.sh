#!/usr/bin/env bash
set -uo pipefail

IMAGE="browsh/browsh"
WRAPPER="$HOME/.local/bin/browsh"

echo "== TTYPE Desk App Store: installing Firefox (browsh, via Docker) =="

if ! command -v docker >/dev/null 2>&1; then
  case "$(uname -s)" in
    Linux)
      echo "-- Docker not found — installing via get.docker.com --"
      echo "-- This runs as a normal command in this window, so you'll be prompted for your sudo password right here if it's needed. --"
      if ! curl -fsSL https://get.docker.com | sh; then
        echo "ERROR: Docker install script failed. Install Docker manually: https://docs.docker.com/engine/install/"
        exit 1
      fi
      ;;
    *)
      echo "ERROR: automatic Docker install is only supported on Linux."
      echo "Install Docker Desktop yourself, then re-run this install: https://docs.docker.com/get-docker/"
      exit 1
      ;;
  esac
else
  echo "-- Docker already installed: $(command -v docker) --"
fi

if ! command -v docker >/dev/null 2>&1; then
  echo "ERROR: docker still not found on PATH after install."
  exit 1
fi

echo "-- Making sure the Docker service is running --"
if ! docker info >/dev/null 2>&1; then
  if command -v systemctl >/dev/null 2>&1; then
    sudo systemctl enable --now docker || true
  elif command -v service >/dev/null 2>&1; then
    sudo service docker start || true
  fi
fi

echo "-- Adding $USER to the docker group so future launches don't need sudo (takes effect after your next login) --"
if ! id -nG "$USER" 2>/dev/null | tr ' ' '\n' | grep -qx docker; then
  sudo usermod -aG docker "$USER" || echo "WARN: could not add $USER to the docker group, continuing anyway"
fi

DOCKER_RUN="docker"
if ! docker info >/dev/null 2>&1; then
  echo "-- Docker daemon isn't reachable without sudo yet (normal until you next log in) — using 'sudo docker' for setup --"
  DOCKER_RUN="sudo docker"
fi

echo "-- Pulling $IMAGE (this may take a minute) --"
if ! $DOCKER_RUN pull "$IMAGE"; then
  echo "ERROR: failed to pull $IMAGE"
  exit 1
fi

echo "-- Writing launcher to $WRAPPER --"
mkdir -p "$HOME/.local/bin"
cat > "$WRAPPER" <<'EOF'
#!/usr/bin/env bash
# Uses plain docker if this session already has group access, falls back to
# sudo (interactive password prompt, same as any terminal command) otherwise.
if docker info >/dev/null 2>&1; then
  exec docker run --rm -it browsh/browsh "$@"
else
  exec sudo docker run --rm -it browsh/browsh "$@"
fi
EOF
chmod +x "$WRAPPER"

echo "== Done. You can close this window. =="
