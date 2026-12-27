# Charbaby + Open 3D Production Pipeline

This integration is deliberately split into **generation**, **intake**, and **game integration**. A GitHub Actions CPU runner is not treated as a persistent CUDA workstation.

## 1. Charbaby character generation

- Upstream: https://github.com/directed-games/charbaby
- Code license: MIT. The upstream README describes its base mesh as CC0.
- Purpose: turn named multi-view reference photos into a textured, rigged human character, then deliver an engine asset.
- Required source views: `front.png`, `three_quarter_left.png`, `profile_left.png`, `back.png`; optional eye close-ups and expression views improve review.
- Upstream prerequisites currently include Python 3.12+, Blender 5.3 with the MPFB2 extension for its default base mesh, a MediaPipe FaceLandmarker task file, and CUDA for the accelerated face-fit/Marigold stages (CPU fallback is slower). An optional Rust acceleration library can be disabled.
- Important maturity warning: upstream describes the project as work in progress and says the end-to-end output has not yet passed independent human visual review. Its `LICENSES.md` also calls out third-party model/weight provenance that must be checked separately. MIT on the code does **not** automatically license every model, weight, or dependency.
- Do not install its GPU stack or assume the GitHub runner can generate characters. Run upstream `charbaby doctor` and inspect `README.md`, `AGENTS.md`, `LICENSE`, `LICENSES.md`, and `docs/ROADMAP.md` in a suitable GPU/Blender 5.3 environment first.

## 2. Bridge into this Godot project

The repository now has `tools/asset_pipeline/prepare_charbaby_delivery.py`.

After an external Charbaby build and human review of its output, stage the delivered GLB:

```bash
python3 tools/asset_pipeline/prepare_charbaby_delivery.py \
  --glb /path/to/charbaby/delivered-character.glb \
  --name hero_variant_01 \
  --license "MIT code; CC0 base mesh; all specific model weights/dependencies reviewed"
```

The bridge:
1. validates the GLB 2.0 header, embedded scene, meshes, and self-contained buffers/textures using the existing standard-library validator;
2. copies the file to `assets/incoming/charbaby/` without overwriting an existing file;
3. writes the required `.glb.asset.json` provenance sidecar;
4. leaves the asset in incoming review, not in a live gameplay scene.

Push to `feature/cloud-3d-asset-pipeline` to run the existing `.github/workflows/ai-asset-intake.yml`, which checks provenance, glTF validity, Blender import, and produces inspection artifacts. CI passing is not a visual quality or Android performance sign-off.

## 3. Complementary open-source projects to evaluate

These are separate tools, not blindly bundled dependencies. Each must pass a version, license, and export test before adoption.

| Area | Project | Intended use | Integration decision |
|---|---|---|---|
| Character generation | [Charbaby](https://github.com/directed-games/charbaby) | Multi-view photos to realistic rigged character | Optional external generation lane; not runnable on current CI by default |
| Single-image 3D | [TripoSR](https://github.com/VAST-AI-Research/TripoSR) | Fast image-to-mesh prototype | Evaluate license of code, weights, and output before use; topology/rigging still needed |
| 3D generation | [Microsoft TRELLIS.2](https://github.com/microsoft/TRELLIS.2) | Image-to-3D assets | Separate GPU lane; check full dependency and asset terms |
| Character canonicalization | [CharacterGen](https://github.com/zju3dv/CharacterGen) | Turn posed character images into canonical character geometry | Research candidate; validate weights and rig/export path |
| Auto-rigging | [UniRig](https://github.com/VAST-AI-Research/UniRig) | Skeleton and skin-weight prediction | Candidate downstream of mesh generation; test retarget quality |
| World generation | [Godot Adventure Game](https://github.com/ProWille/Godot-Adventure-Game) | Chunked terrain and biome streaming concepts | Reference implementation uses C#; port concepts, don't copy as-is into GDScript |
| Terrain | [Procedural Terrain Generator for Godot](https://github.com/EmberNoGlow/Procedural-Terrain-Generator-for-Godot) | Heightmap terrain generation | Reported tested with Godot 4.4; prototype on isolated scene |
| City/world | [OpenCity](https://github.com/webgl-games/opencity) | Open city, roads, vehicles and pedestrians | Built for Godot 4.7; reference only until engine upgrade is separately approved |
| Procedural game assets | [Godot Survival Prototype](https://github.com/AidanxCannon/godot-survival-prototype) | Blender-driven GLB assets and gameplay zones | Inspect individual scripts/assets and licenses before reuse |

## 4. Planned production architecture

- **Characters:** Charbaby (multi-view identity) -> GLB intake -> rig/clip audit -> Godot humanoid retarget -> LODs -> Android profile.
- **Character motion:** evaluate UniRig only if Charbaby's delivered skeleton needs repair; keep one authoritative skeleton/animation state machine.
- **World:** prototype terrain chunks and biome masks in a separate Godot 4.4.1 scene; then connect approved pieces to Cairo district streaming.
- **Environment art:** continue Poly Haven CC0 GLB + ambientCG CC0 PBR materials; preserve source and license in provenance manifests.
- **Visual quality:** tune lighting, shadows, reflection probes, fog, color grading, materials and LODs against Android GPU/memory budgets. Avoid desktop-only effects as defaults.
- **Gameplay:** preserve current mobile joystick, touch camera, aim and fire controls. Do not import a second controller or camera system over them.

## 5. Acceptance gates

1. Confirm source and weight licenses individually.
2. Run upstream unit checks and `charbaby doctor`; produce a sample character outside the game.
3. Inspect front/profile/back renders, facial details, hair, hands, clothing, skeleton, skin weights and animation.
4. Validate delivered GLB and import in Godot 4.4.1.
5. Test retargeted idle/walk/run/aim/fire/death clips and root motion.
6. Measure draw calls, triangles, texture memory, load time and frame rate on Android.
7. Only after these pass, move the approved character from incoming review into the generated runtime asset folder and wire it into a scene.

## 6. Branch and safety

All work remains on `feature/cloud-3d-asset-pipeline`. Nothing in this integration changes `main`, replaces the current player, or claims that Charbaby has been installed or run. Generated character photos should be supplied only with permission from the people depicted.
