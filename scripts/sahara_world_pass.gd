extends Node3D
## Sahara expansion translated from the 12-step Three.js prompts into Godot 4.
## The existing Cairo chapter remains intact; this creates its connected desert frontier.

const TERRAIN_X := 70.0
const TERRAIN_NEAR_Z := -49.0
const TERRAIN_FAR_Z := -238.0
const GRID_STEP := 2.5

var dune_noise := FastNoiseLite.new()
var detail_noise := FastNoiseLite.new()
var world_env: WorldEnvironment
var sun: DirectionalLight3D
var storm_clock := 0.0
var lightning_clock := 4.0
var cloth_points: Array[Vector3] = []
var cloth_previous: Array[Vector3] = []
var cloth_mesh: ImmediateMesh
var cloth_instance: MeshInstance3D
var arch_pieces: Array[RigidBody3D] = []
var arch_broken := false
var lightning_mesh: ImmediateMesh
var lightning_instance: MeshInstance3D
var lightning_light: OmniLight3D

func _ready() -> void:
	name = "SaharaFrontier"
	dune_noise.seed = 28122026
	dune_noise.frequency = 0.022
	dune_noise.fractal_octaves = 4
	dune_noise.fractal_gain = 0.48
	detail_noise.seed = 28122027
	detail_noise.frequency = 0.11
	detail_noise.fractal_octaves = 2
	_build_dune_terrain()
	_build_oasis()
	_build_sand_particles()
	_build_storm_wall()
	_build_fracture_arch()
	_build_cloth_banner()
	_build_lightning_system()
	_attach_hero_foot_dust()

func height_at(x: float, z: float) -> float:
	var track_weight := 1.0 - smoothstep(7.0, 25.0, absf(x))
	var broad := dune_noise.get_noise_2d(x, z) * 5.0
	var fine := detail_noise.get_noise_2d(x, z) * 0.55
	var dunes := (broad + fine) * (1.0 - track_weight * 0.88)
	return dunes + 0.12

func _build_dune_terrain() -> void:
	var vertices := PackedVector3Array()
	var uvs := PackedVector2Array()
	var indices := PackedInt32Array()
	var x_count := int(round((TERRAIN_X * 2.0) / GRID_STEP)) + 1
	var z_count := int(round((TERRAIN_NEAR_Z - TERRAIN_FAR_Z) / GRID_STEP)) + 1
	for zi in range(z_count):
		var z := TERRAIN_NEAR_Z - float(zi) * GRID_STEP
		for xi in range(x_count):
			var x := -TERRAIN_X + float(xi) * GRID_STEP
			vertices.append(Vector3(x, height_at(x, z), z))
			uvs.append(Vector2(float(xi) / 8.0, float(zi) / 8.0))
	for zi in range(z_count - 1):
		for xi in range(x_count - 1):
			var a := zi * x_count + xi
			var b := a + 1
			var c := a + x_count
			var d := c + 1
			indices.append_array(PackedInt32Array([a, c, b, b, c, d]))
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var surface := SurfaceTool.new()
	surface.create_from(mesh, 0)
	surface.generate_normals()
	mesh = surface.commit()
	var sand_shader := Shader.new()
	sand_shader.code = """
shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform vec3 sand_tint : source_color = vec3(0.48, 0.29, 0.15);
uniform float ripple_scale = 34.0;
void fragment() {
 vec2 p = UV * ripple_scale;
 float ripple = sin(p.y * 1.7 + sin(p.x * 0.22) * 2.4) * 0.5 + 0.5;
 float fine = sin(p.x * 3.1 + p.y * 0.7) * 0.5 + 0.5;
 ALBEDO = sand_tint * (0.88 + ripple * 0.10 + fine * 0.035);
 ROUGHNESS = 0.96;
 METALLIC = 0.0;
 NORMAL_MAP = normalize(vec3((ripple - 0.5) * 0.32, (fine - 0.5) * 0.18, 1.0));
 NORMAL_MAP_DEPTH = 0.22;
}
"""
	var sand_material := ShaderMaterial.new()
	sand_material.shader = sand_shader
	var terrain := MeshInstance3D.new()
	terrain.name = "NoiseDisplacedDunes"
	terrain.mesh = mesh
	terrain.material_override = sand_material
	add_child(terrain)
	var body := StaticBody3D.new()
	body.name = "DuneTerrainCollision"
	var collision := CollisionShape3D.new()
	var shape := ConcavePolygonShape3D.new()
	shape.set_faces(mesh.get_faces())
	collision.shape = shape
	body.add_child(collision)
	add_child(body)
	terrain.set_meta("height_function", "height_at")
	terrain.set_meta("wind_normal_ripples", true)

