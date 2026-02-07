#!/usr/bin/env bash
set -euo pipefail

SCRIPTS_DIR="${OPENCLAW_SCRIPTS_DIR:-${OPENCLAW_CONFIG_DIR:-$HOME/.openclaw}/container-scripts}"
source "$SCRIPTS_DIR/_env.sh"

if container_exists; then
  echo "Parando container: ${CONTAINER_NAME}"
  container stop "$CONTAINER_NAME"
else
  echo "Container not found: $CONTAINER_NAME"
fi
