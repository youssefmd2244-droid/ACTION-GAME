#!/usr/bin/env python3
"""Download selected Poly Haven CC0 models as Blender files plus dependencies."""
import argparse, hashlib, json, os, pathlib, re, sys, urllib.parse
import requests

API = "https://api.polyhaven.com"
UA = "CAIRO-SHADOWS-AssetPipeline/1.0 (https://github.com/youssefmd2244-droid/ACTION-GAME; game asset intake)"
S = requests.Session()
S.headers.update({"User-Agent": UA})

def safe_name(value):
    return re.sub(r"[^A-Za-z0-9_.-]+", "_", value).strip("._") or "asset"

def download(url, path, expected_md5=None):
    path.parent.mkdir(parents=True, exist_ok=True)
    h = hashlib.md5()
    with S.get(url, stream=True, timeout=(20, 180)) as response:
        response.raise_for_status()
        with path.open("wb") as out:
            for chunk in response.iter_content(1024 * 1024):
                if chunk:
                    out.write(chunk); h.update(chunk)
    if expected_md5 and h.hexdigest().lower() != expected_md5.lower():
        path.unlink(missing_ok=True)
        raise RuntimeError(f"MD5 mismatch for {path.name}")
    return h.hexdigest()

def main():
    p = argparse.ArgumentParser()
    p.add_argument("--asset-ids", required=True, help="Comma-separated Poly Haven model IDs")
    p.add_argument("--out", default="build/polyhaven")
    p.add_argument("--resolution", default="1k", choices=["1k", "2k", "4k"])
    args = p.parse_args()
    root = pathlib.Path(args.out)
    manifest = []
    for raw_id in args.asset_ids.split(","):
        asset_id = raw_id.strip()
        if not asset_id: continue
        if not re.fullmatch(r"[A-Za-z0-9_-]+", asset_id):
            raise ValueError(f"Invalid asset ID: {asset_id}")
        metadata = S.get(f"{API}/assets", params={"type": "models"}, timeout=45)
        metadata.raise_for_status()
        assets = metadata.json()
        if asset_id not in assets:
            raise RuntimeError(f"{asset_id} is not present in the Poly Haven model catalog")
        info = assets[asset_id]
        files_resp = S.get(f"{API}/files/{urllib.parse.quote(asset_id)}", timeout=45)
        files_resp.raise_for_status()
        files = files_resp.json()
        # The API's documented model source is the downloadable .blend plus its include dependencies.
        blend_root = files.get("blend", {})
        quality = blend_root.get(args.resolution) or blend_root.get("1k") or {}
        blend = quality.get("blend")
        if not blend or not blend.get("url"):
            raise RuntimeError(f"No Blender source file for {asset_id} at {args.resolution}")
        target = root / safe_name(asset_id)
        target.mkdir(parents=True, exist_ok=True)
        downloaded = []
        entries = [(f"{asset_id}.blend", blend)] + list((blend.get("include") or {}).items())
        for name, item in entries:
            if not isinstance(item, dict) or not item.get("url"):
                continue
            # Preserve Poly Haven's relative directory structure so Blender can
            # resolve linked textures and other files beside the .blend source.
            relative = pathlib.PurePosixPath(str(name).replace("\\", "/"))
            if relative.is_absolute() or any(part in ("", ".", "..") for part in relative.parts):
                raise ValueError(f"Unsafe dependency path for {asset_id}: {name}")
            destination = target.joinpath(*relative.parts)
            digest = download(item["url"], destination, item.get("md5"))
            downloaded.append({"file": relative.as_posix(), "md5": digest, "url": item["url"]})
        manifest.append({
            "provider": "Poly Haven", "asset_id": asset_id,
            "name": info.get("name", asset_id), "source": f"https://polyhaven.com/a/{asset_id}",
            "license": "CC0 1.0", "intended_game_path": f"res://assets/library/polyhaven/{asset_id}/",
            "description": info.get("description", ""), "polycount": info.get("polycount"),
            "downloaded_files": downloaded
        })
        print(f"Downloaded {asset_id}: {len(downloaded)} files")
    root.mkdir(parents=True, exist_ok=True)
    (root / "polyhaven_manifest.json").write_text(json.dumps(manifest, indent=2), encoding="utf-8")
    print(f"Manifest written: {root / 'polyhaven_manifest.json'}")

if __name__ == "__main__":
    try: main()
    except Exception as exc:
        print(f"ERROR: {exc}", file=sys.stderr); raise
