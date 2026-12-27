extends RefCounted
## Procedural first-pass hero meshes. Silhouette and signature outfit details follow
## the supplied Youssef/Togeet reference; replace with scanned/high-poly assets later.

static func _mat(color: Color, roughness: float = 0.78, metallic: float = 0.0) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	material.metallic = metallic
	return material

static func _part(parent: Node3D, part_name: String, mesh: Mesh, at: Vector3, size: Vector3, material: Material, wardrobe_slot: String = "") -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = part_name
	instance.mesh = mesh
	instance.position = at
	instance.scale = size
	instance.material_override = material
	if not wardrobe_slot.is_empty():
		instance.set_meta("wardrobe_slot", wardrobe_slot)
	parent.add_child(instance)
	return instance

static func _box(parent: Node3D, part_name: String, at: Vector3, size: Vector3, material: Material, wardrobe_slot: String = "") -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = Vector3.ONE
	return _part(parent, part_name, mesh, at, size, material, wardrobe_slot)

static func _sphere(parent: Node3D, part_name: String, at: Vector3, size: Vector3, material: Material, wardrobe_slot: String = "") -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radius = 0.5
	mesh.height = 1.0
	return _part(parent, part_name, mesh, at, size, material, wardrobe_slot)

static func _capsule(parent: Node3D, part_name: String, at: Vector3, radius: float, height: float, material: Material, wardrobe_slot: String = "") -> MeshInstance3D:
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = height
	return _part(parent, part_name, mesh, at, Vector3.ONE, material, wardrobe_slot)


static func _animated_capsule(parent: Node3D, pivot: Node3D, part_name: String, local_at: Vector3, radius: float, height: float, material: Material, wardrobe_slot: String = "") -> MeshInstance3D:
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = height
	return _part(pivot, part_name, mesh, local_at, Vector3.ONE, material, wardrobe_slot)

