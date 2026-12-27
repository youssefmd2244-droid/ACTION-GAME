extends Node3D
## Isolated visual vertical slice. Does not replace or modify the production main scene.
## Target: Godot 4.4, Compatibility renderer, Android-friendly baseline.
## CI validates the generated CC0 GLB assets and touch-input smoke path (including imported animation clips).

const BLOCK_SIZE := 42.0
const ROAD_WIDTH := 12.0
const WALK_SPEED := 5.0
const SPRINT_SPEED := 8.0

var player: CharacterBody3D
var camera: Camera3D
var cinematic_time := 0.0
var intro_active := true
var sun: DirectionalLight3D
var quality_label: Label3D
var touch_buttons: Array[Button] = []
var character_animation: AnimationPlayer

func _ready() -> void:
	_build_environment()
	_build_ground_and_road()
	_build_city_block()
	_build_street_lighting()
	_build_player()
	_build_hud()
	_build_touch_controls()
	print("VISUAL_SLICE_READY: Cairo rainy-night district test scene")

func _build_environment() -> void:
	var world := WorldEnvironment.new()
	world.name = "CinematicWorldEnvironment"
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color(0.018, 0.035, 0.075)
	sky_material.sky_horizon_color = Color(0.19, 0.16, 0.14)
	sky_material.ground_bottom_color = Color(0.025, 0.028, 0.035)
	sky_material.ground_horizon_color = Color(0.11, 0.09, 0.08)
	sky_material.sun_angle_max = 8.0
	sky.sky_material = sky_material
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.28, 0.34, 0.48)
	env.ambient_light_energy = 0.42
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 0.92
	env.tonemap_white = 5.0
	env.glow_enabled = true
	env.glow_intensity = 0.22
	env.glow_strength = 0.45
	env.fog_enabled = true
	env.fog_light_color = Color(0.22, 0.24, 0.29)
	env.fog_density = 0.009
	env.fog_sky_affect = 0.35
	world.environment = env
	add_child(world)

	sun = DirectionalLight3D.new()
	sun.name = "Moonlight"
	sun.rotation_degrees = Vector3(-48.0, -28.0, 0.0)
	sun.light_color = Color(0.52, 0.62, 0.82)
	sun.light_energy = 0.38
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 55.0
	add_child(sun)

func _material(color: Color, roughness: float = 0.8, metallic: float = 0.0) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = roughness
	mat.metallic = metallic
	# Procedural, runtime-generated PBR maps: no unlicensed third-party textures.
	var albedo_noise := FastNoiseLite.new()
	albedo_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX
	albedo_noise.frequency = 0.075
	albedo_noise.fractal_octaves = 3
	var albedo_map := NoiseTexture2D.new()
	albedo_map.width = 256
	albedo_map.height = 256
	albedo_map.seamless = true
	albedo_map.noise = albedo_noise
	mat.albedo_texture = albedo_map
	var rough_noise := FastNoiseLite.new()
	rough_noise.frequency = 0.045
	var rough_map := NoiseTexture2D.new()
	rough_map.width = 128
	rough_map.height = 128
	rough_map.seamless = true
	rough_map.noise = rough_noise
	mat.roughness_texture = rough_map
	var normal_noise := FastNoiseLite.new()
	normal_noise.frequency = 0.11
	var normal_map := NoiseTexture2D.new()
	normal_map.width = 128
	normal_map.height = 128
	normal_map.seamless = true
	normal_map.noise = normal_noise
	normal_map.as_normal_map = true
	mat.normal_texture = normal_map
	mat.normal_enabled = true
	mat.normal_scale = 0.22
	return mat

func _box(parent: Node3D, node_name: String, pos: Vector3, size: Vector3, mat: Material, collision: bool = false) -> MeshInstance3D:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = node_name
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh_instance.mesh = mesh
	mesh_instance.position = pos
	mesh_instance.material_override = mat
	parent.add_child(mesh_instance)
	if collision:
		var body := StaticBody3D.new()
		body.name = node_name + "_Collision"
		var shape := CollisionShape3D.new()
		var box_shape := BoxShape3D.new()
		box_shape.size = size
		shape.shape = box_shape
		body.position = pos
		body.add_child(shape)
		parent.add_child(body)
	return mesh_instance

