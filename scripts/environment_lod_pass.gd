extends Node3D
## Conservative distance LOD for small environment dressing; hero and combat nodes are excluded.
var processed_meshes := 0
var quality_level := 0

func _ready() -> void:
	_apply_tree(get_parent())
	set_quality_level(0)

func _protected(node: Node) -> bool:
	var n := str(node.name).to_lower()
	return n in ["player","togeet","saharafrontier","cairoworldenvironment","caiosun","caiovisualqualitydirector","environmentmaterialdetailpass","weaponmaterialfinishpass","localreflectionpass","environmentlodpass"]

func _apply_tree(node: Node) -> void:
	for child in node.get_children():
		if _protected(child):
			continue
		if child is MeshInstance3D:
			var mesh := child as MeshInstance3D
			if not mesh.has_meta("lod_original_end"):
				mesh.set_meta("lod_original_end", mesh.visibility_range_end)
				mesh.set_meta("lod_original_margin", mesh.visibility_range_end_margin)
				processed_meshes += 1
		_apply_tree(child)

func set_quality_level(level: int) -> void:
	quality_level = clampi(level,0,9)
	var end_distance := 34.0 if quality_level <= 2 else (58.0 if quality_level <= 5 else 90.0)
	_apply_lod(get_parent(),end_distance)

func _apply_lod(node: Node, end_distance: float) -> void:
	for child in node.get_children():
		if _protected(child):
			continue
		if child is MeshInstance3D and child.has_meta("lod_original_end"):
			var mesh := child as MeshInstance3D
			mesh.visibility_range_end = end_distance
			mesh.visibility_range_end_margin = 6.0
		_apply_lod(child,end_distance)
