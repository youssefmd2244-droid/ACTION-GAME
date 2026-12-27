#!/usr/bin/env python3
"""Structural GLB gate for game assets. Uses only the Python standard library."""
import argparse, json, pathlib, struct, sys

def validate(path: pathlib.Path):
    data = path.read_bytes()
    if len(data) < 20:
        raise ValueError("file is too small to be a GLB")
    magic, version, total = struct.unpack_from("<4sII", data, 0)
    if magic != b"glTF" or version != 2 or total != len(data):
        raise ValueError("invalid GLB header, version, or declared length")
    offset, document = 12, None
    while offset + 8 <= len(data):
        length, kind = struct.unpack_from("<I4s", data, offset)
        offset += 8
        chunk = data[offset:offset+length]
        if len(chunk) != length:
            raise ValueError("truncated GLB chunk")
        if kind == b"JSON":
            document = json.loads(chunk.decode("utf-8").rstrip(" \\t\\r\\n\\0"))
        offset += length
    if document is None:
        raise ValueError("missing JSON chunk")
    if document.get("asset", {}).get("version") != "2.0":
        raise ValueError("asset.version must be 2.0")
    meshes = document.get("meshes", [])
    if not meshes:
        raise ValueError("no meshes found")
    if not document.get("nodes"):
        raise ValueError("no scene nodes found")
    if document.get("buffers") and any(b.get("uri") for b in document["buffers"]):
        raise ValueError("external buffer URI found; GLB must be self-contained")
    if any(img.get("uri") for img in document.get("images", [])):
        raise ValueError("external image URI found; embed textures in GLB")
    return len(meshes), len(document.get("materials", [])), len(data)

def main():
    p=argparse.ArgumentParser()
    p.add_argument("files", nargs="+")
    args=p.parse_args()
    failed=False
    for item in args.files:
        path=pathlib.Path(item)
        try:
            meshes, materials, size=validate(path)
            print(f"PASS {path}: meshes={meshes}, materials={materials}, bytes={size}")
        except Exception as exc:
            failed=True
            print(f"FAIL {path}: {exc}", file=sys.stderr)
    return 1 if failed else 0
if __name__ == "__main__":
    raise SystemExit(main())