func _build_oasis() -> void:
	var water := MeshInstance3D.new()
	water.name = "OasisReflectiveWater"
	var plane := PlaneMesh.new()
	plane.size = Vector2(24.0, 18.0)
	water.mesh = plane
	var water_shader := Shader.new()
	water_shader.code = """
shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
uniform vec4 deep_water : source_color = vec4(0.035,0.18,0.20,1.0);
uniform vec4 shallow_water : source_color = vec4(0.32,0.48,0.39,1.0);
void fragment() {
 float wave = sin(UV.x * 34.0 + TIME * 1.2) * sin(UV.y * 27.0 - TIME * 0.8);
 float wave2 = sin(UV.x * 71.0 - TIME * 1.8) * 0.035;
 float shore = smoothstep(0.0, 0.22, min(min(UV.x,1.0-UV.x),min(UV.y,1.0-UV.y)));
 float fresnel = pow(1.0 - max(dot(normalize(NORMAL), normalize(VIEW)), 0.0), 3.0);
 ALBEDO = mix(mix(shallow_water.rgb, deep_water.rgb, shore * 0.86), vec3(0.24,0.38,0.37), fresnel * 0.62);
 ROUGHNESS = 0.12 + abs(wave) * 0.12;
 METALLIC = 0.28;
 NORMAL = normalize(vec3(wave * 0.10 + wave2, 1.0, wave * 0.08));
}
"""
	var material := ShaderMaterial.new()
	material.shader = water_shader
	water.material_override = material
	water.position = Vector3(27.0, height_at(27.0, -150.0) + 0.08, -150.0)
	add_child(water)
	water.set_meta("screen_space_water_reflection", true)
	var trunk := CylinderMesh.new()
	trunk.top_radius = 0.16
	trunk.bottom_radius = 0.30
	trunk.height = 5.4
	trunk.radial_segments = 8
	var trunk_mat := StandardMaterial3D.new()
	trunk_mat.albedo_color = Color(0.28, 0.16, 0.085)
	trunk_mat.roughness = 0.92
	var crown := SphereMesh.new()
	crown.radius = 1.55
	crown.height = 1.25
	var leaf_mat := StandardMaterial3D.new()
	leaf_mat.albedo_color = Color(0.15, 0.29, 0.12)
	leaf_mat.roughness = 0.82
	var count := 64
	for pair in [[trunk, trunk_mat, 2.7], [crown, leaf_mat, 5.7]]:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = pair[0]
		mm.instance_count = count
		var rng := RandomNumberGenerator.new()
		rng.seed = 445566 if pair[2] == 2.7 else 445567
		for i in range(count):
			var angle := rng.randf_range(0.0, TAU)
			var radius := rng.randf_range(12.0, 32.0)
			var x := 27.0 + cos(angle) * radius
			var z := -150.0 + sin(angle) * radius * 0.72
			var y := height_at(x, z) + float(pair[2])
			var transform := Transform3D(Basis(Vector3.UP, rng.randf_range(0.0, TAU)).scaled(Vector3.ONE * rng.randf_range(0.75, 1.25)), Vector3(x, y, z))
			mm.set_instance_transform(i, transform)
		var inst := MultiMeshInstance3D.new()
		inst.name = "OasisPalmTrunks" if pair[2] == 2.7 else "OasisPalmCanopies"
		inst.multimesh = mm
		inst.material_override = pair[1]
		add_child(inst)

