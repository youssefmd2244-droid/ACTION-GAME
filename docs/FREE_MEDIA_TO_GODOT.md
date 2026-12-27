# Free image/video to Godot pipeline

This pipeline is designed for phone-first use: upload source media to GitHub and let
GitHub Actions perform CPU-side conversion without a paid API or API key.

## Input folder

Put files in `assets/incoming/media/` on branch
`feature/cloud-3d-asset-pipeline`.

Supported still images: PNG, JPG/JPEG, WEBP, BMP.
Supported videos: MP4, MOV, MKV, WEBM, AVI.

A push to that folder automatically starts
`.github/workflows/media-to-godot.yml`. It can also be started from
GitHub Actions > Free Media to Godot Assets > Run workflow.

## What the free conversion produces

- Still image: optimized PNG + a Godot `.tscn` scene containing a camera-facing
  `Sprite3D` card.
- Video: sampled frames (10 fps default, maximum 180 frames) packed into a PNG
  atlas + a Godot `.tscn` scene containing an `AnimatedSprite3D`.
- `import_manifest.json`: source names, frame counts, dimensions and limitations.

The output is uploaded as the Actions artifact
`cairo-shadows-media-to-godot`. Download and extract its contents into the
Godot project at `assets/generated/`; then open the generated `.tscn` scene
from Godot. The scene paths are authored for that destination.

## Important distinction: 2.5D vs true 3D

This zero-cost CPU workflow makes image billboards and video-driven animated
billboards. They are real Godot scene assets and can be placed and played in a
3D level, but they are **not** volumetric 3D reconstruction and the video
animation is not a rigged character animation.

For a true mesh from one image, the next optional stage is TripoSR (MIT):
https://github.com/VAST-AI-Research/TripoSR
It requires model weights and substantial GPU memory for practical speed.
GitHub-hosted standard Ubuntu runners do not provide a guaranteed CUDA GPU,
so this workflow does not pretend to run TripoSR for free on every job.

For video-to-rigged-character motion, a separate pose/retarget stage is needed
(e.g. MediaPipe pose landmarks followed by Blender armature retargeting). Pose
landmarks alone are not a finished animation; a compatible skeleton and
retarget map are required. Do not use footage unless you have permission to
process it and the rights to use its contents in the game.

## Performance and quality

- Video is capped at 180 sampled frames to keep artifacts manageable.
- Default atlas width is 10 cells; high-resolution/long clips should be split.
- Transparent pixels are retained for PNG inputs when present.
- Generated assets are not automatically inserted into gameplay scenes. Review
  scale, collision, sorting, lighting and licensing before shipping.
- The workflow is free within GitHub Actions usage limits; Actions minutes and
  artifact retention are subject to the account's current quota and policy.
