#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
MODE="${1:-auto}"
PYTHON="${PYTHON:-python3}"
VENV="$ROOT/.venv-triposr"

if ! command -v "$PYTHON" >/dev/null 2>&1; then
  echo "Python 3 is required (3.8+). Install it first." >&2
  exit 1
fi
"$PYTHON" -c 'import sys; assert sys.version_info >= (3,8), "Python 3.8+ required"'
"$PYTHON" -m venv "$VENV"
# shellcheck disable=SC1091
source "$VENV/bin/activate"
python -m pip install --upgrade pip setuptools wheel

if [[ "$MODE" == "auto" ]]; then
  if command -v nvidia-smi >/dev/null 2>&1; then MODE="cuda"; else MODE="cpu"; fi
fi
case "$MODE" in
  cuda)
    python -m pip install torch torchvision torchaudio --index-url https://download.pytorch.org/whl/cu121
    ;;
  cpu)
    python -m pip install torch torchvision torchaudio --index-url https://download.pytorch.org/whl/cpu
    ;;
  *)
    echo "Usage: $0 [auto|cuda|cpu]" >&2
    exit 2
    ;;
esac

bash "$ROOT/tools/3d/setup_triposr.sh"
python -m pip install -r "$ROOT/.tools/TripoSR/requirements.txt"
python -m pip install Pillow
python - <<'PY'
import torch
print("PyTorch:", torch.__version__)
print("CUDA available:", torch.cuda.is_available())
if torch.cuda.is_available():
    print("GPU:", torch.cuda.get_device_name(0))
else:
    print("CPU mode selected; reconstruction may be very slow.")
PY
echo "Environment ready. Activate with: source $VENV/bin/activate"