func _build_sand_particles() -> void:
	var particles := GPUParticles3D.new()
	particles.name = "GPUWindblownSand"
	particles.amount = 1400
	particles.lifetime = 2.8
	particles.emitting = true
	particles.position = Vector3(0, 2.0, -145.0)
	particles.visibility_aabb = AABB(Vector3(-85,-10,-100), Vector3(170,35,170))
	var process := ParticleProcessMaterial.new()
	process.direction = Vector3(-1.0, 0.12, -0.18)
	process.spread = 34.0
	process.initial_velocity_min = 0.35
	process.initial_velocity_max = 2.8
	process.gravity = Vector3(0, -0.12, 0)
	process.scale_min = 0.018
	process.scale_max = 0.065
	process.color = Color(0.78, 0.57, 0.34, 0.68)
	particles.process_material = process
	var grain := SphereMesh.new()
	grain.radius = 0.035
	grain.height = 0.07
	particles.draw_pass_1 = grain
	add_child(particles)

func _attach_hero_foot_dust() -> void:
	for hero_name in ["Player", "Togeet"]:
		var hero := get_parent().get_node_or_null(hero_name) as CharacterBody3D
		if hero == null:
			continue
		var dust := GPUParticles3D.new()
		dust.name = "FootstepSandDust"
		dust.amount = 180
		dust.lifetime = 0.55
		dust.emitting = true
		dust.position = Vector3(0, 0.12, 0)
		var process := ParticleProcessMaterial.new()
		process.direction = Vector3(0, 1, 0)
		process.spread = 42.0
		process.initial_velocity_min = 0.12
		process.initial_velocity_max = 0.75
		process.gravity = Vector3(0, -1.6, 0)
		process.scale_min = 0.025
		process.scale_max = 0.09
		process.color = Color(0.72, 0.49, 0.28, 0.55)
		dust.process_material = process
		var puff := SphereMesh.new()
		puff.radius = 0.055
		puff.height = 0.11
		dust.draw_pass_1 = puff
		hero.add_child(dust)

func _build_storm_wall() -> void:
	var wall := MeshInstance3D.new()
	wall.name = "VolumetricSandstormHorizon"
	var sphere := SphereMesh.new()
	sphere.radius = 95.0
	sphere.height = 48.0
	wall.mesh = sphere
	wall.position = Vector3(0, 19.0, -220.0)
	var shader := Shader.new()
	shader.code = """
shader_type spatial;
render_mode unshaded, cull_front, depth_draw_never, blend_mix;
void fragment() {
 vec3 p = VERTEX * 0.045;
 float n = sin(p.x*2.0 + TIME*0.12) * cos(p.y*2.7 - TIME*0.16) + sin(p.z*1.6 + p.x);
 float billow = smoothstep(-0.25, 0.72, n);
 ALBEDO = mix(vec3(0.22,0.13,0.075), vec3(0.66,0.40,0.21), billow);
 ALPHA = 0.10 + billow * 0.20;
}
"""
	var mat := ShaderMaterial.new()
	mat.shader = shader
	wall.material_override = mat
	add_child(wall)
	var storm_particles := GPUParticles3D.new()
	storm_particles.name = "StormCrosswindParticles"
	storm_particles.amount = 950
	storm_particles.lifetime = 3.2
	storm_particles.position = Vector3(0, 1.5, -170)
	var pp := ParticleProcessMaterial.new()
	pp.direction = Vector3(-1, 0.05, 0)
	pp.spread = 14.0
	pp.initial_velocity_min = 2.0
	pp.initial_velocity_max = 7.0
	pp.gravity = Vector3(0, -0.1, 0)
	pp.scale_min = 0.025
	pp.scale_max = 0.11
	pp.color = Color(0.62, 0.39, 0.22, 0.72)
	storm_particles.process_material = pp
	var dust := SphereMesh.new()
	dust.radius = 0.045
	dust.height = 0.09
	storm_particles.draw_pass_1 = dust
	add_child(storm_particles)

