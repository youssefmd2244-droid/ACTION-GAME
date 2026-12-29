# Import generated Blender GLB assets into the Unreal project.
# Run inside Unreal Editor Python, not a standalone system Python interpreter.
import os
import sys
import unreal

args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
if not args:
    raise RuntimeError("Usage: import_cairo_blender_assets.py -- <folder-containing-glb-files>")

source_dir = os.path.abspath(args[0])
if not os.path.isdir(source_dir):
    raise RuntimeError("GLB source folder does not exist: " + source_dir)

destination = "/Game/CAIRO/Imported"
os.makedirs(source_dir, exist_ok=True)
glb_files = sorted(
    os.path.join(source_dir, name)
    for name in os.listdir(source_dir)
    if name.lower().endswith(".glb")
)
if not glb_files:
    raise RuntimeError("No .glb files found in: " + source_dir)

tasks = []
for filename in glb_files:
    task = unreal.AssetImportTask()
    task.filename = filename
    task.destination_path = destination
    task.automated = True
    task.replace_existing = False
    task.save = True
    tasks.append(task)

unreal.AssetToolsHelpers.get_asset_tools().import_asset_tasks(tasks)
for task in tasks:
    unreal.log("CAIRO SHADOWS import: {} -> {}".format(task.filename, task.imported_object_paths))

unreal.EditorAssetLibrary.save_directory(destination, only_if_is_dirty=False, recursive=True)
unreal.log("CAIRO SHADOWS: GLB import tasks finished. Verify meshes/materials in Content Browser.")
