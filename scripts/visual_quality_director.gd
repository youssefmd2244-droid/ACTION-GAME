extends Node3D
## Prompt-inspired, Godot-native visual quality ladder for Cairo Shadows.
## LEVEL 0 preserves the existing scene; higher levels add scalable visual passes.
## Number keys 0-9 switch levels live. All procedural placement uses a fixed seed.

const WORLD_SEED := 28122026
const WARM := Color(1.0, 0.57, 0.30)
const COOL := Color(0.30, 0.48, 0.68)

var current_level: int = 0
var world_environment: WorldEnvironment
var sun_light: DirectionalLight3D
var baseline := {}
var facade_details: MultiMeshInstance3D
var weather_accent: CPUParticles3D
var ground_mesh: MeshInstance3D
var ground_original_material: Material
var baseline_shadow_enabled := true
var baseline_shadow_distance := 55.0
var pbr_ground_material: StandardMaterial3D
var wet_road_material: ShaderMaterial
var emissive_windows: Array[GeometryInstance3D] = []

func _ready() -> void:
	set_process_unhandled_input(true)
	world_environment = get_parent().get_node_or_null("CairoWorldEnvironment") as WorldEnvironment
	sun_light = get_parent().get_node_or_null("CairoSun") as DirectionalLight3D
	_capture_baseline()
	_build_instanced_facade_details()
	_prepare_pbr_ground()
	_prepare_wet_road_material()
	_build_weather_accent()
	_apply_level(0)

func _capture_baseline() -> void:
	if sun_light != null:
		baseline_shadow_enabled = sun_light.shadow_enabled
		baseline_shadow_distance = sun_light.directional_shadow_max_distance
	if world_environment != null and world_environment.environment != null:
		var env := world_environment.environment
		baseline = {
			"glow_enabled": env.glow_enabled,
			"glow_intensity": env.glow_intensity,
			"fog_enabled": env.fog_enabled,
			"fog_density": env.fog_density,
			"fog_color": env.fog_light_color,
			"exposure": env.tonemap_exposure,
			"contrast": env.adjustment_contrast,
			"saturation": env.adjustment_saturation,
			"adjustment_enabled": env.adjustment_enabled
		}

func _build_instanced_facade_details() -> void:
	# Decorative pieces stay on the building edges; the combat lane and camera path remain clear.
	var rng := RandomNumberGenerator.new()
	rng.seed = WORLD_SEED
	var box := BoxMesh.new()
	box.size = Vector3(0.10, 1.22, 1.52)
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.16, 0.19, 0.21)
	material.roughness = 0.42
	material.metallic = 0.18
	material.vertex_color_use_as_albedo = true
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = box
	var count := 0
	for side in [-1.0, 1.0]:
		for building in range(5):
			for floor_index in range(2, 5):
				for window_index in range(3):
					count += 1
	mm.instance_count = count
	var index := 0
	for side in [-1.0, 1.0]:
		for building in range(5):
			for floor_index in range(2, 5):
				for window_index in range(3):
					var z := -31.0 + float(building) * 12.0 + float(window_index) * 2.6
					var x := side * 12.92
					var y := float(floor_index) * 2.45
					var basis := Basis()
					var transform := Transform3D(basis, Vector3(x, y, z))
					mm.set_instance_transform(index, transform)
					var tint := Color(0.32, 0.27, 0.21) if rng.randf() > 0.35 else Color(0.075, 0.11, 0.15)
					mm.set_instance_color(index, tint)
					index += 1
	facade_details = MultiMeshInstance3D.new()
	facade_details.name = "CairoInstancedFacadeDetails"
	facade_details.multimesh = mm
	facade_details.material_override = material
	facade_details.visible = false
	add_child(facade_details)

func _prepare_pbr_ground() -> void:
	var parent := get_parent()
	for body in parent.get_children():
		if body is StaticBody3D:
			for child in body.get_children():
				if child is MeshInstance3D and child.mesh is PlaneMesh:
					ground_mesh = child
					ground_original_material = child.material_override
					break
		if ground_mesh != null:
			break
	if ground_mesh == null:
		return
	var noise := FastNoiseLite.new()
	noise.seed = WORLD_SEED
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX
	noise.frequency = 0.075
	noise.fractal_octaves = 4
	var roughness := NoiseTexture2D.new()
	roughness.width = 256
	roughness.height = 256
	roughness.seamless = true
	roughness.noise = noise
	pbr_ground_material = StandardMaterial3D.new()
	pbr_ground_material.albedo_color = Color(0.12, 0.145, 0.16)
	pbr_ground_material.albedo_texture = roughness
	pbr_ground_material.roughness = 0.88
	pbr_ground_material.roughness_texture = roughness
	pbr_ground_material.metallic = 0.0
	pbr_ground_material.uv1_scale = Vector3(11.0, 11.0, 11.0)

