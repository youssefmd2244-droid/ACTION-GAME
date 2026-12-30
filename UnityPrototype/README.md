# Cairo Shadows Unity Prototype

This is a separate experimental Unity project scaffold. Unreal Engine 5 remains the main Cairo Shadows project. The Unity folder does not import UE5 C++ gameplay automatically.

## Open and run locally
1. Open this folder (`UnityPrototype`) in Unity Hub using Unity **2022.3.62f1 LTS**.
2. In the Editor, choose **Cairo Shadows > Create Prototype Scene**.
3. Open `Assets/Scenes/CairoPrototype.unity` if it is not already open.
4. Press Play. Keyboard: WASD/arrow keys and Space to jump. On touch devices: left half for movement, right half for looking, with on-screen movement controls.

## Android cloud build (Unity Build Automation)
The repository is arranged so Unity Build Automation can build the project from GitHub without a Windows PC:
1. In Unity Cloud Dashboard, open **DevOps > Build Automation** and connect the GitHub repository `youssefmd2244-droid/ACTION-GAME`. This repository is public, so the service can read it without a GitHub token; do not create or share a personal access token for this public repo.
2. Create an Android build configuration.
3. Set **Project subfolder path** to `UnityPrototype`.
4. Select Unity version **2022.3.62f1** (or enable version auto-detection).
5. Keep auto-build disabled initially; start one manual build to test.
6. Use a development/debug build for testing. Do not upload a signing keystore or enable paid builder options.
7. Check the free DevOps usage allowance before starting. Stop if the dashboard shows that the build will incur a charge.

A pre-build editor callback generates the prototype blockout scene and registers it in Build Settings, so the cloud build does not depend on someone opening Unity Editor first.

## Current limitations
- This is a generated blockout scene: simple roads, buildings, a placeholder player and non-interactive training props. It is not a finished realistic game.
- No APK is included until a real Unity Build Automation run succeeds.
- Unity Build Automation requires a Unity Cloud organization/project and source-control connection. I cannot authorize your Unity account or accept billing terms on your behalf.
- Unreal Engine 5 remains the authoritative project; Unity is an optional prototype path.