func _clip_voronoi_cell(poly: PackedVector2Array, seed: Vector2, other: Vector2) -> PackedVector2Array:
	var output := PackedVector2Array()
	if poly.size() < 3:
		return output
	var normal := other - seed
	var midpoint := (seed + other) * 0.5
	for i in range(poly.size()):
		var a := poly[i]
		var b := poly[(i + 1) % poly.size()]
		var da := (a - midpoint).dot(normal)
		var db := (b - midpoint).dot(normal)
		if da <= 0.0:
			output.append(a)
		if (da < 0.0 and db > 0.0) or (da > 0.0 and db < 0.0):
			output.append(a.lerp(b, da / (da - db)))
	return output

func _make_voronoi_prism(poly: PackedVector2Array, depth: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var count := poly.size()
	for i in range(1, count - 1):
		st.add_vertex(Vector3(poly[0].x, poly[0].y, depth))
		st.add_vertex(Vector3(poly[i].x, poly[i].y, depth))
		st.add_vertex(Vector3(poly[i + 1].x, poly[i + 1].y, depth))
		st.add_vertex(Vector3(poly[0].x, poly[0].y, -depth))
		st.add_vertex(Vector3(poly[i + 1].x, poly[i + 1].y, -depth))
		st.add_vertex(Vector3(poly[i].x, poly[i].y, -depth))
	for i in range(count):
		var a := poly[i]
		var b := poly[(i + 1) % count]
		var av := Vector3(a.x, a.y, -depth)
		var bv := Vector3(b.x, b.y, -depth)
		var at := Vector3(a.x, a.y, depth)
		var bt := Vector3(b.x, b.y, depth)
		st.add_vertex(av)
		st.add_vertex(bv)
		st.add_vertex(at)
		st.add_vertex(at)
		st.add_vertex(bv)
		st.add_vertex(bt)
	st.generate_normals()
	return st.commit()

func _add_voronoi_arch_cell(poly: PackedVector2Array, index: int, material: Material) -> void:
	if poly.size() < 3:
		return
	var piece := RigidBody3D.new()
	piece.name = "VoronoiArchCell_%02d" % index
	piece.freeze = true
	piece.position = Vector3(0, 0, -105.0)
	var visual := MeshInstance3D.new()
	visual.mesh = _make_voronoi_prism(poly, 0.68)
	visual.material_override = material
	piece.add_child(visual)
	var points := PackedVector3Array()
	for point in poly:
		points.append(Vector3(point.x, point.y, -0.68))
		points.append(Vector3(point.x, point.y, 0.68))
	var collision := CollisionShape3D.new()
	var shape := ConvexPolygonShape3D.new()
	shape.points = points
	collision.shape = shape
	piece.add_child(collision)
	add_child(piece)
	arch_pieces.append(piece)

func _build_fracture_arch() -> void:
	var stone_mat := StandardMaterial3D.new()
	stone_mat.albedo_color = Color(0.38, 0.27, 0.18)
	stone_mat.roughness = 0.98
	var rng := RandomNumberGenerator.new()
	rng.seed = 991827
	var outer_radius := 5.8
	var inner_radius := 4.25
	var segments := 14
	var cell_index := 0
	for segment_index in range(segments):
		var angle_a := PI * float(segment_index) / float(segments)
		var angle_b := PI * float(segment_index + 1) / float(segments)
		var wedge := PackedVector2Array([
			Vector2(cos(angle_a) * outer_radius, 0.35 + sin(angle_a) * outer_radius),
			Vector2(cos(angle_b) * outer_radius, 0.35 + sin(angle_b) * outer_radius),
			Vector2(cos(angle_b) * inner_radius, 0.35 + sin(angle_b) * inner_radius),
			Vector2(cos(angle_a) * inner_radius, 0.35 + sin(angle_a) * inner_radius)
		])
		var center := Vector2.ZERO
		for point in wedge:
			center += point
		center /= float(wedge.size())
		var offset := Vector2(rng.randf_range(-0.22,0.22), rng.randf_range(-0.16,0.16))
		var seed_a := center + offset
		var seed_b := center - offset
		if offset.length() < 0.08:
			seed_a += Vector2(0.12,0.04)
			seed_b -= Vector2(0.12,0.04)
		var cell_a := _clip_voronoi_cell(wedge, seed_a, seed_b)
		var cell_b := _clip_voronoi_cell(wedge, seed_b, seed_a)
		_add_voronoi_arch_cell(cell_a, cell_index, stone_mat)
		cell_index += 1
		_add_voronoi_arch_cell(cell_b, cell_index, stone_mat)
		cell_index += 1
	var trigger := Area3D.new()
	trigger.name = "ArchFractureTrigger"
	trigger.position = Vector3(0, 2.4, -105.0)
	var trigger_shape := CollisionShape3D.new()
	var area_shape := BoxShape3D.new()
	area_shape.size = Vector3(10.0, 6.0, 5.0)
	trigger_shape.shape = area_shape
	trigger.add_child(trigger_shape)
	trigger.body_entered.connect(_on_arch_body_entered)
	add_child(trigger)

func _on_arch_body_entered(body: Node3D) -> void:
	if arch_broken or not (body.name == "Player" or body.name == "Togeet"):
		return
	arch_broken = true
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	for piece in arch_pieces:
		piece.freeze = false
		var away := (piece.global_position - body.global_position).normalized()
		piece.apply_central_impulse(away * rng.randf_range(2.5, 5.5) + Vector3.UP * rng.randf_range(2.0, 4.5))
		piece.apply_torque_impulse(Vector3(rng.randf_range(-2,2), rng.randf_range(-2,2), rng.randf_range(-2,2)))
	var burst := GPUParticles3D.new()
	burst.name = "ArchDustBurst"
	burst.amount = 260
	burst.one_shot = true
	burst.emitting = true
	burst.position = Vector3(0, 2, -105)
	var process := ParticleProcessMaterial.new()
	process.direction = Vector3(0, 1, 0)
	process.spread = 75
	process.initial_velocity_min = 1.0
	process.initial_velocity_max = 5.0
	process.gravity = Vector3(0, -4, 0)
	process.color = Color(0.48, 0.34, 0.23, 0.8)
	burst.process_material = process
	var puff := SphereMesh.new()
	puff.radius = 0.09
	puff.height = 0.18
	burst.draw_pass_1 = puff
	add_child(burst)

func _build_cloth_banner() -> void:
	const COLS := 13
	const ROWS := 8
	for y in range(ROWS):
		for x in range(COLS):
			var p := Vector3(float(x) * 0.16, -float(y) * 0.12, 0)
			cloth_points.append(p)
			cloth_previous.append(p)
	cloth_mesh = ImmediateMesh.new()
	cloth_instance = MeshInstance3D.new()
	cloth_instance.name = "VerletSimulatedDesertBanner"
	cloth_instance.mesh = cloth_mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.08, 0.12, 0.20)
	mat.roughness = 0.78
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	cloth_instance.material_override = mat
	cloth_instance.position = Vector3(-8, 5.2, -126)
	add_child(cloth_instance)
	var pole := MeshInstance3D.new()
	var pole_mesh := CylinderMesh.new()
	pole_mesh.top_radius = 0.045
	pole_mesh.bottom_radius = 0.06
	pole_mesh.height = 5.4
	pole.mesh = pole_mesh
	pole.position = Vector3(-8, 2.7, -126)
	var metal := StandardMaterial3D.new()
	metal.albedo_color = Color(0.12,0.13,0.15)
	metal.metallic = 0.72
	metal.roughness = 0.32
	pole.material_override = metal
	add_child(pole)
	_update_cloth(0.0)

