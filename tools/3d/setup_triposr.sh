#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
DEST="$ROOT/.tools/TripoSR"
if [[ ! -d "$DEST/.git" ]]; then
  mkdir -p "$(dirname "$DEST")"
  git clone https://github.com/VAST-AI-Research/TripoSR.git "$DEST"
else
  git -C "$DEST" pull --ff-only
fi
python -m pip install --upgrade pip setuptools
echo
echo "TripoSR source is ready at: $DEST"
echo "Install a PyTorch build matching your CUDA/CPU platform from https://pytorch.org/get-started/locally/"
echo "Then run: python -m pip install -r \"$DEST/requirements.txt\""
