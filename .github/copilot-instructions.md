# Cairo Shadows — repository instructions

## Project identity
- Game: Cairo Shadows, a mobile-first third-person action shooter set in Cairo.
- Engine baseline: Godot 4.4.1. Do not upgrade the engine or add plugins requiring a newer Godot version without a separate compatibility decision.
- Primary target: Android landscape, 3D third-person camera, left-thumb movement and right-thumb aim/action.
- Preserve existing tools, assets, scenes, scripts, and gameplay. Add or improve; do not delete/replace unrelated work.

## Safety and collaboration
- Never commit directly to `main`. Work on a named feature branch and use a pull request.
- Do not merge a PR while any required CI check is failing, pending, or skipped.
- Keep character identity assets untouched until the owner supplies the two hero references/models and explicitly approves their integration.
- Never invent assets, claim a device test that did not happen, or report an APK as device-verified based only on CI export.
- Review third-party code, license, provenance, Godot version, Android support, size, and maintenance before adding it. Prefer MIT/BSD/Apache-2.0; record attribution and exact pinned version. Do not copy unknown scripts blindly.
- No secrets, signing keys, private tokens, or credentials in the repository.

## Engineering standards
- Keep gameplay, UI, world generation, AI, and save systems modular.
- Use typed GDScript where practical; use descriptive node names and stable scene paths.
- Avoid adding runtime dependencies when a small native Godot implementation is safer.
- Mobile performance matters: profile before adding expensive real-time shadows, physics, particles, or large textures.
- All touch controls must support multitouch ownership and reset cleanly when released or hidden.
- UI must be readable, non-overlapping, safe-area aware, and tested at multiple landscape aspect ratios.

## Required validation
- Import project with Godot 4.4.1 headless.
- Run the relevant focused test and the complete controller/smoke test workflows.
- Export Android debug APK after code changes that affect runtime/export.
- Inspect workflow logs, not just the green/red badge. Report failures honestly.
- Never call a build a successful gameplay test; physical Android testing is a separate gate.

## Definition of done
A feature is done only when code, tests, documentation, and CI are updated; existing behavior is preserved; and a pull request describes the change, risks, and verification evidence.
