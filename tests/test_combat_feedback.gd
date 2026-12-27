extends SceneTree

func _initialize() -> void:
	call_deferred("_run_tests")


func _check(condition: bool, message: String, failures: Array[String]) -> void:
	if condition:
		print("PASS: " + message)
	else:
		failures.append(message)
		push_error("FAIL: " + message)


func _run_tests() -> void:
	var failures: Array[String] = []
	var packed := load("res://main.tscn") as PackedScene
	_check(packed != null, "main scene loads for combat feedback tests", failures)
	if packed == null:
		quit(1)
		return
	var game := packed.instantiate()
	root.add_child(game)
	await process_frame
	var streams: Dictionary = game.get("combat_sfx_streams")
	var players: Array = game.get("combat_sfx_players")
	_check(streams.size() == 7, "seven procedural combat sound cues are initialized", failures)
	_check(players.size() == 4, "four pooled audio players are initialized", failures)
	for cue in ["shot", "impact", "armor", "melee", "reload", "grenade", "parry"]:
		var stream := streams.get(cue) as AudioStreamWAV
		_check(stream != null, "sound cue exists: " + cue, failures)
		if stream != null:
			_check(stream.format == AudioStreamWAV.FORMAT_16_BITS and stream.data.size() > 0, "sound cue has valid PCM data: " + cue, failures)
	game.call("_apply_weapon_recoil", 0.12, 0.15)
	_check(float(game.get("weapon_recoil_timer")) > 0.0, "weapon recoil timer is armed", failures)
	game.call("_trigger_combat_camera_impact", 0.06, 0.2)
	_check(float(game.get("combat_camera_impact_timer")) > 0.0, "combat camera impact timer is armed", failures)
	game.call("_play_combat_sfx", "shot")
	_check(int(game.get("combat_sfx_player_cursor")) == 1, "pooled sound player advances after playback request", failures)
	game.call("_play_combat_sfx", "missing_cue")
	_check(int(game.get("combat_sfx_player_cursor")) == 1, "unknown sound cue is safely ignored", failures)
	game.queue_free()
	if failures.is_empty():
		print("ALL COMBAT FEEDBACK TESTS PASSED")
		quit(0)
	else:
		push_error("COMBAT FEEDBACK TEST FAILURES: " + str(failures.size()))
		quit(1)
