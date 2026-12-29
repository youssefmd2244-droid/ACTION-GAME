# Blender Python — CAIRO SHADOWS hero duo greybox
# Creates editable, unrigged placeholder mannequins for Yusuf and Togeet.
# Run in Blender: Scripting workspace > Open > Run Script.
# This is NOT a final character model, facial likeness, rig, or animation asset.

import bpy
from mathutils import Vector

# Clear scene objects only; keep the file's datablocks/materials available.
bpy.ops.object.select_all(action='SELECT')
bpy.ops.object.delete(use_global=False)

def mat(name, color, roughness=0.78, metallic=0.0):
    m = bpy.data.materials.get(name) or bpy.data.materials.new(name)
    m.diffuse_color = (*color, 1.0)
    m.use_nodes = True
    bsdf = m.node_tree.nodes.get("Principled BSDF")
    if bsdf:
        bsdf.inputs["Base Color"].default_value = (*color, 1.0)
        bsdf.inputs["Roughness"].default_value = roughness
        bsdf.inputs["Metallic"].default_value = metallic
    return m

BURGUNDY = mat("MAT_Yusuf_Burgundy", (0.22, 0.025, 0.065))
BURGUNDY_DARK = mat("MAT_Yusuf_Shadow", (0.075, 0.012, 0.025))
WHITE = mat("MAT_Togeet_White_Mask", (0.82, 0.82, 0.78), 0.92)
BLACK = mat("MAT_Tactical_Black", (0.025, 0.032, 0.04))
DARK_GREY = mat("MAT_Tactical_Grey", (0.09, 0.105, 0.12))
SKIN = mat("MAT_Skin_Blockout", (0.42, 0.25, 0.18))
HAIR = mat("MAT_Black_Hair", (0.012, 0.012, 0.015))
EYE = mat("MAT_Mask_Eye_Openings", (0.003, 0.004, 0.006))
SOLE = mat("MAT_Boot_Sole", (0.012, 0.012, 0.014))

def assign(obj, material):
    obj.data.materials.append(material)
    return obj

def sphere(name, loc, scale, material, collection=None, segments=20, rings=12):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=segments, ring_count=rings, radius=1, location=loc)
    o = bpy.context.object
    o.name = name
    o.scale = scale
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    assign(o, material)
    return o

def box(name, loc, dims, material, bevel=0.06):
    bpy.ops.mesh.primitive_cube_add(size=1, location=loc)
    o = bpy.context.object
    o.name = name
    o.dimensions = dims
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    assign(o, material)
    if bevel:
        b = o.modifiers.new("Bevel_Soft_Edges", "BEVEL")
        b.width = bevel
        b.segments = 3
        o.modifiers.new("Weighted_Normals", "WEIGHTED_NORMAL")
    return o

def link_segment(name, a, b, radius, material):
    a, b = Vector(a), Vector(b)
    delta = b - a
    mid = (a + b) * 0.5
    bpy.ops.mesh.primitive_cylinder_add(vertices=16, radius=radius, depth=delta.length, location=mid)
    o = bpy.context.object
    o.name = name
    o.rotation_euler = delta.to_track_quat('Z', 'Y').to_euler()
    assign(o, material)
    bevel = o.modifiers.new("Segment_Bevel", "BEVEL")
    bevel.width = min(radius * 0.25, 0.045)
    bevel.segments = 2
    o.modifiers.new("Weighted_Normals", "WEIGHTED_NORMAL")
    sphere(name + "_JointA", a, (radius, radius, radius), material, segments=12, rings=8)
    sphere(name + "_JointB", b, (radius, radius, radius), material, segments=12, rings=8)
    return o

