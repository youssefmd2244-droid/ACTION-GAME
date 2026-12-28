extends Node3D
## Low-cost seeded rock clusters on the Sahara margins; leaves the combat corridor clear.
const SEED := 281228
var rock_count := 0
var rock_root: Node3D

func _ready() -> void:
	var sahara := get_parent().get_node_or_null("SaharaFrontier") as Node3D
	if sahara == null:
		return
	rock_root = Node3D.new()
	rock_root.name = "SaharaRockClusters"
	sahara.add_child(rock_root)
	var rng := RandomNumberGenerator.new()
	rng.seed = SEED
	var palette := [Color(0.29,0.19,0.12), Color(0.42,0.28,0.17), Color(0.52,0.36,0.22)]
	for i in range(36):
		var side := -1.0 if i % 2 == 0 else 1.0
		var x := side * rng.randf_range(12.0, 34.0)
		var z := rng.randf_range(-222.0, -65.0)
		var rock := MeshInstance3D.new()
		rock.name = "WeatheredRock_%02d" % i
		var mesh := SphereMesh.new()
		mesh.radius = rng.randf_range(0.35, 1.25)
		mesh.height = mesh.radius * rng.randf_range(0.65, 1.15)
		mesh.radial_segments = 7
		mesh.rings = 4
		rock.mesh = mesh
		var mat := StandardMaterial3D.new()
		mat.albedo_color = palette[rng.randi_range(0, palette.size()-1)]
		mat.roughness = 0.96
		rock.material_override = mat
		rock.position = Vector3(x, sahara.call("height_at", x, z) + mesh.radius * 0.28, z)
		rock.rotation = Vector3(rng.randf_range(-0.2,0.2), rng.randf_range(0.0,TAU), rng.randf_range(-0.2,0.2))
		rock.scale = Vector3(rng.randf_range(0.8,1.6), rng.randf_range(0.55,1.0), rng.randf_range(0.8,1.5))
		rock.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		rock_root.add_child(rock)
		rock_count += 1