func _build_ground_and_road() -> void:
	var asphalt := _material(Color(0.055, 0.064, 0.075), 0.24, 0.12)
	var concrete := _material(Color(0.28, 0.27, 0.25), 0.92)
	var road := _box(self, "Wet_Asphalt_Road", Vector3(0, -0.12, 0), Vector3(ROAD_WIDTH, 0.2, 100), asphalt)
	road.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_box(self, "Left_Sidewalk", Vector3(-8.0, 0.0, 0), Vector3(4.0, 0.3, 100), concrete)
	_box(self, "Right_Sidewalk", Vector3(8.0, 0.0, 0), Vector3(4.0, 0.3, 100), concrete)
	var floor_body := StaticBody3D.new()
	floor_body.name = "Street_Walkable_Collision"
	var floor_shape := CollisionShape3D.new()
	var floor_box := BoxShape3D.new()
	floor_box.size = Vector3(24.0, 0.4, 100.0)
	floor_shape.shape = floor_box
	floor_body.position = Vector3(0.0, -0.35, 0.0)
	floor_body.add_child(floor_shape)
	add_child(floor_body)
	var marking := _material(Color(0.68, 0.61, 0.42), 0.62)
	for z in range(-45, 50, 12):
		_box(self, "Lane_Marking", Vector3(0, -0.012, float(z)), Vector3(0.12, 0.025, 4.5), marking)
	var puddle_mat := _material(Color(0.045, 0.07, 0.10, 0.78), 0.08, 0.28)
	for i in range(12):
		var puddle := _box(self, "Puddle_%02d" % i, Vector3(-4.5 + float(i % 4) * 2.8, -0.006, -34.0 + float(i / 4) * 25.0), Vector3(1.2 + float(i % 3) * 0.55, 0.012, 0.7 + float(i % 2) * 0.5), puddle_mat)
		puddle.rotation_degrees.y = float((i * 29) % 65)
		puddle.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _build_city_block() -> void:
	if ResourceLoader.exists("res://assets/generated/cairo_facade.glb"):
		var facade_pack := load("res://assets/generated/cairo_facade.glb") as PackedScene
		if facade_pack != null:
			for side in [-1.0, 1.0]:
				for segment in range(5):
					var facade := facade_pack.instantiate() as Node3D
					facade.name = "Generated_CC0_Cairo_Facade"
					facade.position = Vector3(side * 14.0, 0.0, -38.0 + float(segment) * 19.0)
					facade.scale = Vector3(1.35, 1.35, 1.35)
					add_child(facade)
			return
	var plaster := _material(Color(0.34, 0.29, 0.24), 0.94)
	var aged_plaster := _material(Color(0.23, 0.22, 0.20), 0.96)
	var dark_metal := _material(Color(0.045, 0.055, 0.065), 0.38, 0.62)
	var glass := _material(Color(0.035, 0.085, 0.13), 0.12, 0.42)
	var warm_window := _material(Color(0.95, 0.53, 0.19), 0.32, 0.0)
	var sign_mat := _material(Color(0.24, 0.055, 0.035), 0.6)
	for side in [-1.0, 1.0]:
		for segment in range(5):
			var z := -38.0 + float(segment) * 19.0
			var x := side * 14.0
			var height := 12.0 + float((segment * 7) % 4) * 2.2
			var facade_mat: Material = plaster if segment % 2 == 0 else aged_plaster
			_box(self, "Cairo_Facade_%s_%02d" % [str(side), segment], Vector3(x, height * 0.5, z), Vector3(10.0, height, 17.5), facade_mat, true)
			_box(self, "Roof_Parapet", Vector3(x, height + 0.35, z), Vector3(10.2, 0.7, 17.7), aged_plaster)
			for floor_index in range(1, int(height / 3.0)):
				for window_index in range(3):
					var wx := x - side * 3.0 + float(window_index) * 3.0
					var wy := 1.8 + float(floor_index) * 3.0
					var window_mat: Material = warm_window if (segment + floor_index + window_index) % 4 == 0 else glass
					_box(self, "Window", Vector3(wx, wy, z - 8.82), Vector3(1.45, 1.65, 0.08), window_mat)
					_box(self, "Window_Frame", Vector3(wx, wy, z - 8.9), Vector3(1.58, 1.78, 0.07), dark_metal)
					_box(self, "Balcony_Slab", Vector3(wx, wy - 1.05, z - 9.35), Vector3(2.1, 0.14, 1.0), dark_metal)
					_box(self, "Balcony_Rail", Vector3(wx, wy - 0.58, z - 9.78), Vector3(2.0, 0.75, 0.07), dark_metal)
			_box(self, "Shop_Shutter", Vector3(x - side * 4.0, 1.35, z - 8.95), Vector3(3.4, 2.6, 0.16), dark_metal)
			_box(self, "Fictional_Shop_Sign", Vector3(x - side * 4.0, 3.0, z - 9.0), Vector3(4.2, 0.75, 0.2), sign_mat)
			for ac_index in range(2):
				_box(self, "AC_Outdoor_Unit", Vector3(x - side * 3.2 + float(ac_index) * 5.0, 5.2 + float(ac_index) * 2.7, z - 9.2), Vector3(1.1, 0.65, 0.55), dark_metal)
			for cable_index in range(3):
				var cable := MeshInstance3D.new()
				var cable_mesh := CylinderMesh.new()
				cable_mesh.top_radius = 0.035
				cable_mesh.bottom_radius = 0.035
				cable_mesh.height = 17.0
				cable.mesh = cable_mesh
				cable.position = Vector3(x - side * 5.0 + float(cable_index) * 0.35, 7.5, z)
				cable.rotation_degrees.z = 90.0
				cable.material_override = dark_metal
				add_child(cable)

