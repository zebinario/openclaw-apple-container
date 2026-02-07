#!/usr/bin/env bash
set -euo pipefail

SCRIPTS_DIR="${OPENCLAW_SCRIPTS_DIR:-${OPENCLAW_CONFIG_DIR:-$HOME/.openclaw}/container-scripts}"
source "$SCRIPTS_DIR/_env.sh"

IMAGE_NAME="${OPENCLAW_IMAGE:-openclaw:local}"

if container_exists; then
  container stop "$CONTAINER_NAME" >/dev/null 2>&1 || true
  container rm "$CONTAINER_NAME" >/dev/null 2>&1 || true
fi

if container images | awk '{print $1 ":" $2}' | grep -q "^${IMAGE_NAME}$"; then
  container rmi "$IMAGE_NAME"
fi
