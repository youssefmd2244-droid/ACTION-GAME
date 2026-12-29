# CAIRO SHADOWS — High-End Visual Pass (Godot 4)

## What was changed on this branch
- Added `scripts/high_end_visual_quality.gd`.
- Attached it to the existing startup sequence in `scripts/main.gd`, after the Cairo/cinematic/Sahara passes.
- Switched this branch's renderer from Compatibility to Forward+ in `project.godot` so high-end environment features can be requested.
- Original `main` branch and gameplay scripts were not changed.

## Live visual ladder
Press number keys **0–9** while the game is running:
- 0: baseline of this branch's current scene.
- 1–2: same scene baseline, reserved for staged geometry/material upgrades.
- 3: directional shadow range, environment fog and SDFGI.
- 4: SSAO + SSIL contact and indirect-light depth.
- 5: SSR plus wet asphalt shader response.
- 6: HDR glow/bloom.
- 7: volumetric fog.
- 8: GPU rain.
- 9: final contrast/saturation grade.

The visual ladder resets its environment values on each selection, so switching down does not leave later effects enabled. Gameplay, controls, player positions, and TPS camera code are not edited by the visual controller.

## Important honesty / validation status
- Code has been committed to GitHub, but it has **not yet been run in Godot** in this session. No screenshot or successful render is claimed.
- Forward+ requires a compatible Vulkan-capable graphics device/driver. This is a quality-first branch setting; it may not run on every Android device.
- Godot's Forward+ renderer provides the actual supported environment effects. Some features can be limited by the device/driver.
- The rain and asphalt shader are first-pass implementations, not final photogrammetry/PBR texture assets.
- LEVEL 1–2 are currently reserved: dense Cairo facade geometry and full PBR texture sets still need production.
- LEVEL 5 screen-space reflections only show objects represented in the renderer's screen/depth buffers; this is not a full planar reflection solution.
- The attached reference images are visual targets, not screenshots from this project.

## Next required work
1. Run the project with Godot 4.4.1+ and fix any parse/runtime errors.
2. Capture the exact same TPS camera frame at LEVEL 0 and LEVEL 9.
3. Replace the current flat road with a real high-resolution asphalt material set (albedo, normal, roughness, height/AO as appropriate).
4. Expand the Cairo street with detailed modular facade meshes, balconies, cables, AC units, shop interiors and physically scaled props.
5. Improve wet-surface reflections, puddles, rain impact ripples and volumetric light based on screenshot comparisons.
6. Only after visual approval, profile performance; do not reduce visual quality pre-emptively.
