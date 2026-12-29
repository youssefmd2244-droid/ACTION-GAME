#!/usr/bin/env python3
"""Validate the project's free-first external tool registry."""
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
REGISTRY = ROOT / "config" / "creative_tools.json"
ALLOWED_STATUS = {
    "integrated",
    "optional_external",
    "optional_local",
    "optional_local_gpu",
    "external_assistant_not_runtime_dependency",
    "not_integrated_by_design",
    "optional_prototype",
}
REQUIRED = {"id", "category", "role", "status", "cost", "url", "notes"}


def validate(data):
    assert data.get("schema_version") == 1
    assert data.get("project_runtime") == "Unreal Engine 5"
    policy = data.get("policy", {})
    assert policy.get("free_first") is True
    assert policy.get("paid_services_must_be_optional") is True
    assert policy.get("never_require_api_keys_for_core_build") is True
    tools = data.get("tools")
    assert isinstance(tools, list) and tools
    ids = set()
    for tool in tools:
        missing = REQUIRED - set(tool)
        if missing:
            raise ValueError(f"Missing fields for tool: {sorted(missing)}")
        if tool["id"] in ids:
            raise ValueError(f"Duplicate tool id: {tool['id']}")
        ids.add(tool["id"])
        if tool["status"] not in ALLOWED_STATUS:
            raise ValueError(f"Invalid status for {tool['id']}: {tool['status']}")
        if not tool["url"].startswith("https://"):
            raise ValueError(f"Non-HTTPS tool URL: {tool['id']}")
    if "blender" not in ids or "unity" not in ids:
        raise ValueError("Core Blender and Unity engine decision entries must be present")
    if any(t["id"] == "unity" and t["status"] != "optional_prototype" for t in tools):
        raise ValueError("Unity must remain an optional, separate prototype")


def main():
    data = json.loads(REGISTRY.read_text(encoding="utf-8"))
    validate(data)
    print(f"Validated {len(data['tools'])} creative tool entries.")


if __name__ == "__main__":
    main()
