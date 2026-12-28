extends Node
## Hysteresis-based runtime quality governor. It only acts in Auto mode.
const SAMPLE_INTERVAL := 2.0
var sample_clock := 0.0
var low_budget_clock := 0.0
var recovery_clock := 0.0
var current_level := 5
var decisions := 0

func _process(delta: float) -> void:
	sample_clock += delta
	if sample_clock < SAMPLE_INTERVAL:
		return
	sample_clock = 0.0
	var game := get_parent()
	if str(game.get("graphics_profile")) != "auto":
		return
	var fps := float(game.get("graphics_fps_average"))
	if fps < 27.0:
		low_budget_clock += SAMPLE_INTERVAL
		recovery_clock = 0.0
	elif fps > 48.0:
		recovery_clock += SAMPLE_INTERVAL
		low_budget_clock = 0.0
	else:
		low_budget_clock = 0.0
		recovery_clock = 0.0
	if low_budget_clock >= 4.0 and current_level > 2:
		current_level -= 1
		low_budget_clock = 0.0
		_apply_level()
	elif recovery_clock >= 12.0 and current_level < 6:
		current_level += 1
		recovery_clock = 0.0
		_apply_level()

func _apply_level() -> void:
	var director := get_parent().get_node_or_null("CairoVisualQualityDirector")
	if director != null:
		director.call("set_level",current_level)
	decisions += 1
	set_meta("last_auto_quality_level",current_level)
