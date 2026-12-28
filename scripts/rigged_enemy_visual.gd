extends Node3D
## Lightweight animator and role styling for the CC0 Quaternius rigged humanoid.
## The player heroes remain reference-locked; this imported rig is used for enemy units.

var _skeleton: Skeleton3D
var _clock := 0.0
var _role := "runner"
var _is_boss := false
var _bone_ids: Dictionary = {}

func _ready() -> void:
	_skeleton = find_child("Skeleton3D", true, false) as Skeleton3D
	if _skeleton == null:
		push_warning("Rigged enemy GLB imported without a Skeleton3D node.")
		return
	for bone_name in ["upperarm_l", "upperarm_r", "lowerarm_l", "lowerarm_r", "thigh_l", "thigh_r", "calf_l", "calf_r", "spine_02"]:
		_bone_ids[bone_name] = _skeleton.find_bone(bone_name)
	_apply_pose(0.0)

func configure(role: String, tint: Color, boss: bool = false) -> void:
	_role = role
	_is_boss = boss
	if boss:
		scale = Vector3.ONE * 1.18
	var body := find_child("SuperHero_Male", true, false) as MeshInstance3D
	if body == null:
		for candidate in find_children("*", "MeshInstance3D", true, false):
			if candidate.name != "Eyes" and candidate.name != "Eyebrows":
				body = candidate as MeshInstance3D
				break
	if body != null:
		var material := StandardMaterial3D.new()
		material.albedo_color = tint
		material.roughness = 0.68 if not boss else 0.5
		material.metallic = 0.12 if role == "enforcer" or boss else 0.03
		body.material_override = material
		body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	_add_role_gear(tint)

func _add_role_gear(tint: Color) -> void:
	var gear := Node3D.new()
	gear.name = "EnemyRoleGear"
	add_child(gear)
	var dark := StandardMaterial3D.new()
	dark.albedo_color = Color(0.025, 0.03, 0.038)
	dark.roughness = 0.52
	dark.metallic = 0.22
	var accent := StandardMaterial3D.new()
	accent.albedo_color = Color(0.72, 0.43, 0.18) if _is_boss else tint.lightened(0.22)
	accent.metallic = 0.58
	accent.roughness = 0.36
	_add_gear_box(gear, "ChestRig", Vector3(0, 1.19, -0.205), Vector3(0.48, 0.34, 0.075), dark)
	_add_gear_box(gear, "UtilityBelt", Vector3(0, 0.91, -0.18), Vector3(0.54, 0.075, 0.07), dark)
	_add_gear_box(gear, "ShoulderPlateL", Vector3(-0.34, 1.48, -0.015), Vector3(0.18, 0.12, 0.22), accent)
	_add_gear_box(gear, "ShoulderPlateR", Vector3(0.34, 1.48, -0.015), Vector3(0.18, 0.12, 0.22), accent)
	if _role == "sniper":
		_add_gear_box(gear, "RadioPouch", Vector3(0.27, 1.02, -0.2), Vector3(0.13, 0.16, 0.09), accent)
	elif _role == "enforcer" or _is_boss:
		_add_gear_box(gear, "HeavyChestPlate", Vector3(0, 1.22, -0.25), Vector3(0.38, 0.27, 0.055), accent)

func _add_gear_box(parent: Node3D, part_name: String, at: Vector3, dimensions: Vector3, material: Material) -> void:
	var mesh := MeshInstance3D.new()
	mesh.name = part_name
	var box := BoxMesh.new()
	box.size = dimensions
	mesh.mesh = box
	mesh.position = at
	mesh.material_override = material
	parent.add_child(mesh)

func _process(delta: float) -> void:
	if _skeleton == null:
		return
	var moving := false
	var actor := get_parent() as CharacterBody3D
	if actor != null:
		moving = Vector2(actor.velocity.x, actor.velocity.z).length() > 0.2
	_clock += delta * (6.2 if moving else 1.35)
	var swing := sin(_clock) * (0.38 if moving else 0.018)
	_apply_pose(swing)

func _apply_pose(swing: float) -> void:
	if _skeleton == null:
		return
	_set_bone("upperarm_l", Vector3(swing, 0.0, 1.08))
	_set_bone("upperarm_r", Vector3(-swing, 0.0, -1.08))
	_set_bone("lowerarm_l", Vector3(-0.12, 0.0, 0.0))
	_set_bone("lowerarm_r", Vector3(-0.12, 0.0, 0.0))
	_set_bone("thigh_l", Vector3(-swing, 0.0, 0.0))
	_set_bone("thigh_r", Vector3(swing, 0.0, 0.0))
	_set_bone("calf_l", Vector3(maxf(0.0, swing) * 0.55, 0.0, 0.0))
	_set_bone("calf_r", Vector3(maxf(0.0, -swing) * 0.55, 0.0, 0.0))
	_set_bone("spine_02", Vector3(0.0, swing * 0.08, 0.0))

func _set_bone(bone_name: String, euler: Vector3) -> void:
	var index := int(_bone_ids.get(bone_name, -1))
	if index >= 0:
		_skeleton.set_bone_pose_rotation(index, Quaternion.from_euler(euler))
