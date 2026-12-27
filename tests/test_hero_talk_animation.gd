extends SceneTree

const HERO_MODELS = preload("res://scripts/hero_models.gd")

func _initialize() -> void:
	var failures := 0
	for hero in [HERO_MODELS.build_youssef(), HERO_MODELS.build_togeet()]:
		var player := hero.get_node_or_null("AnimationPlayer") as AnimationPlayer
		if player == null or not player.has_animation("talk"):
			push_error("%s is missing the talk animation." % hero.name)
			failures += 1
		if hero.get_node_or_null("SpeechMouth") == null:
			push_error("%s is missing its speech mouth/mask detail." % hero.name)
			failures += 1
		HERO_MODELS.play_talking(hero)
		if player != null and player.current_animation != "talk":
			push_error("%s did not start talking animation." % hero.name)
			failures += 1
		HERO_MODELS.stop_talking(hero)
		hero.free()
	if failures == 0:
		print("PASS: Youssef and Togeet both expose looping talk animation hooks.")
	else:
		push_error("FAIL: %d dialogue animation checks failed." % failures)
	quit(0 if failures == 0 else 1)
