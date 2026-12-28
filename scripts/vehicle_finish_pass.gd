extends Node3D
## Adds small mechanical cues to parked scooter props only; no gameplay vehicle is fabricated.
var detailed_vehicles := 0

func _ready() -> void:
	var district := get_parent().get_node_or_null("CairoDowntownDistrict")
	if district == null:
		return
	for child in district.get_children():
		if str(child.name).begins_with("ParkedScooter_"):
			_add_scooter_finish(child as Node3D)

func _mat(color: Color, metallic: float, roughness: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.metallic = metallic
	m.roughness = roughness
	return m

func _part(parent: Node3D, part_name: String, at: Vector3, size: Vector3, material: Material) -> void:
	var mesh := BoxMesh.new()
	mesh.size = size
	var instance := MeshInstance3D.new()
	instance.name = part_name
	instance.mesh = mesh
	instance.position = at
	instance.material_override = material
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(instance)

func _add_scooter_finish(scooter: Node3D) -> void:
	if scooter.has_meta("finish_pass_applied"):
		return
	var steel := _mat(Color(0.34,0.38,0.40), 0.82, 0.28)
	var amber := _mat(Color(1.0,0.28,0.035), 0.12, 0.3)
	var rubber := _mat(Color(0.025,0.028,0.03), 0.0, 0.94)
	for side in [-1.0,1.0]:
		_part(scooter, "MirrorStem_%s" % str(side), Vector3(side*0.28,1.18,-0.22), Vector3(0.025,0.32,0.025), steel)
		_part(scooter, "MirrorGlass_%s" % str(side), Vector3(side*0.28,1.34,-0.22), Vector3(0.16,0.09,0.035), steel)
		_part(scooter, "Indicator_%s" % str(side), Vector3(side*0.39,0.82,-0.78), Vector3(0.11,0.07,0.08), amber)
	_part(scooter, "BrakeDisc_%s" % str(side), Vector3(side*0.31,0.31,0.62), Vector3(0.035,0.28,0.28), steel)
	_part(scooter, "TyreTread_%s" % str(side), Vector3(side*0.31,0.31,0.62), Vector3(0.07,0.34,0.34), rubber)
	scooter.set_meta("finish_pass_applied", true)
	detailed_vehicles += 1
