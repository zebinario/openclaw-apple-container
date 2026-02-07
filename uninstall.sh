#!/usr/bin/env bash
set -euo pipefail

OPENCLAW_CONFIG_DIR="${OPENCLAW_CONFIG_DIR:-$HOME/.openclaw}"
TARGET_ROOT="$OPENCLAW_CONFIG_DIR"
TARGET_SCRIPTS="$TARGET_ROOT/container-scripts"
BIN_DIR="${OPENCLAW_BIN_DIR:-$HOME/.local/bin}"
PROFILE_FILE="${ZDOTDIR:-$HOME}/.zprofile"
IMAGE_NAME="${OPENCLAW_IMAGE:-openclaw:local}"
CONTAINER_NAME="${OPENCLAW_CONTAINER_NAME:-openclaw}"

BLOCK_BEGIN="# OPENCLAW-CONTAINER-SCRIPTS BEGIN"
BLOCK_END="# OPENCLAW-CONTAINER-SCRIPTS END"

if [[ -f "$PROFILE_FILE" ]]; then
  sed -i '' "/^$BLOCK_BEGIN$/,/^$BLOCK_END$/d" "$PROFILE_FILE"
fi

if command -v container >/dev/null 2>&1; then
  if container ls --all 2>/dev/null | awk 'NR>1 {print $1}' | grep -qx "$CONTAINER_NAME"; then
    container stop "$CONTAINER_NAME" >/dev/null 2>&1 || true
    container rm "$CONTAINER_NAME" >/dev/null 2>&1 || true
  fi
  if container images 2>/dev/null | awk 'NR>1 {print $1 ":" $2}' | grep -qx "$IMAGE_NAME"; then
    container rmi "$IMAGE_NAME" >/dev/null 2>&1 || true
  fi
fi

rm -f "$BIN_DIR/openclaw-start"
rm -f "$BIN_DIR/openclaw-stop"
rm -f "$BIN_DIR/openclaw-restart"
rm -f "$BIN_DIR/openclaw-build"
rm -f "$BIN_DIR/openclaw-remove"
rm -f "$BIN_DIR/openclaw-logs"
rm -f "$BIN_DIR/openclaw-tui"
rm -f "$BIN_DIR/openclaw-shell"
rm -f "$BIN_DIR/openclaw-root-shell"
rm -f "$BIN_DIR/openclaw-status"
rm -rf "$TARGET_SCRIPTS"
rm -f "$TARGET_ROOT/apple-container.sh"
rm -f "$TARGET_ROOT/Dockerfile"
rm -f "$TARGET_ROOT/.dockerignore"

echo "Removed container/image if present."
echo "Removed scripts from: $TARGET_SCRIPTS"
echo "Removed symlinks from: $BIN_DIR"
echo "Updated PATH file:     $PROFILE_FILE"
