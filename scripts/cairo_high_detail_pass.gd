extends Node3D
## High-detail Cairo facade and street dressing pass.
## Additive visual geometry only: no gameplay collision or navigation changes.

const PLASTER_A := Color(0.42, 0.34, 0.26)
const PLASTER_B := Color(0.30, 0.31, 0.30)
const CONCRETE := Color(0.23, 0.24, 0.24)
const METAL := Color(0.045, 0.055, 0.065)
const GLASS_DARK := Color(0.018, 0.045, 0.065)
const GLASS_WARM := Color(0.95, 0.52, 0.22)
const SIGN_RED := Color(0.55, 0.055, 0.025)
const SIGN_GREEN := Color(0.035, 0.25, 0.16)

func _ready() -> void:
	name = "CairoHighDetailPass"
	_build_facade_architecture()
	_build_rooftop_silhouette()
	_build_street_cars()
	_build_utility_infrastructure()
	_build_ground_microdetail()

func _material(color: Color, roughness := 0.82, metallic := 0.0, emission := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = roughness
	m.metallic = metallic
	if emission > 0.0:
		m.emission_enabled = true
		m.emission = color
		m.emission_energy_multiplier = emission
	return m

func _box(parent: Node3D, label: String, at: Vector3, size: Vector3, material: Material, bevel := 0.025) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = label
	var mesh := BoxMesh.new()
	mesh.size = size
	instance.mesh = mesh
	instance.position = at
	instance.material_override = material
	parent.add_child(instance)
	if bevel > 0.0:
		var edge := BevelMesh.new()
		edge.size = size
		edge.material = material
		edge.subdivision = 2
		var rounded := MeshInstance3D.new()
		rounded.name = label + "_EdgeHighlight"
		rounded.mesh = edge
		rounded.position = at
		rounded.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		parent.add_child(rounded)
	return instance

func _cylinder(parent: Node3D, label: String, at: Vector3, radius: float, height: float, material: Material) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = label
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = 20
	instance.mesh = mesh
	instance.position = at
	instance.material_override = material
	parent.add_child(instance)
	return instance

func _build_facade_architecture() -> void:
	var plaster_a := _material(PLASTER_A, 0.96)
	var plaster_b := _material(PLASTER_B, 0.94)
	var trim := _material(Color(0.62, 0.53, 0.40), 0.91)
	var concrete := _material(CONCRETE, 0.98)
	var dark_metal := _material(METAL, 0.44, 0.72)
	var glass := _material(GLASS_DARK, 0.12, 0.35)
	var lit_glass := _material(GLASS_WARM, 0.2, 0.08, 0.42)
	var red := _material(SIGN_RED, 0.32, 0.18, 1.15)
	var green := _material(SIGN_GREEN, 0.32, 0.16, 0.9)
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261229

	for side in [-1.0, 1.0]:
		for building in range(5):
			var z := -31.0 + float(building) * 12.0
			var wall_x := side * 13.08
			var facade := Node3D.new()
			facade.name = "DetailedCairoFacade_%s_%02d" % [str(side), building]
			facade.position = Vector3(wall_x, 0, z)
			add_child(facade)
			var plaster: Material = plaster_a if building % 2 == 0 else plaster_b

			# Tall corner pilasters and floor cornices create layered building depth.
			for edge in [-1.0, 1.0]:
				_box(facade, "FacadeCornerPilaster", Vector3(0, 5.9, edge * 5.55), Vector3(0.34, 11.8, 0.32), trim)
			for floor_y in [2.75, 5.25, 7.7, 10.15]:
				_box(facade, "ProjectingFloorCornice", Vector3(0, floor_y, 0), Vector3(0.48, 0.16, 11.0), concrete)

			for floor_index in range(1, 5):
				var y := 1.15 + float(floor_index) * 2.35
				for window_index in range(4):
					var wz := -4.0 + float(window_index) * 2.65
					var lit := rng.randf() > 0.42
					var window_mat: Material = lit_glass if lit else glass
					# Deep-set window reveals, sill, lintel and frame.
					_box(facade, "WindowReveal", Vector3(side * 0.13, y, wz), Vector3(0.14, 1.34, 1.68), dark_metal, 0.01)
					_box(facade, "WindowGlass", Vector3(side * 0.225, y, wz), Vector3(0.035, 1.12, 1.43), window_mat, 0.0)
					_box(facade, "WindowSill", Vector3(side * 0.31, y - 0.69, wz), Vector3(0.34, 0.12, 1.82), trim)
					_box(facade, "WindowLintel", Vector3(side * 0.29, y + 0.69, wz), Vector3(0.30, 0.13, 1.82), concrete)
					_box(facade, "WindowVerticalMullion", Vector3(side * 0.255, y, wz), Vector3(0.045, 1.18, 0.055), dark_metal, 0.0)
					# Small balconies with steel balusters.
					if floor_index in [2, 3] and window_index % 2 == 0:
						_box(facade, "BalconyDeck", Vector3(side * 0.52, y - 0.60, wz), Vector3(0.9, 0.13, 2.0), concrete)
						_box(facade, "BalconyTopRail", Vector3(side * 0.91, y - 0.08, wz), Vector3(0.07, 0.07, 2.0), dark_metal)
						for post in range(7):
							_box(facade, "BalconyBaluster", Vector3(side * 0.91, y - 0.35, wz - 0.88 + post * 0.29), Vector3(0.045, 0.52, 0.045), dark_metal, 0.01)

			# Air-conditioning condensers, drain pipes and cables.
			for ac_index in range(2):
				var ac_z := -2.8 + float(ac_index) * 5.2
				var ac_y := 3.35 + float((building + ac_index) % 3) * 2.4
				_box(facade, "ACWallBracket", Vector3(side * 0.45, ac_y - 0.38, ac_z), Vector3(0.62, 0.09, 0.82), dark_metal)
				_box(facade, "ACCondenser", Vector3(side * 0.58, ac_y, ac_z), Vector3(0.72, 0.58, 0.82), trim)
				_box(facade, "ACFrontVent", Vector3(side * 0.96, ac_y, ac_z), Vector3(0.035, 0.40, 0.58), dark_metal, 0.0)
				for vent in range(5):
					_box(facade, "ACVentSlat", Vector3(side * 0.985, ac_y - 0.16 + vent * 0.08, ac_z), Vector3(0.018, 0.025, 0.5), METAL if false else dark_metal, 0.0)
			_box(facade, "RainDrainPipe", Vector3(side * 0.33, 5.4, 5.18), Vector3(0.11, 10.8, 0.11), dark_metal)

			# Rooftop parapet and irregular repair patches.
			_box(facade, "RoofParapet", Vector3(0, 11.9, 0), Vector3(0.52, 0.52, 11.1), concrete)
			for patch in range(7):
				var patch_z := rng.randf_range(-5.0, 5.0)
				var patch_y := rng.randf_range(0.8, 10.7)
				_box(facade, "PlasterRepairPatch", Vector3(side * 0.255, patch_y, patch_z), Vector3(0.025, rng.randf_range(0.18, 0.62), rng.randf_range(0.25, 0.9)), trim, 0.0)

			# Shop-level illuminated projecting sign with Arabic typography.
			var sign_mat: Material = red if building % 2 == 0 else green
			_box(facade, "ProjectingShopSign", Vector3(side * 0.78, 2.1, 0), Vector3(0.16, 0.75, 3.9), sign_mat)
			var sign := Label3D.new()
			sign.name = "ArabicShopLabel"
			sign.text = ["بقالة الحارة", "موبايلات", "مشويات", "صيدلية", "قهوة البلد"][building]
			sign.font_size = 44
			sign.pixel_size = 0.008
			sign.modulate = Color(1.0, 0.86, 0.65)
			sign.outline_size = 7
			sign.outline_modulate = Color(0.04, 0.025, 0.02)
			sign.position = Vector3(side * 0.89, 2.1, 0)
			sign.rotation_degrees.y = -90.0 if side > 0.0 else 90.0
			facade.add_child(sign)

func _build_rooftop_silhouette() -> void:
	var tank_mat := _material(Color(0.12, 0.17, 0.18), 0.42, 0.5)
	var dish_mat := _material(Color(0.38, 0.40, 0.40), 0.36, 0.72)
	var concrete := _material(Color(0.25, 0.25, 0.23), 0.95)
	for side in [-1.0, 1.0]:
		for i in range(5):
			var rooftop := Node3D.new()
			rooftop.name = "RooftopEquipment_%s_%02d" % [str(side), i]
			rooftop.position = Vector3(side * 13.0, 12.25, -31.0 + float(i) * 12.0)
			add_child(rooftop)
			_cylinder(rooftop, "BlackWaterTank", Vector3(0, 0.9, 0), 0.72, 1.55, tank_mat)
			_cylinder(rooftop, "TankRim", Vector3(0, 1.7, 0), 0.76, 0.09, dish_mat)
			_box(rooftop, "TankSupport", Vector3(0, 0.12, 0), Vector3(1.2, 0.22, 1.2), concrete)
			var dish := MeshInstance3D.new()
			dish.name = "SatelliteDish"
			var dish_mesh := SphereMesh.new()
			dish_mesh.radius = 0.72
			dish_mesh.height = 0.18
			dish.mesh = dish_mesh
			dish.scale = Vector3(1.0, 0.16, 0.85)
			dish.position = Vector3(1.25, 0.9, 0.15)
			dish.material_override = dish_mat
			rooftop.add_child(dish)
			_cylinder(rooftop, "DishMast", Vector3(1.25, 0.38, 0.15), 0.035, 0.8, tank_mat)

func _build_street_cars() -> void:
	var body_colors := [
		Color(0.58, 0.56, 0.48), Color(0.10, 0.16, 0.20),
		Color(0.34, 0.075, 0.035), Color(0.62, 0.61, 0.56)
	]
	var glass := _material(Color(0.025, 0.07, 0.09), 0.12, 0.48)
	var rubber := _material(Color(0.012, 0.014, 0.016), 0.96)
	var chrome := _material(Color(0.46, 0.49, 0.50), 0.24, 0.88)
	var headlamp := _material(Color(1.0, 0.78, 0.46), 0.2, 0.1, 2.2)
	var tail_lamp := _material(Color(0.75, 0.025, 0.012), 0.22, 0.05, 1.2)
	for i in range(4):
		var car := Node3D.new()
		car.name = "ParkedCairoSedan_%02d" % i
		var side := -1.0 if i % 2 == 0 else 1.0
		car.position = Vector3(side * 5.05, 0, -48.0 + float(i) * 29.0)
		car.rotation_degrees.y = 90.0 if side > 0 else -90.0
		add_child(car)
		var paint := _material(body_colors[i], 0.28, 0.72)
		_box(car, "SedanLowerBody", Vector3(0, 0.62, 0), Vector3(1.85, 0.56, 4.15), paint, 0.11)
		_box(car, "SedanCabin", Vector3(0, 1.12, -0.12), Vector3(1.55, 0.72, 2.25), paint, 0.14)
		_box(car, "FrontWindshield", Vector3(0, 1.17, -1.26), Vector3(1.39, 0.52, 0.035), glass, 0.02)
		_box(car, "RearWindshield", Vector3(0, 1.17, 1.02), Vector3(1.39, 0.52, 0.035), glass, 0.02)
		for window_side in [-1.0, 1.0]:
			_box(car, "SideWindow", Vector3(window_side * 0.79, 1.16, -0.12), Vector3(0.035, 0.48, 1.86), glass, 0.01)
			_box(car, "DoorChromeTrim", Vector3(window_side * 0.94, 0.69, 0), Vector3(0.035, 0.035, 2.4), chrome, 0.0)
		for wheel_x in [-0.88, 0.88]:
			for wheel_z in [-1.32, 1.32]:
				var wheel := _cylinder(car, "RubberTyre", Vector3(wheel_x, 0.36, wheel_z), 0.39, 0.19, rubber)
				wheel.rotation_degrees.z = 90
				var hub := _cylinder(car, "AlloyHub", Vector3(wheel_x * 1.02, 0.36, wheel_z), 0.19, 0.205, chrome)
				hub.rotation_degrees.z = 90
		for lamp_x in [-0.62, 0.62]:
			_box(car, "FrontHeadlamp", Vector3(lamp_x, 0.72, -2.09), Vector3(0.36, 0.18, 0.035), headlamp, 0.025)
			_box(car, "RearTailLamp", Vector3(lamp_x, 0.72, 2.09), Vector3(0.30, 0.16, 0.035), tail_lamp, 0.02)
		_box(car, "FrontBumper", Vector3(0, 0.42, -2.12), Vector3(1.7, 0.12, 0.12), chrome)
		_box(car, "RearBumper", Vector3(0, 0.42, 2.12), Vector3(1.7, 0.12, 0.12), chrome)

func _build_utility_infrastructure() -> void:
	var cable_mat := _material(Color(0.018, 0.022, 0.025), 0.72)
	var pole_mat := _material(Color(0.10, 0.11, 0.12), 0.48, 0.62)
	for side in [-1.0, 1.0]:
		for i in range(7):
			var z := -55.0 + float(i) * 17.0
			_cylinder(self, "UtilityPole", Vector3(side * 7.5, 4.3, z), 0.085, 8.6, pole_mat)
			_box(self, "PoleCrossArm", Vector3(side * 7.5, 7.65, z), Vector3(0.12, 0.12, 1.5), pole_mat)
			for insulator in [-1.0, 1.0]:
				_cylinder(self, "CeramicInsulator", Vector3(side * 7.5, 7.85, z + insulator * 0.55), 0.09, 0.24, _material(Color(0.55, 0.48, 0.34), 0.32))
	# Thin overhead wires span the street in long segments.
	for z in [-50.0, -25.0, 0.0, 25.0]:
		for cable_y in [7.4, 7.8]:
			var cable := MeshInstance3D.new()
			cable.name = "OverheadPowerCable"
			var mesh := CylinderMesh.new()
			mesh.top_radius = 0.018
			mesh.bottom_radius = 0.018
			mesh.height = 15.0
			cable.mesh = mesh
			cable.position = Vector3(0, cable_y, z)
			cable.rotation_degrees.z = 90.0
			cable.material_override = cable_mat
			add_child(cable)

func _build_ground_microdetail() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 84291
	var stone := _material(Color(0.24, 0.23, 0.21), 0.98)
	var dark := _material(Color(0.045, 0.05, 0.052), 0.94)
	var faded := _material(Color(0.46, 0.40, 0.30), 0.96)
	for i in range(95):
		var side := -1.0 if i % 2 == 0 else 1.0
		var z := rng.randf_range(-62.0, 31.0)
		var x := side * rng.randf_range(5.9, 7.55)
		var size := Vector3(rng.randf_range(0.12, 0.55), 0.025, rng.randf_range(0.12, 0.75))
		var debris := _box(self, "SidewalkDebris_%03d" % i, Vector3(x, 0.08, z), size, stone if i % 3 else faded, 0.0)
		debris.rotation_degrees.y = rng.randf_range(-35.0, 35.0)
	for i in range(26):
		var stain := _box(self, "AsphaltOilStain_%02d" % i, Vector3(rng.randf_range(-4.8, 4.8), 0.021, rng.randf_range(-60.0, 30.0)), Vector3(rng.randf_range(0.3, 1.4), 0.012, rng.randf_range(0.5, 2.0)), dark, 0.0)
		stain.rotation_degrees.y = rng.randf_range(-25.0, 25.0)
