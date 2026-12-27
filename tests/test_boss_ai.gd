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
	controller.free()
	if failures == 0:
		print("PASS: boss phase attack patterns select slam and shockwave correctly.")
	else:
		push_error("FAIL: %d boss AI pattern checks failed." % failures)
	quit(0 if failures == 0 else 1)
