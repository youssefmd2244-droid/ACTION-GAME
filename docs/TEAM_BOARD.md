# Cairo Shadows — team board

This is the repository's shared work queue for the specialist agent profiles in `.github/agents/`. It is a planning and handoff system, not proof that separate agents are currently running.

## Roles
- **Game Director:** scope, priorities, milestone sequencing, dependency tracking.
- **Gameplay Engineer:** movement, camera, combat, enemies, missions, save/load.
- **World Builder:** Cairo districts, buildings, props, interiors, navigation, lighting, optimization.
- **Character Artist:** owner-approved hero references, Blender rigging, GLB import, animation integration.
- **QA / Build Engineer:** regression tests, CI, Android export, performance and release gates.

## Active queue

| Priority | Workstream | Acceptance criteria | Status |
|---|---|---|---|
| P0 | Landscape mobile controls | All required checks pass; controls fit safe bounds without overlap; device playtest recorded | Blocked by UI layout regression |
| P0 | CI reliability | Input, UI, smoke, import and Android export workflows green on same commit | In progress |
| P1 | Third-person gameplay slice | Move, aim, shoot, reload, melee, enemy response, pause and save/load work together | Existing systems; audit/integration |
| P1 | Cairo district slice | Connected streets, navigable buildings/interiors, cover, mission route and tested bounds | Existing district; expand in slices |
| P1 | Hero 3D pipeline | Two owner-approved characters rigged, animated, imported and preview-approved | Waiting for owner assets |
| P2 | Combat/mission content | Repeatable encounter director, objective progression, checkpoint and boss flow | Planned |
| P2 | Android optimization | Performance profile, memory/texture budgets, LOD and target-device measurements | Planned |

## Handoff rules
1. Every task names one role, a branch, acceptance criteria, dependencies, and tests.
2. Keep changes small and reviewable; do not have two contributors edit the same files simultaneously.
3. Each handoff includes changed files, test evidence, known risks, and next action.
4. Merge only through PR after required checks pass.
5. Never mark physical-device validation complete without a real device test.
