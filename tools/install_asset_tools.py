#!/usr/bin/env python3
"""Clone optional CAIRO SHADOWS environment-art tools; never execute them."""
from __future__ import annotations
import argparse, json, subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
MANIFEST = Path(__file__).with_name("ASSET_TOOLS_MANIFEST.json")
DEST = ROOT / "ExternalTools"

def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--list", action="store_true")
    p.add_argument("--tool", action="append", help="Tool id; repeat to select several.")
    p.add_argument("--accept-gated-license", action="store_true",
                   help="Explicitly permit cloning gated source after reviewing its current license; does not download model weights.")
    args = p.parse_args()
    data = json.loads(MANIFEST.read_text(encoding="utf-8"))
    if data.get("project") != "CAIRO SHADOWS":
        raise SystemExit("Unexpected manifest.")
    tools = data["tools"]
    if args.list:
        for t in tools:
            print(f'{t["id"]}: {t["license"]} [{t["status"]}]')
        return 0
    selected = set(args.tool or [])
    unknown = selected - {t["id"] for t in tools}
    if unknown:
        p.error("Unknown tool id(s): " + ", ".join(sorted(unknown)))
    results = {}
    for t in tools:
        if selected and t["id"] not in selected:
            continue
        if t["status"] == "manual_license_gate" and not args.accept_gated_license:
            results[t["id"]] = "skipped-license-gate"
            print(f'SKIP {t["id"]}: review and accept current license before using --accept-gated-license')
            continue
        target = DEST / t["id"]
        if target.exists():
            results[t["id"]] = "already-present"
            continue
        target.parent.mkdir(parents=True, exist_ok=True)
        try:
            subprocess.run(["git", "clone", "--depth", "1", t["repository"], str(target)], check=True)
            results[t["id"]] = "source-cloned"
        except subprocess.CalledProcessError as exc:
            results[t["id"]] = f"clone-failed-{exc.returncode}"
    print(json.dumps(results, indent=2))
    return 1 if any(v.startswith("clone-failed") for v in results.values()) else 0

if __name__ == "__main__":
    raise SystemExit(main())
