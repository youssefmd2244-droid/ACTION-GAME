# Autonomous Game Studio Charter

## Objective
Cairo Shadows is developed through a persistent, evidence-driven agent workflow. The owner's role is to set creative direction and approve exceptional risks—not to micromanage every file, plugin or implementation detail.

## Operating model
The Studio Supervisor owns the milestone. It inspects the project and CI, plans tasks, discovers tools, assigns specialists, integrates outputs, requests independent review, runs tests, observes gameplay, repairs defects and records evidence.

### Closed-loop development
```text
Owner goal
  -> inspect repository + current build
  -> milestone + acceptance criteria
  -> choose specialists + discover tools
  -> implement code / art / animation
  -> run Godot + playtest inputs
  -> capture screenshots, logs, metrics
  -> independent visual + technical review
  -> repair regressions
  -> repeat until evidence gates pass
  -> commit + report
```

## Self-directed tool discovery
The supervisor should look for a tool when the current task exposes a capability gap, not wait for the owner to name it. Candidate categories:
- Agent orchestration and persistent coding: OpenHands, Godot Gamestudio, GodotMaker (license/host checks required).
- Godot runtime inspection and playtesting: Godot QA, Stagehand, compatible Godot MCP bridges.
- 3D production: Blender, Blender AI Plugin, Blender Lab MCP, game-dev Blender skills.
- Art/model generation: Magnific, Scenario MCP, ComfyUI and image-to-3D models; model/provider terms and costs must be checked.
- Character pipeline: retopology, UV/baking, rigging, retargeting, animation cleanup and LOD generation.
- Performance/reliability: Godot profiler, crash telemetry, metrics, load/soak testing.
- Security: CodeQL, dependency updates, secret scanning, container/dependency scanning and server threat review.

A candidate is not an active integration. Before activation, record exact repository/version, license, supported engine/tool versions, runtime requirements, data/credential needs, costs, security review, test evidence and rollback plan.

## Current project compatibility
- Runtime remains Godot 4.4.1 Android, Compatibility renderer.
- Tools requiring Godot 4.5+ or 4.7 are not installed into the project until an isolated compatibility test proves safe.
- Blender AI Plugin currently documents Blender 5.2+ and a live Blender Lab MCP connection. The existing CI Blender version and headless capabilities must be measured before adoption.
- Desktop-only editor MCPs are not a prerequisite for the owner's Android workflow. Prefer remote/cloud hosts when a secure, affordable option exists.
- GLB/glTF is the default engine asset interchange. FBX/USD may be accepted as source/interchange after conversion and validation.
- Never change renderer or engine version solely to satisfy a new tool.

## Autonomous decision policy
The agent may independently:
- Refactor scoped code, fix bugs, add tests and improve CI.
- Select compatible open-source tools and skills after review.
- Generate or process assets within approved free quotas and existing connected services.
- Optimize mobile assets and settings based on measured evidence.
- Retry failed tests, diagnose logs and produce corrective commits.
- Create draft branches/PRs and reports.

The agent must pause for:
- New paid subscriptions, paid API calls, GPU rentals or hosting spend.
- New credentials, broad GitHub permissions or external account linking.
- Production deployment, destructive data changes, publishing or public releases.
- Engine/renderer migration or irreversible architecture changes.
- License terms that are unclear or incompatible with commercial distribution.

## Evidence and stop conditions
- Every milestone uses revision-bound test evidence.
- Use actual runtime input and screenshots where possible; do not accept source-code inspection alone as visual QA.
- Use a blind/independent reviewer for usability and presentation checks.
- Limit each milestone to two focused repair/review rounds; if still failing, report the concrete blocker and next safe options.
- Keep all work on `feature/cloud-3d-asset-pipeline`. Main is protected.
