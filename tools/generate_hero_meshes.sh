#!/usr/bin/env bash
set -euo pipefail
ROOT="$(pwd)"
TRIPOSR_DIR="\${TRIPOSR_DIR:-$ROOT/tools/TripoSR}"
SOURCE_DIR="$ROOT/assets/models/heroes/source"
OUTPUT_DIR="$ROOT/assets/models/heroes/generated"

if [[ ! -f "$TRIPOSR_DIR/run.py" ]]; then
  echo "TripoSR not found at: $TRIPOSR_DIR" >&2
  echo "Clone it with: git clone https://github.com/VAST-AI-Research/TripoSR.git tools/TripoSR" >&2
  exit 2
fi
for character in youssef togeet; do
  input="$SOURCE_DIR/\${character}_front.png"
  if [[ ! -f "$input" ]]; then
    echo "Missing isolated reference image: $input" >&2
    echo "Crop one character only from the reference sheet; do not use the full collage." >&2
    exit 3
  fi
  mkdir -p "$OUTPUT_DIR/$character"
  (cd "$TRIPOSR_DIR" && python run.py "$input" --output-dir "$OUTPUT_DIR/$character")
done
echo "Draft meshes generated. Clean/remesh, UV unwrap, rig and animate in Blender, then export:"
echo "  assets/models/heroes/youssef.glb"
echo "  assets/models/heroes/togeet.glb"
echo "Do not ship raw TripoSR output directly in the Android game."
