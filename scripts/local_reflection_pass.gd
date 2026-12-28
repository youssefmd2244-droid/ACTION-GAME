extends Node3D
## Bounded local reflection probes; kept disabled at low quality for mobile performance.
var probes: Array[ReflectionProbe3D] = []
var quality_level := 0

func _ready() -> void:
	_add_probe("CairoStreetReflection", Vector3(0.0,2.2,-18.0), Vector3(9.0,4.0,24.0))
	_add_probe("CafeInteriorReflection", Vector3(0.0,1.8,-55.0), Vector3(5.0,3.0,7.0))
	_add_probe("SaharaOasisReflection", Vector3(27.0,2.0,-150.0), Vector3(14.0,5.0,12.0))
	set_quality_level(0)

func _add_probe(probe_name: String, at: Vector3, extents: Vector3) -> void:
	var probe := ReflectionProbe3D.new()
	probe.name = probe_name
	probe.position = at
	probe.size = extents
	probe.update_mode = ReflectionProbe.UPDATE_ONCE
	probe.intensity = 0.55
	probe.max_distance = 28.0
	probe.visible = false
	add_child(probe)
	probes.append(probe)

func set_quality_level(level: int) -> void:
	quality_level = clampi(level,0,9)
	for probe in probes:
		probe.visible = quality_level >= 5
