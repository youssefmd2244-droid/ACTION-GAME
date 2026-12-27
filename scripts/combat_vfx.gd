extends RefCounted
## Lightweight hitscan feedback for mobile: three untextured meshes, no particles or physics.

const TRACER_COLOR := Color(1.0, 0.68, 0.28, 1.0)
const IMPACT_COLOR := Color(1.0, 0.30, 0.08, 1.0)

static func _emissive_material(color: Color, energy: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = color
	material.emission_enabled = true
	material.emission = color
	material.emission_energy_multiplier = energy
	return material

static func _flash(parent: Node3D, at: Vector3, radius: float, color: Color, energy: float, lifetime: float) -> void:
	var flash := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 0.5
	sphere.height = 1.0
	sphere.radial_segments = 8
	sphere.rings = 4
	flash.mesh = sphere
	flash.material_override = _emissive_material(color, energy)
	flash.position = at
	flash.scale = Vector3.ONE * radius
	parent.add_child(flash)
	var tween := parent.create_tween()
	tween.tween_property(flash, "scale", Vector3.ZERO, lifetime)
	tween.finished.connect(flash.queue_free)

static func spawn_hitscan(parent: Node3D, origin: Vector3, endpoint: Vector3, hit_something: bool) -> void:
	var segment := endpoint - origin
	var distance := segment.length()
	if distance < 0.05:
		return
	var tracer := MeshInstance3D.new()
	tracer.name = "TransientShotTracer"
	var sphere := SphereMesh.new()
	sphere.radius = 0.5
	sphere.height = 1.0
	sphere.radial_segments = 8
	sphere.rings = 4
	tracer.mesh = sphere
	tracer.material_override = _emissive_material(TRACER_COLOR, 2.2)
	tracer.position = origin + segment * 0.5
	tracer.look_at(endpoint, Vector3.UP)
	tracer.scale = Vector3(0.018, 0.018, distance)
	parent.add_child(tracer)
	var tween := parent.create_tween()
	tween.tween_property(tracer, "scale", Vector3(0.001, 0.001, distance * 0.82), 0.085)
	tween.finished.connect(tracer.queue_free)
	_flash(parent, origin + segment.normalized() * 0.42, 0.105, TRACER_COLOR, 3.0, 0.07)
	if hit_something:
		_flash(parent, endpoint, 0.16, IMPACT_COLOR, 2.5, 0.11)
