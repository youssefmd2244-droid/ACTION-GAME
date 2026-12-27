# Cinematic Realism Upgrade — Unreal Engine 5.9 + Godot Android

## Goal

Raise the visual and action direction toward the cinematic realism of Max Payne 3 and John Wick: believable characters, grounded movement, readable gun handling, impactful hits, deliberate camera language, practical lighting, detailed urban environments, and tightly staged combat.

This is a production/tooling plan, not a claim that the game already matches those titles. Visual quality comes from authored assets, animation, lighting, sound, level design and iteration—not from installing an engine alone.

## Engine decision

### Unreal Engine 5.9 — high-fidelity / cinematic candidate

Official engine documentation:
- https://www.unrealengine.com/
- https://dev.epicgames.com/documentation/en-us/unreal-engine/unreal-engine-5-9-release-notes

Relevant built-in systems:
- **Nanite:** virtualized geometry for high-detail static environment meshes and fine-grained streaming. Check the current platform/support matrix per asset and target; do not assume every Nanite feature is available on Android. https://dev.epicgames.com/documentation/unreal-engine/nanite-virtualized-geometry-in-unreal-engine
- **Lumen:** dynamic global illumination and reflections for high-end targets. Lumen on Android is experimental and restricted to high-end Vulkan SM5 desktop-renderer device profiles; the Unreal Mobile Renderer does not support Lumen. It is not a default mobile setting. https://dev.epicgames.com/documentation/en-us/unreal-engine/using-lumen-global-illumination-on-mobile-in-unreal-engine
- **Virtual Shadow Maps:** high-resolution dynamic shadows designed to work with Nanite and Lumen; profile their cost. https://dev.epicgames.com/documentation/unreal-engine/virtual-shadow-maps-in-unreal-engine
- **MetaHuman Animator:** facial/body performance animation from video, audio and supported capture devices. Confirm current licensing and target platform before adopting MetaHuman assets. https://dev.epicgames.com/documentation/metahuman/metahuman-animator-in-unreal-engine
- **Control Rig + Sequencer:** authored character animation and real-time cinematic camera/scene sequencing. https://dev.epicgames.com/documentation/unreal-engine/control-rig-in-unreal-engine
- **Chaos:** physics, ragdolls, vehicles, cloth/hair and controlled destruction. Use selective gameplay destruction rather than simulating every object. https://dev.epicgames.com/documentation/unreal-engine/physics-in-unreal-engine
- **Motion Matching / Unreal Animation Framework:** evaluate for responsive locomotion and combat transitions; UE 5.9 release notes identify the new framework as Experimental, so do not make it a production dependency without a prototype. https://dev.epicgames.com/documentation/en-us/unreal-engine/unreal-engine-5-9-release-notes

### Godot 4.4.1 — current Android game branch

Keep the existing working Godot game and Android APK lane intact while evaluating Unreal separately. Godot's Mobile renderer is specifically intended for mobile GPUs; Forward+ is the high-end desktop renderer and is not the default recommendation for mobile. https://docs.godotengine.org/en/4.4/tutorials/rendering/renderers.html

Godot remains the current playable/mobile implementation until an Unreal prototype demonstrates:
1. Android export on the intended device class;
2. stable touch controls, camera, aim and fire;
3. acceptable sustained frame rate, thermal behavior, memory and load time;
4. equivalent gameplay systems and content;
5. an automated or reproducible build path.

Do not replace the current project, change the Godot version, or change `main` as part of this evaluation.

## Recommended tool stack

| Production area | Candidate | Role / constraint |
|---|---|---|
| Cinematic game engine | Unreal Engine 5.9 | Separate high-fidelity prototype; large editor/SDK and build requirements mean GitHub CPU runners are not assumed to build it |
| Character creation | Charbaby | Multi-view photo-to-character research lane; upstream is WIP, needs Blender 5.3/Python 3.12 and model dependencies; generated outputs require visual and license review |
| Digital humans / face | MetaHuman + MetaHuman Animator | Unreal-native high-fidelity character and performance pipeline; not a drop-in Godot runtime addon |
| Facial/body capture | PoseCap | Open-source webcam/video markerless motion capture for Blender; SMPL-X model setup and its license terms must be checked |
| Rigging / animation authoring | Blender + Rigify; Unreal Control Rig | Author and clean skeletons/animations; maintain one canonical skeleton per character family |
| Environment geometry | Blender, Poly Haven, ambientCG | Build/clean detailed modular streets and PBR materials; keep texture budgets and source manifests |
| Photogrammetry / scan cleanup | RealityCapture or Meshroom (evaluate) | Reconstruct real surfaces where source photos are available; inspect current license, hardware needs and output cleanup |
| Procedural world | Houdini Indie/Apprentice evaluation or Blender Geometry Nodes | Create modular city blocks, debris, road variation and props; Houdini licensing/usage restrictions must be checked |
| Motion / retargeting | UniRig and existing animation libraries | Test only after skeleton mapping and clip quality; do not stack competing animation controllers |
| Cinematic editing | Unreal Sequencer / Blender | Compose slow-motion beats, camera cuts, muzzle flashes, impact timing and environmental sound |

## Action direction: what to build, not just what to install

