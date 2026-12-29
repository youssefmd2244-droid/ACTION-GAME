# Free local image-to-3D pipeline for the two heroes

This project now has a local generation workflow wired to **TripoSR**, the official open-source single-image reconstruction project. Its code and released pretrained model are MIT-licensed. It runs locally; there is no paid API, subscription, hosted service, or per-generation credit. You provide the compute (a CUDA GPU is strongly recommended). TripoSR's upstream README reports roughly 6 GB VRAM for one image by default; CPU fallback is available but can be very slow.

Upstream: https://github.com/VAST-AI-Research/TripoSR

## Generate Youssef and Togeet

1. Use the two separate reference images you supplied: `youssef_reference.png` and `togeet_reference.png` (or pass their actual local paths). The pipeline accepts them separately; no combined collage or fixed image dimensions are required.
2. Install Git and Python 3.8+.
3. Create an isolated environment and install PyTorch plus TripoSR dependencies:
   - Linux/macOS with NVIDIA GPU: `bash tools/3d/setup_environment.sh cuda`
   - Linux/macOS CPU-only: `bash tools/3d/setup_environment.sh cpu`
   - Linux/macOS automatic detection: `bash tools/3d/setup_environment.sh auto`
   - Windows PowerShell: `powershell -ExecutionPolicy Bypass -File tools/3d/setup_environment.ps1 -Mode cuda` (or `cpu` / `auto`). Git and a working C++ build toolchain may be needed for dependencies such as torchmcubes.
   These scripts create `.venv-triposr`, install a CUDA 12.1 or CPU PyTorch wheel, clone the official TripoSR source into `.tools/TripoSR`, and install its requirements. For GPUs requiring a different CUDA wheel, install the matching PyTorch build from https://pytorch.org/get-started/locally/ before installing the TripoSR requirements manually.
4. Run from the repository root:
   ```bash
   source .venv-triposr/bin/activate  # Windows: .venv-triposr\\Scripts\\Activate.ps1\npython tools/3d/prepare_hero_models.py /path/to/youssef_reference.png /path/to/togeet_reference.png --device cuda:0
   ```
   For CPU-only machines use `--device cpu`. The GitHub workflow checks Python syntax, CLI startup and crop bounds only; it does not run GPU inference because standard hosted runners do not provide a guaranteed CUDA GPU.

The script feeds the separate **Youssef** and **Togeet** reference images directly to TripoSR, one at a time. It requests textured GLB output and writes:
- `assets/characters/generated/youssef/youssef.glb`
- `assets/characters/generated/togeet/togeet.glb`

Godot imports GLB as scenes. Open each imported scene to inspect scale, materials, face/hair reconstruction and mesh quality before gameplay use.

## Important quality and gameplay notes

Single-image reconstruction cannot recover hidden sides or exact anatomy. The result is an inferred 3D mesh, not a production-ready animated human. In particular, the supplied image has multiple poses of each character and a detailed Cairo background; the crop step isolates one full-body view per hero, while TripoSR's background-removal stage attempts to discard the rest. Inspect the generated GLBs and re-run with adjusted crop bounds if background fragments remain.

These meshes are the visual starting point only. Before using them as player characters, the project still needs humanoid skeleton/skin weights, retargeted idle/walk/run/aim/shoot animations, collision capsules, LODs and mobile texture/triangle budgets. Do not replace the current procedural gameplay characters until those checks pass.

## Licensing

TripoSR's upstream repository states that its source code and pretrained model are released under MIT. Keep the upstream license and notices with any redistributed copy. This pipeline does not bundle model weights in the game repository; setup downloads them at first inference. The game project and the supplied character references remain separate from TripoSR's license.
