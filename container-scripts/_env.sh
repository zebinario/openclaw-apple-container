#!/usr/bin/env bash
set -euo pipefail

require_cmd() {
  if ! command -v "$1" >/dev/null 2>&1; then
    echo "Missing dependency: $1" >&2
    exit 1
  fi
}

require_cmd container

SCRIPTS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "$SCRIPTS_DIR/.." && pwd)"

ENV_FILE="$SCRIPTS_DIR/env.sh"
if [[ -f "$ENV_FILE" ]]; then
  set -a
  # shellcheck source=/dev/null
  source "$ENV_FILE"
  set +a
fi

CONTAINER_NAME="${OPENCLAW_CONTAINER_NAME:-openclaw}"

container_exists() {
  container ls --all 2>/dev/null | awk 'NR>1 {print $1}' | grep -qx "$CONTAINER_NAME"
}
