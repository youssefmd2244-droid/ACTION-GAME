extends Node3D
## Lightweight reusable ground traces inspired by the Volcano Rally skid-mark technique.
## On-foot slides leave temporary shoe scuffs; future vehicles can reuse add_trace().

const MAX_TRACES := 36
const TRACE_LIFETIME := 2.8
var traces: Array[MeshInstance3D] = []

func add_slide_scuff(world_position: Vector3, travel_direction: Vector3) -> void:
	var direction := travel_direction
	direction.y = 0.0
	if direction.length_squared() < 0.01:
		return
	direction = direction.normalized()
	var side := Vector3.UP.cross(direction).normalized()
	add_trace(world_position - side * 0.19, direction, 0.105, 0.82)
	add_trace(world_position + side * 0.19, direction, 0.105, 0.82)

func add_vehicle_skid(world_position: Vector3, travel_direction: Vector3, sand_surface: bool = false) -> void:
	var direction := travel_direction
	direction.y = 0.0
	if direction.length_squared() < 0.001:
		return
	direction = direction.normalized()
	var side := Vector3.UP.cross(direction).normalized()
	var tint := Color(0.30, 0.19, 0.10, 0.42) if sand_surface else Color(0.035, 0.032, 0.03, 0.46)
	var width := 0.17 if sand_surface else 0.14
	var length := 1.65 if sand_surface else 1.35
	add_trace(world_position - side * 0.28, direction, width, length, tint)
	add_trace(world_position + side * 0.28, direction, width, length, tint)

func add_trace(world_position: Vector3, direction: Vector3, width: float = 0.12, length: float = 0.8, tint: Color = Color(0.055, 0.043, 0.032, 0.34)) -> void:
	var flat_direction := direction
	flat_direction.y = 0.0
	if flat_direction.length_squared() < 0.001:
		return
	flat_direction = flat_direction.normalized()
	while traces.size() >= MAX_TRACES:
		var oldest := traces.pop_front()
		if is_instance_valid(oldest):
			oldest.queue_free()

	var quad := QuadMesh.new()
	quad.size = Vector2(width, length)
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	material.albedo_color = tint
	material.roughness = 1.0
	quad.material = material

	var mark := MeshInstance3D.new()
	mark.name = "TemporaryGroundScuff"
	mark.mesh = quad
	mark.position = world_position + Vector3.UP * 0.028
	mark.rotation = Vector3(-PI * 0.5, atan2(flat_direction.x, flat_direction.z), 0.0)
	add_child(mark)
	traces.append(mark)

	var fade := create_tween()
	fade.tween_property(material, "albedo_color", Color(0.055, 0.043, 0.032, 0.0), TRACE_LIFETIME)
	fade.tween_callback(mark.queue_free)
