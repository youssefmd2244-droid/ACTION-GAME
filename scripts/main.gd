extends Node3D

const HERO_MODELS = preload("res://scripts/hero_models.gd")
const JOYSTICK_SCRIPT = preload("res://scripts/virtual_joystick.gd")
const MOVE_SPEED := 5.0
const YOUSSEF_MOVE_SPEED := 5.0
const TOGEET_MOVE_SPEED := 5.6
const LOOK_SENSITIVITY := 0.004
const GAMEPAD_LOOK_SPEED := 1250.0
const GAMEPAD_DEADZONE := 0.22
const BULLET_RANGE := 80.0
const MAGAZINE_SIZE := 30
const ENEMY_MAX_HEALTH := 3
const ENEMY_MOVE_SPEED := 1.65
const ENEMY_ATTACK_RANGE := 2.0
const LOCALE_FILE := "res://translations/locales.json"
const FONT_PATHS := {
	"ar": "res://fonts/NotoSansArabic.ttf",
	"zh": "res://fonts/NotoSansSC.ttf",
	"ja": "res://fonts/NotoSansJP.ttf",
	"ko": "res://fonts/NotoSansKR.ttf",
	"hi": "res://fonts/NotoSansDevanagari.ttf"
}

var player: CharacterBody3D
var hero_youssef: CharacterBody3D
var hero_togeet: CharacterBody3D
var camera_pivot: Node3D
var camera: Camera3D
var camera_rest_position := Vector3.ZERO
var finisher_camera_shake_timer := 0.0
var finisher_camera_shake_duration := 0.0
var finisher_camera_shake_strength := 0.0
var ammo := MAGAZINE_SIZE
var reserve_ammo := 90
var player_health := 100
var enemy_health: Dictionary = {}
var enemy_armor: Dictionary = {}
var enemy_attack_cooldowns: Dictionary = {}
var enemy_squad_attack_timer := 0.0
var hit_feedback_timer := 0.0
var hit_feedback_label: Label
var enemies: Array[CharacterBody3D] = []
var hud_label: Label
var boss_name_label: Label
var boss_health_bar: ProgressBar
var controls_layer: CanvasLayer
var language_picker: OptionButton
var dialogue_label: Label
var voice_player: AudioStreamPlayer
var voice_manifest: Dictionary = {}
var mission_label: Label
var next_dialogue_button: Button
var hero_switch_button: Button
var locale_data: Dictionary = {}
var current_locale := "ar_EG"
var dialogue_index := 0
var mission_phase := "approach_cafe"
var mission_completion_kind := ""
var mission_wave_index := 1
var side_evidence_collected := 0
var side_evidence_complete := false
var side_evidence_markers: Array[Node3D] = []
var mission_dialogue_active := false
var mission_dialogue_index := 0
var mission_dialogue_lines: Array[String] = []
var mission_marker: MeshInstance3D
var game_started := false
var current_difficulty := "normal"
var melee_cooldown := 0.0
var dodge_timer := 0.0
var parry_timer := 0.0
var parry_cooldown := 0.0
var hero_action_lock := 0.0
var menu_layer: CanvasLayer
var main_menu: Control
var pause_menu: Control
var status_label: Label
var difficulty_picker: OptionButton
var virtual_joystick: Control
var joystick_vector := Vector2.ZERO
var joystick_mode := false
var movement_mode_button: Button
var slide_timer := 0.0
var slide_cooldown := 0.0
var slide_direction := Vector3.ZERO
var cover_stance := false
var cover_status_timer := 0.0
var combo_stage := 0
var combo_window := 0.0
var finisher_pulse_active := false
var finisher_previous_time_scale := 1.0
var finisher_feedback_timer := 0.0
var enemy_hit_stun: Dictionary = {}
var enemy_is_boss: Dictionary = {}
var enemy_roles: Dictionary = {}
var enemy_boss_phases: Dictionary = {}
var enemy_attack_windups: Dictionary = {}
var active_boss_hazards: Array[Dictionary] = []
var active_accountant_drones: Array[Dictionary] = []
var rooftop_reveal: Node3D
var ending_dialogue_active := false
var ending_dialogue_index := 0
var ending_dialogue_lines: Array[String] = []
var enemy_last_seen_positions: Dictionary = {}
var enemy_search_timers: Dictionary = {}
var weapon_show_timer := 0.0
var reload_timer := 0.0
var reload_pending := 0
var dodge_direction := Vector3.ZERO
var world_environment: WorldEnvironment
var sun_light: DirectionalLight3D
var graphics_profile := "auto"
var graphics_sample_timer := 0.0
var graphics_profile_hold_timer := 0.0
var graphics_fps_average := 60.0
var graphics_quality_applied := "balanced"
var street_lights: Array[OmniLight3D] = []
var gamepad_vibration_enabled := true
var locked_enemy: CharacterBody3D
var lock_target_label: Label
var lock_refresh_timer := 0.0
var active_grenades: Array[Dictionary] = []
var grenade_cooldown := 0.0
var sniper_reposition_timers: Dictionary = {}
var combat_sfx_streams: Dictionary = {}
var combat_sfx_players: Array[AudioStreamPlayer] = []
var combat_sfx_player_cursor := 0
var weapon_recoil_timer := 0.0
var weapon_recoil_duration := 0.0
var weapon_recoil_strength := 0.0
var combat_camera_impact_timer := 0.0
var combat_camera_impact_duration := 0.0
var combat_camera_impact_strength := 0.0

func _ready() -> void:
	_load_locales()
	_load_voice_manifest()
	_setup_input_actions()
	_build_world()
	_build_side_mission_evidence()
	var cairo_district := Node3D.new()
	cairo_district.name = "CairoDowntownDistrict"
	cairo_district.set_script(load("res://scripts/cairo_district_builder.gd"))
	add_child(cairo_district)
	_build_player()
	_build_enemies()
	_build_hud()
	_init_combat_audio()
	_apply_language()
	_build_frontend()
	game_started = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _load_locales() -> void:
	var file := FileAccess.open(LOCALE_FILE, FileAccess.READ)
	if file == null:
		push_error("Could not open localization file: " + LOCALE_FILE)
		return
	var parsed = JSON.parse_string(file.get_as_text())
	if parsed is Dictionary:
		locale_data = parsed
	else:
		push_error("Localization JSON is invalid.")

func _setup_input_actions() -> void:
	# One shared action map keeps keyboard/mouse, gamepad and touch controls in sync.
	var key_bindings := {
		"move_forward": KEY_W, "move_back": KEY_S,
		"move_left": KEY_A, "move_right": KEY_D,
		"sprint": KEY_SHIFT, "jump": KEY_SPACE,
		"reload": KEY_R, "melee_light": KEY_F,
		"melee_heavy": KEY_G, "dodge": KEY_V,
		"slide": KEY_C, "switch_hero": KEY_Q,
		"pause": KEY_ESCAPE, "lock_on": KEY_T,
		"target_next": KEY_E, "target_previous": KEY_Z,
		"parry": KEY_X, "cover": KEY_CTRL
	}
	var action_names := [
		"move_forward", "move_back", "move_left", "move_right",
		"look_left", "look_right", "look_up", "look_down",
		"sprint", "jump", "fire", "reload", "melee_light",
		"melee_heavy", "dodge", "parry", "slide", "cover", "switch_hero", "pause", "lock_on", "target_next", "target_previous", "grenade"
	]
	for action_name in action_names:
		if not InputMap.has_action(action_name):
			InputMap.add_action(action_name)
		InputMap.action_erase_events(action_name)
		InputMap.action_set_deadzone(action_name, GAMEPAD_DEADZONE)

	var grenade_key := InputEventKey.new()
	grenade_key.physical_keycode = KEY_H
	InputMap.action_add_event("grenade", grenade_key)

	for action_name in key_bindings:
		var key_event := InputEventKey.new()
		key_event.physical_keycode = key_bindings[action_name]
		InputMap.action_add_event(action_name, key_event)

	# Mouse remains the primary PC firing control.
	var mouse_fire := InputEventMouseButton.new()
	mouse_fire.button_index = MOUSE_BUTTON_LEFT
	InputMap.action_add_event("fire", mouse_fire)

	# Left stick movement and right stick camera look.
	var axis_bindings := {
		"move_forward": [JOY_AXIS_LEFT_Y, -1.0],
		"move_back": [JOY_AXIS_LEFT_Y, 1.0],
		"move_left": [JOY_AXIS_LEFT_X, -1.0],
		"move_right": [JOY_AXIS_LEFT_X, 1.0],
		"look_up": [JOY_AXIS_RIGHT_Y, -1.0],
		"look_down": [JOY_AXIS_RIGHT_Y, 1.0],
		"look_left": [JOY_AXIS_RIGHT_X, -1.0],
		"look_right": [JOY_AXIS_RIGHT_X, 1.0],
		"fire": [JOY_AXIS_TRIGGER_RIGHT, 1.0],
		"cover": [JOY_AXIS_TRIGGER_LEFT, 1.0]
	}
	for action_name in axis_bindings:
		var motion := InputEventJoypadMotion.new()
		motion.axis = axis_bindings[action_name][0]
		motion.axis_value = axis_bindings[action_name][1]
		InputMap.action_add_event(action_name, motion)

	# Standard Xbox / PlayStation face, shoulder and menu button layout.
	var button_bindings := {
		"sprint": JOY_BUTTON_LEFT_STICK,
		"jump": JOY_BUTTON_A,
		"melee_light": JOY_BUTTON_X,
		"melee_heavy": JOY_BUTTON_Y,
		"dodge": JOY_BUTTON_B,
		"slide": JOY_BUTTON_RIGHT_STICK,
		"switch_hero": JOY_BUTTON_LEFT_SHOULDER,
		"reload": JOY_BUTTON_RIGHT_SHOULDER,
		"pause": JOY_BUTTON_START,
		"lock_on": JOY_BUTTON_DPAD_UP,
		"target_next": JOY_BUTTON_DPAD_RIGHT,
		"target_previous": JOY_BUTTON_DPAD_LEFT,
		"parry": JOY_BUTTON_DPAD_DOWN
	}
	for action_name in button_bindings:
		var button_event := InputEventJoypadButton.new()
		button_event.button_index = button_bindings[action_name]
		InputMap.action_add_event(action_name, button_event)

func _build_world() -> void:
	world_environment = WorldEnvironment.new()
	world_environment.name = "CairoWorldEnvironment"
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color(0.075, 0.13, 0.22)
	sky_material.sky_horizon_color = Color(0.78, 0.48, 0.29)
	sky_material.ground_bottom_color = Color(0.055, 0.06, 0.075)
	sky_material.ground_horizon_color = Color(0.30, 0.24, 0.19)
	sky_material.sun_angle_max = 18.0
	sky_material.energy_multiplier = 0.85
	sky.sky_material = sky_material
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.48, 0.43, 0.38)
	env.ambient_light_energy = 0.72
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 1.05
	env.fog_enabled = true
	env.fog_light_color = Color(0.62, 0.48, 0.37)
	env.fog_density = 0.006
	env.fog_sky_affect = 0.35
	world_environment.environment = env
	add_child(world_environment)

	sun_light = DirectionalLight3D.new()
	sun_light.name = "CairoSun"
	sun_light.rotation_degrees = Vector3(-38, -28, 0)
	sun_light.light_color = Color(1.0, 0.82, 0.65)
	sun_light.light_energy = 1.15
	sun_light.shadow_enabled = true
	sun_light.directional_shadow_max_distance = 55.0
	add_child(sun_light)
	_apply_graphics_quality("balanced")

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

	# Procedural Cairo street blockout: keep the central road clear.
	for i in range(12):
		var side := -1.0 if i % 2 == 0 else 1.0
		var row := int(i / 2)
		var building_size := Vector3(randf_range(4.0, 6.5), randf_range(6.0, 15.0), randf_range(5.0, 8.0))
		var building_body := StaticBody3D.new()
		building_body.name = "CairoBuilding_%02d" % i
		building_body.position = Vector3(side * randf_range(11.0, 19.0), 0.0, -25.0 + row * 10.0)
		var building := MeshInstance3D.new()
		var block := BoxMesh.new()
		block.size = building_size
		building.mesh = block
		building.position.y = building_size.y / 2.0
		var material := StandardMaterial3D.new()
		material.albedo_color = Color(0.16, 0.18, 0.21)
		material.roughness = 0.9
		building.material_override = material
		building_body.add_child(building)
		var building_collision := CollisionShape3D.new()
		var building_shape := BoxShape3D.new()
		building_shape.size = building_size
		building_collision.shape = building_shape
		building_collision.position.y = building_size.y / 2.0
		building_body.add_child(building_collision)
		add_child(building_body)

	# Simple painted centre-line markings to establish a readable street.
	for i in range(9):
		var marking := MeshInstance3D.new()
		var stripe := BoxMesh.new()
		stripe.size = Vector3(0.14, 0.025, 2.4)
		marking.mesh = stripe
		var stripe_material := StandardMaterial3D.new()
		stripe_material.albedo_color = Color(0.78, 0.69, 0.48)
		stripe_material.roughness = 0.8
		marking.material_override = stripe_material
		marking.position = Vector3(0.0, 0.015, -40.0 + i * 10.0)
		add_child(marking)

	_spawn_cairo_street_lights()
	_apply_graphics_quality(graphics_quality_applied)
	_spawn_destructible_street_props()


func _spawn_cairo_street_lights() -> void:
	var pole_material := StandardMaterial3D.new()
	pole_material.albedo_color = Color(0.075, 0.085, 0.095)
	pole_material.metallic = 0.72
	pole_material.roughness = 0.38
	var lamp_material := StandardMaterial3D.new()
	lamp_material.albedo_color = Color(1.0, 0.68, 0.28)
	lamp_material.emission_enabled = true
	lamp_material.emission = Color(1.0, 0.48, 0.12)
	lamp_material.emission_energy_multiplier = 2.0
	for side in [-1.0, 1.0]:
		for row in range(3):
			var lamp_root := Node3D.new()
			lamp_root.name = "CairoStreetLamp_%s_%02d" % ["L" if side < 0.0 else "R", row]
			lamp_root.position = Vector3(side * 7.2, 0.0, -7.0 - row * 18.0)
			var pole := MeshInstance3D.new()
			var pole_mesh := CylinderMesh.new()
			pole_mesh.top_radius = 0.055
			pole_mesh.bottom_radius = 0.09
			pole_mesh.height = 4.0
			pole.mesh = pole_mesh
			pole.position.y = 2.0
			pole.material_override = pole_material
			lamp_root.add_child(pole)
			var arm := MeshInstance3D.new()
			var arm_mesh := BoxMesh.new()
			arm_mesh.size = Vector3(0.75, 0.08, 0.10)
			arm.mesh = arm_mesh
			arm.position = Vector3(-side * 0.28, 3.92, 0.0)
			arm.material_override = pole_material
			lamp_root.add_child(arm)
			var bulb := MeshInstance3D.new()
			var bulb_mesh := SphereMesh.new()
			bulb_mesh.radius = 0.12
			bulb_mesh.height = 0.24
			bulb.mesh = bulb_mesh
			bulb.position = Vector3(-side * 0.58, 3.82, 0.0)
			bulb.material_override = lamp_material
			lamp_root.add_child(bulb)
			var light := OmniLight3D.new()
			light.name = "WarmStreetLight"
			light.position = Vector3(-side * 0.58, 3.72, 0.0)
			light.light_color = Color(1.0, 0.64, 0.36)
			light.light_energy = 0.72
			light.omni_range = 10.0
			light.shadow_enabled = false
			lamp_root.add_child(light)
			street_lights.append(light)
			add_child(lamp_root)


func _spawn_destructible_street_props() -> void:
	for index in range(10):
		var prop := RigidBody3D.new()
		prop.name = "DestructibleStreetProp_%02d" % index
		prop.add_to_group("destructible_props")
		var side := -1.0 if index % 2 == 0 else 1.0
		var is_barrel := index % 3 == 0
		prop.position = Vector3(side * randf_range(5.2, 7.2), 0.65, -14.0 - float(index) * 3.6)
		prop.mass = 18.0 if is_barrel else 32.0
		prop.linear_damp = 1.6
		prop.angular_damp = 2.0
		prop.set_meta("prop_health", 3 if is_barrel else 5)
		var visual := MeshInstance3D.new()
		var prop_material := StandardMaterial3D.new()
		prop_material.roughness = 0.86
		if is_barrel:
			var barrel_mesh := CylinderMesh.new()
			barrel_mesh.top_radius = 0.38
			barrel_mesh.bottom_radius = 0.38
			barrel_mesh.height = 1.15
			visual.mesh = barrel_mesh
			prop_material.albedo_color = Color(0.35, 0.18, 0.09)
		else:
			var crate_mesh := BoxMesh.new()
			crate_mesh.size = Vector3(0.95, 0.95, 0.95)
			visual.mesh = crate_mesh
			prop_material.albedo_color = Color(0.34, 0.25, 0.16)
		visual.material_override = prop_material
		prop.add_child(visual)
		var collision := CollisionShape3D.new()
		if is_barrel:
			var cylinder := CylinderShape3D.new()
			cylinder.radius = 0.38
			cylinder.height = 1.15
			collision.shape = cylinder
		else:
			var box := BoxShape3D.new()
			box.size = Vector3(0.95, 0.95, 0.95)
			collision.shape = box
		prop.add_child(collision)
		add_child(prop)


func _damage_destructible(prop: RigidBody3D, damage: int, impact_point: Vector3, impulse_direction: Vector3) -> void:
	if not is_instance_valid(prop) or not prop.is_in_group("destructible_props"):
		return
	var health := int(prop.get_meta("prop_health", 1)) - damage
	prop.set_meta("prop_health", health)
	var direction := impulse_direction.normalized()
	if direction.length_squared() < 0.01:
		direction = Vector3.UP
	prop.apply_impulse(direction * (2.8 + float(damage) * 1.8), impact_point - prop.global_position)
	_spawn_impact_effect(impact_point, Vector3.UP)
	if health > 0:
		var visual := prop.get_node_or_null("MeshInstance3D") as MeshInstance3D
		if visual != null:
			var original_scale := visual.scale
			var tween := create_tween()
			tween.tween_property(visual, "scale", original_scale * 0.88, 0.06)
			tween.tween_property(visual, "scale", original_scale, 0.10)
		return
	_spawn_prop_debris(prop.global_position, direction)
	prop.remove_from_group("destructible_props")
	prop.queue_free()


