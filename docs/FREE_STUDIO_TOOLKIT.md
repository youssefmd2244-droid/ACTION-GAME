# Free Studio Toolkit — Open-source production catalog

This catalog expands the project's production toolbox. It is a **curated candidate list**, not a claim that every desktop application is installed, cloud-hosted, or already integrated into the game. Tools are selected for free/open-source source availability; check each repository's current license, bundled dependencies, model weights, and asset licenses before use.

## Production architecture

1. **Create** assets in specialist tools.
2. **Automate** repeatable import, conversion, validation and packaging with scripts/CLI.
3. **Review** outputs in an isolated test scene and preserve source files.
4. **Integrate** only validated assets into Godot.
5. **Render** cinematics separately from gameplay assets; a rendered video is not a substitute for a rigged, playable character.

## 3D modeling, sculpting and asset creation

| Tool | Main use | Repository |
|---|---|---|
| Blender | Modeling, sculpting, UVs, rigging, animation, simulation, compositing and rendering; Python automation | https://github.com/blender/blender |
| Blockbench | Low-poly/game models, texture painting, simple rigs and animation | https://github.com/JannisX11/blockbench |
| Dust3D | Fast procedural character/prop modeling and rig-ready exports | https://github.com/huxingyi/dust3d |
| Goxel | Voxel modeling and texture painting | https://github.com/guillaumechereau/goxel |
| vengi | Voxel editing, conversion and asset workflows | https://github.com/vengi-voxel/vengi |
| SculptGL | Browser-based sculpting (source project; verify current build/deployment) | https://github.com/stephomi/sculptgl |
| Instant Meshes | Automatic remeshing/retopology research utility | https://github.com/wjakob/instant-meshes |

## Materials, textures, image and concept art

| Tool | Main use | Repository |
|---|---|---|
| Material Maker | Node-based procedural PBR materials and texture generation | https://github.com/RodZill4/material-maker |
| ArmorPaint | 3D PBR texture painting; source is available, but official prebuilt distribution/pricing may vary | https://github.com/armory3d/armorpaint |
| Krita | Concept art, hand-painted textures and 2D frame animation | https://github.com/KDE/krita |
| GIMP | Image editing, texture cleanup, masks and batch operations | https://github.com/GNOME/gimp |
| Inkscape | Vector art, logos, icons, diagrams and UI elements | https://github.com/inkscape/inkscape |
| MyPaint | Digital painting and brush-based concept work | https://github.com/mypaint/mypaint |
| darktable | RAW photo development and reference-image processing | https://github.com/darktable-org/darktable |
| RawTherapee | RAW photo processing for texture/reference photography | https://github.com/RawTherapee/RawTherapee |

## Character rigging, motion and animation

| Tool | Main use | Repository |
|---|---|---|
| Blender Rigify | Procedural humanoid rigging add-on shipped with Blender | https://github.com/blender/blender |
| Cascadeur | Not included: source/license status must be checked separately before adoption | — |
| OpenToonz | 2D animation production, compositing and effects | https://github.com/opentoonz/opentoonz |
| Synfig Studio | Vector/bitmap 2D tweened animation and bone tools | https://github.com/synfig/synfig |
| Pencil2D | Lightweight hand-drawn 2D animation | https://github.com/pencil2d/pencil |
| Tahoma2D | OpenToonz-derived 2D animation and stop-motion workflow | https://github.com/tahoma2d/tahoma2d |
| Pixelorama | Pixel art, sprite sheets, tiles and 2D animation | https://github.com/Orama-Interactive/Pixelorama |
| LibreSprite | Pixel art and sprite animation | https://github.com/LibreSprite/LibreSprite |

Motion-capture and AI motion tools are optional research candidates, not assumed production dependencies. They need a compatible rig, retargeting, cleanup, and explicit model/license review. Do not assume a video-to-motion model produces game-ready animation automatically.

## Environments, terrain and level design

