#!/usr/bin/env bash
set -euo pipefail

resolve_path() {
  local target="$1"
  if command -v realpath >/dev/null 2>&1; then
    realpath "$target"
    return
  fi
  if command -v readlink >/dev/null 2>&1; then
    while [[ -L "$target" ]]; do
      local link
      link="$(readlink "$target")"
      if [[ "$link" == /* ]]; then
        target="$link"
      else
        target="$(cd "$(dirname "$target")" && pwd)/$link"
      fi
    done
  fi
  echo "$target"
}

SCRIPT_PATH="$(resolve_path "${BASH_SOURCE[0]}")"
SOURCE_ROOT="$(cd "$(dirname "$SCRIPT_PATH")" && pwd)"
OPENCLAW_CONFIG_DIR="${OPENCLAW_CONFIG_DIR:-$HOME/.openclaw}"
TARGET_ROOT="$OPENCLAW_CONFIG_DIR"
TARGET_SCRIPTS="$TARGET_ROOT/container-scripts"
BIN_DIR="${OPENCLAW_BIN_DIR:-$HOME/.local/bin}"
PROFILE_FILE="${ZDOTDIR:-$HOME}/.zprofile"

mkdir -p "$TARGET_SCRIPTS"
mkdir -p "$BIN_DIR"

cp -f "$SOURCE_ROOT/container-scripts/apple-container.sh" "$TARGET_ROOT/apple-container.sh"
cp -f "$SOURCE_ROOT/Dockerfile" "$TARGET_ROOT/Dockerfile"
cp -f "$SOURCE_ROOT/.dockerignore" "$TARGET_ROOT/.dockerignore" 2>/dev/null || true
cp -f "$SOURCE_ROOT/install.sh" "$TARGET_ROOT/install.sh"
cp -f "$SOURCE_ROOT/uninstall.sh" "$TARGET_ROOT/uninstall.sh"

cp -R "$SOURCE_ROOT/container-scripts/." "$TARGET_SCRIPTS/"
chmod +x "$TARGET_SCRIPTS"/*.sh
chmod +x "$TARGET_ROOT/install.sh" "$TARGET_ROOT/uninstall.sh"

BLOCK_BEGIN="# OPENCLAW-CONTAINER-SCRIPTS BEGIN"
BLOCK_END="# OPENCLAW-CONTAINER-SCRIPTS END"
PATH_LINE="export PATH=\"$BIN_DIR:\$PATH\""

if [[ ! -f "$PROFILE_FILE" ]]; then
  touch "$PROFILE_FILE"
fi

if ! grep -qF "$BLOCK_BEGIN" "$PROFILE_FILE"; then
  {
    printf "\n%s\n" "$BLOCK_BEGIN"
    printf "%s\n" "$PATH_LINE"
    printf "%s\n" "$BLOCK_END"
  } >>"$PROFILE_FILE"
fi

ln -sf "$TARGET_SCRIPTS/start.sh" "$BIN_DIR/openclaw-start"
ln -sf "$TARGET_SCRIPTS/stop.sh" "$BIN_DIR/openclaw-stop"
ln -sf "$TARGET_SCRIPTS/restart.sh" "$BIN_DIR/openclaw-restart"
ln -sf "$TARGET_SCRIPTS/build.sh" "$BIN_DIR/openclaw-build"
ln -sf "$TARGET_SCRIPTS/remove.sh" "$BIN_DIR/openclaw-remove"
ln -sf "$TARGET_SCRIPTS/logs.sh" "$BIN_DIR/openclaw-logs"
ln -sf "$TARGET_SCRIPTS/tui.sh" "$BIN_DIR/openclaw-tui"
ln -sf "$TARGET_SCRIPTS/shell.sh" "$BIN_DIR/openclaw-shell"
ln -sf "$TARGET_SCRIPTS/root-shell.sh" "$BIN_DIR/openclaw-root-shell"
ln -sf "$TARGET_SCRIPTS/status.sh" "$BIN_DIR/openclaw-status"
echo "Installed scripts to: $TARGET_SCRIPTS"
echo "Symlinks in:         $BIN_DIR"
echo "PATH file:           $PROFILE_FILE"
echo ""
echo "Reloading shell config:"
source "$PROFILE_FILE"
echo ""
echo "Scripts disponíveis:"
echo "  openclaw-build"
echo "  openclaw-start"
echo "  openclaw-stop"
echo "  openclaw-restart"
echo "  openclaw-logs"
echo "  openclaw-tui"
echo "  openclaw-shell"
echo "  openclaw-root-shell"
echo "  openclaw-status"
echo "  openclaw-remove"
echo ""
echo "Variáveis de ambiente (defaults):"
echo "  OPENCLAW_IMAGE=openclaw:local"
echo "  OPENCLAW_CONTAINER_NAME=openclaw"
echo "  OPENCLAW_CONFIG_DIR=\$HOME/.openclaw"
echo "  OPENCLAW_WORKSPACE_DIR=\$HOME/.openclaw/workspace"
echo "  OPENCLAW_GATEWAY_PORT=18789"
echo "  OPENCLAW_GATEWAY_BIND=loopback (opções: loopback | lan | 0.0.0.0)"
echo "  OPENCLAW_MEMORY=4g"
echo "  OPENCLAW_CPUS=4"
echo ""
echo "Você pode definir essas variáveis antes de chamar qualquer script."
echo "Defaults também estão em: $TARGET_SCRIPTS/env.sh"
echo ""
if [[ "${OPENCLAW_GATEWAY_BIND:-}" == "lan" || "${OPENCLAW_GATEWAY_BIND:-}" == "0.0.0.0" ]]; then
  echo "Aviso: Com bind em LAN, a UI pode exigir pareamento."
  echo "Aprovar pelo container:"
  echo "  container exec -it ${OPENCLAW_CONTAINER_NAME:-openclaw} openclaw devices list"
  echo "  container exec -it ${OPENCLAW_CONTAINER_NAME:-openclaw} openclaw devices approve <requestId>"
  echo ""
fi
echo " OPENCLAW_GATEWAY_BIND=lan \\"
echo " OPENCLAW_MEMORY=4g \\"
echo " OPENCLAW_CPUS=4 \\"
echo " openclaw-build"
echo ""
echo "Próximos passos:"
echo "  1. Revise as variáveis em: $TARGET_SCRIPTS/env.sh"
echo "  2. Execute: openclaw-build"
