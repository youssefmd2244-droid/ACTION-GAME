# CAIRO SHADOWS — WORLD ART BIBLE & GODOT 4 WORLD PIPELINE
Studio: ELTWINS
Target: Android first, PC later
Engine: Godot 4
Budget rule: zero-cost tools and assets only; no paid service dependency.

## Source material adapted
This production plan adapts the user's supplied "Astra 6.3 Game Kit", "10 Prompts for a Realistic Game", "Sketch to Shooter" prompt files. Their useful ideas are retained: lock an art bible, make environment concept frames, add procedural detail in layers, preserve gameplay while upgrading visuals, use fixed seeds for repeatable placement, build weather and cinematic color grading in controlled stages, and compare screenshots after each quality level.
The source prompts target Three.js/Higgsfield/browser games. This project is Godot 4 and third-person; therefore use Godot nodes, MultiMeshInstance3D, GridMap where useful, occlusion/visibility ranges, baked lighting and mobile scalability. Do not copy the source engine instructions literally.

## Locked visual identity
- Grounded, cinematic, photoreal-inspired Cairo urban thriller.
- Primary opening mood: rainy night, wet asphalt, practical amber shop lights, restrained red/cyan signage, volumetric-looking haze created economically, puddle reflections, distant traffic and layered city ambience.
- Authentic Cairo cues: Arabic shop signs, balconies, AC units, satellite dishes, overhead cables, shutters, kiosks, microbus/taxi silhouettes, sidewalk curbs, concrete/stone facades. Use fictional shop names and avoid trademarked logos.
- Third-person readable combat spaces; no clutter may block player movement, camera, enemy navigation or mission routes.
- يوسف remains unmasked with curly black hair and burgundy-suit identity. توجيت remains the white-masked character. Never swap identities or redesign their defining appearance.

## World layout (long-term target, not current built map)
A connected Cairo-inspired district map, target approximately 1.5 km x 1.5 km, divided into streamed/mission-sized zones:
1. Downtown Cairo: narrow lanes, older mid-rise facades, shops, balconies, roof access, alley shortcuts and a central avenue. Gameplay: pursuit, close combat, mixed cover.
2. Industrial Zone: warehouses, loading docks, workshops, service roads, container yards and factory interiors. Gameplay: stealth routes, long sightlines, ambushes and boss arena.
3. Upscale District: modern towers, villas, hotel-like lobby, gated streets, underground parking and landscaped courtyards. Gameplay: security patrols, glass interiors and cinematic set pieces.
Start with one small vertical-slice block, not the entire 1.5 km map. Expand only after performance and navigation tests.

## Art bible deliverables
Before production assets, create and approve:
- World overview / top-down blockout map with mission route.
- Four concept views per district: street-level, rooftop, interior, objective arena.
- Material palette: asphalt, worn concrete, limestone, painted plaster, dark metal, glass, wet surfaces.
- Lighting palette: night/rain baseline; warm practical lamps; cool ambient fill; controlled neon accents.
- Modular kit sheet: wall segments, doors, windows, balconies, shop shutters, roof parapets, AC units, cables, lamps, signs, curbs, road pieces.
- Character sheets: يوسف front/side/back/face and outfit sheet; توجيت front/side/back/mask close-up and outfit sheet. Preserve exact identity from supplied reference photos.
These are concept targets; generated images are not game-ready meshes.

## World prompts adapted for image/concept generation
Use these prompts with a genuinely free image-generation tool or local open-source model. Never assume a service is free; verify quota, watermark, and commercial-use license before relying on it.

### Prompt A — Downtown establishing frame
"Create a cinematic environment concept frame for an original third-person action game set in a fictionalized Downtown Cairo street at rainy night. Street-level 35mm film composition, wet asphalt with believable puddle reflections, old Cairo mid-rise buildings, Arabic shop signs using fictional names, balconies, AC units, overhead cables, closed metal shutters, warm tungsten storefront lights against cool blue night ambience, subtle red accents, distant traffic haze. Realistic scale and architecture, grounded urban thriller, physically plausible materials, detailed foreground and readable gameplay route, no people in foreground, no logos, no watermark, 16:9."

### Prompt B — Industrial district
"Environment concept art for a grounded cinematic third-person action game: Cairo industrial district at night after rain, large weathered warehouses, loading docks, corrugated metal, concrete service road, stacked pallets and containers, sodium-vapor lamps, sparse security lights, light mist, wet ground, clear cover positions and multiple readable combat routes, realistic architecture and scale, restrained color grading, no logos, no text, 16:9."

### Prompt C — Upscale district
"Photoreal-inspired environment concept for a fictional upscale Cairo district at night: modern glass-and-stone towers, gated villa entrance, landscaped palms, underground parking ramp, polished wet paving, warm architectural lighting and cool night fill, subtle security infrastructure, cinematic reflections, believable playable street layout, no real company logos, no text, 16:9."

