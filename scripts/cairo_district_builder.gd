extends Node3D
## Procedural first playable Cairo downtown blockout for CAIRO SHADOWS.
## All geometry is generated from primitive meshes so the prototype needs no paid assets.

const WARM := Color(1.0, 0.55, 0.22)
const COOL := Color(0.12, 0.55, 0.95)
const PLASTER := [Color(0.34, 0.27, 0.21), Color(0.42, 0.35, 0.28), Color(0.28, 0.30, 0.31)]

func _ready() -> void:
	_build_shop_fronts()
	_build_windows()
	_build_street_lights()
	_build_cover_props()
	_build_mission_landmark()
	_build_cairo_detail_pass()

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
			var shutter := _mat(Color(0.12, 0.14, 0.16), 0.58)
			_box(facade, "RollerShutter", Vector3(-side * 1.12, 1.0, -1.55), Vector3(0.08, 2.0, 2.5), shutter)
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
