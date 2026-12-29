# CAIRO SHADOWS — Free 3D Asset & Visual Effects Pipeline

This branch is the active Unreal Engine 5 development line. Keep the legacy Godot project and `main` untouched.

## Free image-to-3D tools

| Tool | Best use | Output / notes |
|---|---|---|
| [Hunyuan3D 2.1](https://github.com/Tencent-Hunyuan/Hunyuan3D-2.1) | Higher-fidelity objects and PBR material generation from images | Check model-weight terms and hardware requirements before running |
| [Stable Fast 3D](https://github.com/Stability-AI/stable-fast-3d) | Fast single-image mesh reconstruction with UVs and texture | GLB output; model access is gated and inference needs substantial GPU memory |
| [TripoSR](https://github.com/VAST-AI-Research/TripoSR) | Quick single-image blockout / prop reconstruction | MIT code/model release; GLB output; still needs cleanup for production |

### Image-to-game-asset workflow
1. Use clean object photos with a plain background and a clear silhouette.
2. Generate a GLB with one of the tools above. Treat single-image output as a starting point, not a finished game-ready mesh.
3. Open the GLB in Blender. Fix scale/origin, remove hidden/internal geometry, inspect normals, make UVs, bake or rebuild PBR textures, and create a simplified collision mesh.
4. For hero assets, use multi-view references or manual retopology. A single image cannot reliably infer the unseen back side or exact dimensions.
5. Export GLB/FBX and import to Unreal. Use Nanite selectively for suitable static meshes; keep collision, LOD and material complexity deliberate.
6. Keep generated models, original references, source project, license notes and final exports in separate folders.

## Free environment assets and materials

- [Poly Haven](https://polyhaven.com): CC0 models, PBR textures and HDRIs. Free for commercial use; attribution is not required. [License](https://polyhaven.com/en/license).
- [ambientCG](https://ambientcg.com): CC0 PBR materials, HDRIs and models, including concrete, asphalt, paving, metal and dirt. [License](https://docs.ambientcg.com/license/).
- [Blender](https://www.blender.org/): free/open-source modeling, sculpting, UV and Cycles workflow.

Always keep a per-asset source/license note. Do not assume that every asset found on GitHub, Sketchfab, itch.io or other marketplaces is CC0; inspect the exact asset license before shipping.

## Blender starter kit in this repository

Run `Content/Python/blender/create_cairo_port_art_kit.py` in Blender 4.x. It creates:
- Road and sidewalk modules with lane paint and curbs
- Aged Cairo facade/window modules
- Concrete blast barrier and sandbag stack
- Streetlight, traffic sign and utility cabinet
- A low-poly rubble cluster
- Editable `.blend` source and a modular `.glb` export

This is a procedural art blockout kit, not scanned final art. Replace or layer it with higher-detail CC0 materials/models and project-specific Cairo references.

## Unreal Engine 5 visual target

- Lumen GI/reflections and Virtual Shadow Maps for cinematic lighting tests.
- Nanite for appropriate detailed static architecture/props; do not assume it suits every mesh.
- PBR material layering: aged plaster, exposed aggregate concrete, dusty asphalt, oxidized metal, faded paint and glass.
- Art direction: dense Cairo port streets, weathering, cable clutter, Arabic signage designed in-project, layered rooftops, atmospheric haze and carefully composed warm/cool lighting.
- Niagara effects to author in UE5: muzzle flash, impact sparks, concrete dust, shell casings, smoke plumes, drifting dust, rain/wet-road spray and small debris bursts. Blender meshes can supply debris and mesh particles; Niagara owns runtime simulation.

## Current implementation note

The C++ runtime HUD added in this branch is code-only UMG. It displays the active hero, health, magazine/reserve ammo and combat objective. It has not been compiled or visually tested in Unreal Editor in this environment. The Blender asset workflow has successfully generated editable BLEND files and GLB exports in GitHub Actions. A separate Unreal Editor import helper is available at `Content/Python/import_cairo_blender_assets.py`. The GLBs have not yet been imported into Unreal, and the combat map script still requires Unreal Editor execution. Do not treat the project as compiled or playable until an Unreal build and PIE test succeed.
