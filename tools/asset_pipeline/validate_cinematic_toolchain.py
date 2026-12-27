#!/usr/bin/env python3
"""Validate the committed cinematic tool registry without installing external tools."""
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
REGISTRY = ROOT / "config" / "cinematic_toolchain.json"
REQUIRED = {"unreal_engine", "metahuman", "posecap", "blender", "charbaby", "polyhaven", "ambientcg", "houdini", "meshroom", "unirig", "bloodshot", "google_antigravity", "visual_studio_code", "unity"}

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
    # Additive-only policy: all existing tools and newly approved candidates must remain registered.
    expected_additive = {"google_antigravity", "visual_studio_code", "unity"}
    if not expected_additive.issubset(set(ids)):
        raise SystemExit(f"Missing additive tool entries: {sorted(expected_additive - set(ids))}")
    by_id = {item["id"]: item for item in tools}
    if by_id["unity"].get("status") != "evaluation_candidate_not_installed_or_runtime_integrated":
        raise SystemExit("Unity must remain an isolated evaluation candidate until migration approval")
    if by_id["google_antigravity"].get("status") != "catalogued_not_connected_or_executed":
        raise SystemExit("Antigravity must not be reported connected without an authenticated run")
    if by_id["visual_studio_code"].get("status") != "catalogued_editor_not_installed_or_connected":
        raise SystemExit("VS Code must not be reported connected without verification")
    handoff = data.get("handoff", {})
    if handoff.get("accepted_runtime_format") != "GLB 2.0 self-contained":
        raise SystemExit("Unexpected asset handoff format")
    if handoff.get("incoming_directory") != "assets/incoming/cinematic":
        raise SystemExit("Unexpected cinematic incoming directory")
    print(f"PASS additive toolchain registry: {len(tools)} tools retained; Antigravity, VS Code and Unity catalogued; Bloodshot pinned; runtime remains Godot; handoff is GLB 2.0")
    return 0

if __name__ == "__main__":
    raise SystemExit(main())
