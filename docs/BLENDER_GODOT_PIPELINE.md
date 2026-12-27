# Blender -> Godot asset pipeline

The Poly Haven workflow downloads CC0 Blender source assets and their linked
dependencies, preserving the relative directory structure expected by Blender.
It opens each source file in background Blender, packs linked resources, exports
a self-contained GLB, validates the result with glTF Transform, and stores the
generated scenes under the game project.

## Runtime destination

Generated models are staged at:

`assets/generated/polyhaven/`

The development branch currently includes these six converted CC0 scenes:
`ArmChair_01.glb`, `BarberShopChair_01.glb`, `Barrel_01.glb`,
`Barrel_02.glb`, `boombox.glb`, and `boulder_01.glb`.

Godot 4 imports GLB files placed under the project directory as 3D scenes.
The pipeline commits generated GLBs to
`feature/cloud-3d-asset-pipeline`; after Godot imports them, gameplay scripts
can instantiate them by resource path.

## Blender dependencies and checks

Ubuntu's Blender package uses its own Python runtime. The workflow installs
`python3-numpy` and explicitly adds `/usr/lib/python3/dist-packages` to
`PYTHONPATH`, then preflights NumPy and Blender's glTF 2.0 exporter.

The downloader preserves each dependency's relative path beside its .blend
file. The exporter packs Blender resources before GLB export so linked image
textures are embedded rather than depending on files outside the game project.
The workflow checks that each GLB exists and is non-empty, then runs
`gltf-transform validate` and saves an inspection report.

## Current guarantees and limitations

- Blender conversion and source downloading are separate pipeline stages.
- Source downloads are checked against provider MD5 hashes when supplied.
- GLB validation runs before generated assets are committed or uploaded.
- Generated assets are imported by Godot as scenes; gameplay placement,
  collision setup, LODs, lighting and mobile performance tuning still need
  game-side testing.
- CI validates the conversion pipeline, but does not replace testing in the
  Blender desktop UI or on a physical Android device.
