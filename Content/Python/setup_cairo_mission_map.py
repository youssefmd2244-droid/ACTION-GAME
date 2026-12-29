# Run from Unreal Editor Python or the command-line editor Python executor.
# Creates or reopens the playable Mission01 level, then saves it for cooking.
import unreal

MAP_PATH = "/Game/Maps/Mission01"
ASSET_PATH = "/Game/Maps/Mission01.Mission01"

if unreal.EditorAssetLibrary.does_asset_exist(ASSET_PATH):
    if not unreal.EditorLevelLibrary.load_level(MAP_PATH):
        raise RuntimeError("Could not load existing " + MAP_PATH)
else:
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

# Avoid duplicating the setup actors if the script is run again.
existing_labels = {
    actor.get_actor_label()
    for actor in unreal.EditorLevelLibrary.get_all_level_actors()
}

def spawn_once(actor_class, location, label, rotation=unreal.Rotator(0, 0, 0)):
    if label in existing_labels:
        return
    actor = spawn(actor_class, location, rotation, label)
    existing_labels.add(label)
    return actor

spawn_once(unreal.PlayerStart, unreal.Vector(0, 0, 125), "PLAYER_START_Mission01")
nav = spawn_once(unreal.NavMeshBoundsVolume, unreal.Vector(0, 0, 350), "NAV_Mission01_Street")
if nav:
    nav.set_actor_scale3d(unreal.Vector(58, 16, 8))

sun = spawn_once(unreal.DirectionalLight, unreal.Vector(0, 0, 900), "LIGHT_Sun", unreal.Rotator(-42, -28, 0))
if sun:
    sun_component = sun.get_component_by_class(unreal.DirectionalLightComponent)
    if sun_component:
        sun_component.set_editor_property("intensity", 8.0)
        sun_component.set_editor_property("mobility", unreal.ComponentMobility.MOVABLE)

sky = spawn_once(unreal.SkyLight, unreal.Vector(0, 0, 700), "LIGHT_Sky")
if sky:
    sky_component = sky.get_component_by_class(unreal.SkyLightComponent)
    if sky_component:
        sky_component.set_editor_property("mobility", unreal.ComponentMobility.MOVABLE)
        sky_component.set_editor_property("real_time_capture", True)

spawn_once(unreal.SkyAtmosphere, unreal.Vector(0, 0, 0), "ATMOSPHERE_Cairo")
fog = spawn_once(unreal.ExponentialHeightFog, unreal.Vector(0, 0, 0), "FOG_StreetDepth")
if fog:
    fog_component = fog.get_component_by_class(unreal.ExponentialHeightFogComponent)
    if fog_component:
        fog_component.set_editor_property("fog_density", 0.018)
        fog_component.set_editor_property("fog_height_falloff", 0.22)

settings = unreal.EditorLevelLibrary.get_editor_world().get_world_settings()
game_mode = unreal.load_class(None, "/Script/CairoShadows.CS_GameMode")
if not game_mode:
    raise RuntimeError("CairoShadows.CS_GameMode was not loaded; compile the project first")
settings.set_editor_property("default_game_mode", game_mode)

if not unreal.EditorLevelLibrary.save_current_level():
    raise RuntimeError("Could not save Mission01")
if not unreal.EditorAssetLibrary.does_asset_exist(ASSET_PATH):
    raise RuntimeError("Mission01 asset was not created")
unreal.log("CAIRO SHADOWS: Mission01 is ready for cooking.")