def make_hero(prefix, x, masked=False):
    # Coordinates are local to the hero's centerline; total height about 1.8 m.
    cloth = BLACK if masked else BURGUNDY
    trim = DARK_GREY if masked else BURGUNDY_DARK
    # Legs and footwear
    for side, sx in (("L", -0.19), ("R", 0.19)):
        hip = (x + sx, 0, 0.98)
        knee = (x + sx * 1.05, 0.015, 0.56)
        ankle = (x + sx * 1.05, 0, 0.16)
        link_segment(prefix + "_" + side + "_Thigh", hip, knee, 0.105, cloth)
        link_segment(prefix + "_" + side + "_Shin", knee, ankle, 0.075, trim)
        box(prefix + "_" + side + "_Boot", (x + sx * 1.05, -0.075, 0.09), (0.19, 0.34, 0.16), SOLE, 0.035)
    # Torso, waist, shoulders
    box(prefix + "_Torso", (x, 0, 1.34), (0.56, 0.31, 0.62), cloth, 0.12)
    box(prefix + "_Waist", (x, 0, 1.02), (0.42, 0.28, 0.16), trim, 0.045)
    sphere(prefix + "_Neck", (x, 0, 1.70), (0.105, 0.105, 0.12), SKIN if not masked else BLACK)
    # Arms angled slightly down and away from body
    for side, sx in (("L", -1), ("R", 1)):
        shoulder = (x + sx * 0.31, 0, 1.55)
        elbow = (x + sx * 0.43, -0.005, 1.27)
        wrist = (x + sx * 0.46, -0.025, 1.02)
        link_segment(prefix + "_" + side + "_UpperArm", shoulder, elbow, 0.085, cloth)
        link_segment(prefix + "_" + side + "_Forearm", elbow, wrist, 0.068, trim)
        sphere(prefix + "_" + side + "_Glove", (x + sx * 0.46, -0.04, 0.94), (0.075, 0.07, 0.09), BLACK if masked else SKIN)
    # Head silhouette
    sphere(prefix + "_Head", (x, 0, 1.84), (0.145, 0.14, 0.19), WHITE if masked else SKIN)
    if masked:
        # White full-face mask with a dark eye slit; identity marker only, not final mask topology.
        box(prefix + "_Mask_Eye_Slit", (x, -0.132, 1.88), (0.19, 0.018, 0.045), EYE, 0.012)
        sphere(prefix + "_Mask_Crown", (x, 0.005, 1.98), (0.15, 0.145, 0.07), WHITE)
        # Hood/cowl silhouette
        sphere(prefix + "_Hood_Back", (x, 0.075, 1.82), (0.17, 0.13, 0.20), BLACK)
        sphere(prefix + "_Mask_Front", (x, -0.105, 1.84), (0.137, 0.055, 0.17), WHITE)
        box(prefix + "_Mask_Eye_Slit_Front", (x, -0.158, 1.88), (0.16, 0.012, 0.035), EYE, 0.008)
    else:
        # Curly-hair placeholder made from small dark curls; no generated facial features.
        sphere(prefix + "_Hair_Base", (x, 0.005, 1.97), (0.16, 0.15, 0.105), HAIR)
        for row, z in enumerate((1.99, 2.045)):
            for i in range(9):
                import math
                angle = (i / 9.0) * math.tau
                cx = x + math.cos(angle) * 0.115
                cy = math.sin(angle) * 0.115
                sphere(prefix + "_Curl_%02d_%02d" % (row, i), (cx, cy, z), (0.045, 0.045, 0.045), HAIR, segments=12, rings=8)
        # Burgundy lapel placeholders
        box(prefix + "_Lapel_L", (x - 0.105, -0.166, 1.48), (0.09, 0.025, 0.24), trim, 0.018).rotation_euler[1] = -0.18
        box(prefix + "_Lapel_R", (x + 0.105, -0.166, 1.48), (0.09, 0.025, 0.24), trim, 0.018).rotation_euler[1] = 0.18
    # Ground marker and readable label
    box(prefix + "_Footing", (x, 0, -0.035), (0.85, 0.7, 0.07), DARK_GREY, 0.025)
    bpy.ops.object.text_add(location=(x - 0.42, -0.42, 0.02), rotation=(0, 0, 0))
    label = bpy.context.object
    label.name = prefix + "_Label"
    label.data.body = "TOGEET" if masked else "YOUSSEF"
    label.data.size = 0.16
    label.data.extrude = 0.002
    assign(label, WHITE if masked else BURGUNDY)

make_hero("CHR_Youssef_Blockout", -1.35, masked=False)
make_hero("CHR_Togeet_Blockout", 1.35, masked=True)

# Neutral studio preview lighting and camera.
world = bpy.context.scene.world
if world:
    world.color = (0.08, 0.08, 0.08)
bpy.ops.object.light_add(type='AREA', location=(0, -5, 5))
key = bpy.context.object
key.name = "LIGHT_Hero_Key"
key.data.energy = 900
key.data.shape = 'DISK'
key.data.size = 5
bpy.ops.object.light_add(type='AREA', location=(3, 2, 3.5))
fill = bpy.context.object
fill.name = "LIGHT_Hero_Fill"
fill.data.energy = 500
fill.data.size = 4
bpy.ops.object.camera_add(location=(0, -7.5, 2.65))
camera = bpy.context.object
camera.name = "CAM_Hero_Duo_Preview"
direction = Vector((0, 0, 1.0)) - camera.location
camera.rotation_euler = direction.to_track_quat('-Z', 'Y').to_euler()
camera.data.lens = 48
bpy.context.scene.camera = camera
bpy.context.scene.render.resolution_x = 1400
bpy.context.scene.render.resolution_y = 900
bpy.context.scene.render.resolution_percentage = 100

bpy.ops.object.select_all(action='DESELECT')
print("CAIRO SHADOWS hero duo greybox generated. Save as CHR_HeroDuo_Blockout_v001.blend")
