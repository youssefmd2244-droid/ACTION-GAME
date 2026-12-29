# Hero Duo Blender Blockout — CAIRO SHADOWS

## Contents
- `create_hero_duo_blockout.py`: generates two editable, separate-part humanoid greybox placeholders:
  - Yusuf: uncovered head, black curly-hair silhouette, burgundy outfit.
  - Togeet: white mask marker, dark hood/tactical outfit.
- The scene includes preview lighting, camera, labels, and simple materials.

## Run
1. Open Blender on a computer that supports Blender.
2. Switch to the **Scripting** workspace.
3. Open `create_hero_duo_blockout.py`.
4. Press **Run Script**.
5. Inspect the generated scene and save it as `CHR_HeroDuo_Blockout_v001.blend`.

## Important production limits
- This is geometry blockout only. It is not a likeness-accurate model, finished clothing, facial sculpt, knitted mask, UV set, texture set, skeleton, skin weights, or animation.
- Yusuf's face is intentionally blank; the hair silhouette and burgundy outfit only communicate the approved character identity.
- Togeet's white mask is a simple placeholder and must be replaced with the approved mask reference design. The dark eye slit is not final mask geometry.
- Do not treat these parts as a production-ready rig. Next stage: approve front/side/back visual references, build clean topology, UV unwrap, create a shared humanoid armature, weight-paint, then test walk/run/combat animations.
- This script does not alter the Godot game files or the original `main` branch.