| Tool | Main use | Repository |
|---|---|---|
| Godot Engine | Runtime, gameplay, 3D scenes, AnimationTree, cameras, VFX and cutscenes | https://github.com/godotengine/godot |
| Terrain3D | Terrain system add-on for Godot; validate compatibility with the project's Godot version | https://github.com/TokisanGames/Terrain3D |
| TrenchBroom | 3D level blockout and brush-based map editing | https://github.com/TrenchBroom/TrenchBroom |
| Tiled | 2D tile maps and level layouts | https://github.com/mapeditor/tiled |
| LDtk | Entity-driven 2D level design and JSON export | https://github.com/deepnight/ldtk |
| Qodot | TrenchBroom-to-Godot workflow; verify maintenance/version compatibility | https://github.com/QodotPlugin/Qodot |
| Three.js | Browser-based 3D previews and asset viewers | https://github.com/mrdoob/three.js |
| Babylon.js | Web 3D preview and interactive scene viewer | https://github.com/BabylonJS/Babylon.js |

## Cinematic, VFX, editing and capture

| Tool | Main use | Repository |
|---|---|---|
| Blender Video Sequencer + compositor | Rendered sequences, compositing, camera tracking and VFX | https://github.com/blender/blender |
| Natron | Node-based compositing and VFX | https://github.com/NatronGitHub/Natron |
| Kdenlive | Multitrack video editing, titles, effects and final cut | https://github.com/KDE/kdenlive |
| Shotcut | Video editing and filters | https://github.com/mltframework/shotcut |
| OpenShot | Accessible video editing and titles | https://github.com/OpenShot/openshot-qt |
| OBS Studio | Screen/game capture and recording | https://github.com/obsproject/obs-studio |
| FFmpeg | Headless video/audio encoding, transcoding and montage automation | https://github.com/FFmpeg/FFmpeg |
| OpenTimelineIO | Editorial timeline interchange and automation | https://github.com/AcademySoftwareFoundation/OpenTimelineIO |

## Audio and sound design

| Tool | Main use | Repository |
|---|---|---|
| Audacity | Record, clean and edit dialogue and sound effects | https://github.com/audacity/audacity |
| LMMS | Music composition and sequencing | https://github.com/LMMS/lmms |
| Ardour | Multitrack recording, editing and mixing | https://github.com/Ardour/ardour |
| Hydrogen | Drum-machine patterns and rhythm production | https://github.com/hydrogen-music/hydrogen |
| Surge XT | Open-source synthesizer for sound/music design | https://github.com/surge-synthesizer/surge |
| OpenAL Soft | 3D positional audio runtime library | https://github.com/kcat/openal-soft |

## Asset conversion, optimization, validation and pipeline

| Tool | Main use | Repository |
|---|---|---|
| glTF Transform | Scriptable glTF/GLB inspect, transform, optimize and validate operations | https://github.com/donmccurdy/glTF-Transform |
| meshoptimizer | Mesh/index/vertex/LOD optimization library and tools | https://github.com/zeux/meshoptimizer |
| Assimp | Import/conversion library for many 3D formats | https://github.com/assimp/assimp |
| OpenImageIO | Image I/O and batch image processing | https://github.com/AcademySoftwareFoundation/OpenImageIO |
| OpenColorIO | Consistent color management across rendering/VFX tools | https://github.com/AcademySoftwareFoundation/OpenColorIO |
| OpenAssetIO | Interchange layer for asset-management integrations | https://github.com/AcademySoftwareFoundation/OpenAssetIO |
| AYON | Open-source production tracking and pipeline management; deployment is a separate service | https://github.com/ynput/ayon |
| Kitsu | Production tracking for animation/VFX teams; deployment is a separate service | https://github.com/cgwire/kitsu |

## Optional local AI research

These are code/model projects, not guaranteed free hosted services. Running them may require a capable GPU, significant storage/RAM, and model-specific license review.

