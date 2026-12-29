import importlib.util
import json
import sys
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch
from zipfile import ZipFile

SCRIPT = Path(__file__).resolve().parents[1] / "tools" / "package_awaken_asset_pack.py"
SPEC = importlib.util.spec_from_file_location("package_awaken_asset_pack", SCRIPT)
MODULE = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(MODULE)


class AwakenAssetPackTests(unittest.TestCase):
    def test_creates_zip_with_supported_assets_and_manifest(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            source = root / "input"
            source.mkdir()
            (source / "Youssef.fbx").write_bytes(b"fake-fbx")
            (source / "Togeet.glb").write_bytes(b"fake-glb")
            (source / "ignore.png").write_bytes(b"not-a-3d-asset")
            output = root / "out" / "preview.zip"
            with patch.object(sys, "argv", ["package_awaken_asset_pack.py",
                                            "--input", str(source),
                                            "--output", str(output)]):
                self.assertEqual(MODULE.main(), 0)
            self.assertTrue(output.is_file())
            with ZipFile(output) as archive:
                names = set(archive.namelist())
                self.assertIn("Assets/Youssef.fbx", names)
                self.assertIn("Assets/Togeet.glb", names)
                self.assertIn("README-AWAKEN.md", names)
                self.assertIn("manifest.json", names)
                manifest = json.loads(archive.read("manifest.json"))
                self.assertEqual(manifest["asset_count"], 2)

    def test_rejects_empty_asset_folder(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            source = root / "input"
            source.mkdir()
            with patch.object(sys, "argv", ["package_awaken_asset_pack.py",
                                            "--input", str(source),
                                            "--output", str(root / "out.zip")]):
                with self.assertRaises(SystemExit):
                    MODULE.main()


if __name__ == "__main__":
    unittest.main()