1. **Character locomotion:** grounded walk/run, acceleration/deceleration, turn-in-place, start/stop, crouch, cover lean and weapon-ready locomotion.
2. **Gun handling:** weapon-specific idle/aim/fire/reload/recoil, two-hand IK, muzzle alignment, shell ejection, hit reactions and reload interruption.
3. **Combat choreography:** authored encounter spaces, enemy flanking/cover, readable telegraphs, coordinated but fair reactions, close-quarters transitions and carefully timed takedowns. Keep violence fictional and gameplay-focused.
4. **Cinematic camera:** shoulder camera, controlled FOV, camera lag, recoil impulse, selective hit-stop, slow-motion ability with clear player control, motion blur only when readable, and authored cutscenes.
5. **Physical response:** layered hit reactions, ragdoll handoff, object impulses, breakable selected props and sound/visual feedback.
6. **Realistic city:** modular Cairo street kits, high-quality PBR surfaces, decals, cables, signage, grime, wet surfaces, practical lights, fog and carefully placed set dressing.
7. **Audio:** weapon layers, cloth/footsteps, room tone, reverb zones, distant traffic, impact sweeteners and occlusion.

## Android quality tiers

- **Tier A (high-end Android):** dynamic shadows on selected lights, high-quality normal/roughness maps, limited transparent effects, selective reflections, dense near-camera detail and carefully profiled particles.
- **Tier B (mid-range):** baked/partly baked lighting, reduced shadow distance, fewer dynamic lights, lower texture sizes, mesh LODs and simpler particles.
- **Tier C (entry-level):** Compatibility renderer where necessary, baked lighting, low-cost materials, aggressive LOD/culling and reduced crowd/physics counts.

Never enable desktop Lumen, unrestricted ray tracing, Nanite or full-scene destruction as a blanket mobile preset. Profile on physical devices; the CI headless test is not a GPU performance test.

## Proposed staged evaluation

### Stage 1 — no disruption
- Keep Godot 4.4.1 and the current Android APK workflow.
- Use Unreal 5.9 documentation and create an isolated prototype plan.
- Compare one short Cairo alley, one hero character and one 20–30 second combat vignette.
- Use the same source assets where formats and licenses permit.

### Stage 2 — visual benchmark
Compare screenshots/video and measured frame times for:
- face/skin/hair;
- cloth and weapon materials;
- dynamic shadows and night lighting;
- character animation and foot contact;
- glass, wet asphalt and reflections;
- debris, hit response and ragdoll;
- Android memory, thermals and sustained FPS.

### Stage 3 — decision gate
Only propose an engine migration if the Unreal prototype can be built and tested on the target Android hardware, and its visual gain justifies the engineering cost. Otherwise, keep Godot for the game and use Blender/Unreal only for approved source assets or cinematic renders.

## Hardware and access reality

Unreal Editor is a substantial desktop application and needs a compatible workstation/GPU for practical authoring. A GitHub Actions Ubuntu CPU runner is not a substitute for a persistent Unreal workstation or a CUDA machine. Because the project is currently operated through GitHub/mobile, do not claim Unreal is installed, connected, or building until a real environment and a successful Android package test exist.

## Licensing

Unreal Engine is free to use under Epic's terms, with royalties generally applying to qualifying game-product gross revenue above the stated US$1 million threshold; read the current agreement before release: https://www.unrealengine.com/license. MetaHuman, capture models, marketplace assets, scans, fonts, music and AI model weights each have separate terms. Preserve license/provenance for every shipped asset.

## Repository handoff integration

The repository now contains:
- `config/cinematic_toolchain.json`: machine-readable registry for Unreal, MetaHuman, PoseCap, Blender, Charbaby, Poly Haven, ambientCG, Houdini, Meshroom and UniRig, including their current integration status.
- `tools/asset_pipeline/validate_cinematic_toolchain.py`: CI gate that checks the registry and prevents an unreviewed change to the current Android runtime.
- `tools/asset_pipeline/prepare_cinematic_delivery.py`: common intake bridge for reviewed GLB exports from Unreal, MetaHuman, PoseCap/Blender and other listed authoring tools.
- `assets/incoming/cinematic/`: staging location for delivered cinematic assets.
- `.github/workflows/ai-asset-intake.yml`: validates provenance, compiles the pipeline scripts, validates incoming GLBs and tests Blender import.

Example external handoff command (run only after exporting a reviewed, self-contained GLB):
```bash
python3 tools/asset_pipeline/prepare_cinematic_delivery.py \\
  --glb /path/to/reviewed-export.glb \\
  --name hero_cinematic_v01 \\
  --tool metahuman \\
  --source "Unreal project / MetaHuman export" \\
  --license "List the confirmed licenses for the character, textures and dependencies"
```

The bridge only stages and validates files. It does not remotely install Unreal, log into MetaHuman, run PoseCap, download gated model weights, or generate a character. Those tools require their own workstation, account, model setup or GPU environment. Their output is connected to the game through the common GLB intake route, then still requires visual, rig/animation, Godot import and physical Android review.

This is an integration layer, not a completed engine migration or proof that every external application is installed. All changes remain on `feature/cloud-3d-asset-pipeline`; `main` is untouched.
