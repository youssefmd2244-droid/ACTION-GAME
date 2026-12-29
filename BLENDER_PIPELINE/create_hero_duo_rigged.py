# Blender background pipeline: rigged CAIRO SHADOWS hero duo.
# Generates separate editable Blender rigs, looping actions and Unreal-ready FBX files.
import bpy, math, os
from mathutils import Vector

OUT = os.environ.get("CAIRO_ASSET_OUT", "build/blender/rigged")
os.makedirs(OUT, exist_ok=True)

def clear_scene():
    bpy.ops.object.select_all(action='SELECT')
    bpy.ops.object.delete(use_global=False)

def material(name, color, rough=0.72, metal=0.0):
    m=bpy.data.materials.new(name); m.diffuse_color=(*color,1)
    m.use_nodes=True
    bs=m.node_tree.nodes.get("Principled BSDF")
    if bs:
        bs.inputs["Base Color"].default_value=(*color,1)
        bs.inputs["Roughness"].default_value=rough
        bs.inputs["Metallic"].default_value=metal
    return m

BURGUNDY=material("MAT_Youssef_Burgundy",(0.22,0.025,0.06))
DARK=material("MAT_Tactical_Black",(0.018,0.024,0.032))
WHITE=material("MAT_Togeet_Mask",(0.82,0.83,0.80))
SKIN=material("MAT_Skin_Stylized",(0.42,0.25,0.18))
HAIR=material("MAT_Hair_Black",(0.012,0.012,0.015))
METAL=material("MAT_Gunmetal",(0.07,0.085,0.10),0.32,0.72)

BONES={
 "root":((0,0,0.08),(0,0,0.98),None),
 "pelvis":((0,0,0.92),(0,0,1.12),"root"),
 "spine":((0,0,1.08),(0,0,1.52),"pelvis"),
 "chest":((0,0,1.42),(0,0,1.63),"spine"),
 "neck":((0,0,1.60),(0,0,1.72),"chest"),
 "head":((0,0,1.70),(0,0,2.02),"neck"),
 "upper_arm.L":((-.30,0,1.53),(-.43,0,1.27),"chest"),
 "lower_arm.L":((-.43,0,1.27),(-.47,-.02,1.02),"upper_arm.L"),
 "hand.L":((-.47,-.02,1.02),(-.47,-.08,.93),"lower_arm.L"),
 "upper_arm.R":((.30,0,1.53),(.43,0,1.27),"chest"),
 "lower_arm.R":((.43,0,1.27),(.47,-.02,1.02),"upper_arm.R"),
 "hand.R":((.47,-.02,1.02),(.47,-.08,.93),"lower_arm.R"),
 "thigh.L":((-.18,0,1.00),(-.19,0,.55),"pelvis"),
 "calf.L":((-.19,0,.55),(-.19,0,.16),"thigh.L"),
 "foot.L":((-.19,0,.16),(-.19,-.22,.10),"calf.L"),
 "thigh.R":((.18,0,1.00),(.19,0,.55),"pelvis"),
 "calf.R":((.19,0,.55),(.19,0,.16),"thigh.R"),
 "foot.R":((.19,0,.16),(.19,-.22,.10),"calf.R"),
}

def make_armature(prefix, x):
    data=bpy.data.armatures.new(prefix+"_Skeleton")
    arm=bpy.data.objects.new(prefix+"_Armature",data)
    bpy.context.collection.objects.link(arm); arm.location=(x,0,0)
    bpy.context.view_layer.objects.active=arm; arm.select_set(True)
    bpy.ops.object.mode_set(mode='EDIT')
    for name,(a,b,parent) in BONES.items():
        bone=data.edit_bones.new(name)
        bone.head=a; bone.tail=b
        if parent: bone.parent=data.edit_bones.get(parent)
        bone.use_connect=False
    bpy.ops.object.mode_set(mode='OBJECT'); arm.select_set(False)
    return arm

def mesh_part(name, kind, loc, scale, mat, bone, arm, bevel=0.0):
    if kind=="sphere":
        bpy.ops.mesh.primitive_uv_sphere_add(segments=20, ring_count=12, radius=1, location=loc)
    else:
        bpy.ops.mesh.primitive_cube_add(size=1, location=loc)
    obj=bpy.context.object; obj.name=name; obj.scale=scale
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    obj.data.materials.append(mat)
    if bevel and kind=="cube":
        mod=obj.modifiers.new("Soft tailoring edges","BEVEL"); mod.width=bevel; mod.segments=3
        obj.modifiers.new("Weighted normals","WEIGHTED_NORMAL")
    group=obj.vertex_groups.new(name=bone)
    group.add([v.index for v in obj.data.vertices],1.0,'REPLACE')
    mod=obj.modifiers.new("Armature Deform","ARMATURE"); mod.object=arm
    return obj

