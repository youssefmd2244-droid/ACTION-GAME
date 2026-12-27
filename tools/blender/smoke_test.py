import bpy
import os
from mathutils import Vector

# Clean factory scene and build a tiny reusable GLB validation scene.
bpy.ops.object.select_all(action="SELECT")
bpy.ops.object.delete(use_global=False)

def material(name, color, metallic=0.0, roughness=0.7):
    mat = bpy.data.materials.new(name=name)
    mat.diffuse_color = (*color, 1.0)
    mat.use_nodes = True
    bsdf = mat.node_tree.nodes.get("Principled BSDF")
    if bsdf:
        bsdf.inputs["Base Color"].default_value = (*color, 1.0)
        bsdf.inputs["Metallic"].default_value = metallic
        bsdf.inputs["Roughness"].default_value = roughness
    return mat

asphalt = material("CS_Asphalt", (0.055, 0.052, 0.05), roughness=0.92)
limestone = material("CS_Cairo_Limestone", (0.48, 0.37, 0.25), roughness=0.86)
gold = material("ELTWINS_Warm_Gold", (0.72, 0.39, 0.10), metallic=0.65, roughness=0.3)

# Ground plane.
bpy.ops.mesh.primitive_plane_add(size=18, location=(0, 0, 0))
ground = bpy.context.object
ground.name = "CairoStreet_Ground"
ground.data.materials.append(asphalt)

# Simple Cairo facade block.
bpy.ops.mesh.primitive_cube_add(size=1, location=(0, 3.2, 2.0))
building = bpy.context.object
building.name = "CairoFacade_Blockout"
building.dimensions = (5.0, 1.1, 4.0)
bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
building.data.materials.append(limestone)

# ELTWINS gold marker.
bpy.ops.mesh.primitive_uv_sphere_add(segments=24, ring_count=12, radius=0.55, location=(0, 0.2, 1.0))
marker = bpy.context.object
marker.name = "ELTWINS_AssetPipeline_Marker"
marker.data.materials.append(gold)

# Camera and lighting for inspectable scene.
bpy.ops.object.light_add(type="AREA", location=(1.5, -3.0, 7.0))
light = bpy.context.object
light.name = "Cairo_KeyLight"
light.data.energy = 900
light.data.shape = "DISK"
light.data.size = 6.0

bpy.ops.object.camera_add(location=(9, -13, 8))
camera = bpy.context.object
camera.name = "Cairo_Overview_Camera"
direction = Vector((0, 1, 1.2)) - camera.location
camera.rotation_euler = direction.to_track_quat("-Z", "Y").to_euler()
camera.data.lens = 48
bpy.context.scene.camera = camera

# Select all mesh objects for clean GLB export.
bpy.ops.object.select_all(action="DESELECT")
for obj in bpy.context.scene.objects:
    if obj.type == "MESH":
        obj.select_set(True)
bpy.context.view_layer.objects.active = ground

out = os.path.abspath("build/blender/cairo_shadows_blender_smoke_test.glb")
os.makedirs(os.path.dirname(out), exist_ok=True)
bpy.ops.export_scene.gltf(filepath=out, export_format="GLB", use_selection=True)
print("BLENDER_GLTF_EXPORT_OK:", out)
