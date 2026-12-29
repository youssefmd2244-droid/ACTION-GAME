extends Node
## High-end visual quality ladder for CAIRO SHADOWS.
## Keys 0-9 switch visual levels live. This changes rendering only.

const LEVEL_LABEL := "CAIRO SHADOWS | VISUAL LEVEL "
var level := 0
var world_env: WorldEnvironment
var sun: DirectionalLight3D
var asphalt: MeshInstance3D
var rain: GPUParticles3D
var grade_label: Label
var wet_material: ShaderMaterial

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	await get_tree().process_frame
	var root := get_parent()
	world_env = root.get_node_or_null("CairoWorldEnvironment") as WorldEnvironment
	sun = root.get_node_or_null("CairoSun") as DirectionalLight3D
	asphalt = _find_asphalt(root)
	_create_grade_label()
	_create_rain()
	_create_wet_shader()
	apply_level(0)

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		var key := (event as InputEventKey).keycode
		if key >= KEY_0 and key <= KEY_9:
			apply_level(key - KEY_0)

func _find_asphalt(root: Node) -> MeshInstance3D:
	for child in root.get_children():
		if child is StaticBody3D:
			for part in child.get_children():
				if part is MeshInstance3D and part.mesh is PlaneMesh:
					return part
	return null

func _create_grade_label() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 30
	add_child(layer)
	grade_label = Label.new()
	grade_label.position = Vector2(18, 82)
	grade_label.add_theme_font_size_override("font_size", 16)
	grade_label.add_theme_color_override("font_color", Color(1.0, 0.72, 0.38))
	grade_label.text = LEVEL_LABEL + "0  |  press 0-9"
	layer.add_child(grade_label)

func _create_rain() -> void:
	rain = GPUParticles3D.new()
	rain.name = "HighEndRain_GPU"
	rain.amount = 5200
	rain.lifetime = 1.35
	rain.position = Vector3(0, 9, -15)
	rain.visibility_aabb = AABB(Vector3(-16, -2, -55), Vector3(32, 18, 75))
	rain.emission_shape = GPUParticles3D.EMISSION_SHAPE_BOX
	rain.emission_box_extents = Vector3(15, 0.1, 35)
	var process := ParticleProcessMaterial.new()
	process.direction = Vector3(-0.08, -1.0, -0.04)
	process.spread = 2.0
	process.initial_velocity_min = 17.0
	process.initial_velocity_max = 24.0
	process.gravity = Vector3(0, -9.8, 0)
	process.scale_min = 0.65
	process.scale_max = 1.4
	process.color = Color(0.68, 0.78, 0.9, 0.58)
	rain.process_material = process
	var streak := QuadMesh.new()
	streak.size = Vector2(0.012, 0.42)
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.albedo_color = Color(0.62, 0.75, 0.92, 0.48)
	streak.material = material
	rain.draw_pass_1 = streak
	rain.emitting = false
	add_child(rain)

func _create_wet_shader() -> void:
	var shader := Shader.new()
	shader.code = """
shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform vec3 asphalt_tint : source_color = vec3(0.055, 0.075, 0.09);
uniform float wetness = 0.0;
uniform float puddle_strength = 0.0;
void fragment() {
    vec2 p = UV * 42.0;
    float broad = sin(p.x * 0.11 + sin(p.y * 0.07)) * cos(p.y * 0.09);
    float fine = sin(p.x * 2.7 + sin(p.y * 1.9)) * 0.5 + 0.5;
    float puddle = smoothstep(0.22, 0.78, broad * 0.5 + 0.5);
    float rough = mix(0.88, 0.19, wetness);
    rough = mix(rough, 0.055, puddle * puddle_strength);
    ALBEDO = asphalt_tint * (0.82 + fine * 0.12);
    ROUGHNESS = rough;
    METALLIC = 0.02;
    SPECULAR = mix(0.18, 0.72, wetness);
}
"""
	wet_material = ShaderMaterial.new()
	wet_material.shader = shader
	if asphalt != null:
		asphalt.material_override = wet_material

func apply_level(value: int) -> void:
	level = clampi(value, 0, 9)
	if world_env == null or world_env.environment == null:
		return
	var env := world_env.environment
	# Start from a deterministic baseline every time, then layer the requested level.
	env.glow_enabled = level >= 6
	env.ssao_enabled = level >= 4
	env.ssil_enabled = level >= 4
	env.ssr_enabled = level >= 5
	env.volumetric_fog_enabled = level >= 7
	env.sdfgi_enabled = level >= 3
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 1.0
	env.glow_intensity = 0.62 if level >= 6 else 0.0
	env.glow_bloom = 0.12
	env.glow_strength = 0.8
	env.ssao_radius = 2.0 if level >= 4 else 0.0
	env.ssao_intensity = 2.0 if level >= 4 else 0.0
	env.ssil_intensity = 1.1 if level >= 4 else 0.0
	env.ssr_max_steps = 96 if level >= 5 else 16
	env.ssr_fade_in = 0.12
	env.ssr_fade_out = 2.0
	env.volumetric_fog_density = 0.018 if level >= 7 else 0.0
	env.volumetric_fog_albedo = Color(0.43, 0.52, 0.66)
	env.volumetric_fog_emission = Color(0.025, 0.035, 0.055)
	env.volumetric_fog_length = 110.0
	env.volumetric_fog_detail_spread = 2.0
	env.fog_enabled = level >= 3
	env.fog_density = 0.0045 if level >= 3 else 0.0
	env.adjustment_enabled = level >= 9
	env.adjustment_brightness = 1.0
	env.adjustment_contrast = 1.16 if level >= 9 else 1.0
	env.adjustment_saturation = 0.88 if level >= 9 else 1.0
	if sun != null:
		sun.shadow_enabled = level >= 3
		sun.directional_shadow_max_distance = 120.0 if level >= 3 else 55.0
		sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
		sun.shadow_bias = 0.035
		sun.shadow_normal_bias = 1.0
	if wet_material != null:
		wet_material.set_shader_parameter("wetness", 1.0 if level >= 5 else 0.0)
		wet_material.set_shader_parameter("puddle_strength", 1.0 if level >= 5 else 0.0)
	rain.emitting = level >= 8
	grade_label.text = LEVEL_LABEL + str(level) + "  |  press 0-9"

func _exit_tree() -> void:
	if rain != null:
		rain.emitting = false
