"""Blender background script: clean TripoSR OBJ, create a draft humanoid rig/actions, export GLB."""
import argparse, bpy, sys
from pathlib import Path
from mathutils import Vector

def arguments():
    argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    p = argparse.ArgumentParser()
    p.add_argument("--input", required=True)
    p.add_argument("--output", required=True)
    p.add_argument("--character", default="hero")
    return p.parse_args(argv)

def import_obj(path):
    if hasattr(bpy.ops.wm, "obj_import"):
        bpy.ops.wm.obj_import(filepath=path)
    else:
        bpy.ops.import_scene.obj(filepath=path)

def make_rig(meshes):
    data = bpy.data.armatures.new("Hero_Armature")
    arm = bpy.data.objects.new("Hero_Rig", data)
    bpy.context.collection.objects.link(arm)
    bpy.context.view_layer.objects.active = arm
    arm.select_set(True)
    bpy.ops.object.mode_set(mode="EDIT")
    bones = {}
    def bone(name, head, tail, parent=None, deform=True):
        b = data.edit_bones.new(name)
        b.head, b.tail, b.use_deform = head, tail, deform
        if parent: b.parent = bones[parent]
        bones[name] = b
    bone("root",(0,0,0),(0,0,.12),deform=False)
    bone("pelvis",(0,0,.88),(0,0,1.02),"root")
    bone("spine",(0,0,1.02),(0,0,1.22),"pelvis")
    bone("chest",(0,0,1.22),(0,0,1.42),"spine")
    bone("neck",(0,0,1.42),(0,0,1.53),"chest")
    bone("head",(0,0,1.53),(0,0,1.76),"neck")
    for side, sign in (("L",-1),("R",1)):
        bone(f"clavicle.{side}",(0,0,1.39),(sign*.23,0,1.38),"chest")
        bone(f"upper_arm.{side}",(sign*.23,0,1.38),(sign*.39,0,1.14),f"clavicle.{side}")
        bone(f"forearm.{side}",(sign*.39,0,1.14),(sign*.47,-.015,.96),f"upper_arm.{side}")
        bone(f"hand.{side}",(sign*.47,-.015,.96),(sign*.49,-.06,.88),f"forearm.{side}")
        bone(f"thigh.{side}",(sign*.12,0,.91),(sign*.14,0,.52),"pelvis")
        bone(f"shin.{side}",(sign*.14,0,.52),(sign*.14,0,.12),f"thigh.{side}")
        bone(f"foot.{side}",(sign*.14,0,.12),(sign*.14,-.18,.07),f"shin.{side}")
    bpy.ops.object.mode_set(mode="OBJECT")
    bpy.ops.object.select_all(action="DESELECT")
    for ob in meshes: ob.select_set(True)
    bpy.context.view_layer.objects.active = meshes[0]
    if len(meshes) > 1: bpy.ops.object.join()
    mesh = meshes[0]
    mesh.name = "Hero_Body"
    bpy.context.view_layer.update()
    bounds = [mesh.matrix_world @ Vector(c) for c in mesh.bound_box]
    lo = Vector((min(v.x for v in bounds),min(v.y for v in bounds),min(v.z for v in bounds)))
    hi = Vector((max(v.x for v in bounds),max(v.y for v in bounds),max(v.z for v in bounds)))
    h = max(hi.z-lo.z,1e-4)
    mesh.location -= Vector(((lo.x+hi.x)*.5,(lo.y+hi.y)*.5,lo.z))
    mesh.scale = (1.76/h,)*3
    bpy.ops.object.transform_apply(location=True,rotation=True,scale=True)
    for poly in mesh.data.polygons: poly.use_smooth = True
    bpy.ops.object.select_all(action="DESELECT")
    mesh.select_set(True); arm.select_set(True)
    bpy.context.view_layer.objects.active = arm
    bpy.ops.object.parent_set(type="ARMATURE_AUTO")
    if not mesh.vertex_groups:
        raise RuntimeError("Automatic skinning created no vertex groups; inspect mesh and retry.")
    return arm, mesh

def add_action(arm, name, keys):
    bpy.ops.object.select_all(action="DESELECT")
    arm.select_set(True); bpy.context.view_layer.objects.active = arm
    bpy.ops.object.mode_set(mode="POSE")
    for pb in arm.pose.bones: pb.rotation_mode = "XYZ"
    action = bpy.data.actions.new(name)
    arm.animation_data_create(); arm.animation_data.action = action
    for frame, values in keys:
        for bone_name, rotation in values.items():
            pb = arm.pose.bones.get(bone_name)
            if pb:
                pb.rotation_euler = rotation
                pb.keyframe_insert(data_path="rotation_euler",frame=frame,group=bone_name)
    bpy.ops.object.mode_set(mode="OBJECT")
    track = arm.animation_data.nla_tracks.new()
    track.name = name
    strip = track.strips.new(name,1,action)
    strip.name = name
    arm.animation_data.action = None

def build_animations(arm):
    def pose(al=0,ar=0,ll=0,lr=0,sp=0):
        return {"upper_arm.L":(al,0,0),"upper_arm.R":(ar,0,0),
                "thigh.L":(ll,0,0),"thigh.R":(lr,0,0),"spine":(sp,0,0)}
    add_action(arm,"idle",[(1,pose()),(20,pose(sp=.025)),(40,pose())])
    add_action(arm,"walk",[(1,pose(.35,-.35,-.42,.42)),(11,pose(-.35,.35,.42,-.42)),(21,pose(.35,-.35,-.42,.42))])
    add_action(arm,"run",[(1,pose(.7,-.7,-.75,.75)),(8,pose(-.7,.7,.75,-.75)),(15,pose(.7,-.7,-.75,.75))])
    add_action(arm,"melee_1",[(1,pose()),(6,pose(ar=-1.15,sp=-.12)),(12,pose(ar=.35,sp=.08)),(18,pose())])
    add_action(arm,"hit_react",[(1,pose()),(5,pose(al=-.5,ar=.5,sp=.18)),(12,pose())])

def main():
    args = arguments()
    bpy.ops.object.select_all(action="SELECT"); bpy.ops.object.delete(use_global=False)
    import_obj(str(Path(args.input).resolve()))
    meshes = [o for o in bpy.context.scene.objects if o.type == "MESH"]
    if not meshes: raise RuntimeError("No mesh found in TripoSR OBJ.")
    arm, mesh = make_rig(meshes)
    build_animations(arm)
    bpy.ops.object.select_all(action="DESELECT")
    arm.select_set(True); mesh.select_set(True)
    bpy.context.view_layer.objects.active = arm
    Path(args.output).parent.mkdir(parents=True,exist_ok=True)
    bpy.ops.export_scene.gltf(filepath=str(Path(args.output).resolve()),export_format="GLB",
        use_selection=True,export_apply=True,export_animations=True,
        export_nla_strips=True,export_skins=True,export_materials="EXPORT")
    print("Exported draft humanoid GLB:",args.output)

if __name__ == "__main__": main()
