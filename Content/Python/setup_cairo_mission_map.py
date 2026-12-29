# Run from Unreal Editor: Tools > Execute Python Script.
# Creates a real UE5 mission level with lighting, PlayerStart and a NavMesh bounds volume.
import unreal

MAP_PATH = "/Game/Maps/Mission01"

if not unreal.EditorLevelLibrary.new_level(MAP_PATH):
    raise RuntimeError("Could not create " + MAP_PATH)

world = unreal.EditorLevelLibrary.get_editor_world()
if not world:
    raise RuntimeError("Editor world is unavailable")

def spawn(actor_class, location, rotation=unreal.Rotator(0, 0, 0), label=None):
    actor = unreal.EditorLevelLibrary.spawn_actor_from_class(actor_class, location, rotation)
    if not actor:
        raise RuntimeError("Failed to spawn " + actor_class.get_name())
    if label:
        actor.set_actor_label(label)
    return actor

# Spawn a PlayerStart; CS_GameMode supplies the playable character and runtime street.
spawn(unreal.PlayerStart, unreal.Vector(0, 0, 125), label="PLAYER_START_Mission01")

# Nav bounds cover the runtime-generated street, sidewalks, and enemy encounter.
nav = spawn(unreal.NavMeshBoundsVolume, unreal.Vector(0, 0, 350), label="NAV_Mission01_Street")
nav.set_actor_scale3d(unreal.Vector(58, 16, 8))

sun = spawn(unreal.DirectionalLight, unreal.Vector(0, 0, 900), unreal.Rotator(-42, -28, 0), "LIGHT_Sun")
sun_component = sun.get_component_by_class(unreal.DirectionalLightComponent)
if sun_component:
    sun_component.set_editor_property("intensity", 8.0)
    sun_component.set_editor_property("mobility", unreal.ComponentMobility.MOVABLE)

sky = spawn(unreal.SkyLight, unreal.Vector(0, 0, 700), label="LIGHT_Sky")
sky_component = sky.get_component_by_class(unreal.SkyLightComponent)
if sky_component:
    sky_component.set_editor_property("mobility", unreal.ComponentMobility.MOVABLE)
    sky_component.set_editor_property("real_time_capture", True)

atmosphere = spawn(unreal.SkyAtmosphere, unreal.Vector(0, 0, 0), label="ATMOSPHERE_Cairo")
fog = spawn(unreal.ExponentialHeightFog, unreal.Vector(0, 0, 0), label="FOG_StreetDepth")
fog_component = fog.get_component_by_class(unreal.ExponentialHeightFogComponent)
if fog_component:
    fog_component.set_editor_property("fog_density", 0.018)
    fog_component.set_editor_property("fog_height_falloff", 0.22)

# Assign the C++ game mode to this map.
settings = unreal.EditorLevelLibrary.get_editor_world().get_world_settings()
game_mode = unreal.load_class(None, "/Script/CairoShadows.CS_GameMode")
if game_mode:
    settings.set_editor_property("default_game_mode", game_mode)

unreal.EditorLevelLibrary.save_current_level()
unreal.log("CAIRO SHADOWS: Mission01 created. Build navigation (Build > Build Paths) before Play.")
