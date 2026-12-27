#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
sudo apt-get update
sudo apt-get install -y git curl unzip python3-venv python3-pip blender
GODOT_VERSION="4.4.1"
TOOLS_DIR="$HOME/.local/share/eltwins-tools"
mkdir -p "$TOOLS_DIR" "$HOME/.local/bin"
if ! command -v godot >/dev/null 2>&1 || ! godot --version 2>/dev/null | grep -q "^4\\.4\\.1"; then
  ARCHIVE="$TOOLS_DIR/Godot_v${GODOT_VERSION}-stable_linux.x86_64.zip"
  curl -fL --retry 3 "https://github.com/godotengine/godot/releases/download/${GODOT_VERSION}-stable/Godot_v${GODOT_VERSION}-stable_linux.x86_64.zip" -o "$ARCHIVE"
  unzip -oq "$ARCHIVE" -d "$TOOLS_DIR"
  chmod +x "$TOOLS_DIR/Godot_v${GODOT_VERSION}-stable_linux.x86_64"
  ln -sfn "$TOOLS_DIR/Godot_v${GODOT_VERSION}-stable_linux.x86_64" "$HOME/.local/bin/godot"
fi
python3 -m venv "$ROOT/.venv-blender-mcp"
"$ROOT/.venv-blender-mcp/bin/python" -m pip install --upgrade pip
"$ROOT/.venv-blender-mcp/bin/pip" install "git+https://github.com/djeada/blender-mcp-server.git@v0.5.0"
# Add the upstream Blender MCP server as a second, independent option.
# The existing headless Blender MCP server and its policy are retained.
if ! command -v uvx >/dev/null 2>&1; then
  curl -LsSf https://astral.sh/uv/install.sh | sh
fi
export PATH="$HOME/.local/bin:$HOME/.cargo/bin:$PATH"
uvx mcp-for-blender install-addon || echo "Blender add-on install deferred; check Blender addon paths after setup."

echo "ELTWINS cloud bootstrap complete."
echo "Godot: $(godot --version)"
echo "Blender: $(blender --version | head -n 1)"
echo "MCP launch definitions are in .vscode/mcp.json; start both from the VS Code MCP panel."
