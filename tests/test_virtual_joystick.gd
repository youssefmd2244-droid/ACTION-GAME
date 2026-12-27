extends SceneTree

const JOYSTICK_SCRIPT = preload("res://scripts/virtual_joystick.gd")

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
	var joystick := JOYSTICK_SCRIPT.new() as Control
	root.add_child(joystick)
	joystick.size = Vector2(160, 160)

	joystick.call("_update_from_position", Vector2(10000.0, 80.0))
	var pushed_value: Vector2 = joystick.get("value")
	_check(is_equal_approx(pushed_value.x, 1.0), "joystick clamps horizontal input to +1")
	_check(is_equal_approx(pushed_value.y, 0.0), "horizontal input does not add vertical movement")

	joystick.call("_set_value", Vector2(0.04, 0.02))
	var deadzone_value: Vector2 = joystick.get("value")
	_check(deadzone_value == Vector2.ZERO, "joystick deadzone removes accidental drift")

	joystick.set("finger_index", 3)
	joystick.call("_update_from_position", Vector2(140.0, 80.0))
	joystick.call("reset_input")
	_check(int(joystick.get("finger_index")) == -1, "reset releases the active touch pointer")
	_check(joystick.get("value") == Vector2.ZERO, "reset clears movement input")

	joystick.size = Vector2(12.0, 12.0)
	joystick.call("_update_from_position", Vector2(12.0, 6.0))
	var tiny_control_value: Vector2 = joystick.get("value")
	_check(tiny_control_value.length() <= 1.0, "small controls never produce values outside the normalized range")

	joystick.queue_free()
	if failures == 0:
		print("ALL VIRTUAL JOYSTICK TESTS PASSED")
		quit(0)
	else:
		push_error("VIRTUAL JOYSTICK TEST FAILURES: " + str(failures))
		quit(1)
