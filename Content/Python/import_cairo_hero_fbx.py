# Run inside Unreal Editor Python after downloading the Blender FBX workflow artifact.
# Usage: import_cairo_hero_fbx.py -- <folder-containing-hero-fbx-files>
import os
import sys
import unreal

args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
if not args:
    raise RuntimeError("Usage: import_cairo_hero_fbx.py -- <folder>")
source_dir = os.path.abspath(args[0])
if not os.path.isdir(source_dir):
    raise RuntimeError("FBX folder not found: " + source_dir)

destination = "/Game/CAIRO/Characters"
os.makedirs(source_dir, exist_ok=True)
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
    if not task.get_editor_property("imported_object_paths"):
        raise RuntimeError("Import failed: " + filename)
    unreal.log("Imported hero FBX: " + filename + " -> " + str(task.get_editor_property("imported_object_paths")))

unreal.EditorAssetLibrary.save_directory(destination, only_if_is_dirty=False, recursive=True)
unreal.log("CAIRO SHADOWS: Hero FBX import finished. Assign imported Skeletal Meshes to character Blueprint defaults.")