func _spawn_prop_debris(origin: Vector3, direction: Vector3) -> void:
	for index in range(4):
		var fragment := RigidBody3D.new()
		fragment.name = "PropDebris"
		fragment.add_to_group("prop_debris")
		fragment.mass = 0.7
		fragment.linear_damp = 2.4
		var mesh_instance := MeshInstance3D.new()
		var fragment_mesh := BoxMesh.new()
		fragment_mesh.size = Vector3(randf_range(0.12, 0.28), randf_range(0.12, 0.24), randf_range(0.12, 0.28))
		mesh_instance.mesh = fragment_mesh
		var debris_material := StandardMaterial3D.new()
		debris_material.albedo_color = Color(0.31, 0.22, 0.13)
		debris_material.roughness = 0.9
		mesh_instance.material_override = debris_material
		fragment.add_child(mesh_instance)
		var collision := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = fragment_mesh.size
		collision.shape = shape
		fragment.add_child(collision)
		add_child(fragment)
		fragment.global_position = origin + Vector3(randf_range(-0.22, 0.22), randf_range(0.2, 0.8), randf_range(-0.22, 0.22))
		var scatter := Vector3(randf_range(-1.0, 1.0), randf_range(0.4, 1.2), randf_range(-1.0, 1.0))
		fragment.apply_central_impulse((direction + scatter).normalized() * randf_range(2.0, 4.2))
		get_tree().create_timer(4.0).timeout.connect(fragment.queue_free)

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
	var youssef_model := HERO_MODELS.build_youssef()
	player.add_child(youssef_model)
	HERO_MODELS.apply_youssef_outfit(youssef_model, "burgundy")
	add_child(player)
	camera_pivot = Node3D.new()
	camera_pivot.position.y = 1.55
	player.add_child(camera_pivot)
	camera = Camera3D.new()
	camera.position = Vector3(0, 0.35, 4.8)
	camera_rest_position = camera.position
	camera.rotation_degrees.x = -8
	camera.current = true
	camera_pivot.add_child(camera)

	# Togeet is the second playable lead; he is inactive until switched in.
	hero_youssef = player
	hero_togeet = CharacterBody3D.new()
	hero_togeet.name = "Togeet"
	hero_togeet.position = player.position + Vector3(1.5, 0, 0)
	var togeet_collision := CollisionShape3D.new()
	var togeet_capsule := CapsuleShape3D.new()
	togeet_capsule.radius = 0.42
	togeet_capsule.height = 1.8
	togeet_collision.shape = togeet_capsule
	togeet_collision.position.y = 0.9
	togeet_collision.disabled = true
	hero_togeet.add_child(togeet_collision)
	var togeet_model := HERO_MODELS.build_togeet()
	hero_togeet.add_child(togeet_model)
	HERO_MODELS.apply_togeet_outfit(togeet_model, "black")
	hero_togeet.visible = false
	add_child(hero_togeet)


func _set_hero_animation(animation_name: String, one_shot: bool = false) -> void:
	if not is_instance_valid(player):
		return
	var is_youssef := player == hero_youssef
	var model_name := "Youssef_Reference_Model" if is_youssef else "Togeet_Reference_Model"
	var model := player.get_node_or_null(model_name) as Node3D
	if model == null:
		return
	var resolved_animation := animation_name
	if not one_shot and (animation_name == "walk" or animation_name == "run"):
		resolved_animation = ("youssef_" if is_youssef else "togeet_") + animation_name
	if one_shot:
		HERO_MODELS.play_oneshot(model, resolved_animation)
	else:
		HERO_MODELS.play_animation(model, resolved_animation)

func _switch_hero() -> void:
	if not game_started or not is_instance_valid(player):
		return
	_rumble_gamepads(0.12, 0.28, 0.09)
	combo_stage = 0
	combo_window = 0.0
	_set_cover_stance(false)
	var old_player := player
	var next_player := hero_togeet if player == hero_youssef else hero_youssef
	var old_collision := old_player.get_node_or_null("CollisionShape3D") as CollisionShape3D
	if old_collision:
		old_collision.set_deferred("disabled", true)
	old_player.visible = false
	next_player.visible = true
	var next_collision := next_player.get_node_or_null("CollisionShape3D") as CollisionShape3D
	if next_collision:
		next_collision.set_deferred("disabled", false)
	player = next_player
	camera_pivot.reparent(player)
	_update_hud()

func _build_enemies() -> void:
	# Four readable combat roles: fast pressure, durable pressure, flankers, and ranged snipers.
	var roles := ["runner", "enforcer", "flanker", "sniper"]
	var role_colors := {
		"runner": Color(0.62, 0.12, 0.055),
		"enforcer": Color(0.20, 0.23, 0.28),
		"flanker": Color(0.48, 0.30, 0.08),
		"sniper": Color(0.18, 0.42, 0.58)
	}
	for i in range(4):
		var role: String = roles[i % roles.size()]
		var enemy := CharacterBody3D.new()
		enemy.name = "Wave_%d_Target_%d_%s" % [mission_wave_index, i, role]
		enemy.position = Vector3(-7.0 + i * 4.5, 0, (-43.0 if mission_wave_index == 1 else -54.0) - (i % 2) * 4.0)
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
		mat.albedo_color = role_colors[role]
		mat.roughness = 0.75
		mesh.material_override = mat
		enemy.add_child(mesh)
		if role == "enforcer":
			var armor_plate := MeshInstance3D.new()
			armor_plate.name = "ArmorPlate"
			var plate_mesh := BoxMesh.new()
			plate_mesh.size = Vector3(0.58, 0.42, 0.16)
			armor_plate.mesh = plate_mesh
			armor_plate.position = Vector3(0.0, 1.18, -0.37)
			var plate_material := StandardMaterial3D.new()
			plate_material.albedo_color = Color(0.10, 0.13, 0.17)
			plate_material.metallic = 0.78
			plate_material.roughness = 0.32
			armor_plate.material_override = plate_material
			enemy.add_child(armor_plate)
		enemy.set_meta("combat_role", role)
		add_child(enemy)
		enemies.append(enemy)
		var enemy_id := enemy.get_instance_id()
		enemy_roles[enemy_id] = role
		enemy_health[enemy_id] = ENEMY_MAX_HEALTH + (4 if role == "enforcer" and mission_wave_index >= 2 else (2 if role == "enforcer" else 0))
		enemy_armor[enemy_id] = (5 if mission_wave_index >= 2 else 3) if role == "enforcer" else 0
		enemy_attack_cooldowns[enemy_id] = 0.18 * i
		enemy_attack_windups[enemy_id] = 0.0

func _apply_enemy_damage(target: CharacterBody3D, damage: int) -> int:
	var target_id := target.get_instance_id()
	var remaining_damage := maxi(0, damage)
	var armor_before := int(enemy_armor.get(target_id, 0))
	if armor_before > 0 and remaining_damage > 0:
		var absorbed := mini(armor_before, remaining_damage)
		enemy_armor[target_id] = armor_before - absorbed
		remaining_damage -= absorbed
		if int(enemy_armor[target_id]) <= 0:
			var armor_visual := target.get_node_or_null("ArmorPlate") as MeshInstance3D
			if armor_visual == null:
				armor_visual = target.get_node_or_null("BossArmorPlate") as MeshInstance3D
			if armor_visual != null:
				armor_visual.visible = false
			var boss_insignia := target.get_node_or_null("BossInsignia") as MeshInstance3D
			if boss_insignia != null:
				boss_insignia.visible = false
			var armor_body := target.get_node_or_null("BossBody") as MeshInstance3D
			if armor_body != null and armor_body.material_override is StandardMaterial3D:
				var exposed_material := (armor_body.material_override as StandardMaterial3D).duplicate() as StandardMaterial3D
				exposed_material.albedo_color = Color(0.30, 0.12, 0.09)
				exposed_material.roughness = 0.86
				armor_body.material_override = exposed_material
	if remaining_damage > 0:
		enemy_health[target_id] = maxi(0, int(enemy_health.get(target_id, ENEMY_MAX_HEALTH)) - remaining_damage)
	return int(enemy_health.get(target_id, ENEMY_MAX_HEALTH))


func _build_hud() -> void:
	mission_marker = MeshInstance3D.new()
	mission_marker.name = "CafeObjectiveMarker"
	var marker_mesh := SphereMesh.new()
	marker_mesh.radius = 0.45
	marker_mesh.height = 0.9
	mission_marker.mesh = marker_mesh
	var marker_material := StandardMaterial3D.new()
	marker_material.albedo_color = Color(1.0, 0.52, 0.12)
	marker_material.emission_enabled = true
	marker_material.emission = Color(1.0, 0.35, 0.06)
	marker_material.emission_energy_multiplier = 2.0
	mission_marker.material_override = marker_material
	mission_marker.position = Vector3(0, 1.1, -48)
	add_child(mission_marker)
	controls_layer = CanvasLayer.new()
	add_child(controls_layer)

	mission_label = Label.new()
	mission_label.position = Vector2(20, 12)
	mission_label.add_theme_font_size_override("font_size", 18)
	mission_label.add_theme_color_override("font_color", Color(1.0, 0.78, 0.35))
	controls_layer.add_child(mission_label)

	hud_label = Label.new()
	hud_label.position = Vector2(20, 42)
	hud_label.add_theme_font_size_override("font_size", 20)
	hud_label.add_theme_color_override("font_color", Color.WHITE)
	controls_layer.add_child(hud_label)

	lock_target_label = Label.new()
	lock_target_label.anchor_left = 0.5
	lock_target_label.anchor_right = 0.5
	lock_target_label.position = Vector2(-170, 105)
	lock_target_label.size = Vector2(340, 28)
	lock_target_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lock_target_label.add_theme_font_size_override("font_size", 17)
	lock_target_label.add_theme_color_override("font_color", Color(1.0, 0.48, 0.20))
	lock_target_label.text = ""
	controls_layer.add_child(lock_target_label)

	boss_name_label = Label.new()
	boss_name_label.anchor_left = 0.5
	boss_name_label.anchor_right = 0.5
	boss_name_label.position = Vector2(-160, 44)
	boss_name_label.size = Vector2(320, 24)
	boss_name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	boss_name_label.add_theme_font_size_override("font_size", 18)
	boss_name_label.add_theme_color_override("font_color", Color(1.0, 0.72, 0.42))
	boss_name_label.visible = false
	controls_layer.add_child(boss_name_label)

	boss_health_bar = ProgressBar.new()
	boss_health_bar.anchor_left = 0.5
	boss_health_bar.anchor_right = 0.5
	boss_health_bar.position = Vector2(-160, 70)
	boss_health_bar.size = Vector2(320, 16)
	boss_health_bar.min_value = 0
	boss_health_bar.max_value = 28
	boss_health_bar.value = 28
	boss_health_bar.show_percentage = false
	boss_health_bar.visible = false
	controls_layer.add_child(boss_health_bar)

	hit_feedback_label = Label.new()
	hit_feedback_label.anchor_left = 0.5
	hit_feedback_label.anchor_right = 0.5
	hit_feedback_label.anchor_top = 0.5
	hit_feedback_label.anchor_bottom = 0.5
	hit_feedback_label.position = Vector2(-70, -52)
	hit_feedback_label.size = Vector2(140, 50)
	hit_feedback_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hit_feedback_label.add_theme_font_size_override("font_size", 30)
	hit_feedback_label.add_theme_color_override("font_color", Color(1.0, 0.3, 0.2))
	hit_feedback_label.text = ""
	controls_layer.add_child(hit_feedback_label)

	language_picker = OptionButton.new()
	language_picker.anchor_left = 1.0
	language_picker.anchor_right = 1.0
	language_picker.position = Vector2(-230, 18)
	language_picker.custom_minimum_size = Vector2(210, 46)
	var names: Dictionary = locale_data.get("language_names", {})
	for locale_code in names.keys():
		language_picker.add_item(str(names[locale_code]))
		language_picker.set_item_metadata(language_picker.item_count - 1, str(locale_code))
	language_picker.item_selected.connect(_on_language_selected)
	controls_layer.add_child(language_picker)

	dialogue_label = Label.new()
	dialogue_label.anchor_left = 0.5
	dialogue_label.anchor_right = 0.5
	dialogue_label.anchor_top = 1.0
	dialogue_label.anchor_bottom = 1.0
	dialogue_label.position = Vector2(-310, -230)
	dialogue_label.size = Vector2(620, 72)
	dialogue_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dialogue_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	dialogue_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	dialogue_label.add_theme_font_size_override("font_size", 20)
	dialogue_label.add_theme_color_override("font_color", Color.WHITE)
	controls_layer.add_child(dialogue_label)

	voice_player = AudioStreamPlayer.new()
	voice_player.name = "DialogueVoicePlayer"
	voice_player.bus = "Master"
	add_child(voice_player)

	next_dialogue_button = Button.new()
	next_dialogue_button.anchor_left = 0.5
	next_dialogue_button.anchor_right = 0.5
	next_dialogue_button.anchor_top = 1.0
	next_dialogue_button.anchor_bottom = 1.0
	next_dialogue_button.position = Vector2(-65, -150)
	next_dialogue_button.custom_minimum_size = Vector2(130, 48)
	next_dialogue_button.pressed.connect(_next_dialogue)
	next_dialogue_button.visible = false
	controls_layer.add_child(next_dialogue_button)

	_add_hold_button("W", Vector2(92, -150), "move_forward")
	_add_hold_button("S", Vector2(92, -78), "move_back")
	_add_hold_button("A", Vector2(20, -78), "move_left")
	_add_hold_button("D", Vector2(164, -78), "move_right")
	_add_hold_button("RUN", Vector2(92, -222), "sprint")
	virtual_joystick = JOYSTICK_SCRIPT.new()
	virtual_joystick.name = "VirtualJoystick"
	virtual_joystick.anchor_left = 0.0
	virtual_joystick.anchor_right = 0.0
	virtual_joystick.anchor_top = 1.0
	virtual_joystick.anchor_bottom = 1.0
	virtual_joystick.position = Vector2(22, -192)
	virtual_joystick.size = Vector2(160, 160)
	virtual_joystick.vector_changed.connect(_on_joystick_changed)
	virtual_joystick.visible = false
	controls_layer.add_child(virtual_joystick)
	movement_mode_button = Button.new()
	movement_mode_button.name = "MovementModeButton"
	movement_mode_button.text = "JOYSTICK / D-PAD"
	movement_mode_button.custom_minimum_size = Vector2(150, 42)
	movement_mode_button.anchor_top = 1.0
	movement_mode_button.anchor_bottom = 1.0
	movement_mode_button.position = Vector2(22, -245)
	movement_mode_button.pressed.connect(_toggle_movement_mode)
	controls_layer.add_child(movement_mode_button)

	hero_switch_button = Button.new()
	hero_switch_button.name = "HeroSwitchButton"
	hero_switch_button.custom_minimum_size = Vector2(150, 48)
	hero_switch_button.anchor_left = 0.5
	hero_switch_button.anchor_right = 0.5
	hero_switch_button.anchor_top = 1.0
	hero_switch_button.anchor_bottom = 1.0
	hero_switch_button.position = Vector2(-75, -88)
	hero_switch_button.pressed.connect(_switch_hero)
	controls_layer.add_child(hero_switch_button)

	var fire := Button.new()
	fire.custom_minimum_size = Vector2(108, 58)
	fire.anchor_left = 1.0
	fire.anchor_right = 1.0
	fire.anchor_top = 1.0
	fire.anchor_bottom = 1.0
	fire.position = Vector2(-132, -150)
	fire.name = "FireButton"
	fire.pressed.connect(_shoot)
	controls_layer.add_child(fire)

	var reload := Button.new()
	reload.custom_minimum_size = Vector2(108, 52)
	reload.anchor_left = 1.0
	reload.anchor_right = 1.0
	reload.anchor_top = 1.0
	reload.anchor_bottom = 1.0
	reload.position = Vector2(-252, -150)
	reload.name = "ReloadButton"
	reload.pressed.connect(_reload_weapon)
	controls_layer.add_child(reload)

	_add_action_button("JumpButton", "JUMP", Vector2(-104, -228), _jump)
	_add_action_button("PunchButton", "PUNCH", Vector2(-214, -228), func(): _melee_attack(false))
	_add_action_button("HeavyPunchButton", "HEAVY", Vector2(-104, -306), func(): _melee_attack(true))
	_add_action_button("SlideButton", "SLIDE", Vector2(-214, -306), _slide)
	_add_action_button("ParryButton", "PARRY", Vector2(-214, -384), _parry)
	_add_action_button("CoverButton", "COVER", Vector2(-104, -384), _toggle_cover_stance)
	_add_action_button("GrenadeButton", "GRENADE", Vector2(-104, -462), _throw_grenade)

	var slow := Button.new()
	slow.custom_minimum_size = Vector2(132, 48)
	slow.anchor_left = 1.0
	slow.anchor_right = 1.0
	slow.anchor_top = 1.0
	slow.anchor_bottom = 1.0
	slow.position = Vector2(-156, -82)
	slow.name = "BulletTimeButton"
	slow.pressed.connect(_toggle_slow_motion)
	controls_layer.add_child(slow)

func _add_hold_button(caption: String, offset: Vector2, action_name: String) -> void:
	var button := Button.new()
	button.set_meta("movement_button", true)
	button.text = caption
	button.custom_minimum_size = Vector2(64, 64)
	button.anchor_top = 1.0
	button.anchor_bottom = 1.0
	button.position = Vector2(20, -20) + offset
	button.set_meta("movement_action", action_name)
	button.button_down.connect(func(): Input.action_press(action_name))
	button.button_up.connect(func(): Input.action_release(action_name))
	controls_layer.add_child(button)

func _on_language_selected(index: int) -> void:
	var code = language_picker.get_item_metadata(index)
	if code is String:
		current_locale = code
		dialogue_index = 0
		_apply_language()

func _text(key: String) -> String:
	var ui: Dictionary = locale_data.get("ui", {})
	var language: Dictionary = ui.get(current_locale, ui.get("en", {}))
	return str(language.get(key, key))

func _apply_locale_font(control: Control) -> void:
	var font_path := ""
	if current_locale.begins_with("ar"):
		font_path = FONT_PATHS["ar"]
	elif current_locale == "zh_CN":
		font_path = FONT_PATHS["zh"]
	elif current_locale == "ja":
		font_path = FONT_PATHS["ja"]
	elif current_locale == "ko":
		font_path = FONT_PATHS["ko"]
	elif current_locale == "hi":
		font_path = FONT_PATHS["hi"]
	if font_path.is_empty():
		return
	if ResourceLoader.exists(font_path):
		var locale_font := load(font_path) as Font
		if locale_font != null:
			control.add_theme_font_override("font", locale_font)
	else:
		push_warning("Missing locale font: " + font_path + ". Add the licensed Noto font file described in fonts/README_AR.md.")

func _apply_language() -> void:
	if locale_data.is_empty():
		return
	var is_rtl := current_locale == "ar_EG" or current_locale == "ar_SA"
	var direction := Control.LAYOUT_DIRECTION_RTL if is_rtl else Control.LAYOUT_DIRECTION_LTR
	_apply_locale_font(mission_label)
	_apply_locale_font(hud_label)
	_apply_locale_font(dialogue_label)
	_apply_locale_font(next_dialogue_button)
	_apply_locale_font(language_picker)
	mission_label.text = _text("mission")
	_update_hud()
	dialogue_label.text = _current_dialogue()
	_play_current_dialogue_voice()
	next_dialogue_button.text = _text("next")
	mission_label.layout_direction = direction
	hud_label.layout_direction = direction
	dialogue_label.layout_direction = direction
	dialogue_label.text_direction = Control.TEXT_DIRECTION_RTL if is_rtl else Control.TEXT_DIRECTION_LTR
	next_dialogue_button.layout_direction = direction
	for node_name in ["FireButton", "BulletTimeButton", "ReloadButton", "JumpButton", "PunchButton", "HeavyPunchButton", "SlideButton"]:
		var button := controls_layer.get_node_or_null(node_name) as Button
		if button:
			match node_name:
				"FireButton":
					button.text = _text("fire")
				"ReloadButton":
					button.text = _text("reload")
				"BulletTimeButton":
					button.text = _text("bullet_time")
				"JumpButton":
					button.text = _text("jump")
				"PunchButton":
					button.text = _text("punch")
				"HeavyPunchButton":
					button.text = _text("heavy")
				"SlideButton":
					button.text = _text("slide")
			_apply_locale_font(button)
			button.layout_direction = direction
	for node in controls_layer.get_children():
		if node is Button and node.has_meta("movement_action"):
			var action_name := str(node.get_meta("movement_action"))
			if action_name == "sprint":
				node.text = _text("run")
			_apply_locale_font(node)
			node.layout_direction = direction
	if is_instance_valid(movement_mode_button):
		movement_mode_button.text = _text("joystick") if joystick_mode else _text("dpad")
		_apply_locale_font(movement_mode_button)
		movement_mode_button.layout_direction = direction

func _current_dialogue() -> String:
	var lines: Dictionary = locale_data.get("dialogue", {})
	var selected: Array = lines.get(current_locale, lines.get("en", []))
	if selected.is_empty():
		return ""
	return str(selected[dialogue_index % selected.size()])


