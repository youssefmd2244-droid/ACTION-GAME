extends Node3D

const MOVE_SPEED := 5.0
const LOOK_SENSITIVITY := 0.004
const BULLET_RANGE := 80.0

var player: CharacterBody3D
var camera_pivot: Node3D
var camera: Camera3D
var ammo := 30
var enemies: Array[CharacterBody3D] = []
var hud_label: Label
var controls_layer: CanvasLayer

func _ready() -> void:
	_setup_input_actions()
	_build_world()
	_build_player()
	_build_enemies()
	_build_hud()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _setup_input_actions() -> void:
	var actions := {
		"move_forward": KEY_W,
		"move_back": KEY_S,
		"move_left": KEY_A,
		"move_right": KEY_D
	}
	for action_name in actions:
		if not InputMap.has_action(action_name):
			InputMap.add_action(action_name)
		var key_event := InputEventKey.new()
		key_event.physical_keycode = actions[action_name]
		InputMap.action_add_event(action_name, key_event)

func _build_world() -> void:
	var world := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.42, 0.48, 0.58)
	env.ambient_light_energy = 0.65
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	world.environment = env
	add_child(world)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -28, 0)
	sun.light_energy = 1.3
	sun.shadow_enabled = true
	add_child(sun)

	var floor_body := StaticBody3D.new()
	var floor_mesh := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(100, 100)
	floor_mesh.mesh = plane
	var floor_mat := StandardMaterial3D.new()
	floor_mat.albedo_color = Color(0.12, 0.14, 0.16)
	floor_mat.roughness = 0.95
	floor_mesh.material_override = floor_mat
	floor_body.add_child(floor_mesh)
	var floor_collision := CollisionShape3D.new()
	var floor_shape := BoxShape3D.new()
	floor_shape.size = Vector3(100, 0.2, 100)
	floor_collision.shape = floor_shape
	floor_collision.position.y = -0.1
	floor_body.add_child(floor_collision)
	add_child(floor_body)

	# Greybox building silhouettes for the first performance-friendly blockout.
	for i in range(12):
		var building := MeshInstance3D.new()
		var block := BoxMesh.new()
		block.size = Vector3(randf_range(3.0, 6.0), randf_range(5.0, 14.0), randf_range(3.0, 6.0))
		building.mesh = block
		var material := StandardMaterial3D.new()
		material.albedo_color = Color(0.16, 0.18, 0.21)
		material.roughness = 0.9
		building.material_override = material
		building.position = Vector3(randf_range(-24, 24), block.size.y / 2.0, randf_range(-28, 18))
		add_child(building)

func _build_player() -> void:
	player = CharacterBody3D.new()
	player.name = "Player"
	player.position = Vector3(0, 1, 8)
	var collision := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.42
	capsule.height = 1.8
	collision.shape = capsule
	collision.position.y = 0.9
	player.add_child(collision)

	var mesh := MeshInstance3D.new()
	var model := CapsuleMesh.new()
	model.radius = 0.42
	model.height = 1.8
	mesh.mesh = model
	mesh.position.y = 0.9
	var body_mat := StandardMaterial3D.new()
	body_mat.albedo_color = Color(0.08, 0.1, 0.13)
	body_mat.metallic = 0.15
	mesh.material_override = body_mat
	player.add_child(mesh)
	add_child(player)

	camera_pivot = Node3D.new()
	camera_pivot.position.y = 1.55
	player.add_child(camera_pivot)
	camera = Camera3D.new()
	camera.position = Vector3(0, 0.35, 4.8)
	camera.rotation_degrees.x = -8
	camera.current = true
	camera_pivot.add_child(camera)

func _build_enemies() -> void:
	for i in range(4):
		var enemy := CharacterBody3D.new()
		enemy.name = "Target_%d" % i
		enemy.position = Vector3(-7.0 + i * 4.5, 0, -8.0 - (i % 2) * 5.0)
		var collision := CollisionShape3D.new()
		var capsule := CapsuleShape3D.new()
		capsule.radius = 0.42
		capsule.height = 1.8
		collision.shape = capsule
		collision.position.y = 0.9
		enemy.add_child(collision)
		var mesh := MeshInstance3D.new()
		var model := CapsuleMesh.new()
		model.radius = 0.42
		model.height = 1.8
		mesh.mesh = model
		mesh.position.y = 0.9
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.35, 0.055, 0.045)
		mat.roughness = 0.75
		mesh.material_override = mat
		enemy.add_child(mesh)
		add_child(enemy)
		enemies.append(enemy)

