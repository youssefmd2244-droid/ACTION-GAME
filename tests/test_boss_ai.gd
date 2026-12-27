extends SceneTree

const MAIN_SCRIPT = preload("res://scripts/main.gd")

func _initialize() -> void:
	var controller = MAIN_SCRIPT.new()
	var failures := 0
	var cases := [
		{"phase": 1, "count": 1, "distance": 6.0, "expected": "slam"},
		{"phase": 2, "count": 0, "distance": 6.0, "expected": "slam"},
		{"phase": 2, "count": 1, "distance": 3.5, "expected": "slam"},
		{"phase": 2, "count": 1, "distance": 6.0, "expected": "shockwave"},
		{"phase": 2, "count": 3, "distance": 7.4, "expected": "shockwave"}
	]
	for test_case in cases:
		var actual: String = controller.call(
			"_select_boss_attack_kind",
			test_case.phase,
			test_case.count,
			test_case.distance
		)
		if actual != test_case.expected:
			push_error("Boss pattern mismatch: phase %d count %d distance %.1f expected %s got %s" % [
				test_case.phase, test_case.count, test_case.distance, test_case.expected, actual
			])
			failures += 1

	var phase_cases := [
		{"health": 28, "expected": 1},
		{"health": 15, "expected": 1},
		{"health": 14, "expected": 2},
		{"health": 8, "expected": 2},
		{"health": 7, "expected": 3},
		{"health": 1, "expected": 3},
		{"health": 0, "expected": 3}
	]
	for phase_case in phase_cases:
		var actual_phase: int = controller.call("_boss_phase_for_health", phase_case.health)
		if actual_phase != phase_case.expected:
			push_error("Boss phase threshold mismatch: HP %d expected phase %d got %d" % [phase_case.health, phase_case.expected, actual_phase])
			failures += 1
	var rage_cases := [
		{"count": 0, "distance": 6.0, "expected": "shockwave"},
		{"count": 1, "distance": 6.0, "expected": "quake"},
		{"count": 2, "distance": 6.0, "expected": "slam"},
		{"count": 3, "distance": 6.0, "expected": "shockwave"},
		{"count": 4, "distance": 3.0, "expected": "quake"}
	]
	for rage_case in rage_cases:
		var rage_attack: String = controller.call("_select_boss_attack_kind", 3, rage_case.count, rage_case.distance)
		if rage_attack != rage_case.expected:
			push_error("Rage attack mismatch: count %d expected %s got %s" % [rage_case.count, rage_case.expected, rage_attack])
			failures += 1
	var expected_reaches := {"slam": 3.25, "shockwave": 7.0, "quake": 8.5}
	for attack_name in expected_reaches:
		var actual_reach: float = controller.call("_boss_attack_reach", attack_name)
		if not is_equal_approx(actual_reach, float(expected_reaches[attack_name])):
			push_error("Boss attack reach mismatch for %s" % attack_name)
			failures += 1
	var rage_quake_windup: float = controller.call("_boss_attack_windup", 3, "quake")
	var rage_slam_windup: float = controller.call("_boss_attack_windup", 3, "slam")
	if rage_quake_windup <= rage_slam_windup:
		push_error("Quake must have a longer readable telegraph than the rage slam.")
		failures += 1
	var rage_quake_damage: int = controller.call("_boss_attack_damage", 3, "quake")
	var rage_slam_damage: int = controller.call("_boss_attack_damage", 3, "slam")
	if rage_quake_damage <= rage_slam_damage:
		push_error("Final phase quake should be more dangerous than the final phase slam.")
		failures += 1

	var hazard_cases := [
		{"distance": 0.0, "radius": 1.75, "expected": true},
		{"distance": 1.74, "radius": 1.75, "expected": true},
		{"distance": 1.76, "radius": 1.75, "expected": false},
		{"distance": 3.0, "radius": 1.75, "expected": false}
	]
	for hazard_case in hazard_cases:
		var hazard_hit: bool = controller.call("_boss_hazard_contains_player", hazard_case.distance, hazard_case.radius)
		if hazard_hit != hazard_case.expected:
			push_error("Boss hazard radius mismatch at distance %.2f" % hazard_case.distance)
			failures += 1
	var hazard_damage_cases := [
		{"difficulty": "story", "expected": 5},
		{"difficulty": "normal", "expected": 8},
		{"difficulty": "hard", "expected": 12},
		{"difficulty": "extreme", "expected": 16}
	]
	for hazard_case in hazard_damage_cases:
		var hazard_damage: int = controller.call("_boss_hazard_damage_for_difficulty", hazard_case.difficulty)
		if hazard_damage != hazard_case.expected:
			push_error("Boss hazard damage mismatch for difficulty %s" % hazard_case.difficulty)
			failures += 1

	var ending_locales := ["ar_EG", "ar_SA", "en", "en_GB", "fr", "es", "de", "it", "tr", "pt_BR", "ru", "zh_CN", "ko", "ja", "hi"]
	for locale in ending_locales:
		var ending_lines: Array = controller.call("_ending_dialogue_for_locale", locale)
		if ending_lines.size() != 3 or str(ending_lines[0]).strip_edges().is_empty() or str(ending_lines[1]).strip_edges().is_empty() or str(ending_lines[2]).strip_edges().is_empty():
			push_error("Mission ending dialogue must contain three non-empty lines for locale: " + locale)
			failures += 1
	var egyptian_ending: Array = controller.call("_ending_dialogue_for_locale", "ar_EG")
	var saudi_ending: Array = controller.call("_ending_dialogue_for_locale", "ar_SA")
	if not str(egyptian_ending[1]).contains("الليلة دي") or not str(saudi_ending[1]).contains("الليلة هذي"):
		push_error("Egyptian and Saudi Arabic ending dialogue must preserve regional phrasing.")
		failures += 1
	controller.free()
	if failures == 0:
		print("PASS: boss phase attack patterns select slam and shockwave correctly.")
	else:
		push_error("FAIL: %d boss AI pattern checks failed." % failures)
	quit(0 if failures == 0 else 1)
