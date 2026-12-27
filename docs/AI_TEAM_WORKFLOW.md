# Cairo Shadows — AI Production Team

## Goal
Use specialist AI workflows and open-source tools as parallel contributors while keeping the Android game stable, secure and measurable.

## Specialist roles
- Producer/reviewer: decomposes requests, assigns file ownership and reviews integration.
- Gameplay engineer: movement, mobile controls, combat, camera, enemies and game logic.
- Graphics pipeline: Blender, GLB intake, PBR, environments, lighting and asset optimization.
- Character/animation: image-to-3D, rigging, retargeting, locomotion and cinematic animation.
- QA/performance: regression tests, CI, APK exports, device checks and performance evidence.
- Realism/3D artist: cinematic environment quality, realistic PBR, topology, UVs, LODs and 3ds Max interchange.
- Technical animator: skeletons, retargeting, combat choreography, root motion and animation QA.
- Performance/reliability: frame-time, memory, loading stalls, crash reproduction and server reliability.
- Backend/security: authoritative server rules, authentication, secrets, abuse prevention and load readiness.
- Code debugger: reproduce defects, find root causes, make minimal fixes and add regression tests.

Role prompts live in `.github/agents/`; the machine-readable registry is `config/ai_team.json`.

## Graphics, 3D and realism

### Blender
- Project: https://www.blender.org/
- Used in the asset CI lane for headless GLB import checks. Blender also supports FBX, glTF/GLB and USD interchange.
- Background rendering and scripting can run remotely without a desktop UI.
- CI import validation is not proof of a finished high-quality asset; topology, UVs, material response, scale, LODs and in-game appearance still need review.

### 3ds Max
- Product: https://www.autodesk.com/products/3ds-max/overview
- Professional proprietary desktop DCC, not an open-source tool and not installed on GitHub runners.
- Keep it as an optional authoring source; exchange through FBX, GLB/glTF or USD when supported, then validate the exported asset in Blender and Godot.
- No claim that a 3ds Max license or live connection is available.

### Magnific AI
- Website: https://magnific.ai/
- ChatGPT-connected creative capabilities are available in this conversation for image generation/enhancement, PBR map generation, 3D model generation, rigging and motion workflows where supported.
- This is not yet a repository-side API integration or autonomous CI worker. Generated files must be delivered into the asset intake process with provenance and license review.

### ComfyUI
- Source: https://github.com/comfyanonymous/ComfyUI
- Open node-based image/texture workflow. Candidate only: needs a GPU host, model downloads, storage and model-by-model license review; not currently connected to this repository.

## Coding and engine automation
- OpenHands: https://github.com/OpenHands/OpenHands — preferred candidate for parallel coding agents, but needs a hosted Agent Server, model credentials and GitHub permissions.
- OpenHands SDK: https://github.com/OpenHands/software-agent-sdk — candidate remote agent execution runtime.
- Funplay Godot MCP: https://github.com/FunplayAI/funplay-godot-mcp — editor automation candidate requiring a live desktop editor.
- godot-agent: https://github.com/aigengame/godot-agent — current upstream requires Godot 4.6+; incompatible with this project's pinned 4.4.1 baseline until a separately approved migration.
- gamedev-skills: https://github.com/setcodes/gamedev-skills — reusable game design, Godot and Blender skills.
- WASD Engine: https://github.com/WASDEngine/WASD-Engine — desktop-only GPL-3.0-only evaluation; not part of the Android-first pipeline.

## Animation
- Prefer GLB/glTF runtime assets, validated skeletons and reviewed retargeting.
- AI motion generation is a draft: test foot contact, balance, root motion, weapon grip, clipping and animation loops.
- Do not adopt plugins requiring newer Godot versions without a separate compatibility test.

## Lag, crashes and performance
- Use Godot's built-in debugger and profiler first; identify bottlenecks before optimizing.
- Track frame time (not just average FPS), memory, loading time, draw calls, shader cost, overdraw, physics and thermal behavior.
- CI/headless checks do not measure Android GPU or thermal throttling. Device performance claims require an actual device run and recorded build/device/settings.
- Sentry is a candidate for crash/error telemetry, requiring a project and protected DSN.
- Prometheus + Grafana are candidates for server metrics and dashboards; not deployed.
- k6 is a candidate for API load/stress/soak tests; not yet in CI.

## Server and security
- Keep multiplayer authority on the server; validate movement, damage, inventory, currency and match results server-side.
- Use TLS, least-privilege credentials, input validation, rate limits, audit logs and abuse controls.
- Trivy and GitHub CodeQL are candidates for dependency/container and static-code scanning. Dependabot is a candidate/native GitHub feature to configure.
- No game backend is deployed or scaled by this registry. Capacity claims require load/soak tests and real server metrics.
- Never commit API keys, signing keys, DSNs or server credentials.

## Candidate external systems and their activation status
The exact status and license for every tool are tracked in `config/ai_team.json`. A tool listed as a candidate is not installed, running or connected. ChatGPT-connected Magnific tools can be used in this conversation, but repository automation still requires an approved delivery path.

## Work process
1. Producer defines scope, acceptance criteria, target files, dependencies and risks.
2. Independent specialists use separate branches/worktrees or non-overlapping file scopes.
3. Assets enter `assets/incoming/` with source, license, model/provider and checksum metadata.
4. CI runs Python syntax checks, registry checks, manifest checks, GLB validation and Blender import checks.
5. QA runs Godot headless import/smoke and Android export where applicable.
6. Producer reviews diffs, test evidence and licensing before integration.
7. Nothing is merged to `main` without explicit owner approval.

## Mobile-first and security constraints
- Prefer GitHub-hosted CI, web interfaces and remote agent runtimes; do not require the owner to have a desktop computer.
- Keep Godot 4.4.1 Android until a separately approved engine migration passes compatibility and device tests.
- Give external agents least-privilege GitHub access and isolate untrusted assets/scripts.
- No external paid service, cloud GPU, server deployment or scaling action without explicit budget/credential authorization.
- All claims distinguish configured, connected, running, tested and production-ready states.
