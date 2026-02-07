#!/usr/bin/env bash
set -euo pipefail

# Defaults for OpenClaw container scripts.
# Override any value by exporting it before running a script.

: "${OPENCLAW_IMAGE:=openclaw:local}"
: "${OPENCLAW_CONTAINER_NAME:=openclaw}"

: "${OPENCLAW_CONFIG_DIR:="$HOME/.openclaw"}"
: "${OPENCLAW_WORKSPACE_DIR:="$HOME/.openclaw/workspace"}"

: "${OPENCLAW_GATEWAY_PORT:=18789}"
: "${OPENCLAW_GATEWAY_BIND:=lan}" # loopback | lan | 0.0.0.0

: "${OPENCLAW_MEMORY:=4g}"
: "${OPENCLAW_CPUS:=4}"
