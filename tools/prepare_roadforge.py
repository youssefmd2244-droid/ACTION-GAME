#!/usr/bin/env python3
"""Prepare the optional RoadForge UE 5.7 city-generation plugin.

The upstream project is pinned to a reviewed commit. The plugin is installed and
enabled only for an exact UE 5.7 Windows build. Other engine versions are left
untouched rather than risking an incompatible plugin.
"""
from __future__ import annotations

import argparse
import json
import shutil
import subprocess
import tempfile
from pathlib import Path

ROADFORGE_REPO = "https://github.com/YuuhenR/roadforge-osm-ue5-procedural-city.git"
ROADFORGE_COMMIT = "781cb046483cc1887e80085aacf0fb2951f4746d"
EXPECTED_ENGINE = (5, 7)


def read_engine_version(ue_root: Path) -> tuple[int, int]:
    version_file = ue_root / "Engine" / "Build" / "Build.version"
    if not version_file.is_file():
        raise FileNotFoundError(f"Unreal Build.version not found: {version_file}")
    version = json.loads(version_file.read_text(encoding="utf-8"))
    return int(version["MajorVersion"]), int(version["MinorVersion"])


def enable_plugin(project_file: Path) -> None:
    data = json.loads(project_file.read_text(encoding="utf-8"))
    plugins = data.setdefault("Plugins", [])
    entry = next((p for p in plugins if p.get("Name") == "RoadForge"), None)
    if entry is None:
        plugins.append({"Name": "RoadForge", "Enabled": True})
    else:
        entry["Enabled"] = True
    for dependency in ("PCG", "ProceduralMeshComponent"):
        dep = next((p for p in plugins if p.get("Name") == dependency), None)
        if dep is None:
            plugins.append({"Name": dependency, "Enabled": True})
        else:
            dep["Enabled"] = True
    project_file.write_text(json.dumps(data, indent=2) + "\n", encoding="utf-8")


def install(project_root: Path, ue_root: Path) -> bool:
    version = read_engine_version(ue_root)
    if version != EXPECTED_ENGINE:
        print(
            f"RoadForge skipped: upstream is validated for UE 5.7; "
            f"runner has UE {version[0]}.{version[1]}. Project unchanged."
        )
        return False

    project_file = project_root / "CAIRO_SHADOWS.uproject"
    if not project_file.is_file():
        raise FileNotFoundError(f"Project descriptor not found: {project_file}")

    plugin_dir = project_root / "Plugins" / "RoadForge"
    marker = plugin_dir / ".cairo-shadows-managed"
    if plugin_dir.exists() and not marker.is_file():
        raise RuntimeError(
            f"{plugin_dir} already exists and is not managed by this installer; "
            "refusing to overwrite it."
        )

    with tempfile.TemporaryDirectory(prefix="roadforge-source-") as tmp:
        checkout = Path(tmp) / "upstream"
        subprocess.run(
            ["git", "clone", "--filter=blob:none", "--no-checkout", "--depth", "1",
             ROADFORGE_REPO, str(checkout)],
            check=True,
        )
        subprocess.run(
            ["git", "-C", str(checkout), "sparse-checkout", "init", "--no-cone"],
            check=True,
        )
        sparse = Path(tmp) / "sparse-patterns"
        sparse.write_text(
            "/Plugins/RoadForge/RoadForge.uplugin\n"
            "/Plugins/RoadForge/Source/**\n"
            "/LICENSE\n",
            encoding="utf-8",
        )
        subprocess.run(
            ["git", "-C", str(checkout), "sparse-checkout", "set", "--no-cone",
             "--stdin"],
            input=sparse.read_text(encoding="utf-8"),
            text=True,
            check=True,
        )
        subprocess.run(
            ["git", "-C", str(checkout), "checkout", ROADFORGE_COMMIT],
            check=True,
        )

        source_plugin = checkout / "Plugins" / "RoadForge"
        descriptor = json.loads(
            (source_plugin / "RoadForge.uplugin").read_text(encoding="utf-8")
        )
        if descriptor.get("EngineVersion") != "5.7.0":
            raise RuntimeError("Pinned RoadForge descriptor no longer matches UE 5.7.0.")

        if plugin_dir.exists():
            shutil.rmtree(plugin_dir)
        plugin_dir.mkdir(parents=True)
        shutil.copy2(source_plugin / "RoadForge.uplugin", plugin_dir / "RoadForge.uplugin")
        shutil.copytree(source_plugin / "Source", plugin_dir / "Source")
        shutil.copy2(checkout / "LICENSE", plugin_dir / "LICENSE-RoadForge.txt")
        marker.write_text(
            json.dumps({"repo": ROADFORGE_REPO, "commit": ROADFORGE_COMMIT}, indent=2) + "\n",
            encoding="utf-8",
        )

    enable_plugin(project_file)
    print(f"RoadForge installed and enabled from pinned commit {ROADFORGE_COMMIT}.")
    print("OSM generation is editor-driven; no external map data was downloaded.")
    return True


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--project-root", type=Path, required=True)
    parser.add_argument("--ue-root", type=Path, required=True)
    args = parser.parse_args()
    install(args.project_root.resolve(), args.ue_root.resolve())
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
