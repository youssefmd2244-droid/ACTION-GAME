# Run inside Unreal Editor Python after downloading the Blender workflow artifact.
# Usage: import_cairo_hero_fbx.py -- <folder-containing-hero-fbx-files>
import os
import sys
import unreal

args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
# CI downloads the preflight artifact into this default folder.
# An explicit folder argument remains supported for manual editor use.
source_dir = os.path.abspath(args[0]) if args else os.path.join(unreal.Paths.project_dir(), "Build", "GeneratedAssets")
if not os.path.isdir(source_dir):
    raise RuntimeError("FBX folder not found: " + source_dir)

destination = "/Game/CAIRO/Characters"
files = sorted(os.path.join(source_dir, n) for n in os.listdir(source_dir) if n.lower().endswith(".fbx"))
if not files:
    raise RuntimeError("No hero FBX files found in " + source_dir)

tools = unreal.AssetToolsHelpers.get_asset_tools()
for filename in files:
    options = unreal.FbxImportUI()
    options.set_editor_property("import_mesh", True)
    options.set_editor_property("import_as_skeletal", True)
    options.set_editor_property("import_animations", True)
    options.set_editor_property("import_materials", True)
    options.set_editor_property("import_textures", True)
    options.set_editor_property("mesh_type_to_import", unreal.FBXImportType.FBXIT_SKELETAL_MESH)
    task = unreal.AssetImportTask()
    task.set_editor_property("filename", filename)
    task.set_editor_property("destination_path", destination)
    task.set_editor_property("automated", True)
    task.set_editor_property("replace_existing", True)
    task.set_editor_property("save", True)
    task.set_editor_property("options", options)
    tools.import_asset_tasks([task])
    imported = task.get_editor_property("imported_object_paths")
    if not imported:
        raise RuntimeError("Import failed: " + filename)
    unreal.log("Imported FBX: " + filename + " -> " + str(imported))

assets = unreal.EditorAssetLibrary.list_assets(destination, recursive=True, include_folder=False)
def find_asset(prefix, suffix):
    matches = [p for p in assets if prefix.lower() in p.lower() and suffix.lower() in p.lower()]
    if not matches:
        return None
    return unreal.load_asset(sorted(matches)[0])

def configure_character(class_path, prefix):
    cls = unreal.load_class(None, class_path)
    if not cls:
        raise RuntimeError("Character class unavailable: " + class_path)
    cdo = unreal.get_default_object(cls)
    mesh = find_asset(prefix, "Rigged")
    # Select skeletal mesh asset, not animation sequence.
    if mesh and not isinstance(mesh, unreal.SkeletalMesh):
        mesh = None
    if not mesh:
        candidates = [p for p in assets if prefix.lower() in p.lower()]
        for path in candidates:
            candidate = unreal.load_asset(path)
            if isinstance(candidate, unreal.SkeletalMesh):
                mesh = candidate
                break
    if not mesh:
        raise RuntimeError("Skeletal mesh asset not found for " + prefix)
    cdo.set_editor_property("character_skeletal_mesh", mesh)
    for prop, token in (("idle_animation", "idle"), ("walk_animation", "walk"), ("run_animation", "run")):
        candidate = find_asset(prefix, token)
        if candidate and isinstance(candidate, unreal.AnimSequence):
            cdo.set_editor_property(prop, candidate)
        else:
            unreal.log_warning("Animation clip not found: " + prefix + " " + token)
    unreal.log("Configured " + class_path + " with " + mesh.get_name())

configure_character("/Script/CairoShadows.CS_YoussefCharacter", "CHR_Youssef_Rigged")
configure_character("/Script/CairoShadows.CS_TogeetCharacter", "CHR_Togeet_Rigged")
configure_character("/Script/CairoShadows.CS_EnemyCharacter", "CHR_Enemy_Rigged")
unreal.EditorAssetLibrary.save_directory(destination, only_if_is_dirty=False, recursive=True)
unreal.log("CAIRO SHADOWS: skeletal meshes and available idle/walk/run clips assigned to C++ class defaults.")
