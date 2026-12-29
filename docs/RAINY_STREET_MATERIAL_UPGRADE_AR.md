# CAIRO SHADOWS — Rainy Street Material Upgrade

## Implemented in this pass
- Procedural asphalt shader: multi-scale aggregate/grain, dampness mask, roughness variation and subtle normal detail.
- Procedural concrete shader: mottling, fine grain, surface pits and stain variation for existing sidewalks, curbs, facades and cafe surfaces.
- Glass shader for shopfronts and windows: tinted transparency, Fresnel-like edge response and restrained interior glow.
- Nine animated puddle surfaces with ripple rings and stylized cyan/amber neon reflection cues.
- Three localized neon bounce lights.
- Existing camera-area rain emitter increased to 520 CPU particles and repositioned to follow the active camera.

## Important renderer limitation
The current project uses Godot's Compatibility renderer. The puddle shader therefore supplies a stylized reflection approximation; this pass does **not** claim true screen-space reflections or planar reflections. Those require a renderer/feature path that supports them and a visual runtime check. The material shaders are procedural and do not require external texture downloads.

## Integration
The new pass is attached after the existing Cairo, cinematic and Sahara world passes. It only changes visual materials/effects and does not alter character controls, combat, collisions, mission logic or map layout.

## Validation status
Committed source is not the same as a tested render. Godot was not available in this workflow, so import, shader compilation, runtime screenshots, rain appearance and frame-time checks remain unverified. Run the project in Godot 4 and inspect the first rainy street scene before marking this pass Tested.