static func _add_rig_and_animations(root: Node3D) -> void:
	var rig := Node3D.new()
	rig.name = "Rig"
	root.add_child(rig)
	var skeleton := Skeleton3D.new()
	skeleton.name = "Skeleton3D"
	rig.add_child(skeleton)
	var bone_names := ["Root", "Spine", "Head", "LeftUpperArm", "RightUpperArm", "LeftUpperLeg", "RightUpperLeg"]
	for bone_name in bone_names:
		skeleton.add_bone(bone_name)
	skeleton.set_bone_parent(1, 0)
	skeleton.set_bone_parent(2, 1)
	skeleton.set_bone_parent(3, 1)
	skeleton.set_bone_parent(4, 1)
	skeleton.set_bone_parent(5, 0)
	skeleton.set_bone_parent(6, 0)
	skeleton.set_bone_rest(0, Transform3D.IDENTITY)
	skeleton.set_bone_rest(1, Transform3D(Basis.IDENTITY, Vector3(0, 1.0, 0)))
	skeleton.set_bone_rest(2, Transform3D(Basis.IDENTITY, Vector3(0, 0.55, 0)))
	skeleton.set_bone_rest(3, Transform3D(Basis.IDENTITY, Vector3(-0.42, 0.35, 0)))
	skeleton.set_bone_rest(4, Transform3D(Basis.IDENTITY, Vector3(0.42, 0.35, 0)))
	skeleton.set_bone_rest(5, Transform3D(Basis.IDENTITY, Vector3(-0.19, 0.95, 0)))
	skeleton.set_bone_rest(6, Transform3D(Basis.IDENTITY, Vector3(0.19, 0.95, 0)))
	for pivot_name in ["LeftArm", "RightArm", "LeftLeg", "RightLeg"]:
		var pivot := Node3D.new()
		pivot.name = pivot_name
		rig.add_child(pivot)
		match pivot_name:
			"LeftArm":
				pivot.position = Vector3(-0.46, 1.43, 0)
			"RightArm":
				pivot.position = Vector3(0.46, 1.43, 0)
			"LeftLeg":
				pivot.position = Vector3(-0.19, 0.98, 0)
			"RightLeg":
				pivot.position = Vector3(0.19, 0.98, 0)

	var player := AnimationPlayer.new()
	player.name = "AnimationPlayer"
	player.root_node = NodePath(".")
	root.add_child(player)
	var library := AnimationLibrary.new()
	var clips := {
		"idle": {"loop": true, "duration": 1.6, "arm": 0.025, "leg": 0.0},
		"walk": {"loop": true, "duration": 0.72, "arm": 0.42, "leg": 0.58},
		"run": {"loop": true, "duration": 0.48, "arm": 0.72, "leg": 0.88},
		"youssef_walk": {"loop": true, "duration": 0.76, "arm": 0.38, "leg": 0.52},
		"togeet_walk": {"loop": true, "duration": 0.68, "arm": 0.48, "leg": 0.64},
		"youssef_run": {"loop": true, "duration": 0.5, "arm": 0.66, "leg": 0.82},
		"togeet_run": {"loop": true, "duration": 0.44, "arm": 0.82, "leg": 0.98},
		"melee": {"loop": false, "duration": 0.42, "arm": 1.15, "leg": 0.12},
		"melee_2": {"loop": false, "duration": 0.40, "arm": 1.05, "leg": 0.16},
		"melee_3": {"loop": false, "duration": 0.48, "arm": 1.3, "leg": 0.22},
		"youssef_melee_1": {"loop": false, "duration": 0.34, "arm": 1.12, "leg": 0.14},
		"youssef_melee_2": {"loop": false, "duration": 0.32, "arm": 1.0, "leg": 0.18},
		"youssef_melee_3": {"loop": false, "duration": 0.46, "arm": 1.48, "leg": 0.28},
		"togeet_melee_1": {"loop": false, "duration": 0.48, "arm": 1.28, "leg": 0.20},
		"togeet_melee_2": {"loop": false, "duration": 0.52, "arm": 1.42, "leg": 0.26},
		"togeet_melee_3": {"loop": false, "duration": 0.62, "arm": 1.68, "leg": 0.38},
		"youssef_heavy": {"loop": false, "duration": 0.52, "arm": 1.58, "leg": 0.26},
		"togeet_heavy": {"loop": false, "duration": 0.66, "arm": 1.88, "leg": 0.42},
		"finisher_youssef": {"loop": false, "duration": 0.56, "arm": 1.75, "leg": 0.32},
		"finisher_togeet": {"loop": false, "duration": 0.72, "arm": 2.05, "leg": 0.48},
		"jump": {"loop": false, "duration": 0.55, "arm": 0.42, "leg": 0.34},
		"slide": {"loop": false, "duration": 0.58, "arm": 0.7, "leg": 0.3},
		"hit_react": {"loop": false, "duration": 0.34, "arm": 0.55, "leg": 0.08},
		"dodge": {"loop": false, "duration": 0.55, "arm": 0.82, "leg": 0.52},
		"reload": {"loop": false, "duration": 0.9, "arm": 0.4, "leg": 0.0},
		"shoot": {"loop": false, "duration": 0.24, "arm": 0.16, "leg": 0.0}
	}
	for clip_name in clips:
		var config: Dictionary = clips[clip_name]
		var anim := Animation.new()
		anim.length = float(config["duration"])
		anim.loop_mode = Animation.LOOP_LINEAR if bool(config["loop"]) else Animation.LOOP_NONE
		for pivot_name in ["LeftArm", "RightArm", "LeftLeg", "RightLeg"]:
			var track := anim.add_track(Animation.TYPE_VALUE)
			anim.track_set_path(track, NodePath("Rig/" + pivot_name + ":rotation"))
			var sign := -1.0 if pivot_name == "LeftArm" or pivot_name == "RightLeg" else 1.0
			var amplitude := float(config["arm"]) if pivot_name.ends_with("Arm") else float(config["leg"])
			if clip_name == "idle":
				anim.track_insert_key(track, 0.0, Vector3(0, 0, 0))
				anim.track_insert_key(track, anim.length * 0.5, Vector3(sign * amplitude, 0, 0))
				anim.track_insert_key(track, anim.length, Vector3(0, 0, 0))
			elif (clip_name.begins_with("melee") or clip_name.begins_with("youssef_melee") or clip_name.begins_with("togeet_melee") or (clip_name.begins_with("finisher") or clip_name.ends_with("_heavy"))) and pivot_name == "RightArm":
				var swing := -1.35
				match clip_name:
					"melee_2", "youssef_melee_2": swing = -1.1
					"melee_3", "youssef_melee_3": swing = -1.55
					"togeet_melee_1": swing = -1.28
					"togeet_melee_2": swing = -1.48
					"togeet_melee_3": swing = -1.82
					"finisher_togeet", "togeet_heavy": swing = -2.0
					"youssef_heavy": swing = -1.88
					"finisher_youssef": swing = -1.72
				anim.track_insert_key(track, 0.0, Vector3.ZERO)
				anim.track_insert_key(track, anim.length * 0.34, Vector3(swing, 0, -0.18))
				anim.track_insert_key(track, anim.length * 0.68, Vector3(0.25, 0, 0.08))
				anim.track_insert_key(track, anim.length, Vector3.ZERO)
			elif clip_name == "finisher_youssef" and pivot_name == "LeftArm":
				anim.track_insert_key(track, 0.0, Vector3.ZERO)
				anim.track_insert_key(track, anim.length * 0.28, Vector3(-0.35, 0.0, 0.48))
				anim.track_insert_key(track, anim.length * 0.62, Vector3(0.32, 0.0, -0.24))
				anim.track_insert_key(track, anim.length, Vector3.ZERO)
			elif clip_name == "finisher_togeet" and pivot_name == "LeftArm":
				anim.track_insert_key(track, 0.0, Vector3.ZERO)
				anim.track_insert_key(track, anim.length * 0.3, Vector3(-0.72, 0.0, 0.62))
				anim.track_insert_key(track, anim.length * 0.66, Vector3(0.92, 0.0, -0.42))
				anim.track_insert_key(track, anim.length, Vector3.ZERO)
			elif clip_name == "finisher_youssef" and pivot_name == "RightLeg":
				anim.track_insert_key(track, 0.0, Vector3.ZERO)
				anim.track_insert_key(track, anim.length * 0.42, Vector3(-0.24, 0.0, 0.0))
				anim.track_insert_key(track, anim.length, Vector3.ZERO)
			elif clip_name == "finisher_togeet" and pivot_name.ends_with("Leg"):
				var brace_sign := -1.0 if pivot_name == "LeftLeg" else 1.0
				anim.track_insert_key(track, 0.0, Vector3.ZERO)
				anim.track_insert_key(track, anim.length * 0.38, Vector3(brace_sign * 0.52, 0.0, 0.0))
				anim.track_insert_key(track, anim.length * 0.78, Vector3(-brace_sign * 0.18, 0.0, 0.0))
				anim.track_insert_key(track, anim.length, Vector3.ZERO)
			elif clip_name == "jump" and pivot_name.ends_with("Leg"):
				anim.track_insert_key(track, 0.0, Vector3.ZERO)
				anim.track_insert_key(track, anim.length * 0.38, Vector3(-0.48, 0, 0))
				anim.track_insert_key(track, anim.length, Vector3.ZERO)
			elif clip_name == "slide" and pivot_name.ends_with("Leg"):
				anim.track_insert_key(track, 0.0, Vector3.ZERO)
				anim.track_insert_key(track, anim.length * 0.3, Vector3(0.9, 0, 0))
				anim.track_insert_key(track, anim.length, Vector3.ZERO)
			elif clip_name == "hit_react" and pivot_name.ends_with("Arm"):
				anim.track_insert_key(track, 0.0, Vector3.ZERO)
				anim.track_insert_key(track, anim.length * 0.3, Vector3(-0.65, 0, 0.25))
				anim.track_insert_key(track, anim.length, Vector3.ZERO)
			elif clip_name == "dodge":
				var side_sign := -1.0 if pivot_name == "LeftLeg" or pivot_name == "RightArm" else 1.0
				anim.track_insert_key(track, 0.0, Vector3.ZERO)
				anim.track_insert_key(track, anim.length * 0.28, Vector3(side_sign * amplitude * 0.85, 0, side_sign * 0.18))
				anim.track_insert_key(track, anim.length * 0.72, Vector3(-side_sign * amplitude * 0.45, 0, 0))
				anim.track_insert_key(track, anim.length, Vector3.ZERO)
			elif clip_name == "reload" and pivot_name == "RightArm":
				anim.track_insert_key(track, 0.0, Vector3.ZERO)
				anim.track_insert_key(track, anim.length * 0.4, Vector3(-0.85, 0, 0.15))
				anim.track_insert_key(track, anim.length * 0.8, Vector3(-0.35, 0, 0))
				anim.track_insert_key(track, anim.length, Vector3.ZERO)
			elif clip_name == "shoot" and pivot_name.ends_with("Arm"):
				anim.track_insert_key(track, 0.0, Vector3.ZERO)
				anim.track_insert_key(track, anim.length * 0.35, Vector3(-0.12, 0, 0))
				anim.track_insert_key(track, anim.length, Vector3.ZERO)
			else:
				anim.track_insert_key(track, 0.0, Vector3(sign * amplitude, 0, 0))
				anim.track_insert_key(track, anim.length * 0.5, Vector3(-sign * amplitude, 0, 0))
				anim.track_insert_key(track, anim.length, Vector3(sign * amplitude, 0, 0))

		# Root-level secondary motion adds weight to the entire silhouette without
		# changing the character's gameplay transform or reference proportions.
		var body_position_track := anim.add_track(Animation.TYPE_VALUE)
		anim.track_set_path(body_position_track, NodePath(".:position"))
		var body_rotation_track := anim.add_track(Animation.TYPE_VALUE)
		anim.track_set_path(body_rotation_track, NodePath(".:rotation"))
		var neutral_position := Vector3.ZERO
		var neutral_rotation := Vector3.ZERO
		if clip_name == "idle":
			anim.track_insert_key(body_position_track, 0.0, neutral_position)
			anim.track_insert_key(body_position_track, anim.length * 0.5, Vector3(0, 0.012, 0))
			anim.track_insert_key(body_position_track, anim.length, neutral_position)
			anim.track_insert_key(body_rotation_track, 0.0, neutral_rotation)
			anim.track_insert_key(body_rotation_track, anim.length * 0.5, Vector3(0, 0, 0.012))
			anim.track_insert_key(body_rotation_track, anim.length, neutral_rotation)
		elif clip_name.ends_with("_walk") or clip_name == "walk":
			anim.track_insert_key(body_position_track, 0.0, neutral_position)
			anim.track_insert_key(body_position_track, anim.length * 0.25, Vector3(0, 0.022, 0))
			anim.track_insert_key(body_position_track, anim.length * 0.5, neutral_position)
			anim.track_insert_key(body_position_track, anim.length * 0.75, Vector3(0, 0.022, 0))
			anim.track_insert_key(body_position_track, anim.length, neutral_position)
			anim.track_insert_key(body_rotation_track, 0.0, Vector3(0, 0, -0.018))
			anim.track_insert_key(body_rotation_track, anim.length * 0.5, Vector3(0, 0, 0.018))
			anim.track_insert_key(body_rotation_track, anim.length, Vector3(0, 0, -0.018))
		elif clip_name.ends_with("_run") or clip_name == "run":
			anim.track_insert_key(body_position_track, 0.0, neutral_position)
			anim.track_insert_key(body_position_track, anim.length * 0.25, Vector3(0, 0.045, 0))
			anim.track_insert_key(body_position_track, anim.length * 0.5, neutral_position)
			anim.track_insert_key(body_position_track, anim.length * 0.75, Vector3(0, 0.045, 0))
			anim.track_insert_key(body_position_track, anim.length, neutral_position)
			anim.track_insert_key(body_rotation_track, 0.0, Vector3(-0.075, 0, -0.025))
			anim.track_insert_key(body_rotation_track, anim.length * 0.5, Vector3(-0.075, 0, 0.025))
			anim.track_insert_key(body_rotation_track, anim.length, Vector3(-0.075, 0, -0.025))
		elif clip_name == "dodge":
			anim.track_insert_key(body_position_track, 0.0, neutral_position)
			anim.track_insert_key(body_position_track, anim.length * 0.28, Vector3(0, -0.06, 0))
			anim.track_insert_key(body_position_track, anim.length * 0.72, Vector3(0, -0.025, 0))
			anim.track_insert_key(body_position_track, anim.length, neutral_position)
			anim.track_insert_key(body_rotation_track, 0.0, neutral_rotation)
			anim.track_insert_key(body_rotation_track, anim.length * 0.28, Vector3(0, 0, 0.16))
			anim.track_insert_key(body_rotation_track, anim.length * 0.72, Vector3(0, 0, -0.08))
			anim.track_insert_key(body_rotation_track, anim.length, neutral_rotation)
		elif clip_name == "slide":
			anim.track_insert_key(body_position_track, 0.0, neutral_position)
			anim.track_insert_key(body_position_track, anim.length * 0.3, Vector3(0, -0.2, 0))
			anim.track_insert_key(body_position_track, anim.length * 0.8, Vector3(0, -0.2, 0))
			anim.track_insert_key(body_position_track, anim.length, neutral_position)
			anim.track_insert_key(body_rotation_track, 0.0, neutral_rotation)
			anim.track_insert_key(body_rotation_track, anim.length * 0.3, Vector3(0.18, 0, 0))
			anim.track_insert_key(body_rotation_track, anim.length * 0.8, Vector3(0.18, 0, 0))
			anim.track_insert_key(body_rotation_track, anim.length, neutral_rotation)
		elif clip_name == "hit_react":
			anim.track_insert_key(body_position_track, 0.0, neutral_position)
			anim.track_insert_key(body_position_track, anim.length * 0.3, Vector3(0, -0.035, 0.08))
			anim.track_insert_key(body_position_track, anim.length, neutral_position)
			anim.track_insert_key(body_rotation_track, 0.0, neutral_rotation)
			anim.track_insert_key(body_rotation_track, anim.length * 0.3, Vector3(0.12, 0, 0))
			anim.track_insert_key(body_rotation_track, anim.length, neutral_rotation)
		else:
			anim.track_insert_key(body_position_track, 0.0, neutral_position)
			anim.track_insert_key(body_position_track, anim.length, neutral_position)
			anim.track_insert_key(body_rotation_track, 0.0, neutral_rotation)
			anim.track_insert_key(body_rotation_track, anim.length, neutral_rotation)
		library.add_animation(clip_name, anim)
	player.add_animation_library("", library)

