extends Node3D
## Procedural first playable Cairo downtown blockout for CAIRO SHADOWS.
## All geometry is generated from primitive meshes so the prototype needs no paid assets.

const WARM := Color(1.0, 0.55, 0.22)
const COOL := Color(0.12, 0.55, 0.95)
const PLASTER := [Color(0.34, 0.27, 0.21), Color(0.42, 0.35, 0.28), Color(0.28, 0.30, 0.31)]

var neon_sign_materials: Array[StandardMaterial3D] = []
var neon_sign_clock := 0.0

func _process(delta: float) -> void:
	neon_sign_clock += delta
	for index in range(neon_sign_materials.size()):
		var material := neon_sign_materials[index]
		if is_instance_valid(material):
			material.emission_energy_multiplier = 1.12 + 0.07 * sin(neon_sign_clock * 2.2 + float(index) * 1.7)

func _ready() -> void:
	_build_shop_fronts()
	_build_windows()
	_build_street_lights()
	_build_cover_props()
	_build_mission_landmark()
	_build_cafe_interior()
	_build_cafe_supply_pickups()
	_build_cairo_detail_pass()
	_build_street_life_pass()
	_build_road_surface_details()
	_build_street_signage()

func _mat(color: Color, roughness := 0.82, emission := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = roughness
	if emission > 0.0:
		m.emission_enabled = true
		m.emission = color
		m.emission_energy_multiplier = emission
	return m

func _box(parent: Node3D, name: String, pos: Vector3, size: Vector3, material: Material, collision := false) -> MeshInstance3D:
	var mesh := MeshInstance3D.new()
	mesh.name = name
	var shape := BoxMesh.new()
	shape.size = size
	mesh.mesh = shape
	mesh.position = pos
	mesh.material_override = material
	parent.add_child(mesh)
	if collision:
		var body := StaticBody3D.new()
		body.name = name + "_Collision"
		var cs := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = size
		cs.shape = box
		body.position = pos
		body.add_child(cs)
		parent.add_child(body)
	return mesh

func _build_shop_fronts() -> void:
	for side in [-1.0, 1.0]:
		for i in range(4):
			var z := -25.0 + i * 12.0
			var x: float = float(side) * 8.0
			var facade := Node3D.new()
			facade.name = "ShopFront_%s_%02d" % [str(side), i]
			facade.position = Vector3(x, 0, z)
			add_child(facade)
			var wall_mat := _mat(PLASTER[i % PLASTER.size()])
			_box(facade, "Facade", Vector3.ZERO, Vector3(2.0, 5.5, 9.5), wall_mat, true)
			var sign_mat := _mat(WARM if i % 2 == 0 else COOL, 0.35, 1.6)
			_box(facade, "ArabicShopSign", Vector3(-side * 1.08, 2.65, 0), Vector3(0.12, 0.62, 4.8), sign_mat)
			var shop_names := ["MARKET", "MOBILE", "GRILL", "PHARMACY"]
			var sign_text := Label3D.new()
			sign_text.name = "ShopSignText"
			sign_text.text = shop_names[i]
			sign_text.position = Vector3(-side * 1.16, 2.64, 0)
			sign_text.rotation_degrees.y = 90.0 if side < 0.0 else -90.0
			sign_text.font_size = 42
			sign_text.pixel_size = 0.009
			sign_text.modulate = Color(1.0, 0.9, 0.72)
			sign_text.outline_size = 6
			sign_text.outline_modulate = Color(0.07, 0.045, 0.025)
			facade.add_child(sign_text)
			var neon_color := Color(1.0, 0.34, 0.12) if i % 2 == 0 else Color(0.10, 0.68, 1.0)
			var neon_material := _mat(neon_color, 0.24, 1.12)
			neon_material.emission_enabled = true
			neon_material.emission = neon_color
			neon_sign_materials.append(neon_material)
			var neon_panel := _box(facade, "NeonOpenPanel", Vector3(-side * 1.10, 3.16, 2.05), Vector3(0.07, 0.20, 0.78), neon_material)
			neon_panel.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			var neon_text := Label3D.new()
			neon_text.name = "NeonOpenText"
			neon_text.text = "OPEN"
			neon_text.position = Vector3(-side * 1.15, 3.16, 2.05)
			neon_text.rotation_degrees.y = 90.0 if side < 0.0 else -90.0
			neon_text.font_size = 22
			neon_text.pixel_size = 0.006
			neon_text.modulate = Color(1.0, 0.92, 0.78)
			neon_text.outline_size = 3
			neon_text.outline_modulate = Color(0.025, 0.025, 0.04)
			facade.add_child(neon_text)
			# Fabric shop awning with alternating sun-faded stripes.
			var awning_mat_a := _mat(Color(0.55, 0.16, 0.09), 0.9)
			var awning_mat_b := _mat(Color(0.82, 0.72, 0.56), 0.92)
			_box(facade, "ShopAwningFrame", Vector3(-side * 1.32, 2.12, 1.55), Vector3(0.82, 0.12, 2.85), wall_mat)
			for stripe in range(7):
				_box(facade, "AwningStripe_%02d" % stripe, Vector3(-side * 1.42, 2.02, 0.28 + float(stripe) * 0.42), Vector3(0.62, 0.08, 0.38), awning_mat_a if stripe % 2 == 0 else awning_mat_b)
			for support_z in [-0.05, 3.15]:
				_box(facade, "AwningSupport_%s" % str(support_z), Vector3(-side * 1.2, 2.0, support_z), Vector3(0.08, 0.72, 0.08), _mat(Color(0.18, 0.17, 0.15), 0.8))
			var shutter := _mat(Color(0.12, 0.14, 0.16), 0.58)
			_box(facade, "RollerShutter", Vector3(-side * 1.12, 1.0, -1.55), Vector3(0.08, 2.0, 2.5), shutter)
			for slat in range(7):
				_box(facade, "ShutterSlat_%02d" % slat, Vector3(-side * 1.17, 0.28 + float(slat) * 0.23, -1.55), Vector3(0.025, 0.025, 2.42), _mat(Color(0.23, 0.25, 0.27), 0.7))
			var glass := _mat(Color(0.06, 0.13, 0.18, 0.78), 0.12)
			_box(facade, "ShopWindow", Vector3(-side * 1.13, 1.45, 1.55), Vector3(0.06, 1.7, 2.6), glass)

func _build_windows() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 17017
	for side in [-1.0, 1.0]:
		for building_index in range(5):
			for floor_index in range(2, 5):
				for window_index in range(3):
					var z := -31.0 + building_index * 12.0 + window_index * 2.6
					var x: float = float(side) * 13.1
					var lit := rng.randf() > 0.48
					var c := Color(1.0, 0.66, 0.32) if lit else Color(0.035, 0.055, 0.075)
					var material := _mat(c, 0.22, 0.7 if lit else 0.0)
					_box(self, "Window_%s_%d_%d_%d" % [str(side), building_index, floor_index, window_index], Vector3(x, floor_index * 2.45, z), Vector3(0.08, 1.05, 1.35), material)

func _build_street_lights() -> void:
	for side in [-1.0, 1.0]:
		for i in range(3):
			var lamp := Node3D.new()
			lamp.name = "StreetLamp"
			lamp.position = Vector3(side * 5.7, 0, -28.0 + i * 27.0)
			add_child(lamp)
			_box(lamp, "Pole", Vector3(0, 3.0, 0), Vector3(0.13, 6.0, 0.13), _mat(Color(0.12, 0.13, 0.15), 0.42))
			_box(lamp, "Arm", Vector3(-side * 0.55, 5.85, 0), Vector3(1.15, 0.12, 0.12), _mat(Color(0.12, 0.13, 0.15)))
			_box(lamp, "LampGlow", Vector3(-side * 1.0, 5.72, 0), Vector3(0.5, 0.16, 0.42), _mat(WARM, 0.25, 2.0))
			var light := OmniLight3D.new()
			light.position = Vector3(-side * 1.0, 5.45, 0)
			light.light_color = WARM
			light.light_energy = 1.0
			light.omni_range = 9.0
			lamp.add_child(light)

func _build_cover_props() -> void:
	var crate_mat := _mat(Color(0.19, 0.22, 0.23), 0.88)
	var dumpster_mat := _mat(Color(0.10, 0.20, 0.17), 0.7)
	for i in range(5):
		var z := -18.0 + i * 13.0
		_box(self, "StreetCoverCrate_%d" % i, Vector3(-3.5, 0.65, z), Vector3(1.3, 1.3, 1.3), crate_mat, true)
		if i % 2 == 0:
			_box(self, "Dumpster_%d" % i, Vector3(3.7, 0.7, z - 4.0), Vector3(1.5, 1.4, 2.1), dumpster_mat, true)

func _build_mission_landmark() -> void:
	var arch := Node3D.new()
	arch.name = "LastNightCafe_Landmark"
	arch.position = Vector3(0, 0, -48)
	add_child(arch)
	_box(arch, "CafeSign", Vector3(0, 3.1, 0), Vector3(7.0, 0.75, 0.18), _mat(Color(0.8, 0.23, 0.08), 0.35, 1.4))
	var cafe_title := Label3D.new()
	cafe_title.name = "CafeTitle"
	cafe_title.text = "LAST NIGHT CAFE"
	cafe_title.position = Vector3(0, 3.08, 0.105)
	cafe_title.font_size =  48
	cafe_title.pixel_size = 0.008
	cafe_title.modulate = Color(1.0, 0.82, 0.58)
	cafe_title.outline_size = 8
	cafe_title.outline_modulate = Color(0.12, 0.025, 0.015)
	arch.add_child(cafe_title)
	_box(arch, "CafeDoorLeft", Vector3(-1.3, 1.1, 0), Vector3(1.0, 2.2, 0.18), _mat(Color(0.08, 0.10, 0.12), 0.35))
	_box(arch, "CafeDoorRight", Vector3(1.3, 1.1, 0), Vector3(1.0, 2.2, 0.18), _mat(Color(0.08, 0.10, 0.12), 0.35))


func _build_cairo_detail_pass() -> void:
	# Reuse a small material palette so the extra street dressing stays inexpensive.
	var concrete := _mat(Color(0.29, 0.27, 0.24), 0.94)
	var metal := _mat(Color(0.075, 0.085, 0.09), 0.48, 0.0)
	var fabric_red := _mat(Color(0.48, 0.095, 0.045), 0.88)
	var fabric_green := _mat(Color(0.12, 0.29, 0.19), 0.9)
	var ac_mat := _mat(Color(0.68, 0.67, 0.61), 0.72)
	var warm_glass := _mat(Color(0.72, 0.40, 0.18), 0.2, 0.35)

	# Sidewalk kerbs and broken paving slabs frame the combat lane.
	for side in [-1.0, 1.0]:
		_box(self, "RaisedKerb_%s" % str(side), Vector3(side * 6.25, 0.12, -25.0), Vector3(0.22, 0.24, 72.0), concrete)
		for i in range(18):
			var z := -59.0 + float(i) * 4.0
			var slab := _box(self, "SidewalkSlab_%s_%02d" % [str(side), i], Vector3(side * 7.0, 0.035, z), Vector3(1.15, 0.07, 3.75), concrete)
			slab.material_override = concrete

	# Shop awnings, metal frames, external AC units and balconies give facades scale.
	for side in [-1.0, 1.0]:
		for i in range(4):
			var z := -25.0 + float(i) * 12.0
			var x: float = side * 6.85
			var awning_color: Material = fabric_red if i % 2 == 0 else fabric_green
			_box(self, "ShopAwning_%s_%02d" % [str(side), i], Vector3(x, 2.15, z), Vector3(0.48, 0.12, 4.2), awning_color)
			for post in [-1.0, 1.0]:
				_box(self, "AwningSupport_%s_%02d_%s" % [str(side), i, str(post)], Vector3(side * 6.58, 1.55, z + post * 1.95), Vector3(0.07, 1.25, 0.07), metal)
			_box(self, "ACUnit_%s_%02d" % [str(side), i], Vector3(side * 12.15, 3.0 + float(i % 2) * 2.4, z + 2.2), Vector3(0.72, 0.48, 0.62), ac_mat)
			_box(self, "ACVent_%s_%02d" % [str(side), i], Vector3(side * 11.77, 3.0 + float(i % 2) * 2.4, z + 2.2), Vector3(0.025, 0.30, 0.34), metal)

	# Repeated balcony rails and concrete ledges along upper floors.
	for side in [-1.0, 1.0]:
		for building_index in range(5):
			var z := -31.0 + float(building_index) * 12.0
			for floor_index in [2, 3]:
				var y := float(floor_index) * 2.45 - 0.62
				_box(self, "BalconySlab_%s_%d_%d" % [str(side), building_index, floor_index], Vector3(side * 13.0, y, z), Vector3(0.72, 0.13, 5.2), concrete)
				_box(self, "BalconyTopRail_%s_%d_%d" % [str(side), building_index, floor_index], Vector3(side * 13.0, y + 0.72, z), Vector3(0.07, 0.07, 5.2), metal)
				for post_index in range(7):
					var rail_z := z - 2.45 + float(post_index) * 0.82
					_box(self, "BalconyPost_%s_%d_%d_%d" % [str(side), building_index, floor_index, post_index], Vector3(side * 13.0, y + 0.38, rail_z), Vector3(0.055, 0.72, 0.055), metal)

	# Rooftop water tanks and satellite dishes establish a recognizable Cairo skyline.
	for side in [-1.0, 1.0]:
		for i in range(3):
			var rooftop := Node3D.new()
			rooftop.name = "CairoRooftopDetails_%s_%d" % [str(side), i]
			rooftop.position = Vector3(side * 14.0, 8.5 + float(i % 2) * 2.5, -30.0 + float(i) * 24.0)
			add_child(rooftop)
			var tank := MeshInstance3D.new()
			tank.name = "WaterTank"
			var cylinder := CylinderMesh.new()
			cylinder.top_radius = 0.48
			cylinder.bottom_radius = 0.48
			cylinder.height = 1.05
			tank.mesh = cylinder
			tank.position.y = 0.58
			tank.material_override = ac_mat
			rooftop.add_child(tank)
			var dish := MeshInstance3D.new()
			dish.name = "SatelliteDish"
			var dish_mesh := CylinderMesh.new()
			dish_mesh.top_radius = 0.0
			dish_mesh.bottom_radius = 0.48
			dish_mesh.height = 0.08
			dish.mesh = dish_mesh
			dish.position = Vector3(0.75, 0.35, 0.0)
			dish.rotation_degrees.z = 90.0
			dish.material_override = metal
			rooftop.add_child(dish)

	# A few warm interior lights make shop windows feel occupied at night.
	for side in [-1.0, 1.0]:
		for i in range(4):
			var glow := _box(self, "ShopInteriorGlow_%s_%d" % [str(side), i], Vector3(side * 7.88, 1.45, -25.0 + float(i) * 12.0 + 1.55), Vector3(0.025, 1.25, 1.9), warm_glass)
			glow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _build_street_life_pass() -> void:
	var asphalt_mark := _mat(Color(0.72, 0.64, 0.48), 0.96)
	var rubber := _mat(Color(0.035, 0.04, 0.045), 0.98)
	var painted_metal := _mat(Color(0.78, 0.58, 0.18), 0.72)
	var wire_mat := _mat(Color(0.045, 0.05, 0.055), 0.68)
	var bag_mat := _mat(Color(0.075, 0.12, 0.085), 0.98)
	var stone := _mat(Color(0.38, 0.34, 0.29), 0.98)

	# Faded lane dashes and a worn pedestrian crossing make the road readable.
	for i in range(9):
		var z := -56.0 + float(i) * 8.0
		var dash := _box(self, "FadedLaneDash_%02d" % i, Vector3(0, 0.018, z), Vector3(0.12, 0.035, 3.0), asphalt_mark)
		dash.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for i in range(7):
		var stripe := _box(self, "CrosswalkStripe_%02d" % i, Vector3(-2.7 + float(i) * 0.9, 0.025, -8.0), Vector3(0.52, 0.035, 2.1), asphalt_mark)
		stripe.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	# Short protective bollards protect shopfronts without blocking the combat route.
	for side in [-1.0, 1.0]:
		for i in range(8):
			var z := -53.0 + float(i) * 7.0
			var post := _box(self, "StreetBollard_%s_%02d" % [str(side), i], Vector3(side * 5.85, 0.48, z), Vector3(0.22, 0.96, 0.22), painted_metal)
			post.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			_box(self, "BollardBase_%s_%02d" % [str(side), i], Vector3(side * 5.85, 0.12, z), Vector3(0.42, 0.24, 0.42), stone)

	# Utility cables are thin cylinders between existing street-light positions.
	for side in [-1.0, 1.0]:
		for i in range(2):
			var start := Vector3(side * 5.7, 6.15, -28.0 + float(i) * 27.0)
			var finish := Vector3(side * 5.7, 6.15, -1.0 + float(i) * 27.0)
			var cable := MeshInstance3D.new()
			cable.name = "OverheadUtilityCable_%s_%d" % [str(side), i]
			var cable_mesh := CylinderMesh.new()
			cable_mesh.top_radius = 0.018
			cable_mesh.bottom_radius = 0.018
			cable_mesh.height = start.distance_to(finish)
			cable.mesh = cable_mesh
			cable.position = (start + finish) * 0.5
			cable.basis = Basis(Quaternion(Vector3.UP, (finish - start).normalized()))
			cable.material_override = wire_mat
			cable.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(cable)

	# Small street-side clutter: tied refuse bags and rough stone piles.
	for i in range(6):
		var side := -1.0 if i % 2 == 0 else 1.0
		var z := -45.0 + float(i) * 14.0
		var bag := MeshInstance3D.new()
		bag.name = "StreetRefuseBag_%02d" % i
		var bag_mesh := SphereMesh.new()
		bag_mesh.radius = 0.34
		bag_mesh.height = 0.62
		bag.mesh = bag_mesh
		bag.position = Vector3(side * 6.75, 0.32, z)
		bag.scale = Vector3(1.0, 0.82, 1.25)
		bag.material_override = bag_mat
		bag.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(bag)
		var rubble := _box(self, "CurbStone_%02d" % i, Vector3(side * 6.45, 0.12, z + 1.0), Vector3(0.36, 0.22, 0.42), stone)
		rubble.rotation.y = float(i) * 0.37
		rubble.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	# A few parked scooters add scale and visual storytelling, kept as low-poly props.
	for i in range(2):
		var scooter := Node3D.new()
		scooter.name = "ParkedScooter_%02d" % i
		scooter.position = Vector3(-5.25 if i == 0 else 5.25, 0.0, -39.0 + float(i) * 34.0)
		add_child(scooter)
		var body := _box(scooter, "ScooterBody", Vector3(0, 0.62, 0), Vector3(0.38, 0.42, 1.25), painted_metal)
		body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var seat := _box(scooter, "ScooterSeat", Vector3(0, 0.91, 0.12), Vector3(0.34, 0.12, 0.62), rubber)
		seat.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var lamp_mat := _mat(Color(0.92, 0.78, 0.48), 0.32, true)
		var lamp := _box(scooter, "ScooterHeadlamp", Vector3(0, 0.68, -0.64), Vector3(0.22, 0.16, 0.045), lamp_mat)
		lamp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var rear_lamp := _box(scooter, "ScooterRearLamp", Vector3(0, 0.68, 0.64), Vector3(0.16, 0.12, 0.04), _mat(Color(0.62, 0.08, 0.055), 0.4))
		rear_lamp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for mirror_side in [-1.0, 1.0]:
			var mirror_stem := _box(scooter, "MirrorStem_%s" % str(mirror_side), Vector3(mirror_side * 0.2, 1.13, -0.36), Vector3(0.035, 0.34, 0.035), rubber)
			mirror_stem.rotation_degrees.z = mirror_side * -18.0
			mirror_stem.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			var mirror := _box(scooter, "Mirror_%s" % str(mirror_side), Vector3(mirror_side * 0.25, 1.29, -0.36), Vector3(0.16, 0.12, 0.045), painted_metal)
			mirror.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		# Mechanical finish: exposed fork, footboards, exhaust and hub details.
		for fork_x in [-0.13, 0.13]:
			var fork := MeshInstance3D.new()
			fork.name = "ScooterFrontFork_%s" % str(fork_x)
			var fork_mesh := CylinderMesh.new()
			fork_mesh.top_radius = 0.035
			fork_mesh.bottom_radius = 0.045
			fork_mesh.height = 0.62
			fork.mesh = fork_mesh
			fork.position = Vector3(fork_x, 0.56, -0.42)
			fork.rotation_degrees.z = 8.0
			fork.material_override = painted_metal
			fork.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			scooter.add_child(fork)
		var footboard := _box(scooter, "ScooterFootboard", Vector3(0, 0.39, 0.12), Vector3(0.48, 0.08, 0.64), rubber)
		footboard.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var exhaust := MeshInstance3D.new()
		exhaust.name = "ScooterExhaust"
		var exhaust_mesh := CylinderMesh.new()
		exhaust_mesh.top_radius = 0.075
		exhaust_mesh.bottom_radius = 0.095
		exhaust_mesh.height = 0.72
		exhaust.mesh = exhaust_mesh
		exhaust.position = Vector3(0.24, 0.38, 0.35)
		exhaust.rotation_degrees.z = 90.0
		exhaust.material_override = _mat(Color(0.19, 0.20, 0.21), 0.28, 0.0)
		exhaust.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		scooter.add_child(exhaust)
		var plate := _box(scooter, "ScooterRegistrationPlate", Vector3(0, 0.56, 0.69), Vector3(0.28, 0.18, 0.025), _mat(Color(0.78, 0.76, 0.66), 0.78))
		plate.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for indicator_side in [-1.0, 1.0]:
			var indicator := _box(scooter, "ScooterIndicator_%s" % str(indicator_side), Vector3(indicator_side * 0.22, 0.72, -0.57), Vector3(0.075, 0.055, 0.055), _mat(Color(1.0, 0.48, 0.08), 0.24, 0.7))
			indicator.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for wheel_z in [-0.43, 0.43]:
			var wheel := MeshInstance3D.new()
			wheel.name = "ScooterWheel"
			var wheel_mesh := CylinderMesh.new()
			wheel_mesh.top_radius = 0.25
			wheel_mesh.bottom_radius = 0.25
			wheel_mesh.height = 0.13
			wheel.mesh = wheel_mesh
			wheel.rotation_degrees.z = 90.0
			wheel.position = Vector3(0, 0.25, wheel_z)
			wheel.material_override = rubber
			wheel.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			scooter.add_child(wheel)



func _build_street_signage() -> void:
	var pole_mat := _mat(Color(0.19, 0.21, 0.22), 0.72)
	var sign_blue := _mat(Color(0.035, 0.19, 0.34), 0.68)
	var sign_white := _mat(Color(0.88, 0.86, 0.78), 0.82)
	var sign_red := _mat(Color(0.68, 0.07, 0.045), 0.72)

	# Street-name boards at the two ends of the playable block.
	for i in range(2):
		var sign := Node3D.new()
		sign.name = "CairoStreetSign_%02d" % i
		sign.position = Vector3(-7.25 if i == 0 else 7.25, 0.0, -48.0 if i == 0 else 43.0)
		add_child(sign)
		_box(sign, "SignPole", Vector3(0, 2.0, 0), Vector3(0.12, 4.0, 0.12), pole_mat)
		_box(sign, "SignBoard", Vector3(0, 3.48, 0), Vector3(1.55, 0.58, 0.12), sign_blue)
		var title := Label3D.new()
		title.name = "StreetName"
		title.text = "CAIRO STREET"
		title.font_size =  36
		title.pixel_size = 0.006
		title.position = Vector3(0, 3.48, -0.071)
		title.modulate = Color(0.96, 0.94, 0.86)
		title.outline_size = 3
		sign.add_child(title)

	# A compact stop sign and a pedestrian signal give the crossing a clear visual cue.
	var stop := Node3D.new()
	stop.name = "StreetStopSign"
	stop.position = Vector3(-6.95, 0.0, -10.0)
	add_child(stop)
	_box(stop, "StopPole", Vector3(0, 1.35, 0), Vector3(0.09, 2.7, 0.09), pole_mat)
	_box(stop, "StopPlate", Vector3(0, 2.48, 0), Vector3(0.78, 0.68, 0.12), sign_red)
	var stop_text := Label3D.new()
	stop_text.name = "StopText"
	stop_text.text = "STOP"
	stop_text.font_size = 28
	stop_text.pixel_size = 0.006
	stop_text.position = Vector3(0, 2.48, -0.071)
	stop_text.modulate = Color.WHITE
	stop_text.outline_size = 2
	stop.add_child(stop_text)

	var pedestrian_signal := Node3D.new()
	pedestrian_signal.name = "PedestrianSignal"
	pedestrian_signal.position = Vector3(6.92, 0.0, -9.6)
	add_child(pedestrian_signal)
	_box(pedestrian_signal, "SignalPole", Vector3(0, 1.45, 0), Vector3(0.09, 2.9, 0.09), pole_mat)
	_box(pedestrian_signal, "SignalHousing", Vector3(0, 2.72, 0), Vector3(0.42, 0.86, 0.22), pole_mat)
	_box(pedestrian_signal, "SignalRedLens", Vector3(0, 2.94, -0.12), Vector3(0.2, 0.2, 0.035), sign_red)
	_box(pedestrian_signal, "SignalGreenLens", Vector3(0, 2.49, -0.12), Vector3(0.2, 0.2, 0.035), _mat(Color(0.08, 0.38, 0.16), 0.4, 0.7))


func _build_road_surface_details() -> void:
	var iron := _mat(Color(0.12, 0.13, 0.14), 0.76)
	var iron_edge := _mat(Color(0.24, 0.25, 0.24), 0.82)
	var worn_paint := _mat(Color(0.56, 0.48, 0.34), 0.96)
	var asphalt_patch := _mat(Color(0.075, 0.082, 0.086), 0.99)

	# Recessed-looking drain grates along both curbs, built from a shared low-cost palette.
	for side in [-1.0, 1.0]:
		for i in range(4):
			var z := -49.0 + float(i) * 17.0
			var drain := Node3D.new()
			drain.name = "RoadDrain_%s_%02d" % ["Left" if side < 0.0 else "Right", i]
			drain.position = Vector3(side * 5.95, 0.045, z)
			add_child(drain)
			_box(drain, "DrainFrame", Vector3.ZERO, Vector3(0.48, 0.07, 1.15), iron_edge)
			_box(drain, "DrainDarkInset", Vector3(0, 0.04, 0), Vector3(0.39, 0.025, 1.04), iron)
			for bar in range(7):
				_box(drain, "DrainBar_%02d" % bar, Vector3(0, 0.065, -0.45 + float(bar) * 0.15), Vector3(0.34, 0.035, 0.045), iron_edge)

	# Manhole covers and subtle patch repairs break up the otherwise uniform asphalt.
	for i in range(3):
		var z := -42.0 + float(i) * 29.0
		var cover := MeshInstance3D.new()
		cover.name = "RoadManhole_%02d" % i
		var cover_mesh := CylinderMesh.new()
		cover_mesh.top_radius = 0.56
		cover_mesh.bottom_radius = 0.56
		cover_mesh.height = 0.055
		cover.mesh = cover_mesh
		cover.position = Vector3(1.8 if i % 2 == 0 else -1.8, 0.035, z)
		cover.material_override = iron_edge
		cover.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(cover)
		for mark in range(4):
			_box(self, "ManholeGrip_%02d_%02d" % [i, mark], Vector3(cover.position.x - 0.24 + float(mark) * 0.16, 0.069, z), Vector3(0.07, 0.018, 0.025), iron)
		var patch := _box(self, "AsphaltRepairPatch_%02d" % i, Vector3(-0.65 if i % 2 == 0 else 0.65, 0.012, z + 3.0), Vector3(1.25, 0.018, 2.4), asphalt_patch)
		patch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	# Tactile warning pads at both ends of the pedestrian crossing.
	var tactile_mat := _mat(Color(0.62, 0.48, 0.27), 0.94)
	for side in [-1.0, 1.0]:
		var pad := Node3D.new()
		pad.name = "CrosswalkTactilePad_%s" % ["Left" if side < 0.0 else "Right"]
		pad.position = Vector3(side * 6.82, 0.035, -8.0)
		add_child(pad)
		_box(pad, "TactileBase", Vector3.ZERO, Vector3(1.05, 0.045, 2.15), iron_edge)
		for row in range(4):
			for column in range(5):
				_box(pad, "TactileDot_%02d_%02d" % [row, column], Vector3(-0.38 + float(column) * 0.19, 0.09, -0.78 + float(row) * 0.52), Vector3(0.075, 0.075, 0.075), tactile_mat)

	# Faded curb paint appears in short, irregular sections rather than a perfect stripe.
	for side in [-1.0, 1.0]:
		for i in range(10):
			if i % 3 == 1:
				continue
			var z := -57.0 + float(i) * 6.2
			var paint := _box(self, "WornKerbPaint_%s_%02d" % [str(side), i], Vector3(side * 6.24, 0.252, z), Vector3(0.018, 0.018, 2.8), worn_paint)
			paint.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _build_cafe_interior() -> void:
	# Enterable combat-ready cafe room directly behind the existing street landmark.
	# The street-facing side stays open so the player can walk in from the road.
	var plaster := _mat(Color(0.36, 0.29, 0.23), 0.92)
	var floor_mat := _mat(Color(0.16, 0.14, 0.12), 0.96)
	var dark_wood := _mat(Color(0.16, 0.075, 0.035), 0.68)
	var brass := _mat(Color(0.52, 0.32, 0.12), 0.36, 0.18)
	var fabric := _mat(Color(0.34, 0.075, 0.045), 0.94)
	var warm_glow := _mat(Color(1.0, 0.48, 0.18), 0.28, 1.8)

	var room := Node3D.new()
	room.name = "LastNightCafe_Interior"
	room.position = Vector3(0, 0, -48.0)
	add_child(room)

	# Eight-by-twelve-metre room with an open entrance facing the street.
	_box(room, "CafeFloor", Vector3(0, 0.09, -6.0), Vector3(8.4, 0.18, 12.0), floor_mat, true)
	_box(room, "CafeLeftWall", Vector3(-4.25, 1.85, -6.0), Vector3(0.25, 3.7, 12.0), plaster, true)
	_box(room, "CafeRightWall", Vector3(4.25, 1.85, -6.0), Vector3(0.25, 3.7, 12.0), plaster, true)
	_box(room, "CafeBackWall", Vector3(0, 1.85, -12.0), Vector3(8.5, 3.7, 0.25), plaster, true)
	_box(room, "CafeCeilingBeam", Vector3(0, 3.65, -6.0), Vector3(8.2, 0.18, 11.8), dark_wood)

	# Service counter and back-bar shelves.
	_box(room, "CafeServiceCounter", Vector3(0, 0.62, -10.2), Vector3(4.2, 1.05, 0.82), dark_wood, true)
	_box(room, "CafeCounterTop", Vector3(0, 1.18, -10.2), Vector3(4.45, 0.12, 0.96), brass)
	for shelf in range(3):
		_box(room, "CafeBackBarShelf_%d" % shelf, Vector3(0, 1.65 + float(shelf) * 0.48, -11.72), Vector3(3.6, 0.08, 0.42), dark_wood)
	for bottle in range(7):
		var bottle_mat := _mat([Color(0.12, 0.28, 0.19), Color(0.38, 0.16, 0.06), Color(0.16, 0.22, 0.34)][bottle % 3], 0.28)
		var bottle_mesh := MeshInstance3D.new()
		bottle_mesh.name = "CafeBottle_%02d" % bottle
		var bottle_shape := CylinderMesh.new()
		bottle_shape.top_radius = 0.07
		bottle_shape.bottom_radius = 0.10
		bottle_shape.height = 0.34
		bottle_mesh.mesh = bottle_shape
		bottle_mesh.position = Vector3(-1.45 + float(bottle) * 0.48, 1.42 + float(bottle % 2) * 0.48, -11.55)
		bottle_mesh.material_override = bottle_mat
		room.add_child(bottle_mesh)

	# Two tables with chairs form cover without blocking the central combat lane.
	for table_index in range(2):
		var x := -2.35 if table_index == 0 else 2.35
		var z := -5.0 if table_index == 0 else -7.5
		var table := Node3D.new()
		table.name = "CafeTable_%d" % table_index
		table.position = Vector3(x, 0, z)
		room.add_child(table)
		_box(table, "TableTop", Vector3(0, 0.92, 0), Vector3(1.55, 0.14, 1.25), dark_wood, true)
		for leg_x in [-0.58, 0.58]:
			for leg_z in [-0.44, 0.44]:
				_box(table, "TableLeg_%s_%s" % [str(leg_x), str(leg_z)], Vector3(leg_x, 0.45, leg_z), Vector3(0.11, 0.9, 0.11), brass)
		for chair_index in range(2):
			var chair_z := -1.05 if chair_index == 0 else 1.05
			_box(table, "ChairSeat_%d" % chair_index, Vector3(0, 0.48, chair_z), Vector3(0.68, 0.12, 0.68), fabric, true)
			_box(table, "ChairBack_%d" % chair_index, Vector3(0, 0.95, chair_z + (0.28 if chair_index == 0 else -0.28)), Vector3(0.68, 0.82, 0.12), fabric)

	# Wall-mounted framed artwork and warm pendant lights create a readable interior.
	for side in [-1.0, 1.0]:
		for frame_index in range(2):
			_box(room, "CafeWallFrame_%s_%d" % [str(side), frame_index], Vector3(side * 4.08, 2.35, -3.0 - float(frame_index) * 3.8), Vector3(0.07, 0.95, 1.35), brass)
			_box(room, "CafeWallArt_%s_%d" % [str(side), frame_index], Vector3(side * 4.025, 2.35, -3.0 - float(frame_index) * 3.8), Vector3(0.035, 0.78, 1.18), dark_wood)
	for light_index in range(3):
		var pendant := Node3D.new()
		pendant.name = "CafePendant_%d" % light_index
		pendant.position = Vector3(-2.5 + float(light_index) * 2.5, 3.35, -3.0 - float(light_index % 2) * 3.0)
		room.add_child(pendant)
		_box(pendant, "PendantShade", Vector3(0, -0.22, 0), Vector3(0.48, 0.22, 0.48), brass)
		var glow := OmniLight3D.new()
		glow.name = "PendantLight"
		glow.position.y = -0.42
		glow.light_color = Color(1.0, 0.58, 0.32)
		glow.light_energy = 0.72
		glow.omni_range = 6.5
		pendant.add_child(glow)

	# A service doorway on the right wall creates a secondary tactical sightline.
	_box(room, "KitchenDoorFrameTop", Vector3(4.06, 2.15, -9.4), Vector3(0.22, 0.18, 1.45), brass)
	_box(room, "KitchenDoorFrameFront", Vector3(4.06, 1.1, -10.05), Vector3(0.22, 2.1, 0.18), brass)
	_box(room, "KitchenDoorFrameBack", Vector3(4.06, 1.1, -8.75), Vector3(0.22, 2.1, 0.18), brass)


func _build_cafe_supply_pickups() -> void:
	var ammo_mat := _mat(Color(0.19, 0.27, 0.16), 0.82)
	var metal_mat := _mat(Color(0.42, 0.39, 0.31), 0.48)
	var medical_mat := _mat(Color(0.78, 0.78, 0.72), 0.72)
	var red_mat := _mat(Color(0.72, 0.045, 0.045), 0.45, 0.22)
	var room := get_node_or_null("LastNightCafe_Interior") as Node3D
	if room == null:
		return

	# Supplies are physical, touch-triggered pickups placed off the central combat lane.
	var ammo_pickup := Area3D.new()
	ammo_pickup.name = "CafeAmmoPickup"
	ammo_pickup.position = Vector3(-3.0, 0.72, -3.4)
	ammo_pickup.add_to_group("gameplay_pickup")
	ammo_pickup.set_meta("pickup_type", "ammo")
	ammo_pickup.set_meta("pickup_amount", 30)
	var ammo_visual := MeshInstance3D.new()
	ammo_visual.name = "AmmoCrateVisual"
	var ammo_box := BoxMesh.new()
	ammo_box.size = Vector3(0.72, 0.62, 0.62)
	ammo_visual.mesh = ammo_box
	ammo_visual.material_override = ammo_mat
	ammo_pickup.add_child(ammo_visual)
	var ammo_band := MeshInstance3D.new()
	ammo_band.name = "AmmoCrateBand"
	var band_mesh := BoxMesh.new()
	band_mesh.size = Vector3(0.76, 0.12, 0.66)
	ammo_band.mesh = band_mesh
	ammo_band.position.y = 0.08
	ammo_band.material_override = metal_mat
	ammo_pickup.add_child(ammo_band)
	var ammo_area_shape := CollisionShape3D.new()
	ammo_area_shape.name = "AmmoPickupCollision"
	var ammo_sphere := SphereShape3D.new()
	ammo_sphere.radius = 1.15
	ammo_area_shape.shape = ammo_sphere
	ammo_pickup.add_child(ammo_area_shape)
	room.add_child(ammo_pickup)

	var medkit_pickup := Area3D.new()
	medkit_pickup.name = "CafeMedkitPickup"
	medkit_pickup.position = Vector3(3.0, 0.72, -8.4)
	medkit_pickup.add_to_group("gameplay_pickup")
	medkit_pickup.set_meta("pickup_type", "medkit")
	medkit_pickup.set_meta("pickup_amount", 35)
	var medkit_visual := MeshInstance3D.new()
	medkit_visual.name = "MedkitCaseVisual"
	var medkit_box := BoxMesh.new()
	medkit_box.size = Vector3(0.68, 0.48, 0.58)
	medkit_visual.mesh = medkit_box
	medkit_visual.material_override = medical_mat
	medkit_pickup.add_child(medkit_visual)
	var cross_vertical := MeshInstance3D.new()
	cross_vertical.name = "MedicalCrossVertical"
	var cross_v_mesh := BoxMesh.new()
	cross_v_mesh.size = Vector3(0.13, 0.34, 0.035)
	cross_vertical.mesh = cross_v_mesh
	cross_vertical.position = Vector3(0, 0.02, -0.302)
	cross_vertical.material_override = red_mat
	medkit_pickup.add_child(cross_vertical)
	var cross_horizontal := MeshInstance3D.new()
	cross_horizontal.name = "MedicalCrossHorizontal"
	var cross_h_mesh := BoxMesh.new()
	cross_h_mesh.size = Vector3(0.34, 0.13, 0.035)
	cross_horizontal.mesh = cross_h_mesh
	cross_horizontal.position = Vector3(0, 0.02, -0.302)
	cross_horizontal.material_override = red_mat
	medkit_pickup.add_child(cross_horizontal)
	var medkit_area_shape := CollisionShape3D.new()
	medkit_area_shape.name = "MedkitPickupCollision"
	var medkit_sphere := SphereShape3D.new()
	medkit_sphere.radius = 1.15
	medkit_area_shape.shape = medkit_sphere
	medkit_pickup.add_child(medkit_area_shape)
	room.add_child(medkit_pickup)