func _update_cloth(delta: float) -> void:
	if cloth_points.is_empty():
		return
	const COLS := 13
	const ROWS := 8
	for i in range(cloth_points.size()):
		if i % COLS == 0:
			continue
		var p := cloth_points[i]
		var velocity := (p - cloth_previous[i]) * 0.975
		cloth_previous[i] = p
		var wind := Vector3(0.018 + sin(Time.get_ticks_msec() * 0.002 + p.y * 2.0) * 0.012, -0.002, 0.012)
		cloth_points[i] = p + velocity + wind + Vector3.DOWN * delta * delta * 1.8
	for iteration in range(5):
		for i in range(cloth_points.size()):
			if i % COLS != COLS - 1:
				_constrain_cloth(i, i + 1, 0.16)
			if i + COLS < cloth_points.size():
				_constrain_cloth(i, i + COLS, 0.12)
	cloth_mesh.clear_surfaces()
	cloth_mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES, cloth_instance.material_override)
	for y in range(ROWS - 1):
		for x in range(COLS - 1):
			var a := y * COLS + x
			var b := a + 1
			var c := a + COLS
			var d := c + 1
			for idx in [a,c,b,b,c,d]:
				cloth_mesh.surface_add_vertex(cloth_points[idx])
	cloth_mesh.surface_end()

