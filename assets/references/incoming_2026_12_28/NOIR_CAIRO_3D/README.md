# NOIR CAIRO — 3D Urban Prototype

A Godot 4 third-person starter built around the uploaded visual references. It includes a procedural nighttime Cairo-inspired street, a controllable player, procedural outfit variants, masked rival NPCs, HUD, and a TripoSR image-to-mesh bridge.

## Run
1. Install Godot 4.2+.
2. Open `project.godot` in Godot.
3. Press F6/F5 (Play Project).

## Controls
- WASD / arrows: move
- Shift: sprint
- Mouse: camera look
- Esc: release mouse; click to capture again

## Visual references
The original archive includes 10 visual reference images. They are preserved as image assets in the supplied archive. The prototype character is currently procedural geometry, not a photogrammetric/AI reconstruction. Use the TripoSR bridge in `tools/README_TRIPOSR.md` to create approximate meshes from individual photos.

## Scope
This is a playable foundation, not a finished AAA game. Production work may include rigged GLB models, PBR textures, mocap animations, facial rigs, sound, mission logic, traffic, pedestrians, and optimized lighting. TripoSR is an optional external dependency.