def pose_action(arm,name,style):
    bpy.context.view_layer.objects.active=arm
    bpy.ops.object.mode_set(mode='POSE')
    for p in arm.pose.bones:
        p.rotation_mode='XYZ'; p.rotation_euler=(0,0,0); p.location=(0,0,0)
    arm.animation_data_create()
    arm.animation_data.action=bpy.data.actions.new(prefix_safe(arm.name)+"_"+name)
    scene=bpy.context.scene; scene.frame_start=1; scene.frame_end=25
    frames=(1,7,13,19,25) if style!="idle" else (1,13,25)
    for f in frames:
        scene.frame_set(f)
        phase=(f-1)/24.0*math.tau
        if style=="idle":
            arm.pose.bones["spine"].rotation_euler[1]=math.sin(phase)*0.025
            arm.pose.bones["head"].rotation_euler[1]=math.sin(phase+0.6)*0.018
            arm.pose.bones["root"].location[2]=abs(math.sin(phase))*0.012
        else:
            speed=1.0 if style=="walk" else 1.55
            swing=math.sin(phase*2.0)*speed
            arm.pose.bones["thigh.L"].rotation_euler[1]=swing*0.48
            arm.pose.bones["thigh.R"].rotation_euler[1]=-swing*0.48
            arm.pose.bones["calf.L"].rotation_euler[1]=max(0,-swing)*0.62
            arm.pose.bones["calf.R"].rotation_euler[1]=max(0,swing)*0.62
            arm.pose.bones["upper_arm.L"].rotation_euler[1]=-swing*0.22
            arm.pose.bones["upper_arm.R"].rotation_euler[1]=swing*0.22
            arm.pose.bones["root"].location[2]=abs(math.sin(phase*2))*0.035*speed
        for p in arm.pose.bones:
            p.keyframe_insert(data_path="rotation_euler",frame=f,group=p.name)
        arm.pose.bones["root"].keyframe_insert(data_path="location",frame=f,group="root")
    bpy.ops.object.mode_set(mode='OBJECT')
    action=arm.animation_data.action
    action.name=prefix_safe(arm.name)+"_"+name
    action.use_fake_user=True
    return action

def prefix_safe(s): return s.replace("_Armature","")

def build_hero(prefix,x,masked):
    arm=make_armature(prefix,x)
    cloth=DARK if masked else BURGUNDY
    trim=METAL if masked else material("MAT_Burgundy_Trim",(0.075,0.008,0.022))
    parts=[]
    def add(name, kind, loc, scale, mat, bone, bevel=0.0):
        parts.append(mesh_part(name, kind, loc, scale, mat, bone, arm, bevel))
    add(prefix+"_Torso","cube",(x,0,1.34),(.58,.34,.62),cloth,"spine",.11)
    add(prefix+"_Pelvis","cube",(x,0,1.00),(.43,.30,.20),trim,"pelvis",.05)
    add(prefix+"_Neck","sphere",(x,0,1.66),(.11,.11,.12),SKIN if not masked else DARK,"neck")
    add(prefix+"_Head","sphere",(x,0,1.84),(.15,.145,.20),SKIN if not masked else WHITE,"head")
    if masked:
        add(prefix+"_Mask_Front","cube",(x,-.132,1.84),(.24,.055,.29),WHITE,"head",.07)
        add(prefix+"_Mask_Eye_Slit","cube",(x,-.164,1.89),(.19,.012,.035),DARK,"head",.008)
        add(prefix+"_Hood","sphere",(x,.055,1.84),(.18,.16,.23),DARK,"head")
    else:
        add(prefix+"_Hair","sphere",(x,.005,1.99),(.17,.16,.11),HAIR,"head")
        for side in (-1,1):
            add(prefix+"_Lapel_"+str(side),"cube",(x+side*.11,-.18,1.48),(.09,.025,.24),trim,"spine",.02)
    for side,suffix in ((-1,"L"),(1,"R")):
        add(prefix+"_UpperArm_"+suffix,"sphere",(x+side*.36,0,1.40),(.105,.105,.23),cloth,"upper_arm."+suffix)
        add(prefix+"_Forearm_"+suffix,"sphere",(x+side*.45,-.015,1.14),(.085,.09,.20),trim,"lower_arm."+suffix)
        add(prefix+"_Hand_"+suffix,"sphere",(x+side*.47,-.07,.96),(.075,.07,.09),DARK if masked else SKIN,"hand."+suffix)
        add(prefix+"_Thigh_"+suffix,"sphere",(x+side*.19,0,.78),(.12,.13,.27),cloth,"thigh."+suffix)
        add(prefix+"_Shin_"+suffix,"sphere",(x+side*.19,0,.36),(.085,.095,.23),trim,"calf."+suffix)
        add(prefix+"_Boot_"+suffix,"cube",(x+side*.19,-.10,.10),(.20,.36,.16),DARK,"foot."+suffix,.035)
    # Keep each body part as a separately weighted mesh for predictable rigid skinning.
    bpy.context.view_layer.objects.active=arm
    arm.select_set(True)
    for obj in parts: obj.select_set(True)
    bpy.ops.object.mode_set(mode='OBJECT')
    for style in ("idle","walk","run"):
        pose_action(arm,style,style)
    # Export armature + all skinned parts with every action/NLA clip.
    bpy.ops.object.select_all(action='DESELECT')
    arm.select_set(True)
    for obj in parts: obj.select_set(True)
    bpy.context.view_layer.objects.active=arm
    path=os.path.join(OUT,prefix+".fbx")
    bpy.ops.export_scene.fbx(filepath=path,use_selection=True,object_types={'ARMATURE','MESH'},
        apply_unit_scale=True,apply_scale_options='FBX_SCALE_ALL',axis_forward='-Z',axis_up='Y',
        add_leaf_bones=False,primary_bone_axis='Y',secondary_bone_axis='X',
        bake_anim=True,bake_anim_use_all_actions=True,bake_anim_use_nla_strips=False,
        bake_anim_simplify_factor=0.0,mesh_smooth_type='FACE')
    # Save a native editable file for this character.
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(OUT,prefix+".blend"))
    print("EXPORTED",path)

clear_scene()
scene=bpy.context.scene
scene.render.engine='BLENDER_EEVEE'
scene.render.resolution_x=960; scene.render.resolution_y=640
build_hero("CHR_Youssef_Rigged", 0.0, False)
# Clear and rebuild second rig separately to keep each FBX clean and importable.
clear_scene()
build_hero("CHR_Togeet_Rigged", 0.0, True)
clear_scene()
build_hero("CHR_Enemy_Rigged", 0.0, True)
print("CAIRO SHADOWS: rigged hero duo, idle/walk/run actions exported.")
