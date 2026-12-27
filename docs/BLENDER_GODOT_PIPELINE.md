# Blender -> Godot asset pipeline

The Poly Haven workflow downloads CC0 Blender source assets, exports each
`.blend` to a self-contained GLB with Blender's glTF exporter, validates the
GLB with glTF Transform, and packages both source/provenance and exports.

## Runtime destination

Generated models are staged at:

`assets/generated/polyhaven/`

Godot 4 imports GLB files placed under the project directory as 3D scenes.
After downloading the Actions artifact, extract the contents so the GLB files
land in `assets/generated/polyhaven/`, then reopen/rescan the project in Godot.
The GLB scene can then be instantiated from a gameplay scene or loaded by path.

## Blender dependencies

Ubuntu's Blender package uses its own Python runtime. The workflow installs
`python3-numpy` and explicitly adds `/usr/lib/python3/dist-packages` to
`PYTHONPATH` for Blender, because the glTF exporter imports NumPy from that
system package. A preflight step imports NumPy inside Blender and checks that
the glTF export operator is registered before downloading assets.

## Current guarantees and limitations

- Blender conversion and download are separate pipeline stages.
- GLB validation runs before artifact upload.
- Workflow artifacts are downloadable build outputs; this pipeline does not
  silently commit large generated binary models to the Git repository.
- The models are imported by Godot as scenes, but gameplay placement, collision
  setup, LODs, lighting and performance tuning still need game-side work.