func _load_voice_manifest() -> void:
	var file := FileAccess.open("res://audio/voice_manifest.json", FileAccess.READ)
	if file == null:
		push_warning("Voice manifest not found. Subtitles will work without voice audio.")
		return
	var parsed = JSON.parse_string(file.get_as_text())
	if parsed is Dictionary:
		voice_manifest = parsed

func _play_current_dialogue_voice() -> void:
	if not is_instance_valid(voice_player):
		return
	voice_player.stop()
	var locale_voices: Dictionary = voice_manifest.get(current_locale, {})
	var line_key := str(dialogue_index % max(1, _current_dialogue_count()))
	var audio_path := str(locale_voices.get(line_key, ""))
	if audio_path.is_empty():
		return
	if not ResourceLoader.exists(audio_path):
		push_warning("Dialogue audio is not installed: " + audio_path)
		return
	var stream := load(audio_path) as AudioStream
	if stream != null:
		voice_player.stream = stream
		voice_player.play()

func _current_dialogue_count() -> int:
	var lines: Dictionary = locale_data.get("dialogue", {})
	var selected: Array = lines.get(current_locale, lines.get("en", []))
	return selected.size()

func _next_dialogue() -> void:
	if ending_dialogue_active:
		ending_dialogue_index += 1
		if ending_dialogue_index >= ending_dialogue_lines.size():
			ending_dialogue_active = false
			dialogue_label.text = ""
			next_dialogue_button.visible = false
		else:
			dialogue_label.text = ending_dialogue_lines[ending_dialogue_index]
		return
	if mission_dialogue_active:
		mission_dialogue_index += 1
		if mission_dialogue_index >= mission_dialogue_lines.size():
			mission_dialogue_active = false
			dialogue_label.text = ""
			next_dialogue_button.visible = false
			_start_cafe_encounter()
		else:
			dialogue_label.text = mission_dialogue_lines[mission_dialogue_index]
		return
	dialogue_index += 1
	dialogue_label.text = _current_dialogue()
	_play_current_dialogue_voice()

func _begin_cafe_dialogue() -> void:
	mission_phase = "cafe_dialogue"
	mission_dialogue_active = true
	mission_dialogue_index = 0
	var is_egyptian := current_locale == "ar_EG"
	if is_egyptian:
		mission_dialogue_lines = [
			"يوسف: المكالمة قطعت في نص الكلام... وده مش مطمّن.",
			"ليلى عبر الهاتف: لو وصلت للمقهى، متدخلش من الباب الرئيسي. في حد مستنيك.",
			"توجيت عبر اللاسلكي: يوسف، أنا قريب منك. بدّل بينا وقت ما تحتاج، مش هنسيب بعض في الليلة دي."
		]
	else:
		mission_dialogue_lines = [
			"Youssef: The call cut off halfway through... I don't like this.",
			"Layla, over the phone: If you reached the cafe, don't use the front door. Someone is waiting.",
			"Togeet over radio: Youssef, I'm close. Switch to me whenever you need. We're getting through tonight together."
		]
	dialogue_label.text = mission_dialogue_lines[0]
	next_dialogue_button.visible = true
	mission_label.text = "LAST CALL — " + ("استمع للمكالمة" if is_egyptian else "Listen to the call")

func _start_cafe_encounter() -> void:
	mission_phase = "combat"
	mission_label.text = "LAST CALL — " + ("اهزم الحراس" if current_locale.begins_with("ar") else "Defeat the guards")
	if is_instance_valid(mission_marker):
		mission_marker.visible = false

func _spawn_boss() -> void:
	var boss := CharacterBody3D.new()
	boss.name = "Fouad_AlMizan_Boss"
	boss.position = Vector3(0, 0, -53.5)
	var collision := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.62
	shape.height = 2.25
	collision.shape = shape
	collision.position.y = 1.12
	boss.add_child(collision)
	var body := MeshInstance3D.new()
	var capsule := CapsuleMesh.new()
	capsule.radius = 0.62
	capsule.height = 2.25
	body.name = "BossBody"
	body.mesh = capsule
	body.position.y = 1.12
	var armor := StandardMaterial3D.new()
	armor.albedo_color = Color(0.075, 0.085, 0.105)
	armor.roughness = 0.58
	body.material_override = armor
	boss.add_child(body)
	var chest := MeshInstance3D.new()
	var chest_mesh := BoxMesh.new()
	chest_mesh.size = Vector3(0.88, 0.62, 0.48)
	chest.name = "BossArmorPlate"
	chest.mesh = chest_mesh
	chest.position = Vector3(0, 1.25, -0.02)
	chest.material_override = armor
	boss.add_child(chest)
	var insignia := MeshInstance3D.new()
	insignia.name = "BossInsignia"
	var insignia_mesh := BoxMesh.new()
	insignia_mesh.size = Vector3(0.38, 0.09, 0.025)
	insignia.mesh = insignia_mesh
	insignia.position = Vector3(0, 1.43, -0.27)
	var red := StandardMaterial3D.new()
	red.albedo_color = Color(0.68, 0.035, 0.045)
	red.emission_enabled = true
	red.emission = Color(0.35, 0.01, 0.02)
	insignia.material_override = red
	boss.add_child(insignia)
	var phase_light := OmniLight3D.new()
	phase_light.name = "BossPhaseLight"
	phase_light.position = Vector3(0.0, 1.25, 0.0)
	phase_light.omni_range = 5.5
	phase_light.light_energy = 0.0
	phase_light.shadow_enabled = false
	phase_light.visible = false
	boss.add_child(phase_light)
	var attack_warning := MeshInstance3D.new()
	attack_warning.name = "BossAttackWarning"
	var warning_ring := TorusMesh.new()
	warning_ring.inner_radius = 0.88
	warning_ring.outer_radius = 1.0
	attack_warning.mesh = warning_ring
	attack_warning.rotation.x = PI * 0.5
	attack_warning.position.y = 0.055
	var warning_material := StandardMaterial3D.new()
	warning_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	warning_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	warning_material.albedo_color = Color(1.0, 0.22, 0.035, 0.78)
	warning_material.emission_enabled = true
	warning_material.emission = Color(1.0, 0.08, 0.015)
	warning_material.emission_energy_multiplier = 2.2
	attack_warning.material_override = warning_material
	attack_warning.visible = false
	boss.add_child(attack_warning)
	add_child(boss)
	_spawn_boss_cover()
	enemies.append(boss)
	var boss_id := boss.get_instance_id()
	enemy_health[boss_id] = 28
	enemy_armor[boss_id] = 8
	enemy_attack_cooldowns[boss_id] = 0.0
	enemy_hit_stun[boss_id] = 0.0
	enemy_is_boss[boss_id] = true
	enemy_boss_phases[boss_id] = 1
	boss.set_meta("last_phase", 1)
	boss.set_meta("attack_count", 0)
	enemy_attack_windups[boss_id] = 0.0

func _spawn_nour_boss() -> void:
	_spawn_boss()
	if enemies.is_empty():
		return
	var nour: CharacterBody3D = enemies.back() as CharacterBody3D
	nour.name = "Nour_AlHaddad_Smoke_Assassin"
	nour.set_meta("villain_id", "nour")
	nour.set_meta("boss_archetype", "smoke_assassin")
	nour.position = Vector3(3.5, 0.0, -56.0)
	var body := nour.get_node_or_null("BossBody") as MeshInstance3D
	if body != null:
		var material := StandardMaterial3D.new()
		material.albedo_color = Color(0.12, 0.075, 0.19)
		material.metallic = 0.22
		material.roughness = 0.42
		body.material_override = material
	var insignia := nour.get_node_or_null("BossInsignia") as MeshInstance3D
	if insignia != null and insignia.material_override is StandardMaterial3D:
		var mark := insignia.material_override as StandardMaterial3D
		mark.albedo_color = Color(0.48, 0.12, 0.82)
		mark.emission = Color(0.24, 0.035, 0.58)
	var phase_light := nour.get_node_or_null("BossPhaseLight") as OmniLight3D
	if phase_light != null:
		phase_light.light_color = Color(0.56, 0.22, 0.92)
	enemy_health[nour.get_instance_id()] = 24
	enemy_armor[nour.get_instance_id()] = 0
	boss_name_label.text = "NOUR AL-HADDAD" if not current_locale.begins_with("ar") else "نور الحداد"
	if is_instance_valid(hit_feedback_label):
		hit_feedback_label.text = "SMOKE ASSASSIN — WATCH THE DECOYS" if not current_locale.begins_with("ar") else "قاتلة الدخان — احذر الخدع"
		hit_feedback_timer = 2.5

func _spawn_accountant_boss() -> void:
	_clear_accountant_drones()
	_spawn_boss()
	if enemies.is_empty():
		return
	var accountant: CharacterBody3D = enemies.back() as CharacterBody3D
	accountant.name = "The_Accountant_Drone_Controller"
	accountant.set_meta("villain_id", "the_accountant")
	accountant.set_meta("boss_archetype", "drone_controller")
	accountant.position = Vector3(-2.8, 0.0, -56.5)
	var body := accountant.get_node_or_null("BossBody") as MeshInstance3D
	if body != null:
		var material := StandardMaterial3D.new()
		material.albedo_color = Color(0.075, 0.19, 0.22)
		material.metallic = 0.72
		material.roughness = 0.28
		material.emission_enabled = true
		material.emission = Color(0.025, 0.24, 0.29)
		body.material_override = material
	var plate := accountant.get_node_or_null("BossArmorPlate") as MeshInstance3D
	if plate != null:
		plate.visible = false
	var insignia := accountant.get_node_or_null("BossInsignia") as MeshInstance3D
	if insignia != null:
		var mark := StandardMaterial3D.new()
		mark.albedo_color = Color(0.12, 0.88, 0.82)
		mark.emission_enabled = true
		mark.emission = Color(0.04, 0.62, 0.58)
		insignia.material_override = mark
	var phase_light := accountant.get_node_or_null("BossPhaseLight") as OmniLight3D
	if phase_light != null:
		phase_light.light_color = Color(0.08, 0.92, 0.82)
	enemy_health[accountant.get_instance_id()] = 36
	enemy_armor[accountant.get_instance_id()] = 4
	boss_name_label.text = "THE ACCOUNTANT" if not current_locale.begins_with("ar") else "المحاسب"
	accountant.set_meta("drone_attack_timer", 2.0)
	for index in range(3):
		var drone := Node3D.new()
		drone.name = "SurveillanceDrone_%d" % (index + 1)
		var shell := MeshInstance3D.new()
		var sphere := SphereMesh.new()
		sphere.radius = 0.24
		sphere.height = 0.34
		shell.mesh = sphere
		var drone_material := StandardMaterial3D.new()
		drone_material.albedo_color = Color(0.08, 0.22, 0.25)
		drone_material.metallic = 0.82
		drone_material.emission_enabled = true
		drone_material.emission = Color(0.04, 0.68, 0.66)
		shell.material_override = drone_material
		drone.add_child(shell)
		var eye := OmniLight3D.new()
		eye.light_color = Color(0.08, 0.95, 0.82)
		eye.light_energy = 1.25
		eye.omni_range = 2.2
		eye.shadow_enabled = false
		drone.add_child(eye)
		add_child(drone)
		active_accountant_drones.append({"node": drone, "index": index, "phase": float(index) * TAU / 3.0, "target": Vector3.ZERO, "warning": null, "windup": 0.0, "cooldown": 1.2 + float(index) * 0.45, "triggered": false})
	if is_instance_valid(hit_feedback_label):
		hit_feedback_label.text = "DRONE NETWORK ACTIVE — BREAK THE MARKED ZONES" if not current_locale.begins_with("ar") else "شبكة المسيّرات نشطة — اخرج من مناطق الاستهداف"
		hit_feedback_timer = 3.0

func _accountant_drone_damage(difficulty: String) -> int:
	match difficulty:
		"story": return 3
		"hard": return 8
		"extreme": return 11
		_: return 5

func _accountant_drone_warning(position: Vector3) -> MeshInstance3D:
	var marker := MeshInstance3D.new()
	marker.name = "DroneStrikeWarning"
	var disc := CylinderMesh.new()
	disc.top_radius = 1.45
	disc.bottom_radius = 1.45
	disc.height = 0.055
	marker.mesh = disc
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.albedo_color = Color(0.05, 0.95, 0.82, 0.58)
	material.emission_enabled = true
	material.emission = Color(0.02, 0.78, 0.68)
	marker.material_override = material
	add_child(marker)
	marker.global_position = Vector3(position.x, 0.09, position.z)
	return marker

func _update_accountant_drones(delta: float) -> void:
	var boss: CharacterBody3D
	for enemy in enemies:
		if is_instance_valid(enemy) and String(enemy.get_meta("boss_archetype", "")) == "drone_controller":
			boss = enemy
			break
	if not is_instance_valid(boss):
		_clear_accountant_drones()
		return
	for index in range(active_accountant_drones.size()):
		var data: Dictionary = active_accountant_drones[index]
		var drone := data.get("node") as Node3D
		if not is_instance_valid(drone):
			continue
		var phase := float(data.get("phase", 0.0)) + delta * 1.35
		data["phase"] = phase
		var orbit := Vector3(cos(phase) * 3.6, 2.8 + sin(phase * 2.0) * 0.35, sin(phase) * 3.6)
		drone.global_position = boss.global_position + orbit
		var windup := float(data.get("windup", 0.0))
		if windup <= 0.0:
			var cooldown := float(data.get("cooldown", 0.0)) - delta
			if cooldown <= 0.0:
				var target := player.global_position
				var warning := _accountant_drone_warning(target)
				data["target"] = target
				data["warning"] = warning
				data["windup"] = 0.95
				data["triggered"] = false
				data["cooldown"] = 4.2 + float(index) * 0.55
				if is_instance_valid(hit_feedback_label):
					hit_feedback_label.text = "DRONE LOCK — MOVE!" if not current_locale.begins_with("ar") else "المسيّرة حددت موقعك — اتحرك!"
					hit_feedback_timer = 0.8
			else:
				data["cooldown"] = cooldown
		else:
			windup = maxf(0.0, windup - delta)
			data["windup"] = windup
			if windup <= 0.0 and not bool(data.get("triggered", false)):
				var target_position: Vector3 = data.get("target", Vector3.ZERO)
				var player_distance := Vector2(player.global_position.x - target_position.x, player.global_position.z - target_position.z).length()
				if player_distance <= 1.45 and dodge_timer <= 0.0:
					player_health = maxi(0, player_health - _accountant_drone_damage(current_difficulty))
					_set_hero_animation("hit_react", true)
					_rumble_gamepads(0.22, 0.58, 0.16)
					_update_hud()
					if player_health <= 0:
						mission_label.text = _text("mission_failed")
				var warning_node := data.get("warning") as Node3D
				if is_instance_valid(warning_node):
					warning_node.queue_free()
				data["warning"] = null
				data["triggered"] = true
		active_accountant_drones[index] = data

func _clear_accountant_drones() -> void:
	for data in active_accountant_drones:
		var drone := data.get("node") as Node3D
		var warning := data.get("warning") as Node3D
		if is_instance_valid(drone):
			drone.queue_free()
		if is_instance_valid(warning):
			warning.queue_free()
	active_accountant_drones.clear()

func _nour_smoke_reposition_target(source: Vector3, player_position: Vector3, side: float) -> Vector3:
	var away := (source - player_position).normalized()
	var lateral := Vector3(-away.z, 0.0, away.x) * side
	return source + away * 3.8 + lateral * 4.2

func _spawn_nour_smoke_burst(position: Vector3) -> Node3D:
	var cloud := Node3D.new()
	cloud.name = "NourSmokeBurst"
	cloud.global_position = position
	var puff := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 1.35
	sphere.height = 2.7
	puff.mesh = sphere
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.24, 0.12, 0.34, 0.48)
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.emission_enabled = true
	material.emission = Color(0.19, 0.06, 0.32)
	puff.material_override = material
	cloud.add_child(puff)
	add_child(cloud)
	cloud.set_meta("life", 1.15)
	cloud.add_to_group("nour_smoke_effects")
	return cloud

func _update_nour_smoke_effects(delta: float) -> void:
	for cloud in get_tree().get_nodes_in_group("nour_smoke_effects"):
		if not is_instance_valid(cloud):
			continue
		var life := float(cloud.get_meta("life", 0.0)) - delta
		cloud.set_meta("life", life)
		cloud.scale = Vector3.ONE * (1.0 + (1.15 - maxf(0.0, life)) * 0.35)
		if life <= 0.0:
			cloud.queue_free()


func _clear_enemies() -> void:
	for cover in get_tree().get_nodes_in_group("boss_cover"):
		cover.queue_free()
	for grenade_data in active_grenades:
		var grenade_node := grenade_data.get("node") as Node3D
		if is_instance_valid(grenade_node):
			grenade_node.queue_free()
	active_grenades.clear()
	for hazard_data in active_boss_hazards:
		var hazard_node := hazard_data.get("node") as Node3D
		if is_instance_valid(hazard_node):
			hazard_node.queue_free()
	active_boss_hazards.clear()
	_clear_accountant_drones()
	for prop in get_tree().get_nodes_in_group("destructible_props"):
		prop.queue_free()
	for debris in get_tree().get_nodes_in_group("prop_debris"):
		debris.queue_free()
	_spawn_destructible_street_props()
	for enemy in enemies:
		if is_instance_valid(enemy):
			enemy.queue_free()
	enemies.clear()
	enemy_health.clear()
	enemy_armor.clear()
	enemy_attack_cooldowns.clear()
	enemy_hit_stun.clear()
	enemy_is_boss.clear()
	enemy_roles.clear()
	enemy_boss_phases.clear()
	enemy_attack_windups.clear()
	enemy_last_seen_positions.clear()
	enemy_search_timers.clear()
	sniper_reposition_timers.clear()
	enemy_squad_attack_timer = 0.0

func _spawn_rooftop_reveal() -> void:
	if is_instance_valid(rooftop_reveal):
		return
	rooftop_reveal = Node3D.new()
	rooftop_reveal.name = "RooftopRevealSet"
	var figure := HERO_MODELS.build_togeet()
	figure.name = "Togeet_Rooftop_Reveal"
	figure.scale = Vector3.ONE * 0.82
	rooftop_reveal.add_child(figure)
	var rim := MeshInstance3D.new()
	rim.name = "RooftopEdge"
	var rim_mesh := BoxMesh.new()
	rim_mesh.size = Vector3(3.8, 0.18, 1.1)
	rim.mesh = rim_mesh
	var rim_material := StandardMaterial3D.new()
	rim_material.albedo_color = Color(0.12, 0.13, 0.15)
	rim_material.roughness = 0.92
	rim.material_override = rim_material
	rim.position = Vector3(0.0, -0.12, 0.35)
	rooftop_reveal.add_child(rim)
	var reveal_light := OmniLight3D.new()
	reveal_light.name = "RooftopRevealLight"
	reveal_light.position = Vector3(0.0, 2.2, 0.4)
	reveal_light.light_color = Color(0.64, 0.78, 1.0)
	reveal_light.light_energy = 1.15
	reveal_light.omni_range = 6.0
	reveal_light.shadow_enabled = false
	rooftop_reveal.add_child(reveal_light)
	add_child(rooftop_reveal)
	rooftop_reveal.global_position = Vector3(4.6, 5.1, -62.0)
	rooftop_reveal.look_at(Vector3(player.global_position.x, 5.1, player.global_position.z), Vector3.UP)