func _constrain_cloth(a: int, b: int, rest: float) -> void:
	var delta := cloth_points[b] - cloth_points[a]
	var length := delta.length()
	if length < 0.0001:
		return
	var correction := delta * ((length - rest) / length * 0.5)
	if a % 13 != 0:
		cloth_points[a] += correction
	if b % 13 != 0:
		cloth_points[b] -= correction

func _build_lightning_system() -> void:
	lightning_mesh = ImmediateMesh.new()
	lightning_instance = MeshInstance3D.new()
	lightning_instance.name = "FractalStormLightning"
	lightning_instance.mesh = lightning_mesh
	var glow := StandardMaterial3D.new()
	glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glow.albedo_color = Color(0.72, 0.86, 1.0)
	glow.emission_enabled = true
	glow.emission = Color(0.55, 0.78, 1.0)
	glow.emission_energy_multiplier = 7.0
	lightning_instance.material_override = glow
	add_child(lightning_instance)
	lightning_light = OmniLight3D.new()
	lightning_light.name = "LightningFlashLight"
	lightning_light.light_color = Color(0.55, 0.72, 1.0)
	lightning_light.light_energy = 0.0
	lightning_light.omni_range = 55.0
	lightning_light.position = Vector3(18, 28, -184)
	add_child(lightning_light)

func _make_bolt(a: Vector3, b: Vector3, bend: float, depth: int, points: PackedVector3Array) -> void:
	if depth <= 0:
		points.append(a)
		points.append(b)
		return
	var mid := a.lerp(b, 0.5)
	mid.x += randf_range(-bend, bend)
	mid.z += randf_range(-bend * 0.5, bend * 0.5)
	mid.y += randf_range(-bend * 0.25, bend * 0.25)
	_make_bolt(a, mid, bend * 0.55, depth - 1, points)
	_make_bolt(mid, b, bend * 0.55, depth - 1, points)

func _strike_lightning() -> void:
	var points := PackedVector3Array()
	_make_bolt(Vector3(22, 45, -184), Vector3(18, 0, -184), 8.0, 7, points)
	lightning_mesh.clear_surfaces()
	lightning_mesh.surface_begin(Mesh.PRIMITIVE_LINES, lightning_instance.material_override)
	for p in points:
		lightning_mesh.surface_add_vertex(p)
	lightning_mesh.surface_end()
	lightning_light.light_energy = 5.0
	lightning_clock = 5.0

func _update_storm(delta: float) -> void:
	storm_clock += delta
	lightning_clock -= delta
	if lightning_clock <= 0.0:
		_strike_lightning()
	elif lightning_light.light_energy > 0.0:
		lightning_light.light_energy = maxf(0.0, lightning_light.light_energy - delta * 18.0)
	var env_node := get_parent().get_node_or_null("CairoWorldEnvironment") as WorldEnvironment
	if env_node != null and env_node.environment != null:
		var intensity := 0.5 + 0.5 * sin(storm_clock * 0.18)
		env_node.environment.fog_density = lerpf(0.006, 0.012, intensity)

func _process(delta: float) -> void:
	_update_cloth(delta)
	_update_storm(delta)
