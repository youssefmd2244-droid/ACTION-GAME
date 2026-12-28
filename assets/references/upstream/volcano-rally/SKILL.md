# Make 3D look real, v2 — upstream skill (MIT)

Source: https://github.com/aiuniqreate/volcano-rally
Copyright: AIUNIQreate, 2026. See the adjacent LICENSE and THIRD-PARTY.txt.

The upstream skill turns a plain Three.js scene or vehicle into a more realistic scene using scanned surfaces, lighting, material-aware wear, smoke, marks, particles and motion grading.

## Original workflow summary
1. Capture a baseline screenshot.
2. Acquire licensed scanned assets.
3. Apply the scene enhancement helper.
4. Prepare hero model scale, orientation, wheels and meaningful material names.
5. Compare screenshots and inspect the beginning and end of a clip.

The upstream helper is specifically for Three.js r186. It expects vehicle-oriented conventions and is designed for heavy still/video rendering, not a smooth mobile game. It is not installed as a runtime dependency in ACTION-GAME.

## Godot adaptation
Use the project-specific guide in `docs/ART_DIRECTION_PROMPTS_AR.md` and the source-word list in `ten-words.md`. Translate Three.js techniques to Godot nodes/resources, preserve gameplay and character identity, and profile every effect on Android. Never download assets during gameplay startup.