func _ending_dialogue_for_locale(locale: String) -> Array[String]:
	match locale:
		"ar_EG":
			return ["يوسف: مين اللي واقف فوق؟", "توجيت: الليلة دي لسه مخلصتش.", "يوسف: استنى يا توجيت! رايح فين؟"]
		"ar_SA":
			return ["يوسف: مين اللي واقف فوق؟", "توجيت: الليلة هذي ما انتهت.", "يوسف: انتظر يا توجيت! وين رايح؟"]
		"fr":
			return ["Youssef : Qui se tient là-haut ?", "Togeet : Cette nuit est loin d'être terminée.", "Youssef : Attends, Togeet ! Où vas-tu ?"]
		"zh_CN":
			return ["优素福：上面站着的是谁？", "托吉特：今晚还没有结束。", "优素福：等等，托吉特！你要去哪？"]
		"ja":
			return ["ユセフ：屋上にいるのは誰だ？", "トゲート：今夜はまだ終わっていない。", "ユセフ：待て、トゲート！どこへ行く？"]
		"ko":
			return ["유세프: 저 위에 서 있는 사람은 누구야?", "토지트: 오늘 밤은 아직 끝나지 않았어.", "유세프: 기다려, 토지트! 어디 가는 거야?"]
		"hi":
			return ["यूसुफ: ऊपर कौन खड़ा है?", "तोजीत: यह रात अभी खत्म नहीं हुई।", "यूसुफ: रुको, तोजीत! कहाँ जा रहे हो?"]
		_:
			return ["Youssef: Who's standing up there?", "Togeet: This night is not over yet.", "Youssef: Wait, Togeet! Where are you going?"]


func _begin_ending_dialogue() -> void:
	ending_dialogue_active = true
	ending_dialogue_index = 0
	ending_dialogue_lines = _ending_dialogue_for_locale(current_locale)
	dialogue_label.text = ending_dialogue_lines[0]
	next_dialogue_button.visible = true

func _side_mission_contract_profile() -> Dictionary:
	return {
		"id": "lost_dispatch",
		"title_ar": "بلاغ مفقود",
		"title_en": "THE LOST DISPATCH",
		"description_ar": "اجمع 3 أدلة من شوارع وسط البلد لكشف شبكة فؤاد.",
		"description_en": "Collect 3 clues around downtown to expose Fouad's network.",
		"clue_count": 3
	}

func _villain_roster_profile(villain_id: String) -> Dictionary:
	match villain_id:
		"fouad":
			return {"name_ar": "فؤاد الميزان", "name_en": "Fouad Al-Mizan", "archetype": "armored_brawler", "chapter": 4, "signature": "three_phase_arena_control"}
		"nour":
			return {"name_ar": "نور الحداد", "name_en": "Nour Al-Haddad", "archetype": "smoke_assassin", "chapter": 6, "signature": "smoke_and_decoys"}
		"the_accountant":
			return {"name_ar": "المحاسب", "name_en": "The Accountant", "archetype": "drone_controller", "chapter": 8, "signature": "surveillance_drone_network"}
		_:
			return {}

func _side_mission_reward(clue_count: int) -> int:
	return 30 if clue_count >= 3 else 0

func _build_side_mission_evidence() -> void:
	for marker in side_evidence_markers:
		if is_instance_valid(marker):
			marker.queue_free()
	side_evidence_markers.clear()
	if side_evidence_complete:
		return
	var positions := [Vector3(-9.0, 0.12, -24.0), Vector3(8.5, 0.12, -36.0), Vector3(-3.5, 0.12, -57.0)]
	for index in range(side_evidence_collected, positions.size()):
		var marker := Node3D.new()
		marker.name = "LostDispatchClue_%d" % (index + 1)
		marker.position = positions[index]
		var clue := MeshInstance3D.new()
		clue.name = "EvidenceBeacon"
		var mesh := CylinderMesh.new()
		mesh.top_radius = 0.12
		mesh.bottom_radius = 0.12
		mesh.height = 0.34
		clue.mesh = mesh
		var material := StandardMaterial3D.new()
		material.albedo_color = Color(0.08, 0.72, 0.95)
		material.emission_enabled = true
		material.emission = Color(0.02, 0.48, 0.9)
		material.emission_energy_multiplier = 2.4
		clue.material_override = material
		marker.add_child(clue)
		add_child(marker)
		side_evidence_markers.append(marker)

func _update_side_mission_evidence() -> void:
	if not game_started or side_evidence_complete or not is_instance_valid(player):
		return
	for marker in side_evidence_markers.duplicate():
		if not is_instance_valid(marker):
			continue
		if player.global_position.distance_to(marker.global_position) <= 2.2:
			marker.queue_free()
			side_evidence_markers.erase(marker)
			side_evidence_collected = mini(3, side_evidence_collected + 1)
			if side_evidence_collected >= 3:
				side_evidence_complete = true
				reserve_ammo += _side_mission_reward(side_evidence_collected)
				mission_phase = "side_boss"
				mission_label.text = "CHAPTER 06 — NOUR AL-HADDAD: THE SMOKE TRAIL" if not current_locale.begins_with("ar") else "الفصل السادس — نور الحداد: أثر الدخان"
				if is_instance_valid(dialogue_label):
					dialogue_label.text = "نور: كنت بتدور على الحقيقة؟ تعالى ورايا!" if current_locale.begins_with("ar") else "Nour: Looking for the truth? Try to keep up."
				_build_side_mission_evidence()
				_spawn_nour_boss()
			else:
				mission_label.text = ("بلاغ مفقود — الأدلة: " if current_locale.begins_with("ar") else "THE LOST DISPATCH — CLUES: ") + str(side_evidence_collected) + "/3"
			_update_hud()
			break

func _mission_chapter_profile(phase: String, wave: int = 1) -> Dictionary:
	match phase:
		"approach_cafe":
			return {"chapter": 1, "title_ar": "الفصل الأول: آخر نداء", "title_en": "CHAPTER 01: LAST CALL", "objective_ar": "اتجه إلى مقهى آخر الليل", "objective_en": "Reach Last Night Cafe"}
		"combat":
			if wave >= 2:
				return {"chapter": 3, "title_ar": "الفصل الثالث: التعزيزات", "title_en": "CHAPTER 03: REINFORCEMENTS", "objective_ar": "اقضِ على التعزيزات المدرعة", "objective_en": "Eliminate the armored reinforcements"}
			return {"chapter": 2, "title_ar": "الفصل الثاني: كمين المقهى", "title_en": "CHAPTER 02: CAFE AMBUSH", "objective_ar": "اهزم الحراس وافتح الطريق", "objective_en": "Defeat the guards and clear the street"}
		"boss":
			return {"chapter": 4, "title_ar": "الفصل الرابع: غضب الميزان", "title_en": "CHAPTER 04: THE SCALE'S WRATH", "objective_ar": "اهزم فؤاد الميزان", "objective_en": "Defeat Fouad Al-Mizan"}
		_:
			return {"chapter": 5, "title_ar": "الفصل الخامس: الليلة لم تنتهِ", "title_en": "CHAPTER 05: NOT OVER", "objective_ar": "اكتملت المهمة — قابل توجيت", "objective_en": "Mission complete — find Togeet"}

func _mission_objective_text(phase: String, wave: int = 1, locale: String = "") -> String:
	var profile := _mission_chapter_profile(phase, wave)
	return str(profile.objective_ar if locale.begins_with("ar") else profile.objective_en)

func _update_mission_progress() -> void:
	if mission_phase == "approach_cafe":
		var cafe_point := Vector3(0, 0, -48)
		if Vector2(player.global_position.x, player.global_position.z).distance_to(Vector2(cafe_point.x, cafe_point.z)) <= 5.0:
			_begin_cafe_dialogue()
	elif mission_phase == "combat" and enemies.is_empty():
		if mission_wave_index < 2:
			mission_wave_index = 2
			_build_enemies()
			var wave_profile := _mission_chapter_profile("combat", mission_wave_index)
			mission_label.text = str(wave_profile.title_ar if current_locale.begins_with("ar") else wave_profile.title_en) + " — " + _mission_objective_text("combat", mission_wave_index, current_locale)
			_update_hud()
			if is_instance_valid(dialogue_label):
				dialogue_label.text = "فؤاد: فاكر إنك هتخرج من هنا بسهولة؟ التعزيزات وصلت." if current_locale.begins_with("ar") else "Fouad: You think you are walking out of here? Reinforcements are here."
			return
		_spawn_boss()
		mission_phase = "boss"
		var boss_profile := _mission_chapter_profile("boss", mission_wave_index)
		mission_label.text = str(boss_profile.title_ar if current_locale.begins_with("ar") else boss_profile.title_en) + " — " + _mission_objective_text("boss", mission_wave_index, current_locale)
		_update_hud()
		dialogue_label.text = "فؤاد: فاكر إنك هتخرج من هنا بسهولة؟" if current_locale.begins_with("ar") else "Fouad: You think you are walking out of here?"
		next_dialogue_button.visible = false
	elif mission_phase == "boss" and enemies.is_empty():
		mission_phase = "complete"
		mission_completion_kind = "campaign"
		mission_label.text = "LAST CALL — " + ("اكتملت المهمة! توجيت ظهر على السطح." if current_locale.begins_with("ar") else "MISSION COMPLETE — A masked figure appears above.")
		_spawn_rooftop_reveal()
		_begin_ending_dialogue()
	elif mission_phase == "side_boss" and enemies.is_empty():
		mission_phase = "accountant_boss"
		_spawn_accountant_boss()
		mission_label.text = "CHAPTER 08 — THE ACCOUNTANT: EYES EVERYWHERE" if not current_locale.begins_with("ar") else "الفصل الثامن — المحاسب: عيون في كل مكان"
		if is_instance_valid(dialogue_label):
			dialogue_label.text = "نور: أنا عطلت الشبكة... بس المحاسب لسه شايفك!" if current_locale.begins_with("ar") else "Nour: I blinded part of the network... but he can still see you."
		_update_hud()
	elif mission_phase == "accountant_boss" and enemies.is_empty():
		mission_phase = "complete"
		mission_completion_kind = "side_mission"
		mission_label.text = "CHAPTER 08 COMPLETE — SURVEILLANCE NETWORK OFFLINE" if not current_locale.begins_with("ar") else "اكتمل الفصل الثامن — شبكة المراقبة خرجت من الخدمة"
		if is_instance_valid(dialogue_label):
			dialogue_label.text = "الشبكة وقعت... لكن فيه حد تاني بيمولهم." if current_locale.begins_with("ar") else "The network is down... but someone else is funding them."
		_update_hud()

func _update_hud() -> void:
	var is_arabic := current_locale.begins_with("ar")
	var active_name := ("يوسف" if player == hero_youssef else "توجيت") if is_arabic else ("Youssef" if player == hero_youssef else "Togeet")
	var next_name := ("توجيت" if player == hero_youssef else "يوسف") if is_arabic else ("Togeet" if player == hero_youssef else "Youssef")
	if is_instance_valid(hud_label):
		hud_label.text = active_name + "   |   " + _text("health") + ": " + str(player_health) + "   |   " + _text("ammo") + ": " + str(ammo) + "/" + str(reserve_ammo) + "   |   " + _text("targets") + ": " + str(enemies.size())
	if is_instance_valid(hero_switch_button):
		hero_switch_button.text = _text("switch_hero") + " " + next_name
	if is_instance_valid(boss_health_bar):
		var active_boss_health := -1
		for enemy in enemies:
			if is_instance_valid(enemy) and bool(enemy_is_boss.get(enemy.get_instance_id(), false)):
				active_boss_health = int(enemy_health.get(enemy.get_instance_id(), 0))
				break
		boss_health_bar.visible = active_boss_health >= 0
		boss_name_label.visible = active_boss_health >= 0
		if active_boss_health >= 0:
			boss_health_bar.value = active_boss_health
			var active_phase := 1
			for enemy in enemies:
				if is_instance_valid(enemy) and bool(enemy_is_boss.get(enemy.get_instance_id(), false)):
					active_phase = int(enemy_boss_phases.get(enemy.get_instance_id(), 1))
					break
			var phase_title := ("المرحلة " + ("الأولى" if active_phase == 1 else ("الثانية" if active_phase == 2 else "الأخيرة"))) if current_locale.begins_with("ar") else ("PHASE " + ("I" if active_phase == 1 else ("II" if active_phase == 2 else "III — RAGE")))
			boss_name_label.text = _text("boss") + "  |  " + phase_title


func _toggle_lock_on() -> void:
	if not game_started or not (mission_phase in ["combat", "boss", "side_boss", "accountant_boss"]):
		return
	if is_instance_valid(locked_enemy):
		locked_enemy = null
	else:
		locked_enemy = _find_lock_target()
	_update_lock_label()


func _is_lock_target_valid(target: CharacterBody3D) -> bool:
	return is_instance_valid(target) and enemies.has(target) and target.is_inside_tree()


func _find_lock_target() -> CharacterBody3D:
	if not is_instance_valid(player) or not is_instance_valid(camera):
		return null
	var best_target: CharacterBody3D
	var best_score := INF
	var origin := camera.global_position
	var forward := -camera.global_transform.basis.z
	for candidate in enemies:
		if not _is_lock_target_valid(candidate):
			continue
		var aim_point := candidate.global_position + Vector3.UP * 1.0
		var offset := aim_point - origin
		var distance := offset.length()
		if distance > 28.0 or distance < 0.1:
			continue
		var alignment := forward.dot(offset / distance)
		if alignment < 0.18:
			continue
		var query := PhysicsRayQueryParameters3D.create(origin, aim_point)
		query.exclude = [player.get_rid()]
		var hit := get_world_3d().direct_space_state.intersect_ray(query)
		if not hit.is_empty() and hit.collider != candidate:
			continue
		var score := distance + (1.0 - alignment) * 9.0
		if score < best_score:
			best_score = score
			best_target = candidate
	return best_target


func _cycle_lock_target(step: int) -> void:
	if not game_started or enemies.is_empty():
		return
	var candidates: Array[CharacterBody3D] = []
	for candidate in enemies:
		if _is_lock_target_valid(candidate):
			candidates.append(candidate)
	if candidates.is_empty():
		locked_enemy = null
		_update_lock_label()
		return
	candidates.sort_custom(func(a: CharacterBody3D, b: CharacterBody3D) -> bool:
		return player.global_position.distance_squared_to(a.global_position) < player.global_position.distance_squared_to(b.global_position)
	)
	var current_index := candidates.find(locked_enemy)
	if current_index < 0:
		locked_enemy = candidates[0] if step >= 0 else candidates[candidates.size() - 1]
	else:
		var next_index := posmod(current_index + step, candidates.size())
		locked_enemy = candidates[next_index]
	_update_lock_label()


func _update_lock_on(delta: float) -> void:
	lock_refresh_timer = maxf(0.0, lock_refresh_timer - delta)
	if not _is_lock_target_valid(locked_enemy):
		locked_enemy = null
		if lock_refresh_timer <= 0.0:
			lock_refresh_timer = 0.25
			if lock_target_label != null and lock_target_label.text != "":
				_update_lock_label()
	elif lock_refresh_timer <= 0.0:
		lock_refresh_timer = 0.12
		_update_lock_label()


func _update_lock_label() -> void:
	if not is_instance_valid(lock_target_label):
		return
	if _is_lock_target_valid(locked_enemy):
		var hp := int(enemy_health.get(locked_enemy.get_instance_id(), 0))
		var target_name := locked_enemy.name
		lock_target_label.text = "◉ " + target_name + "  |  " + str(hp) + " HP"
	else:
		lock_target_label.text = ""

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_rotate_camera(event.relative)
	elif event is InputEventScreenDrag and event.position.x > get_viewport().get_visible_rect().size.x * 0.4:
		_rotate_camera(event.relative)

	# Use actions rather than device-specific key checks so every device reaches
	# the same gameplay functions. UI controls consume their own pointer events.
	if event.is_action_pressed("fire") and not event.is_echo():
		_shoot()
	elif event.is_action_pressed("reload") and not event.is_echo():
		_reload_weapon()
	elif event.is_action_pressed("melee_light") and not event.is_echo():
		_melee_attack(false)
	elif event.is_action_pressed("melee_heavy") and not event.is_echo():
		_melee_attack(true)
	elif event.is_action_pressed("jump") and not event.is_echo():
		_jump()
	elif event.is_action_pressed("dodge") and not event.is_echo():
		_dodge()
	elif event.is_action_pressed("parry") and not event.is_echo():
		_parry()
	elif event.is_action_pressed("cover") and not event.is_echo():
		_toggle_cover_stance()
	elif event.is_action_pressed("grenade") and not event.is_echo():
		_throw_grenade()
	elif event.is_action_pressed("slide") and not event.is_echo():
		_slide()
	elif event.is_action_pressed("switch_hero") and not event.is_echo():
		_switch_hero()
	elif event.is_action_pressed("pause") and not event.is_echo():
		_toggle_pause()
	elif event.is_action_pressed("lock_on") and not event.is_echo():
		_toggle_lock_on()
	elif event.is_action_pressed("target_next") and not event.is_echo():
		_cycle_lock_target(1)
	elif event.is_action_pressed("target_previous") and not event.is_echo():
		_cycle_lock_target(-1)

func _add_action_button(node_name: String, caption: String, offset: Vector2, callback: Callable) -> void:
	var button := Button.new()
	button.name = node_name
	button.text = caption
	button.custom_minimum_size = Vector2(94, 64)
	button.anchor_left = 1.0
	button.anchor_right = 1.0
	button.anchor_top = 1.0
	button.anchor_bottom = 1.0
	button.position = offset
	button.add_theme_font_size_override("font_size", 15)
	button.pressed.connect(callback)
	controls_layer.add_child(button)

func _on_joystick_changed(value: Vector2) -> void:
	joystick_vector = value

func _toggle_movement_mode() -> void:
	joystick_mode = not joystick_mode
	if is_instance_valid(virtual_joystick):
		virtual_joystick.visible = joystick_mode
		if not joystick_mode:
			joystick_vector = Vector2.ZERO
	for node in controls_layer.get_children():
		if node is Button and node.has_meta("movement_button"):
			node.visible = not joystick_mode
	if is_instance_valid(movement_mode_button):
		movement_mode_button.text = _text("joystick") if joystick_mode else _text("dpad")

func _is_near_cover(max_distance: float = 1.45) -> bool:
	if not is_instance_valid(player):
		return false
	var origin := player.global_position + Vector3.UP * 0.72
	var directions: Array[Vector3] = [
		Vector3.FORWARD, Vector3.BACK, Vector3.LEFT, Vector3.RIGHT,
		(Vector3.FORWARD + Vector3.LEFT).normalized(),
		(Vector3.FORWARD + Vector3.RIGHT).normalized(),
		(Vector3.BACK + Vector3.LEFT).normalized(),
		(Vector3.BACK + Vector3.RIGHT).normalized()
	]
	for direction in directions:
		var query := PhysicsRayQueryParameters3D.create(origin, origin + direction * max_distance)
		query.exclude = [player.get_rid()]
		query.collide_with_areas = false
		var hit := get_world_3d().direct_space_state.intersect_ray(query)
		if not hit.is_empty() and hit.get("collider") is StaticBody3D:
			return true
	return false


func _set_cover_stance(enabled: bool) -> void:
	if not is_instance_valid(player):
		return
	cover_stance = enabled
	var collision := player.get_node_or_null("CollisionShape3D") as CollisionShape3D
	if collision != null and collision.shape is CapsuleShape3D:
		var capsule := collision.shape as CapsuleShape3D
		capsule.height = 1.15 if enabled else 1.8
		collision.position.y = 0.575 if enabled else 0.9
	if is_instance_valid(camera_pivot):
		camera_pivot.position.y = 1.02 if enabled else 1.55
	var model_name := "Youssef_Reference_Model" if player == hero_youssef else "Togeet_Reference_Model"
	var active_model := player.get_node_or_null(model_name) as Node3D
	if active_model != null:
		active_model.scale = Vector3(1.0, 0.80, 1.0) if enabled else Vector3.ONE
		active_model.position.y = -0.22 if enabled else 0.0
	if is_instance_valid(hit_feedback_label):
		hit_feedback_label.text = "IN COVER" if enabled else ""
		hit_feedback_timer = 0.7 if enabled else 0.0
	_rumble_gamepads(0.05, 0.10, 0.05)


