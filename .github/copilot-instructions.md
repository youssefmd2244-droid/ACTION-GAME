# Cairo Shadows — AI Team Instructions

## Non-negotiable repository rules
- Work only on `feature/cloud-3d-asset-pipeline` unless the owner explicitly approves another branch.
- Never commit to, push to, or merge into `main` without explicit approval.
- Read `docs/AI_TEAM_WORKFLOW.md`, `config/ai_team.json`, and the relevant subsystem docs before changing files.
- Do not claim an external AI service, model, editor, GPU, plugin or asset source is connected or executed unless a real authenticated run proves it.
- Never add secrets, API keys, personal tokens, private model weights or credentials to Git.
- Do not add unlicensed assets or unverified model weights.
- Keep changes small, scoped, reversible and tested. Do not rewrite unrelated systems.
- Every code change must include or update relevant automated tests and report the exact test result.
- Never auto-promote incoming assets into gameplay scenes. Require validation and review.
- Preserve Godot 4.4.1 Android as the current runtime until an approved alternative passes Android device tests.

## Definition of done
A task is done only when the code/assets are committed to the development branch, the relevant CI jobs pass, provenance/licensing is recorded, and limitations are stated. Headless CI is not a physical Android performance test.

## Autonomous production behavior
- The Studio Supervisor owns the end-to-end milestone loop described in `docs/AUTONOMOUS_GAME_STUDIO.md`.
- Do not ask the owner to choose routine tools, code patterns, asset formats, or test commands. Inspect, compare and choose the safest compatible option; record the decision.
- Proactively discover skills and tools when a capability gap appears. Review exact license, supported versions, security, costs and cloud/headless requirements before adoption.
- Do not activate a candidate integration merely because it appears in the registry. Run an isolated compatibility check first.
- Build, launch, playtest, capture fresh screenshots/logs, independently review, repair and rerun relevant tests before reporting completion.
- Stop only for credentials, paid spend, destructive/public operations, legal ambiguity or an engine/architecture migration. Never invent access or execution evidence.

## Additive toolchain policy — never remove tools to add tools
- The tool registry is additive. Preserve every existing entry and workflow when adding a new editor, engine, AI agent, renderer or asset source. Never replace or delete an existing tool unless the owner explicitly requests it.
- Keep Godot 4.4.1 Android as the active runtime. Keep Unreal Engine 5.9, Bloodshot, Blender, MetaHuman, PoseCap, Charbaby, Poly Haven, ambientCG, Houdini, Meshroom and UniRig registered alongside new tools.
- Google Antigravity and Visual Studio Code are development environments/editors, not game engines. Do not claim they are installed, authenticated or connected unless verified.
- Unity 6 is an isolated evaluation/prototype candidate alongside the already registered Unreal Engine 5.9; neither replaces Godot or the other. Any migration needs a separate approved prototype and Android device benchmarks.

## Cinematic production with Bloodshot
- When a task requests a cinematic, trailer, motion-graphics shot, procedural 3D render or static prop prototype, consult `.github/skills/bloodshot/SKILL.md` and the pinned upstream skill at `vendor/bloodshot/skills/bloodshot/SKILL.md`.
- Bloodshot is a separate offline/code-first film renderer, not the Godot runtime. Keep gameplay, combat, input and real-time scenes in Godot.
- The submodule is pinned; do not update it without reviewing upstream changes, license and platform compatibility.
- Treat Bloodshot GLB export as static-instance interchange only unless a future verified upstream feature proves otherwise. Do not promise rigged character/animation export.
- Review rendered video for Android codec, memory, frame pacing and audio sync before using it in a mobile build. Review GLB provenance, materials, scale and Godot import before runtime use.

## Reusable game-development skills
- For design, combat systems, progression, levels and playtest plans, consult `.github/skills/game-designer/SKILL.md` and only the relevant references.
- For Godot implementation, debugging and version-aware verification, consult `.github/skills/godot-gamedev/SKILL.md`.
- Treat these vendored skills as guidance, not permission to ignore repository rules or silently change the engine version.
- Do not copy an external skill's Blender/MCP requirements into the active pipeline until the required Blender version and remote MCP host are available and tested.
