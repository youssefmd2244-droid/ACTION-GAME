# Cairo Shadows — production roadmap

## Product target
A polished Android-first, landscape, third-person action shooter set in a believable Cairo environment. The core loop is exploration → objective → encounter → combat → reward/checkpoint → next mission.

## Milestones

### M0 — Stable playable foundation
- [ ] Landscape orientation verified in Android export and on device.
- [ ] Touch layout passes viewport/safe-area/no-overlap tests.
- [ ] Movement, camera, fire, reload, jump, melee, dodge, pause, and hero switch work together.
- [ ] All required Godot CI workflows pass on one commit.
- [ ] Debug APK exports and installs; record a physical-device playtest.

### M1 — Core combat vertical slice
- [ ] Third-person locomotion and camera tuning.
- [ ] Weapon feedback, ammo, reload, hit reactions, enemy telegraphs and damage.
- [ ] One complete mission with objective, encounter, boss, checkpoint, and save/load.
- [ ] Difficulty and mobile performance profiles.

### M2 — Cairo district vertical slice
- [ ] One connected district with main road, side streets, alleys, landmark, enterable interiors, cover and traversal boundaries.
- [ ] Navigation and collision validated.
- [ ] Lighting, materials, decals, props, signs and environmental audio.
- [ ] Android LOD, texture, draw-call, shadow and memory budgets.

### M3 — Hero character production
- [ ] Receive owner-approved references/source assets for both heroes.
- [ ] Build identity-preserving 3D meshes, rigs, materials and animation sets.
- [ ] Validate in isolated preview scene; owner approves before replacing placeholders.
- [ ] Integrate both characters with gameplay and Android optimization.

### M4 — Content and release preparation
- [ ] Mission/encounter data pipeline and repeatable mission templates.
- [ ] More Cairo locations and mission variety.
- [ ] Accessibility, localization, settings, save migration, crash handling.
- [ ] Release signing outside repository, device matrix, store assets and release checklist.

## External code and asset policy
No addon or asset is adopted solely because it is popular. Verify Godot 4.4.1 compatibility, Android support, license, maintenance, security, performance and provenance. Prefer native Godot implementations when they reduce risk. Record accepted dependencies and assets in `docs/ASSET_CREDITS.md`.
