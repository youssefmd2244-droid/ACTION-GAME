extends Node3D

const PLAYER_SCENE = "res://scenes/player_visual.tscn"
var rng := RandomNumberGenerator.new()

func _ready() -> void:
    rng.randomize()
    _build_environment()
    _build_player()
    _build_rivals()
    _build_lighting()

func _mat(color: Color, roughness: float = 0.8, metallic: float = 0.0) -> StandardMaterial3D:
    var m := StandardMaterial3D.new()
    m.albedo_color = color
    m.roughness = roughness
    m.metallic = metallic
    return m

func _box(parent: Node3D, pos: Vector3, size: Vector3, material: Material, name := "Block") -> MeshInstance3D:
    var n := MeshInstance3D.new()
    n.name = name
    var mesh := BoxMesh.new()
    mesh.size = size
    n.mesh = mesh
    n.position = pos
    n.material_override = material
    parent.add_child(n)
    var body := StaticBody3D.new()
    body.position = pos
    var shape := CollisionShape3D.new()
    var box := BoxShape3D.new()
    box.size = size
    shape.shape = box
    body.add_child(shape)
    add_child(body)
    return n

func _build_environment() -> void:
    var asphalt := _mat(Color("24272a"), 0.96)
    var concrete := _mat(Color("55504b"), 0.92)
    var stone := _mat(Color("393638"), 0.9)
    var glass := _mat(Color(0.08, 0.12, 0.15), 0.22, 0.35)
    var gold := _mat(Color("c18a4b"), 0.35, 0.55)
    _box(self, Vector3(0,-0.18,0), Vector3(90,0.3,90), asphalt, "Wet asphalt street")
    for x in [-7.0, 7.0]:
        _box(self, Vector3(x,0.02,0), Vector3(2.2,0.35,90), concrete, "Sidewalk")
    for z in range(-36, 40, 8):
        _box(self, Vector3(0,-0.005,float(z)), Vector3(0.16,0.02,3.2), _mat(Color("c9bda5")), "Road marking")
    for side in [-1, 1]:
        for i in range(6):
            var z := -25.0 + i * 10.0
            var h := rng.randf_range(12.0, 25.0)
            var x := side * rng.randf_range(14.0, 21.0)
            _box(self, Vector3(x,h/2.0,z), Vector3(rng.randf_range(8,12),h,8), stone, "Cairo block")
            for floor_i in range(2, int(h)-1, 3):
                for w in range(2):
                    _box(self, Vector3(x + (float(w)-0.5)*2.8, float(floor_i), z+4.06), Vector3(1.5,1.35,0.08), glass, "Dark window")
        for z in [-20.0, 0.0, 20.0]:
            var pole := _box(self, Vector3(side*8.7,3.2,z), Vector3(0.16,6.4,0.16), gold, "Street lamp")
            _box(self, Vector3(side*8.7,6.35,z-0.55), Vector3(0.9,0.12,0.18), gold, "Lamp arm")

func _build_player() -> void:
    var visual := load(PLAYER_SCENE).instantiate()
    visual.name = "Visual"
    $Player.add_child(visual)

func _build_rivals() -> void:
    var rival_script = load("res://scripts/rival.gd")
    for i in range(3):
        var rival := CharacterBody3D.new()
        rival.name = "MaskedRival_%d" % i
        rival.position = Vector3(-4.0 + i*4.0, 0.1, -8.0 - (i%2)*3.0)
        rival.set_script(rival_script)
        add_child(rival)

func _build_lighting() -> void:
    var env := WorldEnvironment.new()
    var e := Environment.new()
    e.background_mode = Environment.BG_SKY
    e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    e.ambient_light_color = Color("77717b")
    e.ambient_light_energy = 0.45
    e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    e.glow_enabled = true
    env.environment = e
    add_child(env)
    var moon := DirectionalLight3D.new()
    moon.rotation_degrees = Vector3(-48, -25, 0)
    moon.light_color = Color("aab8d0")
    moon.light_energy = 0.55
    add_child(moon)
    for z in [-20.0, 0.0, 20.0]:
        var lamp := OmniLight3D.new()
        lamp.position = Vector3(8.7, 6.0, z)
        lamp.light_color = Color("ffb36c")
        lamp.light_energy = 2.4
        lamp.omni_range = 13
        add_child(lamp)
