extends Node3D
## Cinematic lighting, wet-street reflections and final 3D hero detailing.
## Designed as a lightweight additive pass for the existing mobile-friendly scene.

const WARM := Color(1.0, 0.56, 0.31)
const COOL := Color(0.34, 0.56, 0.82)

func _ready() -> void:
	name = "CinematicCairoPass"
	_apply_environment_grade()
	_add_cinematic_lights()
	_add_wet_street_accents()
	_add_hero_surface_details()
	_apply_procedural_asphalt()
	_add_rain_system()

func _apply_environment_grade() -> void:
	var world := get_parent().get_node_or_null("CairoWorldEnvironment") as WorldEnvironment
	if world == null or world.environment == null:
		return
	var env := world.environment
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 1.0
	env.glow_enabled = true
	env.glow_intensity = 0.42
	env.glow_bloom = 0.08
	env.glow_strength = 0.72
	env.adjustment_enabled = true
	env.adjustment_brightness = 1.02
	env.adjustment_contrast = 1.12
	env.adjustment_saturation = 1.08
	env.fog_enabled = true
	env.fog_density = 0.007
	env.fog_light_color = Color(0.48, 0.39, 0.34)
	env.fog_sky_affect = 0.42

func _add_cinematic_lights() -> void:
	_add_light("WarmCafeKey", Vector3(-5.4, 4.8, -17.0), WARM, 1.35, 15.0)
	_add_light("CoolAlleyFill", Vector3(5.8, 3.5, -29.0), COOL, 0.8, 12.0)
	_add_light("WarmStreetRim", Vector3(-6.0, 5.0, 5.0), WARM, 0.72, 13.0)
	_add_light("BlueDistanceRim", Vector3(4.5, 6.5, -43.0), COOL, 0.55, 18.0)

func _add_light(light_name: String, at: Vector3, tint: Color, energy: float, reach: float) -> void:
	var light := OmniLight3D.new()
	light.name = light_name
	light.position = at
	light.light_color = tint
	light.light_energy = energy
	light.omni_range = reach
	light.shadow_enabled = false
	add_child(light)

func _add_wet_street_accents() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 28122026
	var wet := StandardMaterial3D.new()
	wet.albedo_color = Color(0.12, 0.19, 0.23, 0.34)
	wet.roughness = 0.16
	wet.metallic = 0.22
	wet.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	for i in range(18):
		var patch := MeshInstance3D.new()
		patch.name = "RainPuddle_%02d" % i
		var mesh := SphereMesh.new()
		mesh.radius = 0.5
		mesh.height = 1.0
		mesh.radial_segments = 16
		mesh.rings = 8
		patch.mesh = mesh
		patch.material_override = wet
		patch.position = Vector3(rng.randf_range(-4.7, 4.7), 0.025, rng.randf_range(-42.0, 12.0))
		patch.scale = Vector3(rng.randf_range(0.55, 1.8), 0.012, rng.randf_range(0.35, 1.15))
		add_child(patch)

func _add_hero_surface_details() -> void:
	var parent := get_parent()
	var youssef := parent.get_node_or_null("Player/Youssef_Reference_Model") as Node3D
	var togeet := parent.get_node_or_null("Togeet/Togeet_Reference_Model") as Node3D
	if youssef != null:
		_add_youssef_tailoring(youssef)
	if togeet != null:
		_add_togeet_tactical_finish(togeet)

func _detail_material(color: Color, roughness: float, metallic: float = 0.0) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	material.metallic = metallic
	return material

func _add_box_detail(parent: Node3D, part_name: String, at: Vector3, dimensions: Vector3, material: Material) -> void:
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	var instance := MeshInstance3D.new()
	instance.name = part_name
	instance.mesh = mesh
	instance.position = at
	instance.material_override = material
	parent.add_child(instance)

func _add_sphere_detail(parent: Node3D, part_name: String, at: Vector3, radius: float, material: Material) -> void:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	var instance := MeshInstance3D.new()
	instance.name = part_name
	instance.mesh = mesh
	instance.position = at
	instance.material_override = material
	parent.add_child(instance)

