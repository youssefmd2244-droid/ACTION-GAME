# ELTWINS — Cairo Shadows Visual Production Pipeline

This document adapts the supplied “Sketch to Shooter” workflow to CAIRO SHADOWS. The source workflow is: sketch/reference → realistic game concept art → playable game scene, with iteration in the same creative session. The supplied demo is first-person; CAIRO SHADOWS remains a third-person cinematic action game unless a separate first-person mode is deliberately designed.

## Art direction guardrails
- Original Cairo-inspired contemporary crime thriller; do not reproduce protected characters, logos, costumes, levels, or signature scenes from other games.
- Keep a consistent hero silhouette, face, clothing, weapon proportions and color palette across every generated asset.
- Visual target: grounded cinematic realism, dusty Cairo light, practical urban architecture, readable silhouettes, restrained color grading.
- Deliver separate clean assets where possible: character turnaround, weapon sheet, environment concept, props, UI elements, cinematic keyframes.
- Generated pictures are references/concepts, not automatically usable game meshes, animations, collision, or playable code. Rebuild/import and test assets in Godot.

## Prompt A — original hero concept from a sketch
Use the attached sketch as the primary shape and pose reference. Create an original realistic third-person action-game protagonist for CAIRO SHADOWS, developed by ELTWINS. Preserve the sketch's pose and distinctive silhouette. Outfit: practical dark urban jacket, worn neutral trousers, gloves and believable footwear; no recognizable copyrighted character design. Setting: a narrow Cairo side street at blue hour, dusty cinematic haze, warm shop lights, aged plaster and metal shutters, subtle Arabic street signage kept legible and non-gibberish. Full-body character concept, three-quarter view, realistic game key art, coherent anatomy, production-ready reference sheet, no title text, no watermark.

## Prompt B — weapon concept sheet
Create an original game-art reference sheet for a compact sidearm and a distinct tactical long gun for CAIRO SHADOWS. Show front, side and three-quarter views, consistent scale, believable mechanical construction, neutral studio background, clear material separation and attachment details. No real-world brand logos, no text labels, no watermark. This is a visual design reference, not a functional weapon specification.

## Prompt C — Cairo environment concept
Create a realistic cinematic environment concept for a playable third-person action sequence in a narrow Cairo street. Camera at shoulder height behind the protagonist, with enough space around the character for readable combat. Include parked cars, shop shutters, balconies, overhead cables, textured pavement and layered street depth. Dusty dusk lighting, strong composition, practical cover positions and clear traversal paths. Keep signage plausible; avoid garbled prominent text. No copyrighted game references, no UI, no watermark.

## Prompt D — turn concept art into a playable Godot 4 prototype
Use the attached concept image only as visual direction. Build a small third-person playable greybox scene in Godot 4: over-the-shoulder camera, keyboard/gamepad movement, mobile touch controls, one test enemy, collision-safe street layout, a basic interactable checkpoint and a clear HUD. Preserve the protagonist's camera framing and the environment's broad layout. Use placeholder meshes and animations if production assets are unavailable. Separate scripts and scenes cleanly. Do not claim the image itself is a playable game; implement and test actual controls, collision, combat and save/load behavior.

## Prompt E — cinematic keyframe sequence
Create a storyboard of 5 distinct keyframes for an original CAIRO SHADOWS mission intro: establish the Cairo location, introduce the protagonist, reveal a threat, show a short pursuit beat, end on a playable handoff. Keep character appearance and environment continuity consistent across all frames. Third-person cinematic camera language, original staging, no imitation of any named game's exact scene. Each frame should be a separate composition with no captions or watermark.

## Prompt F — combat animation reference
Create a clean reference storyboard for an original third-person close-combat sequence: guarded stance, quick strike, defensive parry, side-step dodge, counter, disengage. Make the poses readable and physically plausible, preserve the same protagonist outfit and proportions in every frame. This is animation reference only; implement the moves with original rigging and animation in Godot.

## Integration checklist
1. Generate and approve a consistent hero reference before generating multiple character images.
2. Generate environment and weapon references using the same approved art direction.
3. Store approved source files in assets/concepts/ with descriptive names and a short provenance note.
4. Create/import optimized game assets separately in assets/models/, assets/textures/, assets/animations/, and assets/audio/.
5. Implement scene composition, collision, navigation, animation, camera and lighting in Godot; never assume image generation supplies these.
6. Test on Android for draw calls, texture memory, loading time, thermal performance and touch readability; later profile PC separately.
7. Keep source prompts and license/usage notes with the generated asset. Review the current provider terms before commercial release.

## Production priority
Hero visual identity → Cairo street kit → weapon visual set → combat pose references → cinematic storyboard → import/optimization → playable scene integration. Do not block gameplay systems on concept art generation; placeholder assets can keep the vertical slice moving.