func _build_hud() -> void:
	controls_layer = CanvasLayer.new()
	add_child(controls_layer)
	hud_label = Label.new()
	hud_label.position = Vector2(20, 16)
	hud_label.add_theme_font_size_override("font_size", 20)
	hud_label.add_theme_color_override("font_color", Color.WHITE)
	controls_layer.add_child(hud_label)
	_update_hud()

	_add_hold_button("W", Vector2(92, -150), "move_forward")
	_add_hold_button("S", Vector2(92, -78), "move_back")
	_add_hold_button("A", Vector2(20, -78), "move_left")
	_add_hold_button("D", Vector2(164, -78), "move_right")

	var fire := Button.new()
	fire.text = "FIRE"
	fire.custom_minimum_size = Vector2(108, 58)
	fire.anchor_left = 1.0
	fire.anchor_right = 1.0
	fire.anchor_top = 1.0
	fire.anchor_bottom = 1.0
	fire.position = Vector2(-132, -150)
	fire.pressed.connect(_shoot)
	controls_layer.add_child(fire)

	var slow := Button.new()
	slow.text = "BULLET TIME"
	slow.custom_minimum_size = Vector2(132, 48)
	slow.anchor_left = 1.0
	slow.anchor_right = 1.0
	slow.anchor_top = 1.0
	slow.anchor_bottom = 1.0
	slow.position = Vector2(-156, -82)
	slow.pressed.connect(_toggle_slow_motion)
	controls_layer.add_child(slow)

func _add_hold_button(caption: String, offset: Vector2, action_name: String) -> void:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(64, 64)
	button.anchor_left = 0.0
	button.anchor_right = 0.0
	button.anchor_top = 1.0
	button.anchor_bottom = 1.0
	button.position = Vector2(20, -20) + offset
	button.button_down.connect(func(): Input.action_press(action_name))
	button.button_up.connect(func(): Input.action_release(action_name))
	controls_layer.add_child(button)

func _update_hud() -> void:
	if is_instance_valid(hud_label):
		hud_label.text = "CAIRO SHADOWS   |   AMMO %d   |   TARGETS %d" % [ammo, enemies.size()]

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_rotate_camera(event.relative)
	elif event is InputEventScreenDrag and event.position.x > get_viewport().get_visible_rect().size.x * 0.4:
		_rotate_camera(event.relative)
	elif event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _rotate_camera(relative: Vector2) -> void:
	if not is_instance_valid(player):
		return
	player.rotate_y(-relative.x * LOOK_SENSITIVITY)
	camera_pivot.rotation.x = clamp(camera_pivot.rotation.x - relative.y * LOOK_SENSITIVITY, -0.8, 0.35)

func _physics_process(delta: float) -> void:
	if not is_instance_valid(player):
		return
	var x := Input.get_action_strength("move_right") - Input.get_action_strength("move_left")
	var z := Input.get_action_strength("move_back") - Input.get_action_strength("move_forward")
	var direction := (player.transform.basis * Vector3(x, 0, z)).normalized()
	player.velocity.x = direction.x * MOVE_SPEED
	player.velocity.z = direction.z * MOVE_SPEED
	if not player.is_on_floor():
		player.velocity.y -= 18.0 * delta
	else:
		player.velocity.y = 0.0
	player.move_and_slide()

func _shoot() -> void:
	if ammo <= 0:
		return
	ammo -= 1
	var origin := camera.global_position
	var target_point := origin + -camera.global_transform.basis.z * BULLET_RANGE
	var query := PhysicsRayQueryParameters3D.create(origin, target_point)
	query.exclude = [player.get_rid()]
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if not hit.is_empty():
		var target: Object = hit.collider
		if target is CharacterBody3D and enemies.has(target):
			enemies.erase(target)
			target.queue_free()
	_update_hud()

func _toggle_slow_motion() -> void:
	Engine.time_scale = 0.35 if Engine.time_scale > 0.5 else 1.0

func _exit_tree() -> void:
	Engine.time_scale = 1.0
