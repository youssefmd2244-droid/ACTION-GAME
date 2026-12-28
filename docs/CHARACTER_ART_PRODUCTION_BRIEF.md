# Cairo Shadows — Character Art Production Brief

Status: Phase 1 reference review, 2026-12-28
Branch: art/character-3d-pipeline

## Source reference
The owner supplied a 1536x1024 composite reference image showing:
- An unmasked young Egyptian male character with dark curly hair and black sunglasses in a burgundy suit, white shirt, and burgundy tie. Two poses appear to show the same look.
- The same unmasked character in a light/white suit and pale pink shirt (alternate wardrobe).
- Two masked figures in black tactical/street clothing, pale knitted balaclavas, red armbands/tabs, gloves, and combat boots.

The composite is a visual reference, not a production-ready multi-view character sheet. It does not provide clean front/side/back orthographic views, facial texture maps, or rigging data.

## Existing game mapping
The current project already has procedural character builders in `scripts/hero_models.gd`:
- `build_youssef()`: unmasked curly-haired sunglasses character, burgundy suit.
- `apply_youssef_outfit(root, "white")`: white suit wardrobe variant.
- `build_togeet()`: masked black tactical outfit with pale knit mask and red accents.

Do not replace the current playable models until imported assets pass the validation checklist below. Keep current procedural models as fallback.

## Phase 1 — production target
1. Create separate clean front, side, and back reference sheets for Youssef and Togeet from the owner's supplied design. Do not invent new facial identity details.
2. Generate a high-detail source mesh for each character, then retopologize and bake normal/AO/base-color maps.
3. Produce Android-ready GLB assets with a single humanoid skeleton and consistent bone naming.
4. Keep Youssef's burgundy and white suits as material/wardrobe variants on one base mesh.
5. Keep Togeet's balaclava, black tactical clothing, red armband, cargo details, and boots as recognizable signature elements.
6. Add at least idle, walk, run, jump, melee, hit-react, and reload animations. Retarget to the existing gameplay animation interface.
7. Add LODs and mobile texture budgets; retain GL Compatibility renderer compatibility.

## Android acceptance gates
- Target one skinned character mesh per hero; avoid dense multi-part procedural geometry in the shipped asset.
- Use 1K or 2K textures only where justified; prefer compressed mobile-friendly textures.
- Verify materials under the project's GL Compatibility renderer.
- Verify skeleton paths and animation names before enabling imported models.
- Compare frame time, draw calls, and memory on a real Android device.
- Preserve gameplay hitboxes, CharacterBody3D roots, movement, camera, weapon attachment, and hero switching.
- Keep the procedural builders available as a fallback until a device playtest passes.

## Important limitation
A single composite 2D image cannot guarantee a faithful 3D reconstruction of unseen sides or exact facial geometry. Any AI-generated mesh must be reviewed and corrected in Blender before it is treated as final. No paid service or subscription is required by this brief; choose an exportable free/open-source workflow where possible.