| Tool | Main use | Repository |
|---|---|---|
| ComfyUI | Node-based local workflows for image/video models | https://github.com/comfyanonymous/ComfyUI |
| Wan | Open video-generation model family; check each checkpoint's license and hardware needs | https://github.com/Wan-Video/Wan2.2 |
| LTX-Video | Video-generation research and inference workflows | https://github.com/Lightricks/LTX-Video |
| LivePortrait | Portrait animation research | https://github.com/KwaiVGI/LivePortrait |
| TripoSR | Single-image 3D reconstruction research | https://github.com/VAST-AI-Research/TripoSR |

## Automation policy for this game

- **Safe to automate first:** repository checks, asset inventory, file naming, GLB inspection, texture-size reports, glTF validation, optimization trials, Godot headless import/tests, and artifact packaging.
- **Automate only after a test fixture exists:** Blender batch rendering, retargeting, terrain generation, AI inference, video encoding and audio processing.
- **Manual review required:** character silhouette/rig quality, animation foot sliding, materials, lighting, camera composition, VFX readability, audio mix, performance on target mobile hardware, and all third-party licenses.
- **Never overwrite the original asset or main game scene during experiments.** Use a separate branch and test output folder; promote only after review.
- GitHub-hosted runners are suitable for CI and small headless jobs, not an unlimited GPU render farm. Large renders/model inference may exceed free runner time, memory, storage or hardware limits.

## First integration order

1. Keep the existing Quaternius GLB validation workflow intact.
2. Add a tool/asset manifest and a non-destructive inventory step.
3. Validate GLB assets with glTF Transform and import them in a separate Godot test project/scene.
4. Add Blender batch checks and one low-cost cinematic test render.
5. Add audio/video post-processing only after the visual pipeline passes.
6. Do not merge assets into the main game until the isolated test passes.

## License reminder

"Open source" does not mean every asset, model checkpoint, plug-in, font, sound, or downloadable build is free for every use. Review the license at the exact upstream revision and the license of each downloaded asset/model separately. Keep attribution and license records with imported content.


## Generated CC0 studio assets and mobile validation

The isolated visual-slice workflow runs a Blender background pipeline that authors two assets:
- cairo_runner.glb: a stylized humanoid mesh with an armature and Idle/Walk animation clips.
- cairo_facade.glb: a modular Cairo facade with authored base-color and roughness texture maps.

These are generated from the repository's own script, not downloaded third-party assets; their intended license is CC0. The workflow imports the GLBs in Godot 4.4.1, checks that the character animation clips and facade import, simulates a touch movement action, starts the scene headlessly, and uploads the generated GLBs as a 30-day workflow artifact. The generated binary assets are not committed to the repository by this workflow; download the artifact from a successful Actions run and place the files in assets/generated/ when promoting the tested build.

The on-screen directional and sprint buttons are enabled on mobile, with right-side touch-drag camera control. The same actions are covered by a headless input smoke test. This is not a substitute for on-device Android testing: touch ergonomics, thermal behavior, GPU frame time, memory use, and export/install still require a real Android device.


## Generated CC0 studio assets and mobile validation

The isolated visual-slice workflow runs a Blender background pipeline that authors two assets:
- cairo_runner.glb: a stylized humanoid mesh with an armature and Idle/Walk animation clips.
- cairo_facade.glb: a modular Cairo facade with generated base-color and roughness texture maps.

These are generated from the repository's own script, not downloaded third-party assets; their intended license is CC0-1.0 (see assets/generated/LICENSE.txt). The workflow imports the GLBs in Godot 4.4.1, checks the character animation clips and facade import, simulates a touch movement action, starts the scene headlessly, and uploads the generated GLBs as a 30-day workflow artifact. The generated binary assets are CI artifacts rather than committed files; promote them into assets/generated/ only after the matching workflow succeeds.

The on-screen directional and sprint buttons are enabled on mobile, with right-side touch-drag camera control. The same actions are covered by a headless input smoke test. This is not a substitute for on-device Android testing: touch ergonomics, thermal behavior, GPU frame time, memory use, and export/install still require a real Android device.
