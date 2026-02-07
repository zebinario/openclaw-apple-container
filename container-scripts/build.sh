#!/usr/bin/env bash
set -euo pipefail

SCRIPTS_DIR="${OPENCLAW_SCRIPTS_DIR:-${OPENCLAW_CONFIG_DIR:-$HOME/.openclaw}/container-scripts}"
source "$SCRIPTS_DIR/_env.sh"

"$ROOT_DIR/container-scripts/apple-container.sh"