func _toggle_cover_stance() -> void:
	if not game_started or mission_dialogue_active or player_health <= 0 or slide_timer > 0.0 or dodge_timer > 0.0:
		return
	if cover_stance:
		_set_cover_stance(false)
	elif _is_near_cover():
		_set_cover_stance(true)
	else:
		if is_instance_valid(hit_feedback_label):
			hit_feedback_label.text = "NO COVER NEARBY"
			hit_feedback_timer = 0.8


func _cover_speed_multiplier() -> float:
	return 0.48


func _jump() -> void:
	if not game_started or mission_dialogue_active or player_health <= 0 or slide_timer > 0.0:
		return
	if player.is_on_floor():
		_set_cover_stance(false)
		player.velocity.y = 7.0
		hero_action_lock = 0.38
		_set_hero_animation("jump", true)

func _slide() -> void:
	if not game_started or mission_dialogue_active or player_health <= 0 or slide_cooldown > 0.0 or not player.is_on_floor():
		return
	var move_x := joystick_vector.x if joystick_mode else Input.get_action_strength("move_right") - Input.get_action_strength("move_left")
	var move_z := joystick_vector.y if joystick_mode else Input.get_action_strength("move_back") - Input.get_action_strength("move_forward")
	var move_dir := (player.global_transform.basis * Vector3(move_x, 0, move_z)).normalized()
	if move_dir.length_squared() < 0.01:
		move_dir = -player.global_transform.basis.z
	_set_cover_stance(false)
	slide_direction = move_dir
	slide_timer = 0.58
	slide_cooldown = 1.05
	hero_action_lock = slide_timer
	player.velocity.y = 0.0
	_set_hero_animation("slide", true)

func _rotate_camera(relative: Vector2) -> void:
	if is_instance_valid(player):
		player.rotate_y(-relative.x * LOOK_SENSITIVITY)
		camera_pivot.rotation.x = clamp(camera_pivot.rotation.x - relative.y * LOOK_SENSITIVITY, -0.8, 0.35)


func _rumble_gamepads(weak_magnitude: float, strong_magnitude: float, duration: float) -> void:
	if not gamepad_vibration_enabled:
		return
	for device_id in Input.get_connected_joypads():
		Input.start_joy_vibration(device_id, weak_magnitude, strong_magnitude, duration)


func _init_combat_audio() -> void:
	# Procedural cues avoid placeholder or unlicensed audio assets in the prototype.
	for cue in ["shot", "impact", "armor", "melee", "reload", "grenade", "parry"]:
		combat_sfx_streams[cue] = _build_combat_sfx_stream(cue)
	for index in range(4):
		var audio_player := AudioStreamPlayer.new()
		audio_player.name = "CombatSFXPlayer_%d" % index
		audio_player.bus = "Master"
		add_child(audio_player)
		combat_sfx_players.append(audio_player)


