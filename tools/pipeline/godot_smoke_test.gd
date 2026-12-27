extends SceneTree

func _initialize() -> void:
	call_deferred("_run_smoke_test")

func _run_smoke_test() -> void:
	var packed := load("res://scenes/visual_vertical_slice.tscn") as PackedScene
	if packed == null:
		push_error("SMOKE_FAIL: visual slice PackedScene did not load")
		quit(1)
		return
	var scene := packed.instantiate()
	root.add_child(scene)
	await process_frame
	if scene.get_node_or_null("VerticalSlicePlayer") == null:
		push_error("SMOKE_FAIL: player node was not created")
		quit(1)
		return
	if scene.get_node_or_null("VisualSliceHUD") == null:
		push_error("SMOKE_FAIL: HUD was not created")
		quit(1)
		return
	print("GODOT_SMOKE_PASS: scene instantiated, player and HUD exist")
	quit(0)
