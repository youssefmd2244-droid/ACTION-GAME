extends SceneTree

const MAIN_SCENE = preload("res://main.tscn")

var failures := 0

func _check(condition: bool, message: String) -> void:
	if condition:
		print("PASS: ", message)
	else:
		failures += 1
		push_error("FAIL: " + message)

func _initialize() -> void:
	call_deferred("_run_tests")

func _run_tests() -> void:
	var game := MAIN_SCENE.instantiate()
	root.add_child(game)
	await process_frame

	var scale_method := Callable(game, "_mobile_ui_scale_for_size")
	var desktop_scale: float = scale_method.call(Vector2(1280.0, 720.0))
	var medium_scale: float = scale_method.call(Vector2(960.0, 540.0))
	var small_scale: float = scale_method.call(Vector2(640.0, 360.0))
	_check(is_equal_approx(desktop_scale, 1.0), "reference landscape resolution keeps full-size controls")
	_check(is_equal_approx(medium_scale, 0.75), "medium landscape resolution scales controls proportionally")
	_check(is_equal_approx(small_scale, 0.72), "small landscape resolution respects the minimum touch target scale")

	var pause_button := game.get_node_or_null("CanvasLayer/MobilePauseButton") as Button
	_check(pause_button != null, "mobile pause button exists")
	if pause_button != null:
		_check(pause_button.has_meta("mobile_control"), "pause button participates in responsive layout")
		_check(pause_button.pressed.is_connected(Callable(game, "_toggle_pause")), "pause button is connected to pause action")

	var fire := game.get_node_or_null("CanvasLayer/FireButton") as Button
	if fire == null:
		for child in game.get_children():
			if child is CanvasLayer:
				fire = child.get_node_or_null("FireButton") as Button
		_check(false, "fire button exists for responsive layout")
	else:
		_check(fire.has_meta("mobile_control"), "fire button participates in responsive layout")
		var original_size := fire.custom_minimum_size
		game.call("_layout_mobile_controls")
		_check(fire.custom_minimum_size == original_size, "responsive layout does not shrink button twice")
		_check(fire.scale.x >= 0.72 and fire.scale.x <= 1.0, "fire button scale stays within safe bounds")

	var aim := game.get_node_or_null("CanvasLayer/AimButton") as Button
	_check(aim != null, "mobile aim button exists")
	if aim != null:
		_check(aim.has_meta("mobile_control"), "aim button participates in responsive layout")
		var camera := game.get("camera") as Camera3D
		game.call("_toggle_aim_mode")
		_check(is_equal_approx(camera.fov, 48.0), "aim mode narrows camera field of view")
		game.call("_toggle_aim_mode")
		_check(is_equal_approx(camera.fov, 75.0), "aim mode restores normal camera field of view")

	var joystick := game.get_node_or_null("CanvasLayer/VirtualJoystick") as Control
	_check(joystick != null, "virtual joystick exists for touch movement")
	if fire != null:
		_check(fire.button_down.is_connected(Callable(game, "_on_fire_button_down")), "fire button starts hold-to-fire")
		_check(fire.button_up.is_connected(Callable(game, "_on_fire_button_up")), "fire button stops hold-to-fire")

	game.queue_free()
	await process_frame
	if failures == 0:
		print("ALL RESPONSIVE MOBILE UI TESTS PASSED")
		quit(0)
	else:
		push_error("RESPONSIVE MOBILE UI TEST FAILURES: " + str(failures))
		quit(1)
