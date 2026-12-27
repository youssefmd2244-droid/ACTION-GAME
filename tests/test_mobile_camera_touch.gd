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
	# SceneTree headless runs can start with a zero-width root viewport.
	# Give touch-coordinate ownership tests a deterministic mobile-sized surface.
	root.size = Vector2i(1280, 720)
	await process_frame
	_check(root.get_visible_rect().size.x > 0.0, "headless test viewport has a valid width")

	var game := MAIN_SCENE.instantiate()
	root.add_child(game)
	await process_frame

	var player := game.get("player") as CharacterBody3D
	_check(is_instance_valid(player), "camera touch test has an active player")
	if not is_instance_valid(player):
		game.queue_free()
		quit(1)
		return

	var initial_yaw := player.rotation.y
	var left_touch := InputEventScreenTouch.new()
	left_touch.index = 4
	left_touch.position = Vector2(100.0, 300.0)
	left_touch.pressed = true
	game.call("_unhandled_input", left_touch)
	var left_drag := InputEventScreenDrag.new()
	left_drag.index = 4
	left_drag.position = Vector2(180.0, 300.0)
	left_drag.relative = Vector2(80.0, 0.0)
	game.call("_unhandled_input", left_drag)
	_check(int(game.get("camera_touch_index")) == -1, "left-side movement touch is not claimed by camera")
	_check(is_equal_approx(player.rotation.y, initial_yaw), "left-side drag does not rotate camera")

	var camera_touch := InputEventScreenTouch.new()
	camera_touch.index = 7
	camera_touch.position = Vector2(900.0, 300.0)
	camera_touch.pressed = true
	game.call("_unhandled_input", camera_touch)
	_check(int(game.get("camera_touch_index")) == 7, "right-side touch claims camera pointer")

	var other_finger_drag := InputEventScreenDrag.new()
	other_finger_drag.index = 8
	other_finger_drag.position = Vector2(980.0, 300.0)
	other_finger_drag.relative = Vector2(80.0, 0.0)
	game.call("_unhandled_input", other_finger_drag)
	_check(is_equal_approx(player.rotation.y, initial_yaw), "unowned second finger cannot rotate camera")

	var owned_drag := InputEventScreenDrag.new()
	owned_drag.index = 7
	owned_drag.position = Vector2(950.0, 300.0)
	owned_drag.relative = Vector2(50.0, 0.0)
	game.call("_unhandled_input", owned_drag)
	_check(not is_equal_approx(player.rotation.y, initial_yaw), "camera rotates from its owning finger")

	var release := InputEventScreenTouch.new()
	release.index = 7
	release.position = Vector2(950.0, 300.0)
	release.pressed = false
	game.call("_unhandled_input", release)
	var released_yaw := player.rotation.y
	var stale_drag := InputEventScreenDrag.new()
	stale_drag.index = 7
	stale_drag.position = Vector2(1000.0, 300.0)
	stale_drag.relative = Vector2(50.0, 0.0)
	game.call("_unhandled_input", stale_drag)
	_check(int(game.get("camera_touch_index")) == -1, "camera pointer releases on touch end")
	_check(is_equal_approx(player.rotation.y, released_yaw), "released camera finger cannot keep rotating view")

	game.queue_free()
	await process_frame
	if failures == 0:
		print("ALL MOBILE CAMERA TOUCH TESTS PASSED")
		quit(0)
	else:
		push_error("MOBILE CAMERA TOUCH TEST FAILURES: " + str(failures))
		quit(1)
