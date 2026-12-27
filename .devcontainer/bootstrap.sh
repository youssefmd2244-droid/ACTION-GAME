#!/usr/bin/env bash
set -euo pipefail
sudo apt-get update
sudo apt-get install -y git curl unzip python3-venv python3-pip blender
python3 -m venv .venv
. .venv/bin/activate
python -m pip install --upgrade pip
echo "ELTWINS cloud environment bootstrap complete."
echo "Godot 4.4.1 and MCP servers are intentionally not auto-installed until their upstream install commands and protocol compatibility are verified."
