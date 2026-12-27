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
