# TripoSR image-to-3D bridge

TripoSR is an external research project; it is not bundled and is not silently run by Godot. Install it in its own Python environment (GPU/CUDA recommended):

```bash
git clone https://github.com/VAST-AI-Research/TripoSR.git tools/TripoSR
python -m venv .venv
# Activate .venv, then install the dependencies from TripoSR/requirements.txt
pip install -r tools/TripoSR/requirements.txt
python tools/triposr_bridge.py assets/references/main_character_burgundy.png
```

The generated mesh appears under `generated/`. TripoSR produces a single-view approximate asset, not a production-ready rigged character.
