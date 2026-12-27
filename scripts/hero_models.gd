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
	for side in [-1.0, 1.0]:
		_capsule(root, "Youssef_Trousers", Vector3(side * 0.19, 0.57, 0.015), 0.13, 0.86, burgundy, "youssef_suit")
		_box(root, "Youssef_Dress_Shoe", Vector3(side * 0.19, 0.105, -0.075), Vector3(0.22, 0.16, 0.38), shoe_mat)
		_capsule(root, "Youssef_Suit_Sleeve", Vector3(side * 0.46, 1.12, 0), 0.105, 0.66, burgundy, "youssef_suit")
		_capsule(root, "Youssef_Hand", Vector3(side * 0.46, 0.76, -0.005), 0.065, 0.17, skin)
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
	for side in [-1.0, 1.0]:
		_capsule(root, "Togeet_Cargo_Leg", Vector3(side * 0.2, 0.57, 0.025), 0.145, 0.86, cargo, "togeet_clothing")
		_box(root, "Togeet_Cargo_Pocket", Vector3(side * 0.29, 0.62, -0.12), Vector3(0.16, 0.22, 0.09), black_leather, "togeet_clothing")
		_box(root, "Togeet_Combat_Boot", Vector3(side * 0.2, 0.13, -0.07), Vector3(0.25, 0.24, 0.39), glove)
		_capsule(root, "Togeet_Jacket_Sleeve", Vector3(side * 0.49, 1.1, 0), 0.115, 0.68, black_leather, "togeet_clothing")
		_capsule(root, "Togeet_Glove", Vector3(side * 0.49, 0.73, -0.005), 0.075, 0.18, glove)
	# Signature red armband on the left upper arm.
	var band := CylinderMesh.new()
	band.top_radius = 0.13
	band.bottom_radius = 0.13
	band.height = 0.12
	_part(root, "Togeet_Red_Armband", band, Vector3(-0.49, 1.29, 0), Vector3(1, 1, 1), red, "togeet_accent")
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
