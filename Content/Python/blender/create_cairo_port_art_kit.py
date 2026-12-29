# CAIRO SHADOWS - Modular Cairo Port Art Kit
# Run with Blender 4.x in background or Text Editor.
# Output: .blend scene and a GLB containing separate modular props.
import bpy, math, os, sys, random
from mathutils import Vector

random.seed(2244)
args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
out_dir = bpy.path.abspath(args[0]) if args else bpy.path.abspath("//CAIRO_SHADOWS_EXPORTS")
os.makedirs(out_dir, exist_ok=True)

bpy.ops.object.select_all(action="SELECT")
bpy.ops.object.delete(use_global=False)
for datablocks in (bpy.data.materials, bpy.data.curves, bpy.data.meshes):
    pass

def material(name, color, roughness=0.85, metallic=0.0):
    m = bpy.data.materials.new(name)
    m.diffuse_color = (*color, 1.0)
    m.use_nodes = True
    bs = m.node_tree.nodes.get("Principled BSDF")
    bs.inputs["Base Color"].default_value = (*color, 1.0)
    bs.inputs["Roughness"].default_value = roughness
    bs.inputs["Metallic"].default_value = metallic
    return m

asphalt = material("CS_Asphalt_Dark", (0.055,0.060,0.064))
concrete = material("CS_Aged_Concrete", (0.32,0.31,0.28))
curbmat = material("CS_Curb_Stone", (0.48,0.46,0.41))
metal = material("CS_Painted_Metal", (0.10,0.12,0.13), 0.42, 0.72)
rust = material("CS_Rusted_Metal", (0.22,0.105,0.055), 0.72, 0.45)
sand = material("CS_Sandbag_Fabric", (0.38,0.31,0.20))
paint = material("CS_Faded_Traffic_Paint", (0.72,0.61,0.34), 0.8)

def finish(obj, name, mat, bevel=0.0):
    obj.name = name
    if mat: obj.data.materials.append(mat)
    if bevel:
        if hasattr(obj.data, "use_auto_smooth"):
            obj.data.use_auto_smooth = True
        mod = obj.modifiers.new("Worn_Edges", "BEVEL")
        mod.width = bevel
        mod.segments = 2
        obj.modifiers.new("Weighted_Corner_Normals", "WEIGHTED_NORMAL")
    return obj

def cube(name, loc, scale, mat, bevel=0.04):
    bpy.ops.mesh.primitive_cube_add(size=1, location=loc)
    o = bpy.context.object
    o.dimensions = scale
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    return finish(o, name, mat, bevel)

def cyl(name, loc, radius, depth, mat, vertices=16):
    bpy.ops.mesh.primitive_cylinder_add(vertices=vertices, radius=radius, depth=depth, location=loc)
    return finish(bpy.context.object, name, mat, 0.025)

# 12m x 12m road tile, sidewalk strips and worn lane markings
cube("SM_Road_Asphalt_Module_12m", (0,0,-0.18), (12,12,0.36), asphalt, 0.08)
cube("SM_Sidewalk_Left", (-5.1,0,0.02), (1.8,12,0.32), concrete, 0.04)
cube("SM_Sidewalk_Right", (5.1,0,0.02), (1.8,12,0.32), concrete, 0.04)
for y in (-4.0,0.0,4.0):
    cube("SM_Curb_Left", (-4.05,y,0.16), (0.25,3.8,0.34), curbmat, 0.025)
    cube("SM_Curb_Right", (4.05,y,0.16), (0.25,3.8,0.34), curbmat, 0.025)
for y in (-3.5,0.0,3.5):
    cube("SM_Faded_Lane_Marking", (0,y,0.012), (0.12,1.8,0.018), paint, 0.005)

# Building facade modules with deep window recesses and balconies
for x in (-8.0, 8.0):
    cube("SM_Cairo_Facade_Block", (x,0,3.2), (4.0,12.0,6.4), concrete, 0.08)
    for y in (-4.0,0.0,4.0):
        cube("SM_Window_Recess", (x + (-2.02 if x < 0 else 2.02),y,3.9), (0.08,1.65,1.8), metal, 0.025)
        cube("SM_Window_Sill", (x + (-2.12 if x < 0 else 2.12),y,2.95), (0.28,1.9,0.12), curbmat, 0.025)
        cube("SM_Balcony_Slab", (x + (-2.28 if x < 0 else 2.28),y,2.75), (0.65,2.1,0.12), concrete, 0.025)

# Modular road barrier with angled feet and warning stripe blocks
cube("SM_Concrete_Blast_Barrier", (0,7.1,0.75), (4.2,0.65,1.5), concrete, 0.12)
for x in (-1.25,-0.4,0.45,1.3):
    cube("SM_Barrier_Warning_Paint", (x,6.76,0.78), (0.34,0.025,0.95), paint, 0.01)

