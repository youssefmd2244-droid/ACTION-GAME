---
name: hero-3d-pipeline
description: Convert owner-supplied hero references or meshes into identity-preserving, rigged, optimized 3D characters for Godot.
---

# Hero 3D pipeline

- Wait for the owner to provide and approve the two hero references or source meshes.
- Preserve face identity, body proportions, hairstyle, clothing details, and distinguishing features; do not beautify or reinterpret.
- Keep the original references and source meshes read-only.
- Create a separate working copy and record each transformation.
- Prefer Blender and glTF 2.0/GLB export with a humanoid skeleton, clean skin weights, PBR materials, and named clips.
- Validate skeleton orientation, scale, root motion, animation retargeting, material paths, texture compression, and Android memory use.
- Test idle, walk, run, turn, jump, hit reaction, melee, shoot, and reload animations in an isolated Godot scene.
- Only replace placeholder models after the owner approves the in-engine preview.
