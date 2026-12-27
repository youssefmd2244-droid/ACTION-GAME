#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

sudo apt-get update
sudo apt-get install -y --no-install-recommends git curl unzip ca-certificates python3-venv python3-pip blender

GODOT_VERSION="4.4.1"
TOOLS_DIR="$HOME/.local/share/eltwins-tools"
GODOT_BIN="$HOME/.local/bin/godot"
mkdir -p "$TOOLS_DIR" "$HOME/.local/bin"

if ! command -v godot >/dev/null 2>&1 || ! godot --version 2>/dev/null | grep -q "^4\.4\.1"; then
  ARCH="$(dpkg --print-architecture)"
  case "$ARCH" in
    amd64) GODOT_ARCH="linux.x86_64" ;;
    arm64) GODOT_ARCH="linux.arm64" ;;
    *) echo "Unsupported CPU architecture for Godot: $ARCH" >&2; exit 1 ;;
  esac
  ARCHIVE="$TOOLS_DIR/Godot_v${GODOT_VERSION}-stable_${GODOT_ARCH}.zip"
  curl -fL --retry 3 "https://github.com/godotengine/godot/releases/download/${GODOT_VERSION}-stable/Godot_v${GODOT_VERSION}-stable_${GODOT_ARCH}.zip" -o "$ARCHIVE"
  mkdir -p "$TOOLS_DIR/godot"
  unzip -oq "$ARCHIVE" -d "$TOOLS_DIR/godot"
  GODOT_EXE="$(find "$TOOLS_DIR/godot" -maxdepth 2 -type f -name 'Godot*' -perm -u+x | head -n 1)"
  test -n "$GODOT_EXE"
  install -m 0755 "$GODOT_EXE" "$GODOT_BIN"
fi

# Install a single, pinned headless-capable Blender MCP server.
# The separate UI-only Blender add-on is intentionally not registered in Codespaces.
VENV="$ROOT/.venv-blender-mcp"
python3 -m venv "$VENV"
"$VENV/bin/python" -m pip install --upgrade pip
"$VENV/bin/python" -m pip install "blender-mcp-server==0.5.0"
test -x "$VENV/bin/blender-mcp-server"

# Validate both native applications before reporting setup success.
"$GODOT_BIN" --version
blender --background --factory-startup --python-expr 'import bpy; print("BLENDER_HEADLESS_OK", bpy.app.version_string)' --quit
"$VENV/bin/blender-mcp-server" --help >/dev/null

echo "Cairo Shadows cloud tools installed and command checks passed."
