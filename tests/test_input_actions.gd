extends SceneTree

const MAIN_SCRIPT = preload("res://scripts/main.gd")

func _initialize() -> void:
	var controller = MAIN_SCRIPT.new()
	controller.call("_setup_input_actions")
	var failures := 0
	var required_actions := [
		"move_forward", "move_back", "move_left", "move_right",
		"look_left", "look_right", "look_up", "look_down",
		"sprint", "jump", "fire", "reload", "melee_light",
		"melee_heavy", "dodge", "parry", "slide", "cover", "switch_hero", "pause",
		"lock_on", "target_next", "target_previous"
	]
	for action_name in required_actions:
		if not InputMap.has_action(action_name) or InputMap.action_get_events(action_name).is_empty():
			push_error("Missing input action or mapping: " + action_name)
			failures += 1

	for action_name in required_actions:
		if InputMap.has_action(action_name) and not is_equal_approx(InputMap.action_get_deadzone(action_name), 0.22):
			push_error("Unexpected deadzone for action: " + action_name)
			failures += 1

	var keyboard_actions := [
		"move_forward", "move_back", "move_left", "move_right",
		"sprint", "jump", "reload", "melee_light", "melee_heavy",
		"dodge", "parry", "slide", "cover", "switch_hero", "pause",
		"lock_on", "target_next", "target_previous"
	]
	for action_name in keyboard_actions:
		if not _has_event_type(action_name, "InputEventKey"):
			push_error("Keyboard mapping missing: " + action_name)
			failures += 1
	if not _has_event_type("fire", "InputEventMouseButton"):
		push_error("Mouse fire mapping missing")
		failures += 1

	var gamepad_actions := [
		"move_forward", "move_back", "move_left", "move_right",
		"look_left", "look_right", "look_up", "look_down",
		"sprint", "jump", "fire", "reload", "melee_light",
		"melee_heavy", "dodge", "parry", "slide", "cover", "switch_hero", "pause",
		"lock_on", "target_next", "target_previous"
	]
	for action_name in gamepad_actions:
		if not (_has_event_type(action_name, "InputEventJoypadButton") or _has_event_type(action_name, "InputEventJoypadMotion")):
			push_error("Gamepad mapping missing: " + action_name)
			failures += 1

	controller.free()
	if failures == 0:
		print("PASS: all keyboard/mouse and gamepad input mappings exist.")
	else:
		push_error("FAIL: %d input mapping checks failed." % failures)
	quit(0 if failures == 0 else 1)


func _has_event_type(action_name: String, expected_type: String) -> bool:
	for event in InputMap.action_get_events(action_name):
		if expected_type == "InputEventKey" and event is InputEventKey:
			return true
		if expected_type == "InputEventMouseButton" and event is InputEventMouseButton:
			return true
		if expected_type == "InputEventJoypadButton" and event is InputEventJoypadButton:
			return true
		if expected_type == "InputEventJoypadMotion" and event is InputEventJoypadMotion:
			return true
	return false