func _prepare_wet_road_material() -> void:
	var shader := load("res://scripts/wet_cairo_road.gdshader") as Shader
	if shader == null:
		return
	wet_road_material = ShaderMaterial.new()
	wet_road_material.shader = shader
	wet_road_material.set_shader_parameter("wetness", 0.0)
	wet_road_material.set_shader_parameter("puddle_scale", 9.0)
	wet_road_material.set_shader_parameter("ripple_speed", 0.75)

func _build_weather_accent() -> void:
	weather_accent = CPUParticles3D.new()
	weather_accent.name = "CairoWeatherAccent"
	weather_accent.amount = 90
	weather_accent.lifetime = 2.4
	weather_accent.position = Vector3(0.0, 2.2, -20.0)
	weather_accent.visibility_aabb = AABB(Vector3(-8.0, -2.0, -45.0), Vector3(16.0, 9.0, 60.0))
	weather_accent.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	weather_accent.emission_box_extents = Vector3(7.0, 2.0, 27.0)
	weather_accent.direction = Vector3(-0.18, -1.0, 0.05)
	weather_accent.spread = 14.0
	weather_accent.initial_velocity_min = 0.25
	weather_accent.initial_velocity_max = 0.75
	weather_accent.gravity = Vector3(0.0, -0.12, 0.0)
	weather_accent.emitting = false
	var particle_material := StandardMaterial3D.new()
	particle_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	particle_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	particle_material.albedo_color = Color(0.72, 0.76, 0.78, 0.16)
	var particle_mesh := SphereMesh.new()
	particle_mesh.radius = 0.018
	particle_mesh.height = 0.036
	particle_mesh.radial_segments = 6
	particle_mesh.rings = 3
	particle_mesh.material = particle_material
	weather_accent.mesh = particle_mesh
	add_child(weather_accent)

func _unhandled_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	var key := (event as InputEventKey).physical_keycode
	if key >= KEY_0 and key <= KEY_9:
		set_level(key - KEY_0)

func set_level(level: int) -> void:
	_apply_level(clampi(level, 0, 9))

func _apply_level(level: int) -> void:
	current_level = level
	if facade_details != null:
		facade_details.visible = level >= 1
	if ground_mesh != null:
		if level >= 4 and wet_road_material != null:
			var wet_amount := lerpf(0.18, 0.72, float(level - 4) / 5.0)
			wet_road_material.set_shader_parameter("wetness", wet_amount)
			ground_mesh.material_override = wet_road_material
		elif level >= 2 and pbr_ground_material != null:
			ground_mesh.material_override = pbr_ground_material
		else:
			ground_mesh.material_override = ground_original_material
	if world_environment != null and world_environment.environment != null:
		var env := world_environment.environment
		if level == 0:
			for key in baseline:
				match key:
					"glow_enabled": env.glow_enabled = baseline[key]
					"glow_intensity": env.glow_intensity = baseline[key]
					"fog_enabled": env.fog_enabled = baseline[key]
					"fog_density": env.fog_density = baseline[key]
					"fog_color": env.fog_light_color = baseline[key]
					"exposure": env.tonemap_exposure = baseline[key]
					"contrast": env.adjustment_contrast = baseline[key]
					"saturation": env.adjustment_saturation = baseline[key]
					"adjustment_enabled": env.adjustment_enabled = baseline[key]
		else:
			env.glow_enabled = level >= 6
			env.glow_intensity = 0.32 if level >= 6 else float(baseline.get("glow_intensity", 0.0))
			env.fog_enabled = level >= 4 or bool(baseline.get("fog_enabled", false))
			env.fog_density = 0.0045 if level >= 4 else float(baseline.get("fog_density", 0.006))
			env.fog_light_color = Color(0.36, 0.43, 0.53) if level >= 4 else baseline.get("fog_color", Color(0.5, 0.4, 0.3))
			env.tonemap_exposure = 1.0 if level >= 9 else float(baseline.get("exposure", 1.0))
			env.adjustment_enabled = true
			env.adjustment_contrast = 1.08 if level >= 9 else float(baseline.get("contrast", 1.0))
			env.adjustment_saturation = 0.91 if level >= 9 else float(baseline.get("saturation", 1.0))
	if sun_light != null:
		sun_light.shadow_enabled = baseline_shadow_enabled if level < 3 else true
		sun_light.directional_shadow_max_distance = baseline_shadow_distance if level < 3 else 52.0
	if weather_accent != null:
		weather_accent.emitting = level >= 7
		weather_accent.amount = 90 if level < 8 else 150
		weather_accent.initial_velocity_max = 0.75 if level < 8 else 1.1
	for pass_name in ["EnvironmentMaterialDetailPass", "WeaponMaterialFinishPass", "LocalReflectionPass", "EnvironmentLodPass"]:
		var visual_pass := get_parent().get_node_or_null(pass_name)
		if visual_pass != null:
			visual_pass.call("set_quality_level", level)
	set_meta("level_label", "LEVEL %d / 9" % level)
