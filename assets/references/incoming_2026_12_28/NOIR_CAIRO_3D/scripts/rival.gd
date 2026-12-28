extends CharacterBody3D

var origin := Vector3.ZERO
var phase := 0.0
func _ready() -> void:
    origin = position; phase = randf()*TAU
    var capsule := CapsuleShape3D.new(); capsule.radius = 0.38; capsule.height = 2.7
    var col := CollisionShape3D.new(); col.shape = capsule; col.position.y = 1.35; add_child(col)
    _piece(Vector3(0,1.4,0), Vector3(0.7,0.9,0.45), Color("171719"))
    _piece(Vector3(0,2.45,0), Vector3(0.32,0.42,0.32), Color("a87962"))
    _piece(Vector3(0,2.48,-0.27), Vector3(0.34,0.36,0.12), Color("e6dfd3"))
    _piece(Vector3(0,2.78,0), Vector3(0.34,0.18,0.34), Color("171719"))
    _piece(Vector3(-0.22,0.55,0), Vector3(0.2,0.7,0.22), Color("101114"))
    _piece(Vector3(0.22,0.55,0), Vector3(0.2,0.7,0.22), Color("101114"))
    var camera_dummy := Node3D.new(); add_child(camera_dummy)
func _piece(p: Vector3, s: Vector3, c: Color) -> void:
    var m := MeshInstance3D.new(); var mesh := SphereMesh.new(); mesh.radius = 0.5; mesh.height = 1.0; m.mesh = mesh; m.position = p; m.scale = s
    var mat := StandardMaterial3D.new(); mat.albedo_color = c; mat.roughness = 0.8; m.material_override = mat; add_child(m)
func _physics_process(delta: float) -> void:
    phase += delta * 0.35
    position.x = origin.x + sin(phase) * 0.7
    position.z = origin.z + cos(phase*0.7) * 0.45
