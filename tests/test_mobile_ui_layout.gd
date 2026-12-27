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
	root.size = Vector2i(1280, 720)
	await process_frame
	_check(int(ProjectSettings.get_setting("display/window/handheld/orientation", 0)) == 1, "Android handheld orientation is locked to landscape")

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

	var joystick := game.find_child("VirtualJoystick", true, false) as Control
	_check(joystick != null and joystick.visible, "left-thumb joystick is the default mobile movement control")
	var dpad_buttons := game.find_children("*", "Button", true, false)
	var hidden_dpad_count := 0
	for candidate in dpad_buttons:
		if candidate.has_meta("movement_button") and not candidate.visible:
			hidden_dpad_count += 1
	_check(hidden_dpad_count == 5, "legacy D-pad buttons are hidden by default, not layered over the joystick")

	var pause_button := game.find_child("MobilePauseButton", true, false) as Button
	_check(pause_button != null, "mobile pause button exists")
	if pause_button != null:
		_check(pause_button.has_meta("mobile_control"), "pause button participates in responsive layout")
		_check(pause_button.pressed.is_connected(Callable(game, "_toggle_pause")), "pause button is connected to pause action")

	var fire := game.find_child("FireButton", true, false) as Button
	_check(fire != null, "fire button exists for responsive layout")
	if fire != null:
		_check(fire.has_meta("mobile_control"), "fire button participates in responsive layout")
		var original_size := fire.custom_minimum_size
		game.call("_layout_mobile_controls")
		_check(fire.custom_minimum_size == original_size, "responsive layout does not shrink button twice")
		_check(fire.scale.x >= 0.72 and fire.scale.x <= 1.0, "fire button scale stays within safe bounds")

	var right_control_names := ["FireButton", "ReloadButton", "JumpButton", "PunchButton", "HeavyPunchButton", "SlideButton", "ParryButton", "CoverButton", "BulletTimeButton"]
	var right_rects: Array[Rect2] = []
	for control_name in right_control_names:
		var control := game.find_child(control_name, true, false) as Control
		_check(control != null, control_name + " exists in landscape action cluster")
		if control != null:
			var rect := control.get_global_rect()
			print("LAYOUT DEBUG viewport=", game.get_viewport().get_visible_rect(), " control=", control_name, " rect=", rect, " anchors=", [control.anchor_left, control.anchor_top, control.anchor_right, control.anchor_bottom], " offsets=", [control.offset_left, control.offset_top, control.offset_right, control.offset_bottom])
			_check(Rect2(Vector2.ZERO, Vector2(1280, 720)).encloses(rect), control_name + " stays inside landscape safe bounds")
			for other_rect in right_rects:
				_check(not rect.intersects(other_rect), control_name + " does not overlap another action button")
			right_rects.append(rect)

	game.queue_free()
	await process_frame
	if failures == 0:
		print("ALL RESPONSIVE MOBILE UI TESTS PASSED")
		quit(0)
	else:
		push_error("RESPONSIVE MOBILE UI TEST FAILURES: " + str(failures))
		quit(1)
