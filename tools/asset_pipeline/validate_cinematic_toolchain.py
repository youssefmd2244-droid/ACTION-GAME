#!/usr/bin/env python3
"""Validate the committed cinematic tool registry without installing external tools."""
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
REGISTRY = ROOT / "config" / "cinematic_toolchain.json"
REQUIRED = {"unreal_engine", "metahuman", "posecap", "blender", "charbaby", "polyhaven", "ambientcg", "houdini", "meshroom", "unirig", "bloodshot"}

def main() -> int:
    data = json.loads(REGISTRY.read_text(encoding="utf-8"))
    if data.get("schema_version") != 1:
        raise SystemExit("Unsupported cinematic toolchain schema_version")
    if data.get("engine_strategy", {}).get("current_runtime") != "Godot 4.4.1 Android":
        raise SystemExit("Current Android runtime changed without an explicit migration review")
    if data.get("branch_policy") != "feature/cloud-3d-asset-pipeline":
        raise SystemExit("Unexpected branch policy")
    tools = data.get("tools", [])
    ids = [item.get("id") for item in tools]
    missing = REQUIRED - set(ids)
    if missing:
        raise SystemExit(f"Missing tool registry entries: {sorted(missing)}")
    if len(ids) != len(set(ids)):
        raise SystemExit("Duplicate tool IDs in cinematic toolchain registry")
    for item in tools:
        if not item.get("name") or not item.get("role") or not item.get("upstream") or not item.get("integration") or not item.get("status"):
            raise SystemExit(f"Incomplete tool entry: {item.get('id')}")
    bloodshot = next(item for item in tools if item.get("id") == "bloodshot")
    if bloodshot.get("pinned_commit") != "fdb63f553a41497c4aac94d79197ad6786ad1d55":
        raise SystemExit("Bloodshot submodule pin changed; review upstream compatibility before updating it")
    if bloodshot.get("license") != "MIT":
        raise SystemExit("Bloodshot license metadata must be reviewed")
    handoff = data.get("handoff", {})
    if handoff.get("accepted_runtime_format") != "GLB 2.0 self-contained":
        raise SystemExit("Unexpected asset handoff format")
    if handoff.get("incoming_directory") != "assets/incoming/cinematic":
        raise SystemExit("Unexpected cinematic incoming directory")
    print(f"PASS cinematic toolchain registry: {len(tools)} tools; Bloodshot is pinned; runtime remains Godot; cinematic handoff is GLB 2.0")
    return 0

if __name__ == "__main__":
    raise SystemExit(main())
