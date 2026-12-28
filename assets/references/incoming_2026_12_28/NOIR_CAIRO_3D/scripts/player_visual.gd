extends Node3D

@export_enum("Burgundy Suit", "Black Leather", "Green Shirt", "White Shirt") var outfit := 0

func _ready() -> void:
    _build()

func _material(c: Color, r := 0.72, m := 0.0) -> StandardMaterial3D:
    var a := StandardMaterial3D.new(); a.albedo_color = c; a.roughness = r; a.metallic = m; return a

func _part(n: String, shape: Shape3D, pos: Vector3, scale_v: Vector3, mat: Material) -> void:
    var body := StaticBody3D.new(); body.name = n; body.position = pos; add_child(body)
    var mesh := MeshInstance3D.new()
    if shape is CapsuleShape3D:
        var cm := CapsuleMesh.new(); cm.radius = shape.radius; cm.height = shape.height; mesh.mesh = cm
    elif shape is SphereShape3D:
        var sm := SphereMesh.new(); sm.radius = shape.radius; sm.height = shape.radius*2; mesh.mesh = sm
    elif shape is BoxShape3D:
        var bm := BoxMesh.new(); bm.size = shape.size; mesh.mesh = bm
    mesh.scale = scale_v; mesh.material_override = mat; body.add_child(mesh)

func _build() -> void:
    var burgundy := _material(Color("541b2c"), 0.58)
    var shirt := _material(Color("eee8df"), 0.75)
    var skin := _material(Color("b9795c"), 0.72)
    var hair := _material(Color("171416"), 0.95)
    var black := _material(Color("101114"), 0.32, 0.12)
    var pants := burgundy if outfit == 0 else _material(Color("171719"))
    if outfit == 2: pants = _material(Color("e5e0d5"))
    if outfit == 3: pants = _material(Color("f0eee8"))
    var jacket := burgundy if outfit == 0 else black
    if outfit == 2: jacket = _material(Color("123b2d"))
    if outfit == 3: jacket = _material(Color("eee8df"))
    _part("Torso", CapsuleShape3D.new(), Vector3(0,1.42,0), Vector3(0.72,0.9,0.48), jacket)
    _part("Shirt", CapsuleShape3D.new(), Vector3(0,1.55,-0.02), Vector3(0.36,0.64,0.49), shirt)
    _part("Head", SphereShape3D.new(), Vector3(0,2.55,0), Vector3(0.36,0.46,0.34), skin)
    _part("Curly hair", SphereShape3D.new(), Vector3(0,2.88,0.02), Vector3(0.39,0.27,0.38), hair)
    _part("Left leg", CapsuleShape3D.new(), Vector3(-0.22,0.58,0), Vector3(0.22,0.78,0.25), pants)
    _part("Right leg", CapsuleShape3D.new(), Vector3(0.22,0.58,0), Vector3(0.22,0.78,0.25), pants)
    _part("Left shoe", BoxShape3D.new(), Vector3(-0.22,0.12,-0.13), Vector3(1,1,1), black)
    _part("Right shoe", BoxShape3D.new(), Vector3(0.22,0.12,-0.13), Vector3(1,1,1), black)
    _part("Left arm", CapsuleShape3D.new(), Vector3(-0.52,1.48,0), Vector3(0.2,0.68,0.22), jacket)
    _part("Right arm", CapsuleShape3D.new(), Vector3(0.52,1.48,0), Vector3(0.2,0.68,0.22), jacket)
    if outfit == 0:
        _part("Tie", BoxShape3D.new(), Vector3(0,1.77,-0.26), Vector3(0.13,0.56,0.08), burgundy)
    _part("Sunglasses", BoxShape3D.new(), Vector3(0,2.59,-0.31), Vector3(0.72,0.13,0.08), black)
