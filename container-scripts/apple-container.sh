#!/usr/bin/env bash
set -euo pipefail

# =========================
# Helpers
# =========================
require_cmd() {
  if ! command -v "$1" >/dev/null 2>&1; then
    echo "Missing dependency: $1" >&2
    exit 1
  fi
}

require_cmd container
require_cmd openssl

# =========================
# Paths & Defaults
# =========================
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

ENV_FILE="$ROOT_DIR/container-scripts/env.sh"
if [[ -f "$ENV_FILE" ]]; then
  set -a
  # shellcheck source=/dev/null
  source "$ENV_FILE"
  set +a
fi

IMAGE_NAME="${OPENCLAW_IMAGE:-openclaw:local}"
CONTAINER_NAME="${OPENCLAW_CONTAINER_NAME:-openclaw}"
PLATFORM="linux/arm64"

container_exists() {
  container ls --all 2>/dev/null | awk 'NR>1 {print $1}' | grep -qx "$CONTAINER_NAME"
}

OPENCLAW_CONFIG_DIR="${OPENCLAW_CONFIG_DIR:-$HOME/.openclaw}"
OPENCLAW_WORKSPACE_DIR="${OPENCLAW_WORKSPACE_DIR:-$HOME/.openclaw/workspace}"

OPENCLAW_GATEWAY_PORT="${OPENCLAW_GATEWAY_PORT:-18789}"
OPENCLAW_GATEWAY_BIND="${OPENCLAW_GATEWAY_BIND:-loopback}" # loopback | lan | 0.0.0.0

MEMORY="${OPENCLAW_MEMORY:-4g}"
CPUS="${OPENCLAW_CPUS:-4}"

mkdir -p "$OPENCLAW_CONFIG_DIR"
mkdir -p "$OPENCLAW_WORKSPACE_DIR"

# =========================
# Token
# =========================
if [[ -z "${OPENCLAW_GATEWAY_TOKEN:-}" ]]; then
  OPENCLAW_GATEWAY_TOKEN="$(openssl rand -hex 32)"
fi
export OPENCLAW_GATEWAY_TOKEN

# =========================
# Build Image
# =========================
echo "==> Building image: $IMAGE_NAME"
container build \
  --platform "$PLATFORM" \
  --no-cache \
  --tag "$IMAGE_NAME" \
  -f "$ROOT_DIR/Dockerfile" \
  "$ROOT_DIR"

# =========================
# Cleanup old container
# =========================
if container_exists; then
  echo "==> Removing existing container: $CONTAINER_NAME"
  container stop "$CONTAINER_NAME" >/dev/null 2>&1 || true
  container rm "$CONTAINER_NAME" >/dev/null 2>&1 || true
fi

# =========================
# Run Container
# =========================
echo "==> Starting OpenClaw container"
			
PORT_ARGS=()
if [[ "$OPENCLAW_GATEWAY_BIND" != "loopback" ]]; then
  PORT_ARGS=(-p "${OPENCLAW_GATEWAY_PORT}:${OPENCLAW_GATEWAY_PORT}")
fi

container run -d \
  --platform "$PLATFORM" \
  --name "$CONTAINER_NAME" \
  --memory "$MEMORY" \
  --cpus "$CPUS" \
  --volume "$OPENCLAW_CONFIG_DIR:/home/node/.openclaw" \
  --volume "$OPENCLAW_WORKSPACE_DIR:/home/node/.openclaw/workspace" \
  --env HOME="/home/node" \
  --env OPENCLAW_GATEWAY_PORT="$OPENCLAW_GATEWAY_PORT" \
  --env OPENCLAW_GATEWAY_BIND="$OPENCLAW_GATEWAY_BIND" \
  --env OPENCLAW_GATEWAY_TOKEN="$OPENCLAW_GATEWAY_TOKEN" \
  "${PORT_ARGS[@]}" \
  "$IMAGE_NAME" \
  openclaw gateway --allow-unconfigured --bind "$OPENCLAW_GATEWAY_BIND" --port "$OPENCLAW_GATEWAY_PORT"

# =========================
# Onboarding
# =========================
echo ""
echo "==> Onboarding (interactive)"
echo "When prompted:"
echo "  - Gateway bind: $OPENCLAW_GATEWAY_BIND"
echo "  - Gateway auth: token"
echo "  - Gateway token: $OPENCLAW_GATEWAY_TOKEN"
echo "  - Install Gateway daemon: No"
echo ""

container exec -it "$CONTAINER_NAME" \
  openclaw onboard --no-install-daemon

# =========================
# Info
# =========================
echo ""
echo "==> OpenClaw running"
echo "Config dir:     $OPENCLAW_CONFIG_DIR"
echo "Workspace dir:  $OPENCLAW_WORKSPACE_DIR"
echo "Gateway port:   $OPENCLAW_GATEWAY_PORT"
echo "Gateway bind:   $OPENCLAW_GATEWAY_BIND"
echo "Token:          $OPENCLAW_GATEWAY_TOKEN"
echo ""

if [[ "$OPENCLAW_GATEWAY_BIND" == "loopback" ]]; then
  echo "Access method:"
  echo "  SSH tunnel:"
  echo "    ssh -N -L ${OPENCLAW_GATEWAY_PORT}:127.0.0.1:${OPENCLAW_GATEWAY_PORT} user@<host>"
  echo "  Then open:"
  echo "    http://localhost:${OPENCLAW_GATEWAY_PORT}/?token=$OPENCLAW_GATEWAY_TOKEN"
else
  echo "Access URL (local):"
  echo "  http://localhost:${OPENCLAW_GATEWAY_PORT}/?token=$OPENCLAW_GATEWAY_TOKEN"
  echo "Access URL (remote):"
  echo "  http://<host>:${OPENCLAW_GATEWAY_PORT}/?token=$OPENCLAW_GATEWAY_TOKEN"
fi

if [[ "$OPENCLAW_GATEWAY_BIND" != "loopback" ]]; then
  echo ""
  echo "Aviso: Com bind em LAN, a UI pode exigir pareamento."
  echo "Aprovar pelo container:"
  echo "  container exec -it $CONTAINER_NAME openclaw devices list"
  echo "  container exec -it $CONTAINER_NAME openclaw devices approve <requestId>"
fi

echo ""
echo "Useful commands:"
echo "  Logs:"
echo "    container logs -f $CONTAINER_NAME"
echo ""
echo "  Exec shell:"
echo "    container exec -it $CONTAINER_NAME /bin/bash"
echo ""
echo "  Health:"
echo "    container exec -it $CONTAINER_NAME openclaw status"
