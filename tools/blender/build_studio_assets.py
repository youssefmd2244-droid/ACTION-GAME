# Self-authored CC0 procedural studio assets. Run with Blender background mode.
import bpy, math, os, random
from mathutils import Euler

OUT = os.path.join(os.getcwd(), "assets", "generated")
os.makedirs(OUT, exist_ok=True)
random.seed(2244)

def reset():
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.object.delete(use_global=False)
    for datablocks in (bpy.data.meshes, bpy.data.materials, bpy.data.armatures, bpy.data.actions, bpy.data.images):
        for item in list(datablocks):
            if item.users == 0:
                datablocks.remove(item)

def make_pbr(name, color, roughness):
    mat = bpy.data.materials.new(name)
    mat.diffuse_color = (*color, 1)
    mat.use_nodes = True
    nodes, links = mat.node_tree.nodes, mat.node_tree.links
    bsdf = nodes.get("Principled BSDF")
    bsdf.inputs["Base Color"].default_value = (*color, 1)
    bsdf.inputs["Roughness"].default_value = roughness
    # Authored seamless micro-variation maps, packed into the exported GLB.
    img = bpy.data.images.new(name + "_albedo_CC0", width=64, height=64, alpha=False)
    pixels = []
    for y in range(64):
        for x in range(64):
            n = random.uniform(0.88, 1.12)
            pixels.extend((min(1, color[0]*n), min(1, color[1]*n), min(1, color[2]*n), 1))
    img.pixels = pixels
    img.pack()
    tex = nodes.new("ShaderNodeTexImage")
    tex.image = img
    links.new(tex.outputs["Color"], bsdf.inputs["Base Color"])
    rough = bpy.data.images.new(name + "_roughness_CC0", width=64, height=64, alpha=False)
    rp = []
    for y in range(64):
        for x in range(64):
            n = random.uniform(max(0, roughness-0.12), min(1, roughness+0.12))
            rp.extend((n,n,n,1))
    rough.pixels = rp
    rough.pack()
    rt = nodes.new("ShaderNodeTexImage")
    rt.image = rough
    links.new(rt.outputs["Color"], bsdf.inputs["Roughness"])
    return mat

def add_uv(name, loc, scale, mat, bone=None, groups=None):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=12, ring_count=8, location=loc)
    obj = bpy.context.object
    obj.name = name
    obj.scale = scale
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    obj.data.materials.append(mat)
    if bone and groups is not None:
        vg = obj.vertex_groups.new(name=bone)
        vg.add(list(range(len(obj.data.vertices))), 1.0, "REPLACE")
    return obj

def add_capsule_part(name, a, b, radius, mat, bone, objects):
    mid = (a[0]+b[0])/2, (a[1]+b[1])/2, (a[2]+b[2])/2
    vec = (b[0]-a[0], b[1]-a[1], b[2]-a[2])
    length = math.sqrt(sum(v*v for v in vec))
    bpy.ops.mesh.primitive_cylinder_add(vertices=12, radius=radius, depth=length, location=mid)
    obj = bpy.context.object
    obj.name = name
    obj.rotation_mode = "QUATERNION"
    from mathutils import Vector
    obj.rotation_quaternion = Vector((0,0,1)).rotation_difference(Vector(vec))
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    obj.data.materials.append(mat)
    vg = obj.vertex_groups.new(name=bone)
    vg.add(list(range(len(obj.data.vertices))), 1.0, "REPLACE")
    objects.append(obj)

