# ELTWINS — Cloud 3D Asset Pipeline (Godot 4.4.1)
Status: environment prototype created in Magnific Environment. This is NOT a native Blender project or an exported GLB yet.

## Goal
Create production-ready, original 3D assets for CAIRO SHADOWS and integrate them into Godot as playable content. The cloud Environment prototype is for visual development and blocking only. Final game assets must be exported as GLB/glTF (or Blender .blend + GLB exports), imported into Godot, assigned real collision/navigation/animation and validated on Android.

## Current cloud prototype
- Magnific Environment project: Cairo Shadows — ELTWINS 3D Asset Lab
- URL: https://www.magnific.com/app/tools/environment/1lCvuJer4r?utm_source=mcp&utm_medium=ai_connector
- Contains a 38-object street blockout: road, pavement/kerbs, Cairo facade blocks with windows, shopfronts, streetlights, parked sedan, a placeholder hero silhouette, cover crate, and Last Night Cafe landmark.
- The generated scene is a visual reference/blockout, not imported into the game and not confirmed exportable as GLB.
- Warnings: primitive overlaps at pavement/building/road intersections and several surface names fell back to available defaults. Review and correct before using as visual reference.

## Requirements for final playable art
### Hero models (Youssef and Togeet)
- Realistic humanoid topology; one skinned mesh or clean modular skinned meshes.
- Full humanoid armature, deform weights, facial/hair/outfit details; stable identity references.
- Export GLB with skeleton, PBR materials, and animation clips.
- Required animation states: idle, walk, jog, sprint, turn-in-place, start/stop, strafe, jump, land, crouch, dodge, slide, aim, fire, reload, melee combos, hit reactions, parry and finishers.
- Godot AnimationTree state machine; blend walk/run by input speed and movement direction. Do not use procedural pivot-only clips as the final character animation solution.

### Cairo environment
- Modular street kits: facades, balconies, shops, shutters, Arabic signage as separate editable text/texture assets, street furniture, vehicles, road props.
- PBR base color/normal/roughness/metallic maps where available.
- LODs, occlusion-friendly modular construction, mobile texture budgets, collision meshes.
- Set dressing must preserve clear walkable paths and cover positions.

### Godot integration
- Keep playable movement/combat in Godot, never bake gameplay into video.
- Third-person camera and dual-touch mobile layout inspired by PUBG Mobile.
- Android landscape orientation and immersive full-screen verified on-device.
- Cinematic opening: ELTWINS logo animation, authored in-engine camera shots where possible, optional Muse clips for non-interactive montage, Arabic/English title, SKIP button, then hand off to live game.
- If video is used, treat it only as an intro/montage; never pretend it is playable 3D content.
- All video/mesh assets imported into Godot and smoke-tested.
- Use a separate branch and CI before producing a new APK. Do not overwrite the user's last working APK or release branch.

## Production sequence
1. Build/approve one high-quality Youssef character sheet and one Togeet sheet.
2. Generate or model production humanoid GLB assets and verify armature/clip contents.
3. Build a modular Cairo street environment with at least one polished playable block.
4. Integrate assets in Godot and create AnimationTree locomotion blend.
5. Implement landscape, opening cinematic and SKIP-to-game flow.
6. Run Godot headless checks, CI, Android build, then on-device tests.

## Important limitations
- Muse Video 2 is a video-generation tool; outputs are video footage and cannot by themselves become a controllable 3D character or playable scene.
- Magnific Environment prototype is not yet proven to export into Blender .blend or game-ready GLB. Obtain an explicit export/file workflow before claiming integration.
- Blender cloud execution still requires a real hosted Blender runtime/Blender MCP service (or another server-side Blender installation). No such direct Blender connection is currently verified.