func _build_combat_sfx_stream(cue: String) -> AudioStreamWAV:
	const SAMPLE_RATE := 22050
	const DURATION := 0.16
	var sample_count := int(SAMPLE_RATE * DURATION)
	var samples := PackedByteArray()
	samples.resize(sample_count * 2)
	var base_frequency := 180.0
	var noise_mix := 0.18
	match cue:
		"shot":
			base_frequency = 118.0
			noise_mix = 0.72
		"impact":
			base_frequency = 92.0
			noise_mix = 0.48
		"armor":
			base_frequency = 720.0
			noise_mix = 0.34
		"melee":
			base_frequency = 74.0
			noise_mix = 0.60
		"reload":
			base_frequency = 540.0
			noise_mix = 0.12
		"grenade":
			base_frequency = 48.0
			noise_mix = 0.82
		"parry":
			base_frequency = 920.0
			noise_mix = 0.25
	for index in range(sample_count):
		var t := float(index) / float(SAMPLE_RATE)
		var envelope := pow(1.0 - float(index) / float(sample_count), 2.0)
		var frequency := base_frequency * (1.0 + 0.8 * (1.0 - t / DURATION))
		var tone := sin(TAU * frequency * t)
		var noise := randf_range(-1.0, 1.0)
		var sample_value := clampf((tone * (1.0 - noise_mix) + noise * noise_mix) * envelope * 0.62, -1.0, 1.0)
		samples.encode_s16(index * 2, int(sample_value * 32767.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = SAMPLE_RATE
	stream.stereo = false
	stream.data = samples
	return stream


func _play_combat_sfx(cue: String, volume_db: float = -5.0, pitch_scale: float = 1.0) -> void:
	if not combat_sfx_streams.has(cue) or combat_sfx_players.is_empty():
		return
	var audio_player := combat_sfx_players[combat_sfx_player_cursor]
	combat_sfx_player_cursor = (combat_sfx_player_cursor + 1) % combat_sfx_players.size()
	audio_player.stop()
	audio_player.stream = combat_sfx_streams[cue] as AudioStream
	audio_player.volume_db = volume_db
	audio_player.pitch_scale = clampf(pitch_scale, 0.65, 1.5)
	audio_player.play()


func _apply_weapon_recoil(strength: float = 0.11, duration: float = 0.12) -> void:
	weapon_recoil_strength = maxf(weapon_recoil_strength, strength)
	weapon_recoil_duration = maxf(weapon_recoil_duration, duration)
	weapon_recoil_timer = maxf(weapon_recoil_timer, duration)


func _trigger_combat_camera_impact(strength: float = 0.045, duration: float = 0.14) -> void:
	combat_camera_impact_strength = maxf(combat_camera_impact_strength, strength)
	combat_camera_impact_duration = maxf(combat_camera_impact_duration, duration)
	combat_camera_impact_timer = maxf(combat_camera_impact_timer, duration)

func _physics_process(delta: float) -> void:
	if not is_instance_valid(player) or not game_started:
		return
	_update_mission_progress()
	_update_lock_on(delta)
	if mission_dialogue_active:
		player.velocity = Vector3.ZERO
		return
	melee_cooldown = maxf(0.0, melee_cooldown - delta)
	dodge_timer = maxf(0.0, dodge_timer - delta)
	parry_timer = maxf(0.0, parry_timer - delta)
	parry_cooldown = maxf(0.0, parry_cooldown - delta)
	hero_action_lock = maxf(0.0, hero_action_lock - delta)
	slide_timer = maxf(0.0, slide_timer - delta)
	slide_cooldown = maxf(0.0, slide_cooldown - delta)
	combo_window = maxf(0.0, combo_window - delta)
	if combo_window <= 0.0:
		combo_stage = 0
	finisher_feedback_timer = maxf(0.0, finisher_feedback_timer - delta)
	if finisher_feedback_timer <= 0.0 and is_instance_valid(hit_feedback_label) and hit_feedback_label.has_meta("finisher_feedback"):
		hit_feedback_label.remove_meta("finisher_feedback")
		hit_feedback_label.text = ""
	if reload_timer > 0.0:
		reload_timer = maxf(0.0, reload_timer - delta)
		if reload_timer == 0.0:
			ammo += reload_pending
			reserve_ammo -= reload_pending
			reload_pending = 0
			_update_hud()
	var x := joystick_vector.x if joystick_mode else Input.get_action_strength("move_right") - Input.get_action_strength("move_left")
	if player_health <= 0:
		player.velocity = Vector3.ZERO
		return
	var z := joystick_vector.y if joystick_mode else Input.get_action_strength("move_back") - Input.get_action_strength("move_forward")
	var direction := (player.transform.basis * Vector3(x, 0, z)).normalized()
	var look_x := Input.get_action_strength("look_right") - Input.get_action_strength("look_left")
	var look_y := Input.get_action_strength("look_down") - Input.get_action_strength("look_up")
	if absf(look_x) + absf(look_y) > 0.01:
		_rotate_camera(Vector2(look_x, look_y) * GAMEPAD_LOOK_SPEED * delta)
	var active_speed := TOGEET_MOVE_SPEED if player == hero_togeet else YOUSSEF_MOVE_SPEED
	if cover_stance:
		if not _is_near_cover(1.7):
			_set_cover_stance(false)
		else:
			active_speed *= _cover_speed_multiplier()
	var sprinting := not cover_stance and Input.is_action_pressed("sprint") and direction.length_squared() > 0.01
	if sprinting:
		active_speed *= 1.45
	if slide_timer > 0.0:
		player.velocity.x = slide_direction.x * 9.2
		player.velocity.z = slide_direction.z * 9.2
	elif dodge_timer > 0.0:
		player.velocity.x = dodge_direction.x * (8.5 if player == hero_youssef else 7.5)
		player.velocity.z = dodge_direction.z * (8.5 if player == hero_youssef else 7.5)
	else:
		player.velocity.x = direction.x * active_speed
		player.velocity.z = direction.z * active_speed
	if not player.is_on_floor():
		player.velocity.y -= 18.0 * delta
	else:
		player.velocity.y = 0.0
	player.move_and_slide()
	if slide_timer > 0.0:
		_set_hero_animation("slide")
	elif hero_action_lock <= 0.0:
		if direction.length_squared() < 0.01:
			_set_hero_animation("idle")
		elif sprinting:
			_set_hero_animation("run")
		else:
			_set_hero_animation("walk")
	if mission_phase in ["combat", "boss", "side_boss", "accountant_boss"]:
		_update_enemies(delta)

func _update_enemies(delta: float) -> void:
	enemy_squad_attack_timer = maxf(0.0, enemy_squad_attack_timer - delta)
	for enemy in enemies.duplicate():
		if not is_instance_valid(enemy):
			continue
		var enemy_id: int = enemy.get_instance_id()
		var to_player: Vector3 = player.global_position - enemy.global_position
		to_player.y = 0.0
		var distance: float = to_player.length()
		var cooldown := float(enemy_attack_cooldowns.get(enemy_id, 0.0))
		cooldown = maxf(0.0, cooldown - delta)
		var is_boss := bool(enemy_is_boss.get(enemy_id, false))
		var hit_stun := maxf(0.0, float(enemy_hit_stun.get(enemy_id, 0.0)) - delta)
		enemy_hit_stun[enemy_id] = hit_stun
		if hit_stun > 0.0:
			enemy.velocity.x = move_toward(enemy.velocity.x, 0.0, 8.0 * delta)
			enemy.velocity.z = move_toward(enemy.velocity.z, 0.0, 8.0 * delta)
			enemy.move_and_slide()
			continue
		var role := String(enemy_roles.get(enemy_id, "runner"))
		var has_line_of_sight := _has_enemy_line_of_sight(enemy)
		var pursuit_target := _update_enemy_last_seen(enemy_id, has_line_of_sight, delta)
		var pursuit_vector: Vector3 = pursuit_target - enemy.global_position
		pursuit_vector.y = 0.0
		if is_boss:
			var boss_hp := int(enemy_health.get(enemy_id, 28))
			var boss_phase := _boss_phase_for_health(boss_hp)
			var previous_phase := int(enemy_boss_phases.get(enemy_id, 1))
			if boss_phase > previous_phase:
				_trigger_boss_phase_transition(enemy, enemy_id, boss_phase)
			enemy_boss_phases[enemy_id] = boss_phase
			_update_boss_ai(enemy, enemy_id, delta, distance, to_player, cooldown, boss_phase)
			enemy_attack_cooldowns[enemy_id] = float(enemy_attack_cooldowns.get(enemy_id, 0.0))
			enemy.move_and_slide()
			continue
		if role == "sniper":
			_update_sniper_ai(enemy, enemy_id, delta, distance, to_player, cooldown, has_line_of_sight)
			enemy.move_and_slide()
			continue
		var tactical_state := _select_enemy_tactical_state(role, distance)
		var move_speed := 2.55 if role == "runner" else (1.15 if role == "enforcer" else 1.85)
		if not has_line_of_sight:
			if float(enemy_search_timers.get(enemy_id, 0.0)) > 0.0 and pursuit_vector.length() > 1.25:
				tactical_state = "advance"
			else:
				tactical_state = "search"
		if tactical_state == "advance" or tactical_state == "flank":
			var direction: Vector3 = pursuit_vector.normalized() if not has_line_of_sight else to_player.normalized()
			if tactical_state == "flank":
				# Keep a stable left/right assignment so flankers approach from different lanes.
				var side_sign := 1.0 if enemy_id % 2 == 0 else -1.0
				var side := Vector3(-direction.z, 0.0, direction.x) * side_sign
				var orbit_goal := player.global_position - direction * 1.8 + side * 4.0
				direction = (orbit_goal - enemy.global_position).normalized()
			# Squad members avoid stacking in one point, preserving readable attack lanes.
			var separation := _enemy_squad_separation(enemy)
			if separation.length_squared() > 0.001:
				direction = (direction + separation * 0.9).normalized()
			enemy.velocity.x = direction.x * move_speed
			enemy.velocity.z = direction.z * move_speed
			if direction.length_squared() > 0.01:
				enemy.look_at(Vector3(player.global_position.x, enemy.global_position.y, player.global_position.z), Vector3.UP)
		else:
			enemy.velocity.x = 0.0
			enemy.velocity.z = 0.0
			if _enemy_can_attack(has_line_of_sight, cooldown, enemy_squad_attack_timer):
				var incoming := 8
				match current_difficulty:
					"story": incoming = 3
					"normal": incoming = 8
					"hard": incoming = 13
					"extreme": incoming = 20
				if role == "enforcer":
					incoming = int(round(float(incoming) * 1.25))
				elif role == "runner":
					incoming = int(round(float(incoming) * 0.75))
				if parry_timer > 0.0:
					_resolve_parry(enemy, enemy_id, false)
				elif dodge_timer <= 0.0:
					player_health = maxi(0, player_health - incoming)
					_rumble_gamepads(0.30, 0.62, 0.16)
					_set_hero_animation("hit_react", true)
				cooldown = 1.0 if role != "runner" else 0.72
				enemy_squad_attack_timer = 0.34
				_update_hud()
				if player_health <= 0:
					mission_label.text = _text("mission_failed")
		enemy_attack_cooldowns[enemy_id] = cooldown
		enemy.move_and_slide()

func _reload_weapon() -> void:
	if not game_started or mission_dialogue_active or player_health <= 0 or reload_timer > 0.0 or ammo >= MAGAZINE_SIZE or reserve_ammo <= 0:
		return
	var needed := MAGAZINE_SIZE - ammo
	reload_pending = mini(needed, reserve_ammo)
	reload_timer = 1.05
	_play_combat_sfx("reload", -10.0, 1.0)
	hero_action_lock = reload_timer
	_set_hero_animation("reload", true)
	if is_instance_valid(status_label):
		status_label.text = _text("reload") + "..."

func _shoot() -> void:
	if not game_started or mission_dialogue_active or not (mission_phase in ["combat", "boss", "side_boss", "accountant_boss"]) or ammo <= 0 or player_health <= 0 or reload_timer > 0.0:
		return
	ammo -= 1
	_play_combat_sfx("shot", -7.0, randf_range(0.94, 1.06))
	_apply_weapon_recoil(0.105 if player == hero_youssef else 0.13, 0.13)
	_trigger_combat_camera_impact(0.018, 0.08)
	_rumble_gamepads(0.08, 0.22, 0.045)
	hero_action_lock = 0.26
	weapon_show_timer = 0.22
	var active_model_name := "Youssef_Reference_Model" if player == hero_youssef else "Togeet_Reference_Model"
	var active_model := player.get_node_or_null(active_model_name) as Node3D
	if active_model != null:
		HERO_MODELS.set_weapon_visible(active_model, true)
	_set_hero_animation("shoot", true)
	var origin := camera.global_position
	var aim_direction := -camera.global_transform.basis.z
	if is_instance_valid(locked_enemy):
		aim_direction = (locked_enemy.global_position + Vector3.UP * 1.0 - origin).normalized()
	var target_point := origin + aim_direction * BULLET_RANGE
	var query := PhysicsRayQueryParameters3D.create(origin, target_point)
	query.exclude = [player.get_rid()]
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if not hit.is_empty():
		var target_body := hit.collider as CharacterBody3D
		if target_body != null and enemies.has(target_body):
			_rumble_gamepads(0.18, 0.42, 0.10)
			var target_id := target_body.get_instance_id()
			var armor_before := int(enemy_armor.get(target_id, 0))
			var remaining_health := _apply_enemy_damage(target_body, 1)
			var push := (target_body.global_position - player.global_position).normalized()
			target_body.velocity.x = push.x * 4.2
			target_body.velocity.z = push.z * 4.2
			_spawn_impact_effect(hit.position, hit.normal)
			_flash_enemy_hit(target_body, armor_before > 0)
			_play_combat_sfx("armor" if armor_before > 0 else "impact", -5.0, randf_range(0.9, 1.12))
			_trigger_combat_camera_impact(0.035, 0.12)
			enemy_hit_stun[target_id] = 0.18
			hit_feedback_label.text = ("ARMOR HIT  %d" % maxi(0, armor_before - 1)) if armor_before > 0 else (_text("hit") + "  %d/%d" % [ENEMY_MAX_HEALTH - remaining_health, ENEMY_MAX_HEALTH])
			hit_feedback_timer = 0.45
			if remaining_health <= 0:
				enemies.erase(target_body)
				enemy_health.erase(target_id)
				enemy_armor.erase(target_id)
				enemy_attack_cooldowns.erase(target_id)
				enemy_hit_stun.erase(target_id)
				enemy_is_boss.erase(target_id)
				enemy_roles.erase(target_id)
				enemy_boss_phases.erase(target_id)
				enemy_attack_windups.erase(target_id)
				target_body.queue_free()
		elif hit.collider is RigidBody3D and (hit.collider as RigidBody3D).is_in_group("destructible_props"):
			_damage_destructible(hit.collider as RigidBody3D, 1, hit.position, aim_direction)
	_update_hud()

func _process(delta: float) -> void:
	_update_finisher_camera_shake(delta)
	grenade_cooldown = maxf(0.0, grenade_cooldown - delta)
	_update_grenades(delta)
	_update_boss_hazards(delta)
	_update_side_mission_evidence()
	_update_nour_smoke_effects(delta)
	_update_accountant_drones(delta)
	_update_adaptive_graphics(delta)
	if weapon_show_timer > 0.0:
		weapon_show_timer = maxf(0.0, weapon_show_timer - delta)
		if weapon_show_timer == 0.0 and is_instance_valid(player):
			var active_model_name := "Youssef_Reference_Model" if player == hero_youssef else "Togeet_Reference_Model"
			var active_model := player.get_node_or_null(active_model_name) as Node3D
			if active_model != null:
				HERO_MODELS.set_weapon_visible(active_model, false)
	if hit_feedback_timer > 0.0:
		hit_feedback_timer = maxf(0.0, hit_feedback_timer - delta)
		if hit_feedback_timer == 0.0 and is_instance_valid(hit_feedback_label) and not hit_feedback_label.has_meta("finisher_feedback"):
			hit_feedback_label.text = ""


func _apply_graphics_quality(profile: String) -> void:
	graphics_quality_applied = profile
	if not is_instance_valid(world_environment) or not is_instance_valid(sun_light):
		return
	var env := world_environment.environment
	match profile:
		"quality":
			sun_light.shadow_enabled = true
			sun_light.directional_shadow_max_distance = 75.0
			env.fog_enabled = true
			env.fog_density = 0.0045
			env.ambient_light_energy = 0.78
			env.glow_enabled = true
		"performance":
			sun_light.shadow_enabled = false
			sun_light.directional_shadow_max_distance = 28.0
			env.fog_enabled = false
			env.ambient_light_energy = 0.68
			env.glow_enabled = false
		_:
			sun_light.shadow_enabled = true
			sun_light.directional_shadow_max_distance = 48.0
			env.fog_enabled = true
			env.fog_density = 0.006
			env.ambient_light_energy = 0.72
			env.glow_enabled = false
	for index in range(street_lights.size()):
		var lamp := street_lights[index]
		if is_instance_valid(lamp):
			lamp.visible = profile == "quality" or (profile == "balanced" and index % 3 == 0)


func _update_adaptive_graphics(delta: float) -> void:
	if graphics_profile != "auto":
		return
	graphics_profile_hold_timer = maxf(0.0, graphics_profile_hold_timer - delta)
	graphics_sample_timer += delta
	if graphics_sample_timer < 2.5:
		return
	graphics_sample_timer = 0.0
	var measured_fps := float(Engine.get_frames_per_second())
	if measured_fps <= 0.0:
		return
	graphics_fps_average = lerpf(graphics_fps_average, measured_fps, 0.35)
	var target_profile := graphics_quality_applied
	if graphics_fps_average < 43.0:
		target_profile = "performance"
	elif graphics_fps_average > 57.0:
		target_profile = "quality"
	elif graphics_fps_average >= 47.0 and graphics_fps_average <= 53.0:
		target_profile = "balanced"
	if target_profile != graphics_quality_applied and graphics_profile_hold_timer <= 0.0:
		_apply_graphics_quality(target_profile)
		graphics_profile_hold_timer = 8.0

func _toggle_slow_motion() -> void:
	Engine.time_scale = 0.35 if Engine.time_scale > 0.5 else 1.0

func _exit_tree() -> void:
	Engine.time_scale = 1.0


# ELTWINS front-end, difficulty, save/load and first melee controls.
func _build_frontend() -> void:
	menu_layer = CanvasLayer.new()
	menu_layer.layer = 10
	menu_layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(menu_layer)
	main_menu = _create_menu_panel("ELTWINS  |  CAIRO SHADOWS")
	var box := main_menu.get_node("Panel/Margin/Items") as VBoxContainer
	_menu_button(box, "NEW GAME", _new_game)
	_menu_button(box, "CONTINUE", _continue_game)
	_menu_button(box, "LOAD SAVE", _continue_game)
	difficulty_picker = OptionButton.new()
	for item in [["مبتدئ — قصة", "story"], ["متوسط — متوازن", "normal"], ["قوي — محترف", "hard"], ["شديد القوة — أسطوري", "extreme"]]:
		difficulty_picker.add_item(item[0])
		difficulty_picker.set_item_metadata(difficulty_picker.item_count - 1, item[1])
	difficulty_picker.select(1)
	box.add_child(difficulty_picker)
	_menu_button(box, "SETTINGS", _open_settings)
	_menu_button(box, "QUIT", func(): get_tree().quit())
	status_label = Label.new()
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(status_label)
	pause_menu = _create_menu_panel("PAUSED")
	pause_menu.visible = false
	var pause_box := pause_menu.get_node("Panel/Margin/Items") as VBoxContainer
	_menu_button(pause_box, "RESUME", _resume_game)
	_menu_button(pause_box, "SAVE GAME", _save_game)
	_menu_button(pause_box, "SETTINGS", _open_settings)
	_menu_button(pause_box, "MAIN MENU", _back_to_menu)

func _create_menu_panel(title_text: String) -> Control:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	menu_layer.add_child(root)
	var shade := ColorRect.new()
	shade.color = Color(0.015, 0.025, 0.045, 0.96)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(shade)
	var panel := PanelContainer.new()
	panel.name = "Panel"
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.position = Vector2(-220, -270)
	panel.size = Vector2(440, 540)
	root.add_child(panel)
	var margin := MarginContainer.new()
	margin.name = "Margin"
	margin.add_theme_constant_override("margin_left", 25)
	margin.add_theme_constant_override("margin_right", 25)
	margin.add_theme_constant_override("margin_top", 25)
	margin.add_theme_constant_override("margin_bottom", 25)
	panel.add_child(margin)
	var items := VBoxContainer.new()
	items.name = "Items"
	items.add_theme_constant_override("separation", 13)
	margin.add_child(items)
	var heading := Label.new()
	heading.text = title_text
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size", 24)
	items.add_child(heading)
	return root

func _menu_button(parent: VBoxContainer, caption: String, callback: Callable) -> void:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(0, 48)
	button.pressed.connect(callback)
	parent.add_child(button)

func _new_game() -> void:
	current_difficulty = str(difficulty_picker.get_item_metadata(difficulty_picker.selected))
	hero_youssef.global_position = Vector3(0, 1, 8)
	hero_togeet.global_position = Vector3(1.5, 1, 8)
	player.global_position = Vector3(0, 1, 8)
	mission_phase = "approach_cafe"
	mission_completion_kind = ""
	mission_wave_index = 1
	side_evidence_collected = 0
	side_evidence_complete = false
	_build_side_mission_evidence()
	if is_instance_valid(rooftop_reveal):
		rooftop_reveal.queue_free()
	rooftop_reveal = null
	for hazard_data in active_boss_hazards:
		var hazard_node := hazard_data.get("node") as Node3D
		if is_instance_valid(hazard_node):
			hazard_node.queue_free()
	active_boss_hazards.clear()
	ending_dialogue_active = false
	ending_dialogue_index = 0
	ending_dialogue_lines.clear()
	mission_dialogue_active = false
	mission_dialogue_index = 0
	dialogue_label.text = ""
	next_dialogue_button.visible = false
	for enemy in enemies:
		if is_instance_valid(enemy):
			enemy.queue_free()
	enemies.clear()
	enemy_health.clear()
	enemy_armor.clear()
	enemy_attack_cooldowns.clear()
	enemy_hit_stun.clear()
	enemy_is_boss.clear()
	enemy_roles.clear()
	enemy_boss_phases.clear()
	enemy_attack_windups.clear()
	enemy_last_seen_positions.clear()
	enemy_search_timers.clear()
	sniper_reposition_timers.clear()
	enemy_squad_attack_timer = 0.0
	_build_enemies()
	if is_instance_valid(mission_marker):
		mission_marker.visible = true
	mission_label.text = "LAST CALL — " + ("اتجه إلى مقهى آخر الليل" if current_locale.begins_with("ar") else "Reach Last Night Cafe")
	player_health = 100
	ammo = MAGAZINE_SIZE
	reserve_ammo = 90
	game_started = true
	get_tree().paused = false
	main_menu.visible = false
	pause_menu.visible = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_save_game()
	_update_hud()

func _continue_game() -> void:
	if not FileAccess.file_exists("user://save_slot_1.json"):
		status_label.text = "No save found. Choose NEW GAME."
		return
	var file := FileAccess.open("user://save_slot_1.json", FileAccess.READ)
	if file == null:
		return
	var data = JSON.parse_string(file.get_as_text())
	if not data is Dictionary or not (int(data.get("version", 0)) in [1, 2, 3, 4, 5]):
		status_label.text = "Save data is invalid or unsupported."
		return
	var p: Array = data.get("position", [0, 1, 8])
	if p.size() == 3:
		player.global_position = Vector3(float(p[0]), float(p[1]), float(p[2]))
	if int(data.get("version", 1)) >= 2:
		var yp: Array = data.get("youssef_position", p)
		var tp: Array = data.get("togeet_position", p)
		if yp.size() == 3:
			hero_youssef.global_position = Vector3(float(yp[0]), float(yp[1]), float(yp[2]))
		if tp.size() == 3:
			hero_togeet.global_position = Vector3(float(tp[0]), float(tp[1]), float(tp[2]))
		mission_phase = str(data.get("mission_phase", "approach_cafe"))
		mission_completion_kind = str(data.get("completion_kind", ""))
		mission_wave_index = clampi(int(data.get("mission_wave_index", 1)), 1, 2)
		side_evidence_collected = clampi(int(data.get("side_evidence_collected", 0)), 0, 3)
		side_evidence_complete = bool(data.get("side_evidence_complete", side_evidence_collected >= 3))
		_build_side_mission_evidence()
		if mission_phase == "combat":
			_clear_enemies()
			_build_enemies()
		elif mission_phase == "boss":
			_clear_enemies()
			_spawn_boss()
		elif mission_phase == "side_boss":
			_clear_enemies()
			_spawn_nour_boss()
		elif mission_phase == "accountant_boss":
			_clear_enemies()
			_spawn_accountant_boss()
		elif mission_phase == "complete":
			_clear_enemies()
			if mission_completion_kind == "campaign" or (mission_completion_kind == "" and not side_evidence_complete):
				mission_completion_kind = "campaign"
				_spawn_rooftop_reveal()
			elif mission_completion_kind == "":
				mission_completion_kind = "side_mission"
		var active_hero := str(data.get("active_hero", "youssef"))
		player = hero_togeet if active_hero == "togeet" else hero_youssef
		hero_youssef.visible = player == hero_youssef
		hero_togeet.visible = player == hero_togeet
		var yc := hero_youssef.get_node_or_null("CollisionShape3D") as CollisionShape3D
		var tc := hero_togeet.get_node_or_null("CollisionShape3D") as CollisionShape3D
		if yc:
			yc.disabled = player != hero_youssef
		if tc:
			tc.disabled = player != hero_togeet
		camera_pivot.reparent(player)
	player_health = clampi(int(data.get("health", 100)), 0, 100)
	ammo = clampi(int(data.get("ammo", MAGAZINE_SIZE)), 0, MAGAZINE_SIZE)
	reserve_ammo = maxi(0, int(data.get("reserve", 90)))
	current_difficulty = str(data.get("difficulty", "normal"))
	current_locale = str(data.get("locale", "ar_EG"))
	dialogue_index = maxi(0, int(data.get("dialogue", 0)))
	_apply_language()
	game_started = true
	get_tree().paused = false
	main_menu.visible = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if mission_phase == "approach_cafe":
		mission_label.text = "LAST CALL — " + ("اتجه إلى مقهى آخر الليل" if current_locale.begins_with("ar") else "Reach Last Night Cafe")
	elif mission_phase == "combat":
		mission_label.text = "LAST CALL — " + ("اهزم الحراس" if current_locale.begins_with("ar") else "Defeat the guards")
	elif mission_phase == "boss":
		mission_label.text = "LAST CALL — " + ("الزعيم: فؤاد الميزان" if current_locale.begins_with("ar") else "BOSS: FOUAD AL-MIZAN")
		dialogue_label.text = "فؤاد: فاكر إنك هتخرج من هنا بسهولة؟" if current_locale.begins_with("ar") else "Fouad: You think you are walking out of here?"
	elif mission_phase == "side_boss":
		mission_label.text = "CHAPTER 06 — NO WAY OUT" if not current_locale.begins_with("ar") else "الفصل السادس — مفيش مفر"
		dialogue_label.text = "نور: وصلت متأخر." if current_locale.begins_with("ar") else "Nour: You are too late."
	elif mission_phase == "accountant_boss":
		mission_label.text = "CHAPTER 08 — THE ACCOUNTANT" if not current_locale.begins_with("ar") else "الفصل الثامن — المحاسب"
		dialogue_label.text = "المحاسب: كل خطوة محسوبة." if current_locale.begins_with("ar") else "The Accountant: Every move is accounted for."
	elif mission_phase == "complete":
		if mission_completion_kind == "side_mission":
			mission_label.text = "CHAPTER 08 COMPLETE — NETWORK OFFLINE" if not current_locale.begins_with("ar") else "اكتمل الفصل الثامن — الشبكة خرجت من الخدمة"
			dialogue_label.text = "الشبكة وقعت... لكن فيه حد تاني بيمولهم." if current_locale.begins_with("ar") else "The network is down... but someone else is funding them."
		else:
			mission_label.text = "LAST CALL — " + ("اكتملت المهمة" if current_locale.begins_with("ar") else "MISSION COMPLETE")
			dialogue_label.text = "ظلّ أبيض يراقب الشارع من السطح." if current_locale.begins_with("ar") else "A white silhouette watches from the rooftop."
	if mission_phase in ["combat", "boss", "side_boss", "accountant_boss", "complete"] and is_instance_valid(mission_marker):
		mission_marker.visible = false
	_update_hud()

func _save_game() -> void:
	if not is_instance_valid(player):
		return
	var data := {"version": 5, "mission_wave_index": mission_wave_index, "side_evidence_collected": side_evidence_collected, "side_evidence_complete": side_evidence_complete, "completion_kind": mission_completion_kind, "position": [player.global_position.x, player.global_position.y, player.global_position.z], "youssef_position": [hero_youssef.global_position.x, hero_youssef.global_position.y, hero_youssef.global_position.z], "togeet_position": [hero_togeet.global_position.x, hero_togeet.global_position.y, hero_togeet.global_position.z], "active_hero": "togeet" if player == hero_togeet else "youssef", "health": player_health, "ammo": ammo, "reserve": reserve_ammo, "difficulty": current_difficulty, "locale": current_locale, "dialogue": dialogue_index, "mission_phase": mission_phase}
	var temp := "user://save_slot_1.tmp"
	var file := FileAccess.open(temp, FileAccess.WRITE)
	if file == null:
		return
	file.store_string(JSON.stringify(data))
	file.close()
	if FileAccess.file_exists("user://save_slot_1.json"):
		DirAccess.remove_absolute(ProjectSettings.globalize_path("user://save_slot_1.json"))
	DirAccess.rename_absolute(ProjectSettings.globalize_path(temp), ProjectSettings.globalize_path("user://save_slot_1.json"))
	if is_instance_valid(status_label):
		status_label.text = "GAME SAVED"

func _toggle_pause() -> void:
	if not game_started:
		return
	pause_menu.visible = not pause_menu.visible
	get_tree().paused = pause_menu.visible
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if pause_menu.visible else Input.MOUSE_MODE_CAPTURED

func _resume_game() -> void:
	pause_menu.visible = false
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _back_to_menu() -> void:
	_save_game()
	get_tree().paused = false
	game_started = false
	pause_menu.visible = false
	main_menu.visible = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _open_settings() -> void:
	var popup := _create_menu_panel("SETTINGS")
	var box := popup.get_node("Panel/Margin/Items") as VBoxContainer
	for setting in [["MASTER", 0.8], ["MUSIC", 0.7], ["SFX", 0.9]]:
		var label := Label.new()
		label.text = setting[0]
		box.add_child(label)
		var slider := HSlider.new()
		slider.min_value = 0.0
		slider.max_value = 1.0
		slider.step = 0.05
		slider.value = setting[1]
		slider.value_changed.connect(func(value: float):
			AudioServer.set_bus_volume_linear(0, value)
		)
		box.add_child(slider)
	var graphics_label := Label.new()
	graphics_label.text = "GRAPHICS QUALITY"
	box.add_child(graphics_label)
	var graphics_picker := OptionButton.new()
	for option in [["AUTO", "auto"], ["QUALITY", "quality"], ["BALANCED", "balanced"], ["PERFORMANCE", "performance"]]:
		graphics_picker.add_item(option[0])
		graphics_picker.set_item_metadata(graphics_picker.item_count - 1, option[1])
	for i in range(graphics_picker.item_count):
		if str(graphics_picker.get_item_metadata(i)) == graphics_profile:
			graphics_picker.select(i)
	graphics_picker.item_selected.connect(func(index: int):
		graphics_profile = str(graphics_picker.get_item_metadata(index))
		if graphics_profile != "auto":
			_apply_graphics_quality(graphics_profile)
	)
	box.add_child(graphics_picker)
	_menu_button(box, "BACK", func(): popup.queue_free())

func _melee_attack(heavy: bool) -> void:
	if not game_started or not (mission_phase in ["combat", "boss", "side_boss", "accountant_boss"]) or melee_cooldown > 0.0 or slide_timer > 0.0:
		return
	var is_togeet := player == hero_togeet
	if heavy:
		combo_stage = 0
		combo_window = 0.0
	else:
		combo_stage = (combo_stage % 3) + 1 if combo_window > 0.0 else 1
		combo_window = 0.92 if is_togeet else 0.78

	melee_cooldown = (0.38 if is_togeet else 0.24) if not heavy else (0.86 if is_togeet else 0.68)
	_play_combat_sfx("melee", -6.0, 0.88 if heavy else randf_range(1.0, 1.12))
	_apply_weapon_recoil(0.055 if not heavy else 0.09, 0.11)
	hero_action_lock = 0.48 if heavy or combo_stage == 3 else 0.38
	var clip := ""
	if heavy:
		clip = "togeet_heavy" if is_togeet else "youssef_heavy"
	else:
		clip = ("togeet_melee_%d" % combo_stage) if is_togeet else ("youssef_melee_%d" % combo_stage)

	var reach := (3.15 if is_togeet else 2.85) if heavy else (2.45 if is_togeet else 2.2)
	var start := camera.global_position
	var attack_direction := -camera.global_transform.basis.z
	if _is_lock_target_valid(locked_enemy):
		attack_direction = (locked_enemy.global_position + Vector3.UP * 1.0 - start).normalized()
	var finish := start + attack_direction * reach
	var query := PhysicsRayQueryParameters3D.create(start, finish)
	query.exclude = [player.get_rid()]
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if hit.is_empty() or not (hit.collider is CharacterBody3D) or not enemies.has(hit.collider):
		return

	var victim: CharacterBody3D = hit.collider
	var id := victim.get_instance_id()
	var is_boss := bool(enemy_is_boss.get(id, false))
	var damage := 0
	if heavy:
		damage = 3 if is_togeet else 2
	elif is_togeet:
		damage = 2 if combo_stage >= 2 else 1
	else:
		damage = 2 if combo_stage == 3 else 1
	var health_before := int(enemy_health.get(id, ENEMY_MAX_HEALTH))
	var armor_before := int(enemy_armor.get(id, 0))
	var health_damage := maxi(0, damage - armor_before)
	var is_finisher := not is_boss and armor_before <= damage and health_before <= health_damage
	_set_hero_animation(("finisher_togeet" if is_togeet else "finisher_youssef") if is_finisher else clip, true)
	_apply_enemy_damage(victim, damage)
	_rumble_gamepads(0.28 if heavy or combo_stage == 3 else 0.16, 0.68 if is_togeet else 0.52, 0.16 if heavy else 0.11)
	var knockback_strength := (7.0 if is_togeet else 5.5) if heavy else ((5.8 if is_togeet else 4.2) if combo_stage == 3 else (4.4 if is_togeet else 3.2))
	var knockback := (victim.global_position - player.global_position).normalized()
	victim.velocity.x = knockback.x * knockback_strength
	victim.velocity.z = knockback.z * knockback_strength
	enemy_hit_stun[id] = 0.38 if is_finisher else (0.30 if heavy or combo_stage == 3 else 0.19)
	var reaction := victim.create_tween()
	reaction.tween_property(victim, "scale", Vector3(0.86, 1.12, 0.86), 0.075)
	reaction.tween_property(victim, "scale", Vector3.ONE, 0.14)

	if is_finisher:
		_play_finisher_effect(victim, is_togeet)
		if locked_enemy == victim:
			locked_enemy = null
		if is_instance_valid(hit_feedback_label):
			hit_feedback_label.text = "إنهاء حاسم!" if current_locale.begins_with("ar") else "FINISHER!"
			hit_feedback_label.add_theme_color_override("font_color", Color(1.0, 0.72, 0.22))
			hit_feedback_label.set_meta("finisher_feedback", true)
			finisher_feedback_timer = 1.0
		enemy_health.erase(id)
		enemy_armor.erase(id)
		enemy_attack_cooldowns.erase(id)
		enemy_hit_stun.erase(id)
		enemy_is_boss.erase(id)
		enemy_roles.erase(id)
		enemy_boss_phases.erase(id)
		enemy_attack_windups.erase(id)
		enemies.erase(victim)
		victim.queue_free()
	elif int(enemy_health[id]) <= 0:
		enemy_health.erase(id)
		enemy_armor.erase(id)
		enemy_attack_cooldowns.erase(id)
		enemy_hit_stun.erase(id)
		enemy_is_boss.erase(id)
		enemy_roles.erase(id)
		enemy_boss_phases.erase(id)
		enemy_attack_windups.erase(id)
		enemies.erase(victim)
		victim.queue_free()
	_update_lock_label()
	_update_hud()


func _play_finisher_effect(victim: CharacterBody3D, is_togeet: bool) -> void:
	if not finisher_pulse_active:
		finisher_pulse_active = true
		finisher_previous_time_scale = Engine.time_scale
		Engine.time_scale = 0.22
		_restore_finisher_time_scale()
	_trigger_finisher_camera_shake(0.42 if is_togeet else 0.28, 0.24 if is_togeet else 0.18)
	var tint := Color(1.0, 0.28, 0.055) if is_togeet else Color(1.0, 0.72, 0.24)
	var impact := MeshInstance3D.new()
	impact.name = "TogeetFinisherShockwave" if is_togeet else "YoussefFinisherShockwave"
	var pulse := SphereMesh.new()
	pulse.radius = 0.36 if is_togeet else 0.25
	pulse.height = 0.12
	impact.mesh = pulse
	var material := StandardMaterial3D.new()
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.albedo_color = tint
	material.emission_enabled = true
	material.emission = tint
	material.emission_energy_multiplier = 3.0 if is_togeet else 2.0
	impact.material_override = material
	impact.position = victim.global_position + Vector3.UP * 0.12
	add_child(impact)
	var effect_tween := create_tween()
	effect_tween.tween_property(impact, "scale", Vector3(4.2, 0.55, 4.2) if is_togeet else Vector3(3.2, 0.38, 3.2), 0.28)
	effect_tween.parallel().tween_property(material, "albedo_color", Color(tint.r, tint.g, tint.b, 0.0), 0.28)
	effect_tween.tween_callback(impact.queue_free)
	if is_togeet:
		_spawn_finisher_slash(victim.global_position + Vector3.UP * 1.15, tint, -0.72, 0.12, 1.45)
		_spawn_finisher_slash(victim.global_position + Vector3.UP * 1.28, tint, 0.72, 0.10, 1.25)
		_spawn_finisher_slash(victim.global_position + Vector3.UP * 0.92, Color(1.0, 0.82, 0.42), 0.0, 0.08, 1.65)
	else:
		_spawn_finisher_slash(victim.global_position + Vector3.UP * 1.18, tint, -0.58, 0.055, 1.2)
		_spawn_finisher_slash(victim.global_position + Vector3.UP * 1.32, Color(1.0, 0.9, 0.62), 0.58, 0.045, 0.95)


func _spawn_finisher_slash(at: Vector3, tint: Color, angle: float, width: float, length: float) -> void:
	var slash := MeshInstance3D.new()
	var blade := BoxMesh.new()
	blade.size = Vector3(width, width, length)
	slash.mesh = blade
	slash.position = at
	slash.rotation.y = angle
	slash.scale = Vector3(0.35, 0.35, 0.35)
	var slash_material := StandardMaterial3D.new()
	slash_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	slash_material.albedo_color = tint
	slash_material.emission_enabled = true
	slash_material.emission = tint
	slash_material.emission_energy_multiplier = 2.6
	slash.material_override = slash_material
	add_child(slash)
	var slash_tween := create_tween()
	slash_tween.tween_property(slash, "scale", Vector3.ONE, 0.12)
	slash_tween.parallel().tween_property(slash_material, "albedo_color", Color(tint.r, tint.g, tint.b, 0.0), 0.22)
	slash_tween.tween_callback(slash.queue_free)


func _trigger_finisher_camera_shake(strength: float, duration: float) -> void:
	if not is_instance_valid(camera):
		return
	finisher_camera_shake_strength = maxf(finisher_camera_shake_strength, strength)
	finisher_camera_shake_duration = maxf(finisher_camera_shake_duration, duration)
	finisher_camera_shake_timer = maxf(finisher_camera_shake_timer, duration)


func _update_finisher_camera_shake(delta: float) -> void:
	if not is_instance_valid(camera):
		return
	finisher_camera_shake_timer = maxf(0.0, finisher_camera_shake_timer - delta)
	combat_camera_impact_timer = maxf(0.0, combat_camera_impact_timer - delta)
	weapon_recoil_timer = maxf(0.0, weapon_recoil_timer - delta)
	var finisher_fade := finisher_camera_shake_timer / maxf(0.001, finisher_camera_shake_duration) if finisher_camera_shake_timer > 0.0 else 0.0
	var impact_fade := combat_camera_impact_timer / maxf(0.001, combat_camera_impact_duration) if combat_camera_impact_timer > 0.0 else 0.0
	var finisher_offset := Vector3(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0), 0.0) * finisher_camera_shake_strength * finisher_fade
	var impact_offset := Vector3(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0), 0.0) * combat_camera_impact_strength * impact_fade
	var recoil_fade := weapon_recoil_timer / maxf(0.001, weapon_recoil_duration) if weapon_recoil_timer > 0.0 else 0.0
	var recoil_offset := Vector3(0.0, weapon_recoil_strength * recoil_fade * 0.28, weapon_recoil_strength * recoil_fade)
	camera.position = camera_rest_position + finisher_offset + impact_offset + recoil_offset
	if finisher_camera_shake_timer <= 0.0:
		finisher_camera_shake_strength = 0.0
		finisher_camera_shake_duration = 0.0
	if combat_camera_impact_timer <= 0.0:
		combat_camera_impact_strength = 0.0
		combat_camera_impact_duration = 0.0
	if weapon_recoil_timer <= 0.0:
		weapon_recoil_strength = 0.0
		weapon_recoil_duration = 0.0


