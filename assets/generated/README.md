# Generated studio assets

The Blender generator writes these files here during CI:

- cairo_runner.glb — stylized humanoid with armature and Idle/Walk clips.
- cairo_facade.glb — modular facade with generated base-color and roughness maps.

The generator and its output are project-authored and dedicated under CC0-1.0.
See LICENSE.txt. Binary outputs are CI artifacts rather than committed files;
only use them in a build after the corresponding Actions run succeeds.