func _build_street_lighting() -> void:
	var pole_mat := _material(Color(0.045, 0.052, 0.06), 0.34, 0.7)
	var lamp_mat := _material(Color(1.0, 0.66, 0.32), 0.22, 0.0)
	for side in [-1.0, 1.0]:
		for i in range(5):
			var z := -34.0 + float(i) * 17.0
			var x := side * 7.6
			_box(self, "Street_Lamp_Pole", Vector3(x, 4.0, z), Vector3(0.16, 8.0, 0.16), pole_mat)
			_box(self, "Street_Lamp_Head", Vector3(x - side * 0.65, 8.0, z), Vector3(1.4, 0.18, 0.35), lamp_mat)
			var light := OmniLight3D.new()
			light.position = Vector3(x - side * 0.65, 7.7, z)
			light.light_color = Color(1.0, 0.58, 0.29)
			light.light_energy = 1.1
			light.omni_range = 10.0
			light.shadow_enabled = false
			add_child(light)

func _build_player() -> void:
	player = CharacterBody3D.new()
	player.name = "VerticalSlicePlayer"
	player.position = Vector3(0, 1.1, 16)
	add_child(player)
	var imported_character: Node3D
	if ResourceLoader.exists("res://assets/generated/cairo_runner.glb"):
		var character_scene := load("res://assets/generated/cairo_runner.glb") as PackedScene
		if character_scene != null:
			imported_character = character_scene.instantiate() as Node3D
	if imported_character != null:
		imported_character.name = "RiggedCairoRunner"
		imported_character.position.y = 0.02
		imported_character.scale = Vector3.ONE
		player.add_child(imported_character)
		character_animation = imported_character.find_child("AnimationPlayer", true, false) as AnimationPlayer
	else:
		# Safe fallback while the Blender-generated rigged asset is being built by CI.
		var capsule := CapsuleMesh.new()
		capsule.radius = 0.42
		capsule.height = 1.8
		var body_mesh := MeshInstance3D.new()
		body_mesh.mesh = capsule
		body_mesh.material_override = _material(Color(0.18, 0.12, 0.14), 0.72)
		body_mesh.position.y = 0.9
		player.add_child(body_mesh)
	var collider := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.42
	shape.height = 1.8
	collider.shape = shape
	player.add_child(collider)
	var camera_pivot := Node3D.new()
	camera_pivot.name = "CameraPivot"
	camera_pivot.position = Vector3(0, 1.45, 0)
	player.add_child(camera_pivot)
	camera = Camera3D.new()
	camera.name = "ThirdPersonCamera"
	camera.position = Vector3(0, 2.8, 6.8)
	camera.fov = 68.0
	camera.current = true
	camera_pivot.add_child(camera)
	camera.look_at(player.global_position + Vector3(0, 1.0, -5.0))

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	layer.name = "VisualSliceHUD"
	add_child(layer)
	var label := Label.new()
	label.position = Vector2(24, 20)
	label.text = "CAIRO SHADOWS  |  VISUAL VERTICAL SLICE\nRainy-night district • Third-person prototype\nWASD / arrows: move   Shift: sprint   Mouse: look"
	label.add_theme_font_size_override("font_size", 17)
	label.add_theme_color_override("font_color", Color(0.91, 0.91, 0.88))
	layer.add_child(label)

