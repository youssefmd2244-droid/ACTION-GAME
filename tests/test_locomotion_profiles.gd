extends SceneTree

const HERO_MODELS = preload("res://scripts/hero_models.gd")

func _initialize() -> void:
	var failures := 0
	var models := [
		{"name": "Youssef", "model": HERO_MODELS.build_youssef(), "clips": ["youssef_walk", "youssef_run"]},
		{"name": "Togeet", "model": HERO_MODELS.build_togeet(), "clips": ["togeet_walk", "togeet_run"]}
	]
	for item in models:
		var model: Node3D = item["model"]
		var player := model.get_node_or_null("AnimationPlayer") as AnimationPlayer
		if player == null:
			push_error(item["name"] + ": AnimationPlayer missing")
			failures += 1
			model.free()
			continue
		for clip_name in item["clips"]:
			if not player.has_animation(clip_name):
				push_error(item["name"] + ": missing " + clip_name)
				failures += 1
				continue
			var clip := player.get_animation(clip_name)
			var position_track := clip.find_track(NodePath(".:position"), Animation.TYPE_VALUE)
			var rotation_track := clip.find_track(NodePath(".:rotation"), Animation.TYPE_VALUE)
			if position_track < 0 or rotation_track < 0:
				push_error(item["name"] + ": root secondary-motion tracks missing in " + clip_name)
				failures += 1
			elif clip.track_get_key_count(position_track) < 3 or clip.track_get_key_count(rotation_track) < 3:
				push_error(item["name"] + ": root motion keys are incomplete in " + clip_name)
				failures += 1
		model.free()
	if failures == 0:
		print("PASS: hero-specific locomotion clips contain root motion tracks.")
	else:
		push_error("FAIL: %d locomotion animation checks failed." % failures)
	quit(0 if failures == 0 else 1)
