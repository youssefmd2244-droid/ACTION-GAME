extends SceneTree

const MAIN_SCRIPT = preload("res://scripts/main.gd")

func _initialize() -> void:
	var controller = MAIN_SCRIPT.new()
	var failures := 0
	var cases := [
		{"role": "runner", "distance": 8.0, "expected": "advance"},
		{"role": "runner", "distance": 1.2, "expected": "attack"},
		{"role": "enforcer", "distance": 2.0, "expected": "attack"},
		{"role": "enforcer", "distance": 6.0, "expected": "advance"},
		{"role": "flanker", "distance": 5.0, "expected": "flank"},
		{"role": "flanker", "distance": 2.0, "expected": "attack"},
		{"role": "sniper", "distance": 5.0, "expected": "retreat"},
		{"role": "sniper", "distance": 9.0, "expected": "aim"},
		{"role": "sniper", "distance": 14.0, "expected": "advance"}
	]
	for test_case in cases:
		var actual: String = controller.call(
			"_select_enemy_tactical_state",
			test_case.role,
			test_case.distance
		)
		if actual != test_case.expected:
			push_error("Enemy role mismatch: %s at %.1fm expected %s got %s" % [
				test_case.role, test_case.distance, test_case.expected, actual
			])
			failures += 1
	var damage_cases := [
		{"difficulty": "story", "expected": 4},
		{"difficulty": "normal", "expected": 9},
		{"difficulty": "hard", "expected": 14},
		{"difficulty": "extreme", "expected": 20}
	]
	for damage_case in damage_cases:
		var actual_damage: int = controller.call("_sniper_damage_for_difficulty", damage_case.difficulty)
		if actual_damage != damage_case.expected:
			push_error("Sniper damage mismatch for %s: expected %d got %d" % [
				damage_case.difficulty, damage_case.expected, actual_damage
			])
			failures += 1
	var search_cases := [
		{"timer": 1.2, "visible": true, "delta": 0.1, "expected": 3.0},
		{"timer": 1.2, "visible": false, "delta": 0.2, "expected": 1.0},
		{"timer": 0.1, "visible": false, "delta": 0.3, "expected": 0.0}
	]
	for search_case in search_cases:
		var search_timer: float = controller.call(
			"_enemy_search_timer_after_visibility",
			search_case.timer,
			search_case.visible,
			search_case.delta
		)
		if not is_equal_approx(search_timer, search_case.expected):
			push_error("Enemy search timer mismatch: expected %.2f got %.2f" % [
				search_case.expected, search_timer
			])
			failures += 1
	var attack_cases := [
		{"visible": true, "cooldown": 0.0, "squad": 0.0, "expected": true},
		{"visible": false, "cooldown": 0.0, "squad": 0.0, "expected": false},
		{"visible": true, "cooldown": 0.2, "squad": 0.0, "expected": false},
		{"visible": true, "cooldown": 0.0, "squad": 0.2, "expected": false}
	]
	for attack_case in attack_cases:
		var can_attack: bool = controller.call(
			"_enemy_can_attack",
			attack_case.visible,
			attack_case.cooldown,
			attack_case.squad
		)
		if can_attack != attack_case.expected:
			push_error("Enemy attack eligibility mismatch.")
			failures += 1
	var cover_speed: float = controller.call("_cover_speed_multiplier")
	if not is_equal_approx(cover_speed, 0.48):
		push_error("Cover movement multiplier should be 0.48.")
		failures += 1
	var cover_attack_cases := [
		{"visible": true, "cooldown": 0.0, "squad": 0.0, "expected": true},
		{"visible": false, "cooldown": 0.0, "squad": 0.0, "expected": false}
	]
	for cover_case in cover_attack_cases:
		var can_attack: bool = controller.call(
			"_enemy_can_attack",
			cover_case.visible,
			cover_case.cooldown,
			cover_case.squad
		)
		if can_attack != cover_case.expected:
			push_error("Cover attack visibility guard failed.")
			failures += 1
	controller.free()
	if failures == 0:
		print("PASS: runner, enforcer, flanker and sniper tactical states.")
	else:
		push_error("FAIL: %d enemy tactical checks failed." % failures)
	quit(0 if failures == 0 else 1)
