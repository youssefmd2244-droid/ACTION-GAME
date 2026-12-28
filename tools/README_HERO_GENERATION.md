# Youssef + Togeet: reproducible 3D generation pipeline

The main Godot project already loads these exact files when present:
- `generated/hero_burgundy.glb` — Youssef.
- `generated/hero_masked.glb` — Togeet.

## Free tools
- TripoSR: https://github.com/VAST-AI-Research/TripoSR (draft single-image mesh; MIT code license).
- Blender 4.x: https://www.blender.org/ (cleanup, basic humanoid skeleton, auto-weights, animation clips, GLB export).
- Godot 4: https://godotengine.org/ (runtime import).

## Inputs
Place one isolated character image at each path:
- `assets/references/generation_inputs/youssef.jpg`
- `assets/references/generation_inputs/togeet.jpg`

Do not feed the multi-person poster as one input. Crop one character per image. For best likeness, provide front, left, right and back views with neutral lighting.

## Install and run
Install Python 3.10/3.11, PyTorch suitable for your machine/GPU, Blender 4.x, then:

```bash
git clone https://github.com/VAST-AI-Research/TripoSR.git tools/TripoSR
pip install -r tools/TripoSR/requirements.txt
python tools/generate_heroes.py --hero both
```

Use `--hero youssef` or `--hero togeet` for one character. Use `--skip-rig` to stop after the TripoSR OBJ.

## Output and limits
The script creates OBJ drafts under `generated/triposr/`, then invokes Blender to normalize the mesh, create a basic humanoid skeleton, attempt automatic skin weights, author idle/walk/run/melee/hit-react clips and export the GLBs above. The existing `scripts/hero_models.gd` attempts to load those files and preserves the procedural fallback.

**This is an automated draft pipeline, not a verified photoreal character scan.** Single-view reconstruction guesses the back and hidden anatomy. Automatic weights may deform badly; inspect and fix topology, face, hair/mask, clothing seams, weights and animations in Blender. Verify the imported animations and gameplay in Godot, then test Android performance. The generated GLBs are not produced until TripoSR and Blender are actually run on a machine with the required dependencies.