func _restore_finisher_time_scale() -> void:
	await get_tree().create_timer(0.075, true, false, true).timeout
	Engine.time_scale = finisher_previous_time_scale
	finisher_pulse_active = false



func _has_enemy_line_of_sight(enemy: CharacterBody3D) -> bool:
	if not is_instance_valid(player):
		return false
	var origin := enemy.global_position + Vector3.UP * 1.1
	var target := player.global_position + Vector3.UP * (0.48 if cover_stance else 0.9)
	var query := PhysicsRayQueryParameters3D.create(origin, target)
	query.exclude = [enemy.get_rid()]
	query.collide_with_areas = false
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	return hit.is_empty() or hit.get("collider") == player


func _update_enemy_last_seen(enemy_id: int, has_line_of_sight: bool, delta: float) -> Vector3:
	if has_line_of_sight and is_instance_valid(player):
		enemy_last_seen_positions[enemy_id] = player.global_position
		enemy_search_timers[enemy_id] = 3.0
	else:
		enemy_search_timers[enemy_id] = maxf(0.0, float(enemy_search_timers.get(enemy_id, 0.0)) - delta)
	return enemy_last_seen_positions.get(enemy_id, player.global_position if is_instance_valid(player) else Vector3.ZERO)


func _enemy_can_attack(has_line_of_sight: bool, cooldown: float, squad_timer: float) -> bool:
	return has_line_of_sight and cooldown <= 0.0 and squad_timer <= 0.0


func _enemy_search_timer_after_visibility(current_timer: float, has_line_of_sight: bool, delta: float) -> float:
	return 3.0 if has_line_of_sight else maxf(0.0, current_timer - delta)


func _enemy_squad_separation(source: CharacterBody3D) -> Vector3:
	var separation := Vector3.ZERO
	var neighbors := 0
	for other in enemies:
		if other == source or not is_instance_valid(other):
			continue
		var offset := source.global_position - other.global_position
		offset.y = 0.0
		var distance := offset.length()
		if distance > 0.01 and distance < 1.65:
			separation += offset.normalized() * ((1.65 - distance) / 1.65)
			neighbors += 1
	if neighbors > 0:
		separation /= float(neighbors)
	return separation


func _select_enemy_tactical_state(role: String, distance: float) -> String:
	if role == "sniper":
		if distance < 7.0:
			return "retreat"
		if distance > 12.0:
			return "advance"
		return "aim"
	if role == "flanker":
		return "flank" if distance > 2.3 else "attack"
	var attack_range := 1.8 if role == "runner" else 2.15
	return "advance" if distance > attack_range else "attack"


func _update_sniper_ai(sniper: CharacterBody3D, sniper_id: int, delta: float, distance: float, to_player: Vector3, cooldown: float, has_line_of_sight: bool) -> void:
	# Persist the reduced cooldown every frame; otherwise the sniper can stall forever.
	cooldown = maxf(0.0, cooldown)
	enemy_attack_cooldowns[sniper_id] = cooldown
	var state := _select_enemy_tactical_state("sniper", distance)
	var reposition_timer := float(sniper_reposition_timers.get(sniper_id, randf_range(2.0, 3.5))) - delta
	if reposition_timer <= 0.0 and distance < 24.0:
		var away := -to_player.normalized()
		var lateral := Vector3(-away.z, 0.0, away.x) * (1.0 if sniper_id % 2 == 0 else -1.0)
		sniper.set_meta("relocation_target", sniper.global_position + away * 5.0 + lateral * 6.0)
		sniper_reposition_timers[sniper_id] = randf_range(4.0, 6.0)
	else:
		sniper_reposition_timers[sniper_id] = reposition_timer
	if sniper.has_meta("relocation_target"):
		var relocation_target: Vector3 = sniper.get_meta("relocation_target")
		var relocation_vector := relocation_target - sniper.global_position
		relocation_vector.y = 0.0
		if relocation_vector.length() > 0.8:
			sniper.velocity.x = relocation_vector.normalized().x * 2.6
			sniper.velocity.z = relocation_vector.normalized().z * 2.6
			enemy_attack_windups[sniper_id] = 0.0
			return
		sniper.remove_meta("relocation_target")
	if not has_line_of_sight:
		enemy_attack_windups[sniper_id] = 0.0
		sniper.velocity.x = 0.0
		sniper.velocity.z = 0.0
		return
	if state == "advance" or state == "retreat":
		var direction := to_player.normalized()
		if state == "retreat":
			direction = -direction
		sniper.velocity.x = direction.x * 2.0
		sniper.velocity.z = direction.z * 2.0
	else:
		sniper.velocity.x = 0.0
		sniper.velocity.z = 0.0
	if distance > 0.1:
		sniper.look_at(Vector3(player.global_position.x, sniper.global_position.y, player.global_position.z), Vector3.UP)
	var windup := maxf(0.0, float(enemy_attack_windups.get(sniper_id, 0.0)) - delta)
	if float(enemy_attack_windups.get(sniper_id, 0.0)) > 0.0:
		if windup > 0.0:
			enemy_attack_windups[sniper_id] = windup
			var mesh := sniper.get_node_or_null("MeshInstance3D") as MeshInstance3D
			if mesh != null and mesh.material_override is StandardMaterial3D:
				var material := mesh.material_override as StandardMaterial3D
				material.emission_enabled = true
				material.emission = Color(0.04, 0.35, 0.85)
			if is_instance_valid(hit_feedback_label):
				hit_feedback_label.text = "SNIPER AIMING - DODGE!"
				hit_feedback_timer = maxf(hit_feedback_timer, 0.12)
			return
		var damage := _sniper_damage_for_difficulty(current_difficulty)
		_fire_sniper_shot(sniper, damage, distance)
		enemy_attack_windups[sniper_id] = 0.0
		enemy_attack_cooldowns[sniper_id] = 2.35
		var mesh_after := sniper.get_node_or_null("MeshInstance3D") as MeshInstance3D
		if mesh_after != null and mesh_after.material_override is StandardMaterial3D:
			(mesh_after.material_override as StandardMaterial3D).emission_enabled = false
		_update_hud()
		if player_health <= 0:
			mission_label.text = _text("mission_failed")
		return
	if state == "aim" and cooldown <= 0.0:
		enemy_attack_windups[sniper_id] = 0.92
		enemy_attack_cooldowns[sniper_id] = 2.35


func _sniper_damage_for_difficulty(difficulty: String) -> int:
	match difficulty:
		"story": return 4
		"hard": return 14
		"extreme": return 20
		_: return 9


func _fire_sniper_shot(sniper: CharacterBody3D, damage: int, distance: float) -> void:
	if not is_instance_valid(player) or distance > 15.0:
		return
	var muzzle := sniper.global_position + Vector3.UP * 1.35
	var target := player.global_position + Vector3.UP * 0.95
	var query := PhysicsRayQueryParameters3D.create(muzzle, target)
	query.exclude = [sniper.get_rid()]
	query.collide_with_areas = false
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	var end_point: Vector3 = target
	if not hit.is_empty():
		end_point = hit.position
	# A visible blue tracer accompanies the actual hitscan, and solid cover blocks it.
	var tracer := Node3D.new()
	tracer.name = "SniperShotTracer"
	add_child(tracer)
	tracer.global_position = muzzle
	tracer.look_at(end_point, Vector3.UP)
	var beam := MeshInstance3D.new()
	var beam_mesh := BoxMesh.new()
	beam_mesh.size = Vector3(0.055, 0.055, maxf(0.1, muzzle.distance_to(end_point)))
	beam.mesh = beam_mesh
	var beam_material := StandardMaterial3D.new()
	beam_material.albedo_color = Color(0.08, 0.55, 1.0)
	beam_material.emission_enabled = true
	beam_material.emission = Color(0.04, 0.35, 1.0)
	beam_material.emission_energy_multiplier = 3.0
	beam.material_override = beam_material
	beam.position.z = -beam_mesh.size.z * 0.5
	tracer.add_child(beam)
	get_tree().create_timer(0.11).timeout.connect(tracer.queue_free)
	if not hit.is_empty() and hit.collider == player and dodge_timer <= 0.0:
		player_health = maxi(0, player_health - damage)
		_rumble_gamepads(0.28, 0.68, 0.16)
		_set_hero_animation("hit_react", true)
		_update_hud()
		if player_health <= 0:
			mission_label.text = _text("mission_failed")


func _boss_phase_for_health(health: int) -> int:
	if health <= 7:
		return 3
	if health <= 14:
		return 2
	return 1


func _select_boss_attack_kind(phase: int, attack_count: int, distance: float) -> String:
	if phase >= 3:
		if attack_count % 3 == 0 and distance > 3.8:
			return "shockwave"
		if attack_count % 3 == 1:
			return "quake"
	elif phase >= 2 and attack_count % 2 == 1 and distance > 3.8:
		return "shockwave"
	return "slam"


func _boss_attack_reach(attack_kind: String) -> float:
	match attack_kind:
		"shockwave":
			return 7.0
		"quake":
			return 8.5
		_:
			return 3.25


func _boss_attack_windup(phase: int, attack_kind: String) -> float:
	if attack_kind == "quake":
		return 0.98
	if attack_kind == "shockwave":
		return 0.95 if phase == 1 else (0.82 if phase == 2 else 0.68)
	return 0.68 if phase == 1 else (0.48 if phase == 2 else 0.36)


func _boss_hazard_contains_player(distance: float, radius: float) -> bool:
	return distance <= radius


func _boss_hazard_damage_for_difficulty(difficulty: String) -> int:
	match difficulty:
		"story":
			return 5
		"hard":
			return 12
		"extreme":
			return 16
		_:
			return 8


func _spawn_boss_hazard_sequence() -> void:
	if not is_instance_valid(player):
		return
	var center := player.global_position
	var offsets := [Vector3.ZERO, Vector3(-2.8, 0.0, -0.8), Vector3(2.8, 0.0, -0.8)]
	for offset in offsets:
		var marker := Node3D.new()
		marker.name = "BossArenaHazard"
		var ring := MeshInstance3D.new()
		ring.name = "HazardWarningRing"
		var torus := TorusMesh.new()
		torus.inner_radius = 0.9
		torus.outer_radius = 1.0
		ring.mesh = torus
		ring.rotation.x = PI * 0.5
		ring.position.y = 0.07
		var material := StandardMaterial3D.new()
		material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		material.albedo_color = Color(1.0, 0.55, 0.035, 0.82)
		material.emission_enabled = true
		material.emission = Color(1.0, 0.22, 0.015)
		material.emission_energy_multiplier = 2.0
		ring.material_override = material
		marker.add_child(ring)
		add_child(marker)
		marker.global_position = center + offset
		active_boss_hazards.append({
			"node": marker,
			"timer": 1.15,
			"active_timer": 0.28,
			"radius": 1.75,
			"damage": _boss_hazard_damage_for_difficulty(current_difficulty),
			"triggered": false
		})


func _update_boss_hazards(delta: float) -> void:
	for index in range(active_boss_hazards.size() - 1, -1, -1):
		var hazard: Dictionary = active_boss_hazards[index]
		var marker := hazard.get("node") as Node3D
		if not is_instance_valid(marker):
			active_boss_hazards.remove_at(index)
			continue
		var timer := float(hazard.get("timer", 0.0))
		if timer > 0.0:
			timer = maxf(0.0, timer - delta)
			hazard["timer"] = timer
			var pulse := 1.0 + 0.08 * sin(Time.get_ticks_msec() * 0.012)
			marker.scale = Vector3.ONE * pulse
			if timer <= 0.0:
				var ring := marker.get_node_or_null("HazardWarningRing") as MeshInstance3D
				var material := ring.material_override as StandardMaterial3D if ring != null else null
				if material != null:
					material.albedo_color = Color(1.0, 0.035, 0.008, 0.9)
					material.emission = Color(1.0, 0.025, 0.005)
					material.emission_energy_multiplier = 3.0
				marker.scale = Vector3.ONE * 1.12
				if is_instance_valid(player) and not bool(hazard.get("triggered", false)):
					var distance := Vector2(player.global_position.x - marker.global_position.x, player.global_position.z - marker.global_position.z).length()
					if _boss_hazard_contains_player(distance, float(hazard.get("radius", 1.75))):
						player_health = maxi(0, player_health - int(hazard.get("damage", 8)))
						_rumble_gamepads(0.38, 0.78, 0.18)
						_set_hero_animation("hit_react", true)
						hazard["triggered"] = true
						if player_health <= 0 and is_instance_valid(mission_label):
							mission_label.text = _text("mission_failed")
						_update_hud()
		else:
			var active_timer := maxf(0.0, float(hazard.get("active_timer", 0.0)) - delta)
			hazard["active_timer"] = active_timer
			marker.scale = Vector3.ONE * (1.12 + (0.2 * (1.0 - active_timer / 0.28)))
			if active_timer <= 0.0:
				marker.queue_free()
				active_boss_hazards.remove_at(index)
				continue
		active_boss_hazards[index] = hazard


func _boss_attack_damage(phase: int, attack_kind: String) -> int:
	var damage := 11 if phase == 1 else (15 if phase == 2 else 18)
	if attack_kind == "shockwave":
		damage = 13 if phase == 2 else (16 if phase >= 3 else 11)
	elif attack_kind == "quake":
		damage = 20
	match current_difficulty:
		"story":
			damage = maxi(3, int(round(float(damage) * 0.45)))
		"hard":
			damage = int(round(float(damage) * 1.25))
		"extreme":
			damage = int(round(float(damage) * 1.55))
	return damage


func _set_boss_attack_warning(boss: CharacterBody3D, attack_kind: String, enabled: bool) -> void:
	var warning := boss.get_node_or_null("BossAttackWarning") as MeshInstance3D
	if warning == null:
		return
	warning.visible = enabled
	if not enabled:
		return
	var reach := _boss_attack_reach(attack_kind)
	warning.scale = Vector3(reach, reach, reach)
	var warning_material := warning.material_override as StandardMaterial3D
	if warning_material != null:
		var warning_color := Color(1.0, 0.035, 0.015) if attack_kind == "quake" else (Color(1.0, 0.32, 0.025) if attack_kind == "shockwave" else Color(1.0, 0.12, 0.015))
		warning_material.albedo_color = Color(warning_color.r, warning_color.g, warning_color.b, 0.72)
		warning_material.emission = warning_color


