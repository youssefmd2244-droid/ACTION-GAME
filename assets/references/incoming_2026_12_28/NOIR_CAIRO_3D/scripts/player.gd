extends CharacterBody3D

@export var walk_speed := 4.2
@export var sprint_speed := 7.2
@export var acceleration := 14.0
@export var gravity := 18.0
var camera_pivot: Node3D
var camera: Camera3D
var yaw := 0.0
var pitch := -0.16

func _ready() -> void:
    var collision := CollisionShape3D.new(); var capsule := CapsuleShape3D.new(); capsule.radius = 0.42; capsule.height = 2.8; collision.shape = capsule; collision.position.y = 1.4; add_child(collision)
    camera_pivot = Node3D.new(); camera_pivot.position = Vector3(0,2.2,0); add_child(camera_pivot)
    camera = Camera3D.new(); camera.position = Vector3(0,1.0,6.4); camera.fov = 72; camera_pivot.add_child(camera); camera.current = true
    Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
        yaw -= event.relative.x * 0.0025
        pitch = clamp(pitch - event.relative.y * 0.002, -0.55, 0.25)
        camera_pivot.rotation = Vector3(pitch, yaw, 0)
    if event.is_action_pressed("ui_cancel"):
        Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
    if event is InputEventMouseButton and event.pressed:
        Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _physics_process(delta: float) -> void:
    var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
    var forward := Vector3(sin(yaw), 0, -cos(yaw))
    var right := Vector3(cos(yaw), 0, sin(yaw))
    var direction := (right * input_dir.x - forward * input_dir.y).normalized()
    var speed := sprint_speed if Input.is_action_pressed("sprint") else walk_speed
    var target := direction * speed
    velocity.x = move_toward(velocity.x, target.x, acceleration * delta)
    velocity.z = move_toward(velocity.z, target.z, acceleration * delta)
    if not is_on_floor(): velocity.y -= gravity * delta
    else: velocity.y = -0.1
    if direction.length() > 0.1:
        rotation.y = lerp_angle(rotation.y, atan2(direction.x, direction.z), 9.0*delta)
    move_and_slide()