func _add_youssef_tailoring(model: Node3D) -> void:
	var brass := _detail_material(Color(0.72, 0.48, 0.22), 0.28, 0.72)
	var burgundy := _detail_material(Color(0.12, 0.008, 0.025), 0.64)
	for i in range(3):
		_add_sphere_detail(model, "Youssef_Brass_Button_%d" % i, Vector3(0.19, 1.29 - i * 0.13, -0.204), 0.025, brass)
	_add_box_detail(model, "Youssef_Pocket_Flap", Vector3(-0.22, 1.24, -0.197), Vector3(0.16, 0.035, 0.025), burgundy)
	_add_sphere_detail(model, "Youssef_Lapel_Pin", Vector3(-0.205, 1.43, -0.229), 0.032, brass)

func _add_togeet_tactical_finish(model: Node3D) -> void:
	var graphite := _detail_material(Color(0.025, 0.032, 0.04), 0.48, 0.28)
	var trim := _detail_material(Color(0.42, 0.30, 0.18), 0.36, 0.5)
	_add_box_detail(model, "Togeet_Chest_Harness_Left", Vector3(-0.19, 1.34, -0.205), Vector3(0.055, 0.48, 0.045), graphite)
	_add_box_detail(model, "Togeet_Chest_Harness_Right", Vector3(0.19, 1.34, -0.205), Vector3(0.055, 0.48, 0.045), graphite)
	_add_box_detail(model, "Togeet_Harness_Crossbar", Vector3(0, 1.23, -0.232), Vector3(0.38, 0.055, 0.035), trim)
	_add_box_detail(model, "Togeet_Utility_Belt", Vector3(0, 0.82, -0.19), Vector3(0.58, 0.075, 0.07), graphite)


func _apply_procedural_asphalt() -> void:
	# Give the existing road plane a subtle procedural surface instead of a flat color.
	var parent := get_parent()
	for body in parent.get_children():
		if not body is StaticBody3D:
			continue
		for child in body.get_children():
			if not child is MeshInstance3D or not child.mesh is PlaneMesh:
				continue
			var noise := FastNoiseLite.new()
			noise.noise_type = FastNoiseLite.TYPE_SIMPLEX
			noise.frequency = 0.035
			noise.fractal_octaves = 4
			var texture := NoiseTexture2D.new()
			texture.width = 256
			texture.height = 256
			texture.seamless = true
			texture.noise = noise
			var asphalt := StandardMaterial3D.new()
			asphalt.albedo_color = Color(0.24, 0.27, 0.29)
			asphalt.albedo_texture = texture
			asphalt.roughness = 0.9
			asphalt.metallic = 0.06
			asphalt.uv1_scale = Vector3(10.0, 10.0, 10.0)
			(child as MeshInstance3D).material_override = asphalt
			return


func _add_rain_system() -> void:
	# Lightweight GPU rain adds motion and depth without introducing external assets.
	var rain := GPUParticles3D.new()
	rain.name = "CairoRainParticles"
	rain.amount = 180
	rain.lifetime = 1.25
	rain.position = Vector3(0.0, 8.0, -15.0)
	rain.visibility_aabb = AABB(Vector3(-9.0, -1.0, -36.0), Vector3(18.0, 12.0, 42.0))
	var process := ParticleProcessMaterial.new()
	process.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	process.emission_box_extents = Vector3(7.0, 0.1, 28.0)
	process.direction = Vector3(0.0, -1.0, 0.0)
	process.spread = 3.0
	process.initial_velocity_min = 13.0
	process.initial_velocity_max = 17.0
	process.gravity = Vector3(0.0, -9.8, 0.0)
	process.scale_min = 0.8
	process.scale_max = 1.15
	rain.process_material = process
	var streak_material := StandardMaterial3D.new()
	streak_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	streak_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	streak_material.albedo_color = Color(0.62, 0.73, 0.82, 0.42)
	var streak := QuadMesh.new()
	streak.size = Vector2(0.018, 0.48)
	streak.material = streak_material
	rain.draw_pass_1 = streak
	add_child(rain)
