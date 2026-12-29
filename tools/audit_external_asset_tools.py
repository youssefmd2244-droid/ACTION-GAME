#!/usr/bin/env python3
"""Audit optional external asset-tool checkouts without executing upstream code."""
from __future__ import annotations
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
manifest = json.loads((ROOT / "tools/ASSET_TOOLS_MANIFEST.json").read_text(encoding="utf-8"))
external = ROOT / "ExternalTools"
required = {"epic-blender-tools", "b2ue"}
by_id = {item["id"]: item for item in manifest["tools"]}
missing_manifest = sorted(required - set(by_id))
if missing_manifest:
    raise SystemExit("Missing tool manifest entries: " + ", ".join(missing_manifest))

failures = []
for tool_id in sorted(required):
    path = external / tool_id
    if not (path / ".git").exists():
        failures.append(f"{tool_id}: source checkout missing")
        continue
    if tool_id == "epic-blender-tools":
        candidates = [path / "send2ue" / "__init__.py"] if (path / "send2ue" / "__init__.py").is_file() else []
        if not candidates:
            failures.append("epic-blender-tools: Send to Unreal add-on entry point not found")
    elif tool_id == "b2ue":
        readmes = list(path.glob("README*"))
        if not readmes:
            failures.append("b2ue: upstream README missing; cannot verify setup instructions")
    print(f"CHECKED {tool_id}: {by_id[tool_id]['license']} | {path}")

if failures:
    raise SystemExit("\n".join(failures))
print("External tool source audit passed. This does not install Blender add-ons or prove runtime compatibility.")
