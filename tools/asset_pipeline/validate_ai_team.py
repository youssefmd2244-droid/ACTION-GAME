#!/usr/bin/env python3
"""Validate the repository's AI production team and tool integration registry."""
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
REGISTRY = ROOT / "config" / "ai_team.json"
EXPECTED = {
    "studio-supervisor", "producer-reviewer", "gameplay-engineer", "graphics-pipeline",
    "character-animation", "qa-performance", "realism-3d-artist",
    "technical-animator", "performance-reliability", "backend-security",
    "code-debugger",
}

def main() -> int:
    data = json.loads(REGISTRY.read_text(encoding="utf-8"))
    if data.get("schema_version") != 1:
        raise SystemExit("Unsupported AI team registry schema")
    if data.get("branch_policy") != "feature/cloud-3d-asset-pipeline":
        raise SystemExit("AI team branch policy must protect main")
    if data.get("current_runtime") != "Godot 4.4.1 Android":
        raise SystemExit("Runtime change requires a separately approved migration")
    team = data.get("team", [])
    ids = {member.get("id") for member in team}
    if ids != EXPECTED:
        raise SystemExit(f"Expected roles {sorted(EXPECTED)}, got {sorted(ids)}")
    for member in team:
        profile = ROOT / member["profile"]
        if not profile.is_file():
            raise SystemExit(f"Missing agent profile: {member['profile']}")
        if not member.get("responsibility"):
            raise SystemExit(f"Missing responsibility for {member['id']}")
    autonomy = data.get("autonomy", {})
    if autonomy.get("supervisor") != "studio-supervisor":
        raise SystemExit("Autonomous supervisor is not configured")
    if autonomy.get("charter") != "docs/AUTONOMOUS_GAME_STUDIO.md":
        raise SystemExit("Autonomous studio charter is missing")
    if autonomy.get("max_repair_rounds") != 2:
        raise SystemExit("Autonomous repair loop must have a bounded retry policy")
    charter = ROOT / autonomy["charter"]
    if not charter.is_file():
        raise SystemExit("Missing autonomous studio charter")
    skills = data.get("vendored_skills", [])
    skill_ids = [skill.get("id") for skill in skills]
    if len(skill_ids) != len(set(skill_ids)):
        raise SystemExit("Duplicate vendored skill IDs")
    for skill in skills:
        if not (ROOT / skill["path"]).is_file():
            raise SystemExit(f"Missing vendored skill: {skill['path']}")
        if skill.get("license") not in {"MIT", "Apache-2.0", "BSD-3-Clause"}:
            raise SystemExit(f"Unapproved vendored skill license: {skill.get('id')}")
    if skills and not (ROOT / ".github/skills/game-dev-skills-MIT-LICENSE.txt").is_file():
        raise SystemExit("Missing upstream MIT license for vendored skills")
    integrations = data.get("integrations", [])
    integration_ids = [item.get("id") for item in integrations]
    if len(integration_ids) != len(set(integration_ids)):
        raise SystemExit("Duplicate integration IDs")
    for item in integrations:
        for field in ("project", "role", "status", "license"):
            if not item.get(field):
                raise SystemExit(f"Integration {item.get('id')} missing {field}")
        if item.get("status") == "connected" and not item.get("connection_evidence"):
            raise SystemExit(f"Connected integration {item['id']} requires evidence")
    print(f"PASS AI team registry: {len(team)} roles, {len(integrations)} integration records")
    return 0

if __name__ == "__main__":
    raise SystemExit(main())
