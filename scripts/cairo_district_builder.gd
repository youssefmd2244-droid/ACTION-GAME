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
