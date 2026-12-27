extends SceneTree

const HERO_MODELS = preload("res://scripts/hero_models.gd")

func _initialize() -> void:
	var failures := 0
	var cases := [
		{"name": "Youssef", "model": HERO_MODELS.build_youssef(), "clips": ["youssef_melee_1", "youssef_melee_2", "youssef_melee_3", "youssef_heavy", "finisher_youssef"]},
		{"name": "Togeet", "model": HERO_MODELS.build_togeet(), "clips": ["togeet_melee_1", "togeet_melee_2", "togeet_melee_3", "togeet_heavy", "finisher_togeet"]}
	]
	for item in cases:
		var model: Node3D = item["model"]
		var animation_player := model.get_node_or_null("AnimationPlayer") as AnimationPlayer
		if animation_player == null:
			push_error(item["name"] + ": AnimationPlayer is missing")
			failures += 1
		else:
			for clip_name in item["clips"]:
				if not animation_player.has_animation(clip_name):
					push_error(item["name"] + ": missing animation " + clip_name)
					failures += 1
		model.free()
	if failures == 0:
		print("PASS: both heroes have unique three-hit combos and finishers.")
	else:
		push_error("FAIL: %d hero combat animation checks failed." % failures)
	quit(0 if failures == 0 else 1)