static func play_animation(root: Node3D, animation_name: String) -> void:
	var player := root.get_node_or_null("AnimationPlayer") as AnimationPlayer
	if player == null or not player.has_animation(animation_name):
		return
	if player.current_animation != animation_name or not player.is_playing():
		player.play(animation_name)

static func play_oneshot(root: Node3D, animation_name: String) -> void:
	var player := root.get_node_or_null("AnimationPlayer") as AnimationPlayer
	if player == null or not player.has_animation(animation_name):
		return
	player.play(animation_name)

static func _add_sidearm(right_arm: Node3D) -> void:
	var weapon := Node3D.new()
	weapon.name = "Sidearm"
	right_arm.add_child(weapon)
	_box(weapon, "Sidearm_Slide", Vector3(0, -0.53, -0.16), Vector3(0.105, 0.09, 0.34), _mat(Color(0.035, 0.04, 0.045), 0.3, 0.7))
	_box(weapon, "Sidearm_Grip", Vector3(0, -0.64, -0.055), Vector3(0.09, 0.19, 0.1), _mat(Color(0.012, 0.014, 0.018), 0.7))
	weapon.visible = false

static func set_weapon_visible(root: Node3D, visible: bool) -> void:
	var weapon := root.get_node_or_null("Rig/RightArm/Sidearm") as Node3D
	if weapon != null:
		weapon.visible = visible