func _build_touch_controls() -> void:
	var layer := get_node_or_null("VisualSliceHUD") as CanvasLayer
	if layer == null:
		return
	var root := Control.new()
	root.name = "TouchControls"
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(root)
	var viewport_size := get_viewport().get_visible_rect().size
	var button_size := Vector2(76.0, 68.0)
	var base := Vector2(28.0, viewport_size.y - 230.0)
	_add_touch_button(root, "◀", "move_left", base)
	_add_touch_button(root, "▶", "move_right", base + Vector2(164.0, 0.0))
	_add_touch_button(root, "▲", "move_forward", base + Vector2(82.0, -74.0))
	_add_touch_button(root, "▼", "move_back", base + Vector2(82.0, 0.0))
	_add_touch_button(root, "RUN", "sprint", Vector2(viewport_size.x - 126.0, viewport_size.y - 150.0), Vector2(98.0, 78.0))
	root.visible = OS.has_feature("mobile") or OS.has_feature("android") or OS.has_feature("ios")

func _add_touch_button(parent: Control, caption: String, action: String, button_position: Vector2, button_size: Vector2 = Vector2(76.0, 68.0)) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	var control := Button.new()
	control.text = caption
	control.position = button_position
	control.size = button_size
	control.focus_mode = Control.FOCUS_NONE
	control.add_theme_font_size_override("font_size", 22)
	control.modulate = Color(1.0, 1.0, 1.0, 0.78)
	control.button_down.connect(_press_touch_action.bind(action))
	control.button_up.connect(_release_touch_action.bind(action))
	parent.add_child(control)
	touch_buttons.append(control)

func _press_touch_action(action: String) -> void:
	Input.action_press(action)

func _release_touch_action(action: String) -> void:
	Input.action_release(action)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenDrag:
		var screen_size := get_viewport().get_visible_rect().size
		if event.position.x > screen_size.x * 0.43:
			player.rotate_y(-event.relative.x * 0.004)
			camera.rotate_x(-event.relative.y * 0.003)
			camera.rotation.x = clampf(camera.rotation.x, -0.55, 0.35)
	elif event is InputEventMouseButton and event.pressed:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		player.rotate_y(-event.relative.x * 0.003)
		camera.rotate_x(-event.relative.y * 0.002)
		camera.rotation.x = clampf(camera.rotation.x, -0.55, 0.35)

func _physics_process(delta: float) -> void:
	if player == null:
		return
	var input_vector := Vector2.ZERO
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT) or Input.is_action_pressed("move_left"):
		input_vector.x -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT) or Input.is_action_pressed("move_right"):
		input_vector.x += 1.0
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP) or Input.is_action_pressed("move_forward"):
		input_vector.y -= 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN) or Input.is_action_pressed("move_back"):
		input_vector.y += 1.0
	input_vector = input_vector.normalized()
	var direction := (player.global_transform.basis * Vector3(input_vector.x, 0, input_vector.y)).normalized()
	var is_sprinting := Input.is_key_pressed(KEY_SHIFT) or Input.is_action_pressed("sprint")
	var speed := SPRINT_SPEED if is_sprinting else WALK_SPEED
	player.velocity.x = direction.x * speed
	player.velocity.z = direction.z * speed
	if not player.is_on_floor():
		player.velocity.y -= 22.0 * delta
	else:
		player.velocity.y = -0.2
	player.move_and_slide()
	if character_animation != null:
		var clip := "Walk" if input_vector.length() > 0.05 else "Idle"
		if character_animation.has_animation(clip) and character_animation.current_animation != clip:
			character_animation.play(clip)

func _process(delta: float) -> void:
	cinematic_time += delta
	if intro_active and cinematic_time < 5.0:
		var angle := cinematic_time * 0.12
		var target := Vector3(sin(angle) * 22.0, 9.0 + sin(cinematic_time * 0.35) * 0.8, 24.0 + cos(angle) * 9.0)
		camera.global_position = target
		camera.look_at(Vector3(0, 4.0, -4.0))
	else:
		intro_active = false
		var target_position := player.global_position + player.global_transform.basis * Vector3(0, 3.0, 7.5)
		camera.global_position = camera.global_position.lerp(target_position, 1.0 - exp(-4.0 * delta))
		camera.look_at(player.global_position + Vector3(0, 1.2, -2.0))
