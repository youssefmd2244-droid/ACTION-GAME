#!/usr/bin/env python3
"""Clone optional CAIRO SHADOWS environment-art tools without executing them.

Only source repositories are cloned. No model weights, Python packages, plugins,
or third-party code are installed or run by this script.
"""
from __future__ import annotations

import argparse
import json
import os
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
MANIFEST = Path(__file__).with_name("ASSET_TOOLS_MANIFEST.json")
DEST = ROOT / "ExternalTools"


def load_manifest():
    data = json.loads(MANIFEST.read_text(encoding="utf-8"))
    if data.get("project") != "CAIRO SHADOWS":
        raise SystemExit("Unexpected manifest project name.")
    return data


def clone_tool(tool, include_gated: bool):
    tool_id = tool["id"]
    target = DEST / tool_id
    if tool["status"] == "manual_license_gate" and not include_gated:
        print(f"SKIP {tool_id}: gated license; manual review required.")
        return "skipped"
    if tool["status"] == "manual_license_gate":
        if os.environ.get("ACCEPT_STABILITY_COMMUNITY_LICENSE") != "1":
            print(f"SKIP {tool_id}: set ACCEPT_STABILITY_COMMUNITY_LICENSE=1 only after accepting current terms.")
            return "skipped"
    if target.exists():
        print(f"KEEP {tool_id}: {target} already exists; no overwrite.")
        return "existing"
    target.parent.mkdir(parents=True, exist_ok=True)
    command = ["git", "clone", "--depth", "1", tool["repository"], str(target)]
    print("CLONE", tool_id)
    subprocess.run(command, check=True)
    return "cloned"


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--list", action="store_true", help="List tools and their license/status.")
    parser.add_argument("--include-gated", action="store_true", help="Allow the gated tool only after explicit license acceptance.")
    parser.add_argument("--tool", action="append", help="Clone only this tool id; may be repeated.")
    args = parser.parse_args()

    data = load_manifest()
    tools = data["tools"]
    if args.list:
        for item in tools:
            print(f'{item["id"]}: {item["license"]} [{item["status"]}]')
        return 0

    selected = set(args.tool or [])
    unknown = selected - {item["id"] for item in tools}
    if unknown:
        parser.error("Unknown tool id(s): " + ", ".join(sorted(unknown)))

    results = {}
    for item in tools:
        if selected and item["id"] not in selected:
            continue
        try:
            results[item["id"]] = clone_tool(item, args.include_gated)
        except subprocess.CalledProcessError as exc:
            results[item["id"]] = "failed"
            print(f'ERROR {item["id"]}: git exited with {exc.returncode}', file=sys.stderr)

    print(json.dumps(results, indent=2))
    return 1 if "failed" in results.values() else 0


if __name__ == "__main__":
    raise SystemExit(main())