static func build_youssef() -> Node3D:
	var root := Node3D.new()
	root.name = "Youssef_Reference_Model"
	var skin := _mat(Color(0.66, 0.39, 0.27))
	var hair := _mat(Color(0.035, 0.025, 0.022), 0.95)
	var burgundy := _mat(Color(0.24, 0.012, 0.045), 0.72)
	var white := _mat(Color(0.91, 0.88, 0.82))
	var black := _mat(Color(0.025, 0.025, 0.03), 0.35, 0.25)
	var tie_mat := _mat(Color(0.29, 0.025, 0.055))
	var shoe_mat := _mat(Color(0.025, 0.022, 0.025), 0.28, 0.12)

	# Burgundy tailored suit, white shirt and tie.
	_box(root, "Youssef_Suit_Jacket", Vector3(0, 1.12, 0), Vector3(0.72, 0.72, 0.36), burgundy, "youssef_suit")
	_box(root, "Youssef_Shirt", Vector3(0, 1.19, -0.188), Vector3(0.25, 0.58, 0.035), white)
	_box(root, "Youssef_Tie", Vector3(0, 1.15, -0.215), Vector3(0.075, 0.39, 0.025), tie_mat)
	_box(root, "Youssef_Tie_Knot", Vector3(0, 1.43, -0.22), Vector3(0.09, 0.08, 0.04), tie_mat)
	_add_rig_and_animations(root)
	var rig := root.get_node("Rig") as Node3D
	var left_arm := rig.get_node("LeftArm") as Node3D
	var right_arm := rig.get_node("RightArm") as Node3D
	var left_leg := rig.get_node("LeftLeg") as Node3D
	var right_leg := rig.get_node("RightLeg") as Node3D
	for arm in [left_arm, right_arm]:
		_animated_capsule(root, arm, "Youssef_Suit_Sleeve", Vector3(0, -0.19, 0), 0.105, 0.66, burgundy, "youssef_suit")
		_animated_capsule(root, arm, "Youssef_Hand", Vector3(0, -0.54, -0.005), 0.065, 0.17, skin)
	_add_sidearm(right_arm)
	for leg in [left_leg, right_leg]:
		_animated_capsule(root, leg, "Youssef_Trousers", Vector3(0, -0.22, 0.015), 0.13, 0.86, burgundy, "youssef_suit")
		_box(leg, "Youssef_Dress_Shoe", Vector3(0, -0.79, -0.075), Vector3(0.22, 0.16, 0.38), shoe_mat)
	_box(root, "Youssef_Lapel_L", Vector3(-0.14, 1.36, -0.205), Vector3(0.17, 0.31, 0.035), burgundy, "youssef_suit").rotation.z = -0.24
	_box(root, "Youssef_Lapel_R", Vector3(0.14, 1.36, -0.205), Vector3(0.17, 0.31, 0.035), burgundy, "youssef_suit").rotation.z = 0.24

	# Neck, face and recognizable curly black hair.
	_capsule(root, "Youssef_Neck", Vector3(0, 1.55, 0), 0.105, 0.22, skin)
	_sphere(root, "Youssef_Face", Vector3(0, 1.72, -0.005), Vector3(0.39, 0.48, 0.32), skin)
	_sphere(root, "Youssef_Hair_Base", Vector3(0, 1.91, 0.015), Vector3(0.43, 0.28, 0.36), hair)
	for i in range(11):
		var angle := TAU * float(i) / 11.0
		var curl_pos := Vector3(cos(angle) * 0.17, 1.99 + sin(angle) * 0.045, sin(angle) * 0.12)
		_sphere(root, "Youssef_Curl_%02d" % i, curl_pos, Vector3(0.13, 0.13, 0.13), hair)
	_sphere(root, "Youssef_Nose", Vector3(0, 1.71, -0.17), Vector3(0.07, 0.11, 0.07), skin)
	# Sunglasses: dark lenses and bridge across the upper face.
	_box(root, "Youssef_Glasses_Left", Vector3(-0.105, 1.79, -0.169), Vector3(0.17, 0.095, 0.045), black)
	_box(root, "Youssef_Glasses_Right", Vector3(0.105, 1.79, -0.169), Vector3(0.17, 0.095, 0.045), black)
	_box(root, "Youssef_Glasses_Bridge", Vector3(0, 1.80, -0.195), Vector3(0.07, 0.025, 0.025), black)
	return root

