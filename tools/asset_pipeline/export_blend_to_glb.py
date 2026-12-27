import bpy
from pathlib import Path

blend_path = Path(bpy.data.filepath).resolve()
out_path = blend_path.with_suffix(".glb")

if not bpy.data.objects:
    raise RuntimeError(f"No objects in {blend_path}")

if not hasattr(bpy.ops.export_scene, "gltf"):
    raise RuntimeError("Blender glTF 2.0 exporter is not available")

# Make the export independent from the source folder: embed linked images and
# other packable resources into the .blend before writing the self-contained GLB.
try:
    bpy.ops.file.pack_all()
except Exception as exc:
    raise RuntimeError(f"Could not pack Blender resources: {exc}") from exc

bpy.ops.object.select_all(action="SELECT")
result = bpy.ops.export_scene.gltf(
    filepath=str(out_path),
    export_format="GLB",
    use_selection=False,
    export_apply=True,
    export_image_format="AUTO",
)

if "FINISHED" not in result or not out_path.is_file() or out_path.stat().st_size == 0:
    raise RuntimeError(f"GLB export did not produce a valid output: {out_path}")

print(f"EXPORTED_GLB={out_path}")
print(f"GLB_BYTES={out_path.stat().st_size}")
