extends SceneTree

const MAIN_SCRIPT = preload("res://scripts/main.gd")

func _initialize() -> void:
	var controller = MAIN_SCRIPT.new()
	var failures := 0
	var locales := [
		"ar_EG", "ar_SA", "en", "en_GB", "fr", "es", "de",
		"it", "tr", "pt_BR", "ru", "zh_CN", "ko", "ja", "hi"
	]
	for locale in locales:
		var lines: Array = controller.call("_ending_dialogue_for_locale", locale)
		if lines.size() != 3:
			push_error("Ending dialogue must have three beats for locale: " + locale)
			failures += 1
		elif str(lines[0]).strip_edges().is_empty() or str(lines[1]).strip_edges().is_empty() or str(lines[2]).strip_edges().is_empty():
			push_error("Ending dialogue contains an empty line for locale: " + locale)
			failures += 1
	var egyptian: Array = controller.call("_ending_dialogue_for_locale", "ar_EG")
	var saudi: Array = controller.call("_ending_dialogue_for_locale", "ar_SA")
	if not str(egyptian[1]).contains("الليلة دي") or not str(saudi[1]).contains("الليلة هذي"):
		push_error("Egyptian and Saudi Arabic ending lines must use distinct regional phrasing.")
		failures += 1
	var english: Array = controller.call("_ending_dialogue_for_locale", "en")
	if not str(english[1]).contains("not over yet"):
		push_error("English ending dialogue fallback is incorrect.")
		failures += 1
	controller.free()
	if failures == 0:
		print("PASS: localized rooftop ending dialogue covers all 15 supported locales.")
	else:
		push_error("FAIL: %d mission ending dialogue checks failed." % failures)
	quit(0 if failures == 0 else 1)
