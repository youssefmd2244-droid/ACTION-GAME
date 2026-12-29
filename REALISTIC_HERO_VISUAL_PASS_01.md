# CAIRO SHADOWS — REALISTIC HERO VISUAL PASS 01

Branch: `feature/realistic-hero-characters`
Base: `feature/cinematic-mobile-visual-pass`
Target: Android first, Godot 4 Compatibility renderer.

## Scope of this pass
This is a conservative procedural-detail pass for both playable leads. It does not claim photorealistic, production-ready human characters. The current project has no imported humanoid GLB/FBX hero assets; the existing meshes are primitive procedural stand-ins.

### Youssef identity lock
- Preserve curly black hair, visible unmasked face, black sunglasses and burgundy suit.
- Add restrained face silhouette details (ears and subtle moustache), glasses temples, tailored pocket/button/collar details and tie accents.
- Do not change player controller, collision capsule, camera, outfit identity or animation API.

### Togeet identity lock
- Preserve pale knitted face covering and eye slit, black tactical outfit, gloves, boots and red armband accents.
- Add restrained shoulder/cuff/knee/boot construction details and mask edge binding.
- Reuse a shared knit material for thread details to avoid creating a separate material for every stripe.

## Android performance guardrails
- No renderer change; keep Compatibility renderer.
- No real-time extra lights, post-processing additions, particles, physics, scripts per mesh, or imported large textures in this pass.
- Keep the additions as simple meshes under existing hero roots and pivots.
- Profile both heroes visible and during combat on a real Android device before accepting the pass.
- If frame pacing regresses, remove non-silhouette details first.

## Required validation before merge
1. Run Godot headless editor import.
2. Run the complete existing test suite.
3. Launch the main scene headlessly and inspect errors/warnings.
4. Visually inspect Youssef and Togeet front/side/back, idle, walk, run, melee and shooting poses.
5. Confirm mask/eye slit and sunglasses remain readable at normal gameplay camera distance.
6. Build a fresh Android debug APK and test on a physical device; record device model, renderer, average/minimum FPS, memory and thermal behavior.
7. Compare screenshots against the supplied hero reference; do not approve identity drift.

## Honest completion status
- Implemented in this branch: additional procedural visual details for both existing hero stand-ins.
- Not implemented: production humanoid sculpt/retopology, weighted skinning, high-quality PBR texture sets, facial likeness, mocap/retargeted animation, hair cards, cloth simulation, or real-device performance verification.
- Next production milestone: create/import two licensed humanoid GLB assets with a shared humanoid skeleton and optimized LODs, then retarget animations and compare against the approved reference sheets.
