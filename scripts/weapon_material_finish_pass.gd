extends Node3D
## Adds reversible PBR finish to the existing sidearms without changing hero geometry.
var processed_parts := 0
var _original: Dictionary = {}
var _finished: Dictionary = {}
var quality_level := 0

func _ready() -> void:
	for hero_path in ["Player/Youssef_Reference_Model/Rig/RightArm/Sidearm", "Togeet/Togeet_Reference_Model/Rig/RightArm/Sidearm"]:
		var weapon := get_parent().get_node_or_null(hero_path)
		if weapon != null:
			_collect_weapon_parts(weapon)
	set_quality_level(0)

func _collect_weapon_parts(node: Node) -> void:
	if node is MeshInstance3D:
		var part := node as MeshInstance3D
		var source := part.material_override as StandardMaterial3D
		if source != null:
			var key := str(part.get_instance_id())
			var finish := source.duplicate() as StandardMaterial3D
			finish.metallic = clampf(maxf(finish.metallic, 0.58), 0.0, 0.82)
			finish.roughness = clampf(finish.roughness, 0.24, 0.48)
			_original[key] = source
			_finished[key] = finish
			part.set_meta("weapon_finish_key", key)
			processed_parts += 1
	for child in node.get_children():
		_collect_weapon_parts(child)

func set_quality_level(level: int) -> void:
	quality_level = clampi(level, 0, 9)
	for hero_path in ["Player/Youssef_Reference_Model/Rig/RightArm/Sidearm", "Togeet/Togeet_Reference_Model/Rig/RightArm/Sidearm"]:
		var weapon := get_parent().get_node_or_null(hero_path)
		if weapon != null:
			_apply_weapon(weapon, quality_level >= 2)

func _apply_weapon(node: Node, enabled: bool) -> void:
	if node is MeshInstance3D and node.has_meta("weapon_finish_key"):
		var part := node as MeshInstance3D
		var key := str(part.get_meta("weapon_finish_key"))
		part.material_override = _finished.get(key) if enabled else _original.get(key)
	for child in node.get_children():
		_apply_weapon(child, enabled)
