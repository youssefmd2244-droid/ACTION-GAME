---
name: cairo-world-production
description: Build a modular, explorable Cairo environment for a mobile third-person action game, including street layout, buildings, interiors, missions, navigation, and optimization.
---

# Cairo world production

1. Define district boundaries, player routes, mission objectives, landmarks, combat arenas, and return paths before dressing the scene.
2. Build reusable Godot scenes for buildings, shopfronts, street props, interiors, vehicles, lights, cover, and navigation blockers.
3. Use consistent meter scale, collision layers, navigation regions, occlusion, LOD, and mobile texture budgets.
4. Keep gameplay collision simpler than decorative geometry.
5. Use baked/static lighting where practical; profile dynamic shadows and particles on target Android hardware.
6. Use only original or clearly licensed assets. Record source URL, license, author, and pinned version in docs/ASSET_CREDITS.md.
7. Add automated checks for required landmarks, reachable mission objectives, nav connectivity, and world bounds.
8. Deliver one polished playable district slice before expanding the map.
