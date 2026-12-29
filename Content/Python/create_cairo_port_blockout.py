# CAIRO SHADOWS — first playable blockout generator
# Run inside Unreal Editor after enabling PythonScriptPlugin and EditorScriptingUtilities.
# Menu: Tools > Execute Python Script (or File > Execute Python Script, depending on UE version).
import unreal

LEVEL_PATH = "/Game/CAIRO/Maps/L_Cairo_Port_Blockout"
CUBE_PATH = "/Engine/BasicShapes/Cube.Cube"
ENEMY_CLASS_PATH = "/Script/CairoShadows.CS_EnemyCharacter"
EXTRACTION_CLASS_PATH = "/Script/CairoShadows.CS_ExtractionZone"

def log(message):
    unreal.log("[CAIRO SHADOWS] " + str(message))

def spawn_actor(subsystem, actor_class, location, rotation=None, scale=None, label=None):
    actor = subsystem.spawn_actor_from_class(
        actor_class,
        unreal.Vector(location[0], location[1], location[2]),
        rotation or unreal.Rotator(0.0, 0.0, 0.0)
    )
    if not actor:
        log("WARNING: could not spawn " + str(actor_class))
        return None
    if scale:
        actor.set_actor_scale3d(unreal.Vector(scale[0], scale[1], scale[2]))
    if label:
        actor.set_actor_label(label)
    return actor

def spawn_cube(subsystem, cube_mesh, name, location, scale):
    actor = spawn_actor(subsystem, unreal.StaticMeshActor, location, scale=scale, label=name)
    if actor:
        actor.get_component_by_class(unreal.StaticMeshComponent).set_static_mesh(cube_mesh)
    return actor

# Create a fresh level asset. Existing maps are not deleted or overwritten.
if unreal.EditorAssetLibrary.does_asset_exist(LEVEL_PATH + "." + LEVEL_PATH.split("/")[-1]):
    raise RuntimeError("Level already exists. Rename or move the existing level before running; this script will not overwrite it.")

if not unreal.EditorLevelLibrary.new_level(LEVEL_PATH, False):
    raise RuntimeError("Unreal could not create the new level at " + LEVEL_PATH)

editor_actors = unreal.get_editor_subsystem(unreal.EditorActorSubsystem)
cube = unreal.load_asset(CUBE_PATH)
if not cube:
    raise RuntimeError("Engine cube mesh is missing: " + CUBE_PATH)

# Main road slab and side pavements.
spawn_cube(editor_actors, cube, "Road_Asphalt_Blockout", (0, 0, -35), (70, 18, 0.35))
spawn_cube(editor_actors, cube, "Sidewalk_Left", (0, -2050, -5), (70, 2.5, 0.3))
spawn_cube(editor_actors, cube, "Sidewalk_Right", (0, 2050, -5), (70, 2.5, 0.3))

# Dense Cairo street building masses: deliberately blockout geometry, not final architecture.
for index, x in enumerate(range(-5500, 6000, 1100)):
    height_a = 850 + (index % 3) * 260
    height_b = 1050 + ((index + 1) % 3) * 220
    spawn_cube(editor_actors, cube, "Building_Left_%02d" % index,
               (x, -2700, height_a / 2.0), (5.0, 6.0, height_a / 100.0))
    spawn_cube(editor_actors, cube, "Building_Right_%02d" % index,
               (x + 350, 2700, height_b / 2.0), (5.5, 6.0, height_b / 100.0))

# Combat arena and waist-high cover.
spawn_cube(editor_actors, cube, "Combat_Arena_Ground", (2600, 0, -18), (24, 16, 0.18))
for index, pos in enumerate([(1800, -650, 65), (2500, 450, 65), (3300, -350, 65), (3900, 700, 65)]):
    spawn_cube(editor_actors, cube, "Combat_Cover_%02d" % index, pos, (1.8, 0.65, 1.3))

spawn_actor(editor_actors, unreal.PlayerStart, (-4300, 0, 120), label="PlayerStart_Youssef")
spawn_actor(editor_actors, unreal.NavMeshBoundsVolume, (0, 0, 500), scale=(70, 24, 12), label="NavMeshBounds_StreetAndArena")

# Lighting and atmospheric foundation.
spawn_actor(editor_actors, unreal.DirectionalLight, (0, 0, 1800),
            rotation=unreal.Rotator(-35.0, -35.0, 0.0), label="Key_Directional_Light")
spawn_actor(editor_actors, unreal.SkyLight, (0, 0, 1200), label="Ambient_Sky_Light")
spawn_actor(editor_actors, unreal.ExponentialHeightFog, (0, 0, 0), label="Cairo_Atmospheric_Fog")
spawn_actor(editor_actors, unreal.SkyAtmosphere, (0, 0, 0), label="Cairo_Sky_Atmosphere")

enemy_class = unreal.load_class(None, ENEMY_CLASS_PATH)
if enemy_class:
    spawn_actor(editor_actors, enemy_class, (2800, -950, 120), label="Enemy_Blockout_01")
    spawn_actor(editor_actors, enemy_class, (3500, 1050, 120), label="Enemy_Blockout_02")
else:
    log("Enemy C++ class not loaded. Compile the project first, then rerun or place enemies manually.")

extraction_class = unreal.load_class(None, EXTRACTION_CLASS_PATH)
if extraction_class:
    spawn_actor(editor_actors, extraction_class, (4700, 0, 130), label="Mission_Extraction_Zone")
else:
    log("Extraction class not loaded. Compile the project first, then place the extraction actor manually.")

# Set a useful editor camera view and save the new map.
unreal.EditorLevelLibrary.set_level_viewport_camera_info(
    unreal.Vector(-1800, -6500, 2600),
    unreal.Rotator(-18.0, 18.0, 0.0)
)
if not unreal.EditorLevelLibrary.save_current_level():
    raise RuntimeError("Level was created but could not be saved. Save it manually from the Editor.")
log("SUCCESS: created and saved " + LEVEL_PATH)
log("Mission flow: eliminate two enemies, then enter the extraction marker. Verify NavMesh with P before Play In Editor.")
