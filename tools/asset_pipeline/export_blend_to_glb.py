import bpy, os, sys
from pathlib import Path

blend_path = Path(bpy.data.filepath)
out_path = blend_path.with_suffix(".glb")
if not bpy.data.objects:
    raise RuntimeError(f"No objects in {blend_path}")
bpy.ops.object.select_all(action="SELECT")
bpy.ops.export_scene.gltf(filepath=str(out_path), export_format="GLB", use_selection=False, export_apply=True)
print(f"EXPORTED_GLB={out_path}")
