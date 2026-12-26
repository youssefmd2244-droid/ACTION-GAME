extends Node3D

const MOVE_SPEED := 5.0
const LOOK_SENSITIVITY := 0.004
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
var camera_pivot: Node3D
var camera: Camera3D
var ammo := MAGAZINE_SIZE
var reserve_ammo := 90
var player_health := 100
var enemy_health: Dictionary = {}
var enemy_attack_cooldowns: Dictionary = {}
var hit_feedback_timer := 0.0
var hit_feedback_label: Label
var enemies: Array[CharacterBody3D] = []
var hud_label: Label
var controls_layer: CanvasLayer
var language_picker: OptionButton
var dialogue_label: Label
var voice_player: AudioStreamPlayer
var voice_manifest: Dictionary = {}
var mission_label: Label
var next_dialogue_button: Button
var locale_data: Dictionary = {}
var current_locale := "ar_EG"
var dialogue_index := 0

func _ready() -> void:
	_load_locales()
	_load_voice_manifest()
	_setup_input_actions()
	_build_world()
	_build_player()
	_build_enemies()
	_build_hud()
	_apply_language()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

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
		enemy_health[enemy.get_instance_id()] = ENEMY_MAX_HEALTH
		enemy_attack_cooldowns[enemy.get_instance_id()] = 0.0

func _build_hud() -> void:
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
	controls_layer.add_child(next_dialogue_button)

	_add_hold_button("W", Vector2(92, -150), "move_forward")
	_add_hold_button("S", Vector2(92, -78), "move_back")
	_add_hold_button("A", Vector2(20, -78), "move_left")
	_add_hold_button("D", Vector2(164, -78), "move_right")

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
	button.text = caption
	button.custom_minimum_size = Vector2(64, 64)
	button.anchor_top = 1.0
	button.anchor_bottom = 1.0
	button.position = Vector2(20, -20) + offset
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
	dialogue_label.text_direction = TextServer.DIRECTION_RTL if is_rtl else TextServer.DIRECTION_LTR
	next_dialogue_button.layout_direction = direction
	for node_name in ["FireButton", "BulletTimeButton", "ReloadButton"]:
		var button := controls_layer.get_node_or_null(node_name) as Button
		if button:
			if node_name == "FireButton":
				button.text = _text("fire")
			elif node_name == "ReloadButton":
				button.text = _text("reload")
			else:
				button.text = _text("bullet_time")
			_apply_locale_font(button)
			button.layout_direction = direction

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
	dialogue_index += 1
	dialogue_label.text = _current_dialogue()
	_play_current_dialogue_voice()

func _update_hud() -> void:
	if is_instance_valid(hud_label):
		hud_label.text = _text("health") + ": " + str(player_health) + "   |   " + _text("ammo") + ": " + str(ammo) + "/" + str(reserve_ammo) + "   |   " + _text("targets") + ": " + str(enemies.size())

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_rotate_camera(event.relative)
	elif event is InputEventScreenDrag and event.position.x > get_viewport().get_visible_rect().size.x * 0.4:
		_rotate_camera(event.relative)
	elif event is InputEventKey and event.pressed and event.keycode == KEY_R:
		_reload_weapon()
	elif event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _rotate_camera(relative: Vector2) -> void:
	if is_instance_valid(player):
		player.rotate_y(-relative.x * LOOK_SENSITIVITY)
		camera_pivot.rotation.x = clamp(camera_pivot.rotation.x - relative.y * LOOK_SENSITIVITY, -0.8, 0.35)

func _physics_process(delta: float) -> void:
	if not is_instance_valid(player):
		return
	var x := Input.get_action_strength("move_right") - Input.get_action_strength("move_left")
	if player_health <= 0:
		player.velocity = Vector3.ZERO
		return
	var z := Input.get_action_strength("move_back") - Input.get_action_strength("move_forward")
	var direction := (player.transform.basis * Vector3(x, 0, z)).normalized()
	player.velocity.x = direction.x * MOVE_SPEED
	player.velocity.z = direction.z * MOVE_SPEED
	if not player.is_on_floor():
		player.velocity.y -= 18.0 * delta
	else:
		player.velocity.y = 0.0
	player.move_and_slide()
	_update_enemies(delta)

func _update_enemies(delta: float) -> void:
	for enemy in enemies.duplicate():
		if not is_instance_valid(enemy):
			continue
		var enemy_id := enemy.get_instance_id()
		var to_player := player.global_position - enemy.global_position
		to_player.y = 0.0
		var distance := to_player.length()
		var cooldown := float(enemy_attack_cooldowns.get(enemy_id, 0.0))
		cooldown = maxf(0.0, cooldown - delta)
		if distance > ENEMY_ATTACK_RANGE:
			var direction := to_player.normalized()
			enemy.velocity.x = direction.x * ENEMY_MOVE_SPEED
			enemy.velocity.z = direction.z * ENEMY_MOVE_SPEED
			if direction.length_squared() > 0.01:
				enemy.look_at(Vector3(player.global_position.x, enemy.global_position.y, player.global_position.z), Vector3.UP)
		else:
			enemy.velocity.x = 0.0
			enemy.velocity.z = 0.0
			if cooldown <= 0.0:
				player_health = maxi(0, player_health - 8)
				cooldown = 1.0
				_update_hud()
				if player_health <= 0:
					mission_label.text = _text("mission_failed")
		enemy_attack_cooldowns[enemy_id] = cooldown
		enemy.move_and_slide()

func _reload_weapon() -> void:
	if player_health <= 0 or ammo >= MAGAZINE_SIZE or reserve_ammo <= 0:
		return
	var needed := MAGAZINE_SIZE - ammo
	var loaded := mini(needed, reserve_ammo)
	ammo += loaded
	reserve_ammo -= loaded
	_update_hud()

func _shoot() -> void:
	if ammo <= 0 or player_health <= 0:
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
			var target_id := target.get_instance_id()
			var remaining_health := int(enemy_health.get(target_id, ENEMY_MAX_HEALTH)) - 1
			enemy_health[target_id] = remaining_health
			hit_feedback_label.text = _text("hit") + "  %d/%d" % [ENEMY_MAX_HEALTH - remaining_health, ENEMY_MAX_HEALTH]
			hit_feedback_timer = 0.45
			if remaining_health <= 0:
				enemies.erase(target)
				enemy_health.erase(target_id)
				enemy_attack_cooldowns.erase(target_id)
				target.queue_free()
	_update_hud()

func _process(delta: float) -> void:
	if hit_feedback_timer > 0.0:
		hit_feedback_timer = maxf(0.0, hit_feedback_timer - delta)
		if hit_feedback_timer == 0.0 and is_instance_valid(hit_feedback_label):
			hit_feedback_label.text = ""

func _toggle_slow_motion() -> void:
	Engine.time_scale = 0.35 if Engine.time_scale > 0.5 else 1.0

func _exit_tree() -> void:
	Engine.time_scale = 1.0
