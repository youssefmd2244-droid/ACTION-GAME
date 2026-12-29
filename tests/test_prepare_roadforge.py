import importlib.util
import json
import tempfile
import unittest
from pathlib import Path

MODULE_PATH = Path(__file__).resolve().parents[1] / "tools" / "prepare_roadforge.py"
SPEC = importlib.util.spec_from_file_location("prepare_roadforge", MODULE_PATH)
MODULE = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(MODULE)


class RoadForgePreparationTests(unittest.TestCase):
    def test_reads_engine_minor_version(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            version_dir = root / "Engine" / "Build"
            version_dir.mkdir(parents=True)
            (version_dir / "Build.version").write_text(
                json.dumps({"MajorVersion": 5, "MinorVersion": 7}),
                encoding="utf-8",
            )
            self.assertEqual(MODULE.read_engine_version(root), (5, 7))

    def test_enables_plugin_and_dependencies_idempotently(self):
        with tempfile.TemporaryDirectory() as tmp:
            project = Path(tmp) / "CAIRO_SHADOWS.uproject"
            project.write_text(json.dumps({"Plugins": [{"Name": "EnhancedInput", "Enabled": True}]}))
            MODULE.enable_plugin(project)
            MODULE.enable_plugin(project)
            names = [p["Name"] for p in json.loads(project.read_text())["Plugins"]]
            self.assertEqual(names.count("RoadForge"), 1)
            self.assertEqual(names.count("PCG"), 1)
            self.assertEqual(names.count("ProceduralMeshComponent"), 1)

    def test_other_engine_version_is_left_untouched(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            version_dir = root / "Engine" / "Build"
            version_dir.mkdir(parents=True)
            (version_dir / "Build.version").write_text(
                json.dumps({"MajorVersion": 5, "MinorVersion": 8}),
                encoding="utf-8",
            )
            project = root / "CAIRO_SHADOWS.uproject"
            project.write_text('{"Plugins": []}\n', encoding="utf-8")
            self.assertFalse(MODULE.install(root, root))
            self.assertEqual(project.read_text(encoding="utf-8"), '{"Plugins": []}\n')


if __name__ == "__main__":
    unittest.main()
