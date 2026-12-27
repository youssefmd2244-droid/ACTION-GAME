# Free local image-to-3D pipeline for the two heroes

This project now has a local generation workflow wired to **TripoSR**, the official open-source single-image reconstruction project. Its code and released pretrained model are MIT-licensed. It runs locally; there is no paid API, subscription, hosted service, or per-generation credit. You provide the compute (a CUDA GPU is strongly recommended). TripoSR's upstream README reports roughly 6 GB VRAM for one image by default; CPU fallback is available but can be very slow.

Upstream: https://github.com/VAST-AI-Research/TripoSR

## Generate Youssef and Togeet

1. Put the exact combined reference image in the project (or any local path) as `hero_reference.png`. The script expects the 1536x1024 image supplied for these two heroes.
2. Install Git and Python 3.8+.
3. Run `bash tools/3d/setup_triposr.sh`.
4. Install PyTorch for your hardware from https://pytorch.org/get-started/locally/, then install TripoSR dependencies:
   ```bash
   python -m pip install -r .tools/TripoSR/requirements.txt
   python -m pip install Pillow
   ```
5. Run from the repository root:
   ```bash
   python tools/3d/prepare_hero_models.py /path/to/hero_reference.png --device cuda:0
   ```
   For CPU-only machines use `--device cpu`.

The script crops the first full-body burgundy-suit man as **Youssef** and the first full-body masked black-clad man as **Togeet**, then runs TripoSR separately for each. It requests textured GLB output and writes:
- `assets/characters/generated/youssef/youssef.glb`
- `assets/characters/generated/togeet/togeet.glb`

Godot imports GLB as scenes. Open each imported scene to inspect scale, materials, face/hair reconstruction and mesh quality before gameplay use.

## Important quality and gameplay notes

Single-image reconstruction cannot recover hidden sides or exact anatomy. The result is an inferred 3D mesh, not a production-ready animated human. In particular, the supplied image has multiple poses of each character and a detailed Cairo background; the crop step isolates one full-body view per hero, while TripoSR's background-removal stage attempts to discard the rest. Inspect the generated GLBs and re-run with adjusted crop bounds if background fragments remain.

These meshes are the visual starting point only. Before using them as player characters, the project still needs humanoid skeleton/skin weights, retargeted idle/walk/run/aim/shoot animations, collision capsules, LODs and mobile texture/triangle budgets. Do not replace the current procedural gameplay characters until those checks pass.

## Licensing

TripoSR's upstream repository states that its source code and pretrained model are released under MIT. Keep the upstream license and notices with any redistributed copy. This pipeline does not bundle model weights in the game repository; setup downloads them at first inference. The game project and the supplied character reference remain separate from TripoSR's license.
