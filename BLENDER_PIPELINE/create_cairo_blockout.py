# Blender Python script — CAIRO SHADOWS greybox street
# Run inside Blender: Scripting workspace > Open > Run Script.
# Generates editable placeholder geometry only; not final art.

import bpy
from mathutils import Vector

# Start with an empty scene.
bpy.ops.object.select_all(action='SELECT')
bpy.ops.object.delete(use_global=False)

def material(name, color, roughness=0.8, metallic=0.0):
    mat = bpy.data.materials.new(name)
    mat.diffuse_color = (*color, 1.0)
    mat.use_nodes = True
    bsdf = mat.node_tree.nodes.get("Principled BSDF")
    if bsdf:
        bsdf.inputs["Base Color"].default_value = (*color, 1.0)
        bsdf.inputs["Roughness"].default_value = roughness
        bsdf.inputs["Metallic"].default_value = metallic
    return mat

asphalt = material("MAT_Asphalt_Blockout", (0.075, 0.085, 0.095))
sidewalk = material("MAT_Sidewalk_Concrete", (0.32, 0.31, 0.29))
concrete = material("MAT_Building_Concrete", (0.42, 0.39, 0.35))
dark = material("MAT_Window_Dark", (0.035, 0.055, 0.07), 0.35)
paint = material("MAT_Road_Marking", (0.78, 0.72, 0.55))

def cube(name, location, scale, mat, bevel=0.0):
    bpy.ops.mesh.primitive_cube_add(size=1, location=location)
    obj = bpy.context.object
    obj.name = name
    obj.dimensions = scale
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    if mat:
        obj.data.materials.append(mat)
    if bevel > 0:
        mod = obj.modifiers.new("Small_Edge_Bevel", "BEVEL")
        mod.width = bevel
        mod.segments = 2
        obj.modifiers.new("Weighted_Normals", "WEIGHTED_NORMAL")
    return obj

# Street and sidewalks. Blender units are treated as meters.
cube("ENV_Road_Main", (0, 0, -0.12), (12, 70, 0.24), asphalt)
cube("ENV_Sidewalk_Left", (-7.2, 0, 0.02), (2.4, 70, 0.32), sidewalk)
cube("ENV_Sidewalk_Right", (7.2, 0, 0.02), (2.4, 70, 0.32), sidewalk)

# Broken center-line markings.
for i in range(14):
    y = -32 + i * 5
    cube("ENV_Road_Marking_{:02d}".format(i+1), (0, y, 0.012), (0.12, 2.2, 0.025), paint)

# Simple blockout buildings on both sides of the street.
for side in (-1, 1):
    for i in range(6):
        y = -27 + i * 11
        width = 5.5 + (i % 2) * 1.2
        depth = 8.0
        height = 8.0 + (i % 3) * 2.0
        x = side * (10.5 + width * 0.5)
        cube(
            "ENV_Building_S{}_{}".format("L" if side < 0 else "R", i+1),
            (x, y, height * 0.5),
            (width, depth, height),
            concrete,
            bevel=0.06
        )
        # Recess-like dark window placeholders on the street-facing facade.
        facade_x = x - side * (width * 0.5 + 0.015)
        for floor in range(1, max(2, int(height // 3))):
            for col in range(2):
                wy = y - 1.7 + col * 3.4
                wz = floor * 2.6
                cube(
                    "ENV_Window_S{}_{}_F{}_C{}".format(side, i, floor, col),
                    (facade_x, wy, wz),
                    (0.06, 1.1, 1.45),
                    dark
                )

# Basic lighting and camera for a quick viewport preview.
bpy.ops.object.light_add(type='AREA', location=(0, -8, 24))
key = bpy.context.object
key.name = "LIGHT_Blockout_Key"
key.data.energy = 3500
key.data.shape = 'DISK'
key.data.size = 18

bpy.ops.object.camera_add(location=(25, -38, 27))
camera = bpy.context.object
camera.name = "CAM_Blockout_Overview"
direction = Vector((0, 0, 3)) - camera.location
camera.rotation_euler = direction.to_track_quat('-Z', 'Y').to_euler()
camera.data.lens = 38
bpy.context.scene.camera = camera

# Select nothing; leave a clean editable scene.
bpy.ops.object.select_all(action='DESELECT')
print("CAIRO SHADOWS blockout generated. Save as ENV_CairoStreet_Blockout_v001.blend")
