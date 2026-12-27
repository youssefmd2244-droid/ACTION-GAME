extends SceneTree

func _initialize() -> void:
	call_deferred("_run_smoke_test")

func _run_smoke_test() -> void:
	var packed := load("res://scenes/visual_vertical_slice.tscn") as PackedScene
	if packed == null:
		push_error("SMOKE_FAIL: visual slice PackedScene did not load")
		quit(1)
		return
	var scene := packed.instantiate()
	root.add_child(scene)
	await process_frame
	var player := scene.get_node_or_null("VerticalSlicePlayer") as CharacterBody3D
	if player == null:
		push_error("SMOKE_FAIL: player node was not created")
		quit(1)
		return
	if scene.get_node_or_null("VisualSliceHUD/TouchControls") == null:
		push_error("SMOKE_FAIL: touch control layer was not created")
		quit(1)
		return
	if not InputMap.has_action("move_forward") or not InputMap.has_action("sprint"):
		push_error("SMOKE_FAIL: touch input actions were not registered")
		quit(1)
		return
	if ResourceLoader.exists("res://assets/generated/cairo_runner.glb"):
		var character_pack := load("res://assets/generated/cairo_runner.glb") as PackedScene
		if character_pack == null:
			push_error("SMOKE_FAIL: generated rigged character GLB did not import")
			quit(1)
			return
		var character := character_pack.instantiate()
		var animation_player := character.find_child("AnimationPlayer", true, false) as AnimationPlayer
		if animation_player == null:
			push_error("SMOKE_FAIL: generated character has no AnimationPlayer")
			quit(1)
			return
		if not animation_player.has_animation("Idle") or not animation_player.has_animation("Walk"):
			push_error("SMOKE_FAIL: generated character is missing Idle/Walk animation clips")
			quit(1)
			return
		character.free()
	if not ResourceLoader.exists("res://assets/generated/cairo_facade.glb"):
		push_error("SMOKE_FAIL: generated PBR facade GLB is missing")
		quit(1)
		return
	Input.action_press("move_forward")
	await physics_frame
	Input.action_release("move_forward")
	if player.velocity.z > -0.1:
		push_error("SMOKE_FAIL: simulated touch movement did not drive the player")
		quit(1)
		return
	print("GODOT_SMOKE_PASS: scene, player, HUD, touch actions, movement and generated assets verified")
	quit(0)