static func build_togeet() -> Node3D:
	var root := Node3D.new()
	root.name = "Togeet_Reference_Model"
	var black := _mat(Color(0.025, 0.028, 0.032), 0.88)
	var black_leather := _mat(Color(0.055, 0.06, 0.068), 0.48, 0.08)
	var cargo := _mat(Color(0.035, 0.04, 0.045), 0.9)
	var knit := _mat(Color(0.78, 0.75, 0.68), 0.98)
	var red := _mat(Color(0.65, 0.018, 0.035), 0.7)
	var glove := _mat(Color(0.012, 0.013, 0.015), 0.55)
	var eye_dark := _mat(Color(0.008, 0.009, 0.012), 0.98)

	# Black tactical jacket, cargo trousers, gloves and combat boots.
	_box(root, "Togeet_Tactical_Jacket", Vector3(0, 1.12, 0), Vector3(0.76, 0.72, 0.39), black_leather, "togeet_clothing")
	_box(root, "Togeet_Zipper", Vector3(0, 1.13, -0.205), Vector3(0.018, 0.58, 0.018), _mat(Color(0.32, 0.32, 0.31), 0.35, 0.7))
	_add_rig_and_animations(root)
	var rig := root.get_node("Rig") as Node3D
	var left_arm := rig.get_node("LeftArm") as Node3D
	var right_arm := rig.get_node("RightArm") as Node3D
	var left_leg := rig.get_node("LeftLeg") as Node3D
	var right_leg := rig.get_node("RightLeg") as Node3D
	for arm in [left_arm, right_arm]:
		_animated_capsule(root, arm, "Togeet_Jacket_Sleeve", Vector3(0, -0.19, 0), 0.115, 0.68, black_leather, "togeet_clothing")
		_animated_capsule(root, arm, "Togeet_Glove", Vector3(0, -0.54, -0.005), 0.075, 0.18, glove)
	_add_sidearm(right_arm)
	for leg in [left_leg, right_leg]:
		_animated_capsule(root, leg, "Togeet_Cargo_Leg", Vector3(0, -0.22, 0.025), 0.145, 0.86, cargo, "togeet_clothing")
		_box(leg, "Togeet_Cargo_Pocket", Vector3(0.09, -0.25, -0.12), Vector3(0.16, 0.22, 0.09), black_leather, "togeet_clothing")
		_box(leg, "Togeet_Combat_Boot", Vector3(0, -0.79, -0.07), Vector3(0.25, 0.24, 0.39), glove)
	# Signature red armband on the left upper arm.
	var band := CylinderMesh.new()
	band.top_radius = 0.13
	band.bottom_radius = 0.13
	band.height = 0.12
	_part(left_arm, "Togeet_Red_Armband", band, Vector3(0, -0.08, 0), Vector3(1, 1, 1), red, "togeet_accent")
	_box(root, "Togeet_Chest_Pocket_L", Vector3(-0.22, 1.25, -0.207), Vector3(0.2, 0.18, 0.035), black, "togeet_clothing")
	_box(root, "Togeet_Chest_Pocket_R", Vector3(0.22, 1.25, -0.207), Vector3(0.2, 0.18, 0.035), black, "togeet_clothing")
	_capsule(root, "Togeet_Neck", Vector3(0, 1.53, 0), 0.11, 0.2, black)
	_sphere(root, "Togeet_Head_Under_Mask", Vector3(0, 1.72, 0), Vector3(0.4, 0.49, 0.34), black)
	# Pale knitted balaclava; crosswise strands suggest the crochet texture.
	_sphere(root, "Togeet_Knitted_Mask", Vector3(0, 1.73, -0.025), Vector3(0.42, 0.5, 0.36), knit, "togeet_mask")
	_box(root, "Togeet_Eye_Slit", Vector3(0, 1.79, -0.205), Vector3(0.3, 0.075, 0.025), eye_dark)
	for row in range(5):
		var y := 1.57 + float(row) * 0.065
		_box(root, "Togeet_Knit_H_%02d" % row, Vector3(0, y, -0.214), Vector3(0.34, 0.009, 0.008), _mat(Color(0.9, 0.87, 0.8)))
	for col in range(7):
		var x := -0.15 + float(col) * 0.05
		_box(root, "Togeet_Knit_V_%02d" % col, Vector3(x, 1.73, -0.219), Vector3(0.008, 0.3, 0.008), _mat(Color(0.9, 0.87, 0.8)))
	# Red tabs on cargo gear, echoing the reference outfit.
	_box(root, "Togeet_Cargo_Red_Tab_L", Vector3(-0.29, 0.51, -0.174), Vector3(0.045, 0.15, 0.018), red, "togeet_accent")
	_box(root, "Togeet_Cargo_Red_Tab_R", Vector3(0.29, 0.51, -0.174), Vector3(0.045, 0.15, 0.018), red, "togeet_accent")
	return root