# Sandbag stack
for row in range(3):
    for i in range(4-row%2):
        x = (i-(3-row%2)/2)*0.82
        cube("SM_Sandbag_Row_%02d_%02d"%(row,i), (x,8.8,0.34+row*0.43), (0.78,0.48,0.38), sand, 0.14)

# Streetlight: base, pole, arm and lamp head
cyl("SM_Streetlight_Base", (-3.5,-3.5,0.32), 0.28, 0.55, metal)
cyl("SM_Streetlight_Pole", (-3.5,-3.5,3.0), 0.075, 5.2, rust, 12)
cube("SM_Streetlight_Arm", (-2.95,-3.5,5.45), (1.2,0.10,0.10), metal, 0.035)
cube("SM_Streetlight_Lamp", (-2.4,-3.5,5.32), (0.48,0.32,0.18), metal, 0.06)

# Traffic sign and damaged utility cabinet
cyl("SM_Sign_Pole", (3.5,-3.0,1.35), 0.045, 2.7, metal, 12)
cube("SM_Traffic_Sign", (3.5,-3.0,2.45), (0.72,0.08,0.72), paint, 0.025)
cube("SM_Utility_Cabinet", (3.25,3.2,0.85), (0.9,0.65,1.7), metal, 0.06)
cube("SM_Cabinet_Door", (3.25,2.86,0.9), (0.72,0.025,1.45), rust, 0.02)

# Rubble cluster - separate low-poly stones for art-directed placement
for i in range(18):
    loc = (random.uniform(-3.2,3.2), random.uniform(1.0,5.5), 0.16)
    bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=1, radius=random.uniform(0.12,0.42), location=loc)
    o = bpy.context.object
    o.scale = (random.uniform(0.8,1.8), random.uniform(0.6,1.3), random.uniform(0.35,0.8))
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    finish(o, "SM_Concrete_Rubble_%02d"%i, concrete, 0.0)

# Organize scene collections
kit = bpy.data.collections.new("CAIRO_SHADOWS_MODULAR_PORT_KIT")
bpy.context.scene.collection.children.link(kit)
for obj in list(bpy.context.scene.objects):
    for col in list(obj.users_collection):
        col.objects.unlink(obj)
    kit.objects.link(obj)

# Camera and studio lights for a useful Blender preview render
bpy.ops.object.camera_add(location=(17,-21,17))
cam = bpy.context.object
cam.rotation_euler = (Vector((0,1,1.5))-cam.location).to_track_quat("-Z","Y").to_euler()
cam.data.lens = 32
cam.data.clip_end = 500.0
bpy.context.scene.camera = cam
bpy.ops.object.light_add(type="AREA", location=(2,-5,15))
key = bpy.context.object
key.data.energy = 2400
key.data.shape = "DISK"
key.data.size = 10
key.rotation_euler = (Vector((0,0,0))-key.location).to_track_quat("-Z","Y").to_euler()

# Strong directional fill and a non-black world keep the headless preview readable.
bpy.ops.object.light_add(type="SUN", location=(8,-10,18))
sun = bpy.context.object
sun.data.energy = 2.2
sun.data.angle = math.radians(18.0)
sun.rotation_euler = (Vector((0,1,0))-sun.location).to_track_quat("-Z","Y").to_euler()
world = bpy.context.scene.world
if world is None:
    world = bpy.data.worlds.new("CS_Port_World")
    bpy.context.scene.world = world
world.use_nodes = True
background = world.node_tree.nodes.get("Background")
if background:
    background.inputs["Color"].default_value = (0.22, 0.25, 0.29, 1.0)
    background.inputs["Strength"].default_value = 0.45

scene = bpy.context.scene
scene.render.engine = "CYCLES"
scene.cycles.device = "CPU"
scene.cycles.samples = 16
scene.view_settings.view_transform = "Standard"
scene.render.resolution_x = 960
scene.render.resolution_y = 540
scene.render.resolution_percentage = 100
scene.cycles.samples = 16
scene.render.image_settings.file_format = "PNG"
scene.render.filepath = os.path.join(out_dir, "CAIRO_PORT_KIT_PREVIEW.png")
scene.render.image_settings.color_mode = "RGBA"

# Render a CPU-lit preview in headless CI, then save the editable source with higher-quality Cycles settings.
bpy.ops.render.render(write_still=True)
scene.cycles.samples = 64
blend_path = os.path.join(out_dir, "CAIRO_SHADOWS_Cairo_Port_Kit.blend")
bpy.ops.wm.save_as_mainfile(filepath=blend_path)
bpy.ops.object.select_all(action="DESELECT")
for obj in kit.objects:
    obj.select_set(True)
bpy.context.view_layer.objects.active = next(iter(kit.objects))
bpy.ops.export_scene.gltf(filepath=os.path.join(out_dir, "CAIRO_SHADOWS_Cairo_Port_Kit.glb"),
                          export_format="GLB", use_selection=True, export_apply=True)
print("CAIRO_SHADOWS_EXPORTS_READY:", out_dir)