func _trigger_boss_phase_transition(boss: CharacterBody3D, boss_id: int, phase: int) -> void:
	boss.set_meta("last_phase", phase)
	boss.set_meta("use_cover", false)
	enemy_attack_windups[boss_id] = 0.0
	enemy_attack_cooldowns[boss_id] = 0.55
	_set_boss_attack_warning(boss, "", false)
	var body := boss.get_node_or_null("BossBody") as MeshInstance3D
	if body != null and body.material_override is StandardMaterial3D:
		var material := (body.material_override as StandardMaterial3D).duplicate() as StandardMaterial3D
		material.emission_enabled = true
		material.emission = Color(0.95, 0.08, 0.012) if phase == 3 else Color(0.95, 0.24, 0.025)
		material.emission_energy_multiplier = 1.8 if phase == 3 else 1.15
		body.material_override = material
	var phase_light := boss.get_node_or_null("BossPhaseLight") as OmniLight3D
	if phase_light != null:
		phase_light.visible = true
		phase_light.light_color = Color(1.0, 0.055, 0.018) if phase == 3 else Color(1.0, 0.28, 0.045)
		phase_light.light_energy = 2.4 if phase == 3 else 1.35
		var light_tween := create_tween()
		light_tween.tween_property(phase_light, "light_energy", 0.9 if phase == 3 else 0.55, 0.7)
	if is_instance_valid(hit_feedback_label):
		hit_feedback_label.text = ("غضب فؤاد! المرحلة الأخيرة" if current_locale.begins_with("ar") and phase == 3 else ("فؤاد كشف نفسه! المرحلة الثانية" if current_locale.begins_with("ar") else ("FOUAD — FINAL RAGE!" if phase == 3 else "FOUAD — ARMOR BROKEN!")))
		hit_feedback_timer = 1.8
	_play_combat_sfx("impact", -1.5, 0.72 if phase == 3 else 0.88)
	_trigger_combat_camera_impact(0.12 if phase == 3 else 0.075, 0.34)
	_rumble_gamepads(0.42, 0.95, 0.32)


func _update_boss_ai(boss: CharacterBody3D, boss_id: int, delta: float, distance: float, to_player: Vector3, cooldown: float, phase: int) -> void:
	enemy_attack_cooldowns[boss_id] = cooldown
	if String(boss.get_meta("boss_archetype", "")) == "smoke_assassin":
		var smoke_timer := float(boss.get_meta("smoke_reposition_timer", 2.8)) - delta
		if smoke_timer <= 0.0 and distance < 18.0 and not boss.has_meta("smoke_relocation_target"):
			_spawn_nour_smoke_burst(boss.global_position)
			var side := -1.0 if int(boss.get_instance_id()) % 2 == 0 else 1.0
			boss.set_meta("smoke_relocation_target", _nour_smoke_reposition_target(boss.global_position, player.global_position, side))
			boss.set_meta("smoke_reposition_timer", 5.2)
		elif not boss.has_meta("smoke_relocation_target"):
			boss.set_meta("smoke_reposition_timer", smoke_timer)
		if boss.has_meta("smoke_relocation_target"):
			var smoke_target: Vector3 = boss.get_meta("smoke_relocation_target")
			var smoke_direction := smoke_target - boss.global_position
			smoke_direction.y = 0.0
			if smoke_direction.length() > 0.85:
				boss.velocity.x = smoke_direction.normalized().x * 4.1
				boss.velocity.z = smoke_direction.normalized().z * 4.1
				boss.look_at(Vector3(player.global_position.x, boss.global_position.y, player.global_position.z), Vector3.UP)
				return
			boss.remove_meta("smoke_relocation_target")
			boss.velocity.x = 0.0
			boss.velocity.z = 0.0
	var attack_range := 2.35
	var preferred_range := 3.0 if phase == 1 else (5.0 if phase == 2 else 5.8)
	var windup := maxf(0.0, float(enemy_attack_windups.get(boss_id, 0.0)) - delta)
	var attack_kind := String(boss.get_meta("next_attack_kind", "slam"))
	var attack_active := float(enemy_attack_windups.get(boss_id, 0.0)) > 0.0
	if not attack_active and distance > attack_range:
		var direction := to_player.normalized()
		var cover_timer := float(boss.get_meta("cover_timer", 0.0)) - delta
		if cover_timer <= 0.0:
			boss.set_meta("use_cover", not bool(boss.get_meta("use_cover", false)))
			boss.set_meta("cover_timer", randf_range(5.0, 7.0))
		else:
			boss.set_meta("cover_timer", cover_timer)
		if bool(boss.get_meta("use_cover", false)):
			var cover_side := -1.0 if player.global_position.x >= boss.global_position.x else 1.0
			var cover_goal := Vector3(cover_side * 5.1, boss.global_position.y, -56.0)
			var cover_vector := cover_goal - boss.global_position
			cover_vector.y = 0.0
			if cover_vector.length() > 0.8:
				direction = cover_vector.normalized()
				boss.velocity.x = direction.x * 2.0
				boss.velocity.z = direction.z * 2.0
				boss.look_at(Vector3(player.global_position.x, boss.global_position.y, player.global_position.z), Vector3.UP)
				return
			boss.velocity.x = 0.0
			boss.velocity.z = 0.0
			return
		if phase >= 2 and distance < 8.0:
			# Later phases deliberately hold a medium range to bait readable area attacks.
			direction = -direction if distance < preferred_range - 0.8 else Vector3.ZERO
		var boss_speed := 1.25 if phase == 1 else (1.9 if phase == 2 else 2.35)
		boss.velocity.x = direction.x * boss_speed
		boss.velocity.z = direction.z * boss_speed
		if direction.length_squared() > 0.01:
			boss.look_at(Vector3(player.global_position.x, boss.global_position.y, player.global_position.z), Vector3.UP)
	else:
		boss.velocity.x = 0.0
		boss.velocity.z = 0.0
		boss.look_at(Vector3(player.global_position.x, boss.global_position.y, player.global_position.z), Vector3.UP)
	if attack_active:
		if windup > 0.0:
			enemy_attack_windups[boss_id] = windup
			var warning_body := boss.get_node_or_null("BossBody") as MeshInstance3D
			if warning_body != null:
				var warning_material := warning_body.material_override as StandardMaterial3D
				if warning_material != null:
					warning_material.emission_enabled = true
					warning_material.emission = Color(0.9, 0.025, 0.008) if attack_kind == "shockwave" else Color(0.55, 0.015, 0.01)
			if attack_kind != "slam" and is_instance_valid(hit_feedback_label):
				hit_feedback_label.text = "DODGE THE " + attack_kind.to_upper() + "!"
				hit_feedback_timer = maxf(hit_feedback_timer, 0.12)
			return
		var damage := _boss_attack_damage(phase, attack_kind)
		var reach := _boss_attack_reach(attack_kind)
		if distance <= reach:
			if attack_kind == "slam" and distance <= 3.25 and parry_timer > 0.0:
				_resolve_parry(boss, boss_id, true)
			elif dodge_timer <= 0.0:
				player_health = maxi(0, player_health - damage)
				_rumble_gamepads(0.48, 0.88, 0.25)
				_set_hero_animation("hit_react", true)
		enemy_attack_windups[boss_id] = 0.0
		_set_boss_attack_warning(boss, attack_kind, false)
		enemy_attack_cooldowns[boss_id] = 1.15 if phase == 1 else (0.92 if phase == 2 else 0.78)
		var body_after := boss.get_node_or_null("BossBody") as MeshInstance3D
		if body_after != null:
			var material_after := body_after.material_override as StandardMaterial3D
			if material_after != null:
				material_after.emission_enabled = false
		_update_hud()
		if player_health <= 0:
			mission_label.text = _text("mission_failed")
		return
	if cooldown <= 0.0 and distance <= (3.8 if phase == 1 else (7.5 if phase == 2 else 9.0)):
		var attack_count := int(boss.get_meta("attack_count", 0))
		var next_kind := _select_boss_attack_kind(phase, attack_count, distance)
		boss.set_meta("attack_count", attack_count + 1)
		boss.set_meta("next_attack_kind", next_kind)
		enemy_attack_windups[boss_id] = _boss_attack_windup(phase, next_kind)
		if phase >= 3 and next_kind == "quake":
			_spawn_boss_hazard_sequence()
		_set_boss_attack_warning(boss, next_kind, true)
		var telegraph := boss.get_node_or_null("BossBody") as MeshInstance3D
		if telegraph != null:
			var telegraph_material := telegraph.material_override as StandardMaterial3D
			if telegraph_material != null:
				telegraph_material.emission_enabled = true
				telegraph_material.emission = Color(0.95, 0.035, 0.012) if phase >= 3 else Color(0.55, 0.015, 0.01)


func _throw_grenade() -> void:
	if not game_started or mission_dialogue_active or player_health <= 0 or grenade_cooldown > 0.0 or not (mission_phase in ["combat", "boss", "side_boss", "accountant_boss"]):
		return
	grenade_cooldown = 5.0
	_play_combat_sfx("grenade", -8.0, 0.92)
	var grenade := Node3D.new()
	grenade.name = "TacticalGrenade"
	var shell := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 0.16
	sphere.height = 0.32
	shell.mesh = sphere
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.16, 0.22, 0.12)
	material.metallic = 0.72
	material.roughness = 0.34
	shell.material_override = material
	grenade.add_child(shell)
	add_child(grenade)
	grenade.global_position = camera.global_position + (-camera.global_transform.basis.z * 0.8)
	var launch := (-camera.global_transform.basis.z + Vector3.UP * 0.32).normalized()
	active_grenades.append({"node": grenade, "velocity": launch * 12.0, "fuse": 1.65})
	_rumble_gamepads(0.08, 0.16, 0.06)


func _update_grenades(delta: float) -> void:
	for index in range(active_grenades.size() - 1, -1, -1):
		var data: Dictionary = active_grenades[index]
		var grenade := data.get("node") as Node3D
		if not is_instance_valid(grenade):
			active_grenades.remove_at(index)
			continue
		var velocity: Vector3 = data.get("velocity", Vector3.ZERO)
		velocity.y -= 9.8 * delta
		var next_position := grenade.global_position + velocity * delta
		var query := PhysicsRayQueryParameters3D.create(grenade.global_position, next_position)
		query.exclude = [grenade.get_rid()]
		var collision := get_world_3d().direct_space_state.intersect_ray(query)
		if not collision.is_empty():
			next_position = collision.position + collision.normal * 0.08
			velocity = velocity.bounce(collision.normal) * 0.48
		grenade.global_position = next_position
		grenade.rotate_x(8.0 * delta)
		grenade.rotate_z(5.0 * delta)
		data["velocity"] = velocity
		data["fuse"] = float(data.get("fuse", 0.0)) - delta
		active_grenades[index] = data
		if float(data["fuse"]) <= 0.0:
			_detonate_grenade(grenade.global_position)
			grenade.queue_free()
			active_grenades.remove_at(index)


func _detonate_grenade(center: Vector3) -> void:
	var flash := MeshInstance3D.new()
	var blast_mesh := SphereMesh.new()
	blast_mesh.radius = 0.35
	blast_mesh.height = 0.7
	flash.mesh = blast_mesh
	var blast_material := StandardMaterial3D.new()
	blast_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	blast_material.albedo_color = Color(1.0, 0.42, 0.08, 0.82)
	blast_material.emission_enabled = true
	blast_material.emission = Color(1.0, 0.16, 0.025)
	blast_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	flash.material_override = blast_material
	add_child(flash)
	flash.global_position = center
	_play_combat_sfx("grenade", 1.0, 0.72)
	_trigger_combat_camera_impact(0.095, 0.28)
	_rumble_gamepads(0.34, 0.82, 0.22)
	var tween := create_tween()
	tween.tween_property(flash, "scale", Vector3.ONE * 9.0, 0.34)
	tween.parallel().tween_property(blast_material, "albedo_color:a", 0.0, 0.34)
	tween.tween_callback(flash.queue_free)
	for prop in get_tree().get_nodes_in_group("destructible_props"):
		if prop is RigidBody3D and prop.global_position.distance_to(center) <= 5.2:
			_damage_destructible(prop as RigidBody3D, 3, center, (prop.global_position - center).normalized())
	for enemy in enemies:
		if not is_instance_valid(enemy) or enemy.global_position.distance_to(center) > 5.2:
			continue
		var enemy_id := enemy.get_instance_id()
		var damage := 4 if not bool(enemy_is_boss.get(enemy_id, false)) else 6
		_apply_enemy_damage(enemy, damage)
		var away := enemy.global_position - center
		away.y = 0.0
		if away.length_squared() < 0.01:
			away = Vector3.FORWARD
		away = away.normalized()
		enemy.velocity = Vector3(away.x * 7.0, 2.2, away.z * 7.0)
		enemy_hit_stun[enemy_id] = 0.65
		if int(enemy_health[enemy_id]) <= 0:
			enemies.erase(enemy)
			enemy_health.erase(enemy_id)
			enemy_armor.erase(enemy_id)
			enemy_attack_cooldowns.erase(enemy_id)
			enemy_hit_stun.erase(enemy_id)
			enemy_is_boss.erase(enemy_id)
			enemy_roles.erase(enemy_id)
			enemy_boss_phases.erase(enemy_id)
			enemy_attack_windups.erase(enemy_id)
			enemy.queue_free()
	_spawn_shockwave(center)
	_rumble_gamepads(0.35, 0.9, 0.22)
	_update_hud()


func _spawn_shockwave(center: Vector3) -> void:
	var ring := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 0.12
	torus.outer_radius = 0.24
	ring.mesh = torus
	var ring_material := StandardMaterial3D.new()
	ring_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	ring_material.albedo_color = Color(1.0, 0.62, 0.22, 0.75)
	ring_material.emission_enabled = true
	ring_material.emission = Color(1.0, 0.24, 0.04)
	ring_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	ring.material_override = ring_material
	add_child(ring)
	ring.global_position = center + Vector3.UP * 0.08
	ring.scale = Vector3.ONE * 0.5
	var tween := create_tween()
	tween.tween_property(ring, "scale", Vector3.ONE * 22.0, 0.42)
	tween.parallel().tween_property(ring_material, "albedo_color:a", 0.0, 0.42)
	tween.tween_callback(ring.queue_free)


func _spawn_impact_effect(position: Vector3, normal: Vector3) -> void:
	var spark := MeshInstance3D.new()
	var spark_mesh := SphereMesh.new()
	spark_mesh.radius = 0.07
	spark_mesh.height = 0.14
	spark.mesh = spark_mesh
	var spark_material := StandardMaterial3D.new()
	spark_material.albedo_color = Color(1.0, 0.62, 0.22)
	spark_material.emission_enabled = true
	spark_material.emission = Color(1.0, 0.28, 0.05)
	spark.material_override = spark_material
	add_child(spark)
	spark.global_position = position + normal * 0.04
	spark.scale = Vector3.ONE * 1.8
	var tween := create_tween()
	tween.tween_property(spark, "scale", Vector3.ZERO, 0.16)
	tween.tween_callback(spark.queue_free)


func _flash_enemy_hit(target: CharacterBody3D, armored: bool = false) -> void:
	if not is_instance_valid(target):
		return
	var body := target.get_node_or_null("BossBody") as MeshInstance3D
	if body == null:
		body = target.get_node_or_null("MeshInstance3D") as MeshInstance3D
	if body == null:
		return
	var original_material := body.material_override
	if not (original_material is StandardMaterial3D):
		return
	var flash_material := (original_material as StandardMaterial3D).duplicate() as StandardMaterial3D
	flash_material.emission_enabled = true
	flash_material.emission = Color(0.18, 0.62, 1.0) if armored else Color(1.0, 0.20, 0.06)
	flash_material.emission_energy_multiplier = 1.8 if armored else 1.25
	body.material_override = flash_material
	var tween := create_tween()
	tween.tween_property(flash_material, "emission_energy_multiplier", 0.0, 0.12)
	tween.tween_callback(func():
		if is_instance_valid(body):
			body.material_override = original_material
	)


func _spawn_boss_cover() -> void:
	for side in [-1.0, 1.0]:
		var cover := StaticBody3D.new()
		cover.name = "BossStreetBarricade"
		cover.add_to_group("boss_cover")
		cover.position = Vector3(side * 3.25, 0.0, -53.5)
		var block := MeshInstance3D.new()
		var mesh := BoxMesh.new()
		mesh.size = Vector3(1.1, 1.7, 1.0)
		block.mesh = mesh
		block.position.y = 0.85
		var material := StandardMaterial3D.new()
		material.albedo_color = Color(0.19, 0.22, 0.24)
		material.roughness = 0.92
		block.material_override = material
		cover.add_child(block)
		var collision := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = Vector3(1.1, 1.7, 1.0)
		collision.shape = shape
		collision.position.y = 0.85
		cover.add_child(collision)
		add_child(cover)

func _parry() -> void:
	if not game_started or mission_dialogue_active or player_health <= 0 or parry_cooldown > 0.0 or dodge_timer > 0.0 or slide_timer > 0.0:
		return
	parry_timer = 0.42
	_play_combat_sfx("parry", -4.0, 1.0)
	_trigger_combat_camera_impact(0.028, 0.10)
	parry_cooldown = 0.82
	_rumble_gamepads(0.08, 0.18, 0.06)

func _resolve_parry(enemy: CharacterBody3D, enemy_id: int, is_boss: bool) -> void:
	parry_timer = 0.0
	var counter_damage := 3 if is_boss else 2
	_apply_enemy_damage(enemy, counter_damage)
	enemy_hit_stun[enemy_id] = 0.95 if is_boss else 0.75
	enemy_attack_cooldowns[enemy_id] = 1.25
	enemy_attack_windups[enemy_id] = 0.0
	var recoil := (enemy.global_position - player.global_position).normalized()
	enemy.velocity.x = recoil.x * 4.2
	enemy.velocity.z = recoil.z * 4.2
	hit_feedback_label.text = "PERFECT PARRY  +%d" % counter_damage
	hit_feedback_timer = 0.8
	_rumble_gamepads(0.35, 0.72, 0.18)
	if int(enemy_health[enemy_id]) <= 0:
		enemies.erase(enemy)
		enemy_health.erase(enemy_id)
		enemy_armor.erase(enemy_id)
		enemy_attack_cooldowns.erase(enemy_id)
		enemy_hit_stun.erase(enemy_id)
		enemy_is_boss.erase(enemy_id)
		enemy_roles.erase(enemy_id)
		enemy_boss_phases.erase(enemy_id)
		enemy_attack_windups.erase(enemy_id)
		enemy.queue_free()
	_update_hud()

func _dodge() -> void:
	if not game_started or mission_dialogue_active or player_health <= 0 or dodge_timer > 0.0 or slide_timer > 0.0:
		return
	var move_x := joystick_vector.x if joystick_mode else Input.get_action_strength("move_right") - Input.get_action_strength("move_left")
	var move_z := joystick_vector.y if joystick_mode else Input.get_action_strength("move_back") - Input.get_action_strength("move_forward")
	var input_direction := (player.global_transform.basis * Vector3(move_x, 0, move_z)).normalized()
	_set_cover_stance(false)
	dodge_direction = input_direction if input_direction.length_squared() > 0.01 else -player.global_transform.basis.z
	dodge_timer = 0.62 if player == hero_togeet else 0.55
	hero_action_lock = dodge_timer
	_set_hero_animation("dodge", true)