### Prompt D — Interior / mission arena
"Third-person action game level concept, interior of a Cairo warehouse/workshop converted into a dramatic mission arena. Concrete columns, steel mezzanine, tool benches, hanging work lights, wet footprints, scattered crates and waist-high cover, one clear player entrance and two flank routes, boss encounter space readable from the camera, realistic PBR material reference, cinematic but gameplay-first, no characters, no text, 16:9."

### Prompt E — Modular asset sheet
"Technical environment art sheet for a Cairo-inspired game modular kit: isolated modular wall sections, balconies, doors, shop shutters, Arabic signboards with fictional gibberish-free labels, AC units, satellite dishes, drainpipes, cable bundles, street lamps, curbs and road barriers. Neutral studio background, consistent scale, front/three-quarter views, clean separation between pieces, realistic weathered PBR materials, no watermark."

### Prompt F — Character consistency sheets
"Create a neutral studio character turnaround sheet based exactly on the supplied reference image. Preserve the person's face identity, hair, body proportions, outfit colors and accessories. Show front, side, back and close-up, consistent lighting and neutral pose. Do not invent a new face, do not swap the two characters, no extra costume redesign, no text, no watermark."
Apply Prompt F separately: يوسف reference = unmasked curly-haired man; توجيت reference = white knitted face covering/mask.

## Godot 4 build pipeline
1. Blockout: use GridMap or modular MeshInstance3D boxes, NavigationRegion3D, collision, mission path and camera-clearance checks.
2. Modular kit: author reusable GLB/glTF assets in Blender; use consistent meter scale, applied transforms, sensible pivots, collision meshes and LOD variants.
3. Repetition: use MultiMeshInstance3D for repeated lamps, bollards, debris, plants and distant windows. Use deterministic seeded placement. Never instance unique interactive objects or objects needing independent physics.
4. Depth layers: high detail near player, medium detail mid-distance, low-cost silhouettes/facades far away; use visibility ranges and occlusion culling.
5. Materials: StandardMaterial3D with PBR maps when available; share materials and atlases; avoid excessive unique materials and transparent surfaces.
6. Lighting: begin with one DirectionalLight3D or a small number of Omni/Spot lights; bake static lighting where practical; limit real-time shadows on Android; add reflection probes only where they materially help.
7. Rain: begin with inexpensive GPUParticles3D around player/camera, simple puddle decals/planes and subtle ripple shader; scale particle count and effects by graphics preset.
8. Cinematic post: optional WorldEnvironment adjustments, restrained glow, tonemap and color correction; disable grain, heavy SSAO, SSR, volumetric fog and motion blur on low-end Android.
9. QA: use fixed random seed, record object counts/draw calls/frame time, test collision and camera path, compare same camera position at quality levels. Do not alter gameplay while running visual-only upgrades.
10. Replace every placeholder with licensed assets or original models before calling the environment final. Check each asset's license individually.

## Quality ladder (graphics setting)
- Level 0 — Greybox, current fallback.
- Level 1 — Modular street architecture and coherent materials.
- Level 2 — Signs, balconies, cables, AC units, lamps and street props.
- Level 3 — Art-directed night lighting and wet-ground material.
- Level 4 — decals, dirt, edge wear and puddles.
- Level 5 — particles, rain, smoke and subtle atmosphere.
- Level 6 — improved character/environment shadows and reflections where supported.
- Level 7 — cinematic camera polish, restrained color grade and audio ambience.
- Level 8 — high preset for capable PC hardware only.
Every level must be optional and benchmarked. On Android, prioritize stable frame pacing over visual effects.

## Performance guardrails
- Android is the first target: small streamed/mission zones, low-poly collision, limited dynamic lights, baked lighting, shared materials, LODs, visibility ranges, MultiMesh for repetition.
- Keep the player and both heroes readable; do not bury silhouettes in fog, bloom or darkness.
- No fixed FPS promise until tested on target hardware.
- Graphics presets: Low / Balanced / High; default to Balanced only after device profiling.
- Keep a stable seed so screenshots and procedural placement are reproducible.

## Integration order
1. Approve visual identity and one Downtown block art bible.
2. Build a playable greybox mission route with final-scale camera and combat.
3. Create/obtain licensed modular assets and import GLB to Godot.
4. Apply material, lighting and prop passes in quality-level order.
5. Add rain and cinematic polish only after gameplay and mobile performance are stable.
6. Add Industrial and Upscale zones after Downtown vertical slice is validated.
7. Integrate يوسف and توجيت 3D models only after their separate silhouettes and face/mask identity are verified.

## Status honesty
This file is a production blueprint and prompt pack. It does not itself generate images, meshes, textures, animations or a finished world. The repository currently has a placeholder street blockout; no complete 1.5 km world or final cinematic environment is claimed.