static func apply_youssef_outfit(root: Node3D, outfit: String) -> void:
	var color := Color(0.24, 0.012, 0.045)
	if outfit == "white":
		color = Color(0.88, 0.84, 0.77)
	elif outfit == "black":
		color = Color(0.025, 0.03, 0.04)
	for node in root.find_children("*", "MeshInstance3D", true, false):
		if node.has_meta("wardrobe_slot") and node.get_meta("wardrobe_slot") == "youssef_suit":
			var material := _mat(color)
			(node as MeshInstance3D).material_override = material

static func apply_togeet_outfit(root: Node3D, outfit: String) -> void:
	var clothing_color := Color(0.025, 0.028, 0.032)
	var accent_color := Color(0.65, 0.018, 0.035)
	if outfit == "white":
		clothing_color = Color(0.78, 0.76, 0.71)
	elif outfit == "burgundy":
		clothing_color = Color(0.24, 0.012, 0.045)
	elif outfit == "navy":
		clothing_color = Color(0.025, 0.07, 0.15)
	for node in root.find_children("*", "MeshInstance3D", true, false):
		if not node.has_meta("wardrobe_slot"):
			continue
		var slot: String = node.get_meta("wardrobe_slot")
		if slot == "togeet_clothing":
			(node as MeshInstance3D).material_override = _mat(clothing_color)
		elif slot == "togeet_accent":
			(node as MeshInstance3D).material_override = _mat(accent_color)
