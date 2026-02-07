#!/usr/bin/env bash
set -euo pipefail

SCRIPTS_DIR="${OPENCLAW_SCRIPTS_DIR:-${OPENCLAW_CONFIG_DIR:-$HOME/.openclaw}/container-scripts}"
source "$SCRIPTS_DIR/_env.sh"

if container_exists; then
  container start "$CONTAINER_NAME"
else
  echo "Container not found: $CONTAINER_NAME"
  echo "Run: $ROOT_DIR/container-scripts/build.sh"
  exit 1
fi
