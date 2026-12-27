import bpy
import json
import os

source = os.path.abspath("build/blender/UAL1_Standard.glb")
assert os.path.isfile(source), source
bpy.ops.object.select_all(action="SELECT")
bpy.ops.object.delete(use_global=False)
bpy.ops.import_scene.gltf(filepath=source)

objects = list(bpy.context.scene.objects)
armatures = [o for o in objects if o.type == "ARMATURE"]
meshes = [o for o in objects if o.type == "MESH"]
actions = list(bpy.data.actions)
report = {
    "source": "Quaternius Universal Animation Library Standard",
    "license": "CC0 1.0",
    "source_url": "https://quaternius.itch.io/universal-animation-library",
    "objects": len(objects),
    "armatures": [o.name for o in armatures],
    "meshes": [o.name for o in meshes],
    "animation_count": len(actions),
    "animations": [a.name for a in actions],
    "blender_version": bpy.app.version_string,
}
assert armatures, "No armature imported from animation GLB"
assert actions, "No animation actions imported from animation GLB"
assert meshes, "No skinned mesh imported from animation GLB"

# Export the imported source without altering rig, mesh, materials or clips.
bpy.ops.object.select_all(action="DESELECT")
for obj in objects:
    obj.select_set(True)
bpy.context.view_layer.objects.active = armatures[0]
out = os.path.abspath("build/blender/Quaternius_UAL1_Validated.glb")
bpy.ops.export_scene.gltf(filepath=out, export_format="GLB", use_selection=True, export_animations=True)
with open("build/blender/animation_report.json", "w", encoding="utf-8") as f:
    json.dump(report, f, indent=2)
print("QUATERNIUS_IMPORT_OK", json.dumps(report))