def build_character():
    reset()
    cloth = make_pbr("Runner_Cloth_PBR_CC0", (0.16,0.19,0.24), 0.82)
    skin = make_pbr("Runner_Skin_PBR_CC0", (0.55,0.34,0.23), 0.72)
    shoe = make_pbr("Runner_Boots_PBR_CC0", (0.035,0.045,0.055), 0.68)
    pieces = []
    pieces.append(add_uv("Torso", (0,0,1.82), (0.43,0.28,0.63), cloth, "spine"))
    pieces.append(add_uv("Head", (0,0,2.62), (0.24,0.23,0.30), skin, "head"))
    pieces.append(add_uv("Pelvis", (0,0,1.12), (0.34,0.25,0.27), cloth, "root"))
    for side, suffix in [(-1,"L"),(1,"R")]:
        pieces.append(add_uv("Hand_"+suffix, (side*0.73,0,1.42), (0.13,0.13,0.18), skin, "upper_arm."+suffix))
        add_capsule_part("Arm_"+suffix, (side*0.38,0,2.20), (side*0.70,0,1.48), 0.13, cloth, "upper_arm."+suffix, pieces)
        add_capsule_part("Leg_"+suffix, (side*0.18,0,1.05), (side*0.22,0,0.24), 0.17, cloth, "thigh."+suffix, pieces)
        pieces.append(add_uv("Boot_"+suffix, (side*0.22,-0.09,0.12), (0.18,0.30,0.13), shoe, "thigh."+suffix))
    bpy.ops.object.select_all(action="DESELECT")
    for obj in pieces:
        obj.select_set(True)
    bpy.context.view_layer.objects.active = pieces[0]
    bpy.ops.object.join()
    body = bpy.context.object
    body.name = "CairoRunner_Mesh"
    bpy.context.scene.cursor.location = (0,0,0)
    bpy.ops.object.origin_set(type="ORIGIN_CURSOR")
    arm_data = bpy.data.armatures.new("CairoRunner_Rig")
    rig = bpy.data.objects.new("CairoRunner_Rig", arm_data)
    bpy.context.collection.objects.link(rig)
    bpy.context.view_layer.objects.active = rig
    rig.select_set(True)
    bpy.ops.object.mode_set(mode="EDIT")
    bones = [
        ("root",(0,0,0),(0,0,1.1),None),
        ("spine",(0,0,1.1),(0,0,2.3),"root"),
        ("head",(0,0,2.3),(0,0,2.9),"spine"),
        ("upper_arm.L",(-0.30,0,2.15),(-0.72,0,1.45),"spine"),
        ("upper_arm.R",(0.30,0,2.15),(0.72,0,1.45),"spine"),
        ("thigh.L",(-0.16,0,1.1),(-0.22,0,0.15),"root"),
        ("thigh.R",(0.16,0,1.1),(0.22,0,0.15),"root"),
    ]
    for name, head, tail, parent in bones:
        bone = arm_data.edit_bones.new(name)
        bone.head, bone.tail = head, tail
        if parent:
            bone.parent = arm_data.edit_bones[parent]
    bpy.ops.object.mode_set(mode="OBJECT")
    mod = body.modifiers.new("Runner_Armature", "ARMATURE")
    mod.object = rig
    body.parent = rig
    rig.animation_data_create()
    for action_name, walk in [("Idle",False),("Walk",True)]:
        action = bpy.data.actions.new(action_name)
        rig.animation_data.action = action
        for frame in (1, 7, 13 if walk else 25):
            bpy.context.scene.frame_set(frame)
            for bone_name in ("upper_arm.L","upper_arm.R","thigh.L","thigh.R","spine"):
                pb = rig.pose.bones[bone_name]
                pb.rotation_mode = "XYZ"
                phase = math.sin((frame-1) * (math.pi/6 if walk else math.pi/12))
                if walk:
                    if bone_name == "thigh.L": pb.rotation_euler.x = phase * 0.55
                    elif bone_name == "thigh.R": pb.rotation_euler.x = -phase * 0.55
                    elif bone_name == "upper_arm.L": pb.rotation_euler.x = -phase * 0.35
                    elif bone_name == "upper_arm.R": pb.rotation_euler.x = phase * 0.35
                    elif bone_name == "spine": pb.rotation_euler.z = phase * 0.025
                else:
                    pb.rotation_euler.x = phase * (0.025 if bone_name == "spine" else 0.01)
                pb.keyframe_insert(data_path="rotation_euler", frame=frame, group=bone_name)
        action.frame_range = (1, 13 if walk else 25)
        action.use_fake_user = True
        rig.animation_data.action = None
        track = rig.animation_data.nla_tracks.new()
        track.name = action_name
        track.strips.new(action_name, int(action.frame_range[0]), action)
    bpy.context.scene.frame_start, bpy.context.scene.frame_end = 1, 25
    bpy.ops.object.select_all(action="DESELECT")
    rig.select_set(True); body.select_set(True)
    bpy.context.view_layer.objects.active = rig
    path = os.path.join(OUT, "cairo_runner.glb")
    bpy.ops.export_scene.gltf(filepath=path, export_format="GLB", use_selection=True, export_animations=True, export_nla_strips=True, export_skins=True, export_materials="EXPORT")
    return path

def build_facade():
    reset()
    plaster = make_pbr("Cairo_Limestone_PBR_CC0", (0.43,0.34,0.24), 0.92)
    glass = make_pbr("Cairo_Window_Glass_PBR_CC0", (0.035,0.10,0.15), 0.18)
    metal = make_pbr("Cairo_Dark_Metal_PBR_CC0", (0.055,0.065,0.075), 0.48)
    def cube(name, loc, scale, mat):
        bpy.ops.mesh.primitive_cube_add(size=1, location=loc)
        o=bpy.context.object; o.name=name; o.dimensions=scale
        bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
        o.data.materials.append(mat)
        return o
    cube("Modular_Cairo_Facade",(0,0,5),(8,1.2,10),plaster)
    for floor in range(3):
        for col in range(3):
            x=-2.5+col*2.5; z=2.2+floor*2.8
            cube("Window_Glass",(x,-0.64,z),(1.25,0.08,1.5),glass)
            cube("Window_Frame",(x,-0.72,z),(1.42,0.07,1.68),metal)
            cube("Balcony_Slab",(x,-1.05,z-0.95),(1.8,0.65,0.12),metal)
    cube("Shop_Shutter",(0,-0.68,0.85),(3.2,0.08,1.7),metal)
    bpy.ops.object.select_all(action="SELECT")
    path=os.path.join(OUT,"cairo_facade.glb")
    bpy.ops.export_scene.gltf(filepath=path, export_format="GLB", use_selection=True, export_materials="EXPORT")
    return path

if __name__ == "__main__":
    character=build_character()
    facade=build_facade()
    print("STUDIO_ASSETS_READY", character, facade)
