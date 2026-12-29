#!/usr/bin/env python3
"""Static repository checks for the CAIRO SHADOWS Unreal migration branch."""
from pathlib import Path
import json
import py_compile
import sys

ROOT = Path(__file__).resolve().parents[1]
required = [
    "CAIRO_SHADOWS.uproject",
    "Source/CairoShadows/CairoShadows.Build.cs",
    "Source/CairoShadows/Player/CS_PlayerController.cpp",
    "Source/CairoShadows/UI/CS_HUDWidget.cpp",
    "Source/CairoShadows/Pickups/CS_Pickup.cpp",
    "Source/CairoShadows/AI/CS_EnemyCharacter.cpp",
    "Source/CairoShadows/Mission/CS_ExtractionZone.cpp",
    "Content/Python/create_cairo_port_blockout.py",
    "Content/Python/import_cairo_blender_assets.py",
    "Content/Python/import_cairo_hero_fbx.py",
    "Content/Python/setup_cairo_mission_map.py",
    "BLENDER_PIPELINE/create_hero_duo_rigged.py",
    "Content/Python/blender/create_cairo_port_art_kit.py",
]
missing = [item for item in required if not (ROOT / item).is_file()]
if missing:
    raise SystemExit("Missing required project files: " + ", ".join(missing))

project = json.loads((ROOT / "CAIRO_SHADOWS.uproject").read_text(encoding="utf-8"))
plugins = {p.get("Name"): p.get("Enabled", False) for p in project.get("Plugins", [])}
if not plugins.get("PythonScriptPlugin"):
    raise SystemExit("PythonScriptPlugin is not enabled in the project descriptor")
if not plugins.get("Niagara"):
    raise SystemExit("Niagara is not enabled in the project descriptor")

python_files = sorted(list((ROOT / "Content/Python").rglob("*.py")) + list((ROOT / "BLENDER_PIPELINE").rglob("*.py")))
for source in python_files:
    py_compile.compile(str(source), doraise=True, cfile="/tmp/" + source.stem + ".pyc")

cpp_files = list((ROOT / "Source/CairoShadows").rglob("*.h")) + list((ROOT / "Source/CairoShadows").rglob("*.cpp"))
bad = []
for source in cpp_files:
    data = source.read_text(encoding="utf-8")
    if "\\n" in data:
        bad.append(str(source.relative_to(ROOT)))
if bad:
    raise SystemExit("Literal backslash-n sequences found in C++ source: " + ", ".join(bad))

hud = (ROOT / "Source/CairoShadows/Player/CS_PlayerController.cpp").read_text(encoding="utf-8")
if "CreateWidget<UCS_HUDWidget>" not in hud:
    raise SystemExit("HUD is not initialized by the player controller")
enemy = (ROOT / "Source/CairoShadows/AI/CS_EnemyCharacter.cpp").read_text(encoding="utf-8")
if "SpawnActor<ACS_Pickup>" not in enemy:
    raise SystemExit("Enemy pickup drop integration is missing")
controller = (ROOT / "Source/CairoShadows/Player/CS_PlayerController.cpp").read_text(encoding="utf-8")
if "RespawnControlledHero" not in controller:
    raise SystemExit("Player respawn integration is missing")
weapon = (ROOT / "Source/CairoShadows/Components/CS_WeaponComponent.cpp").read_text(encoding="utf-8")
if "SpawnSystemAtLocation" not in weapon:
    raise SystemExit("Optional Niagara weapon effect integration is missing")

print(f"Static validation passed: {len(required)} required files, {len(python_files)} Python scripts, {len(cpp_files)} C++ files.")
print("Note: this is not an UnrealBuildTool compile or an Editor/PIE runtime test.")
