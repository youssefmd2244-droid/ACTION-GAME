import importlib.util
import json
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SPEC = importlib.util.spec_from_file_location(
    "validate_creative_tools", ROOT / "tools" / "validate_creative_tools.py"
)
MODULE = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(MODULE)


class CreativeToolRegistryTests(unittest.TestCase):
    def test_repository_registry_is_valid(self):
        data = json.loads((ROOT / "config" / "creative_tools.json").read_text(encoding="utf-8"))
        MODULE.validate(data)

    def test_duplicate_ids_are_rejected(self):
        data = json.loads((ROOT / "config" / "creative_tools.json").read_text(encoding="utf-8"))
        data["tools"].append(dict(data["tools"][0]))
        with self.assertRaisesRegex(ValueError, "Duplicate tool id"):
            MODULE.validate(data)

    def test_unity_is_optional_separate_prototype(self):
        data = json.loads((ROOT / "config" / "creative_tools.json").read_text(encoding="utf-8"))
        next(t for t in data["tools"] if t["id"] == "unity")["status"] = "integrated"
        with self.assertRaisesRegex(ValueError, "Unity must remain"):
            MODULE.validate(data)


if __name__ == "__main__":
    unittest.main()
