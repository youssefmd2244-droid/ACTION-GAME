extends Node3D
## Procedural scorpion boss with two-bone leg IK and a segmented animated tail.

var leg_segments: Array[Dictionary] = []
var tail_segments: Array[MeshInstance3D] = []
var claw_nodes: Array[MeshInstance3D] = []
var body_mesh: MeshInstance3D
var time_passed := 0.0

func _ready() -> void:
	_build_body()
	_build_legs()
	_build_claws()
	_build_tail()

func _material(color: Color, metallic: float, roughness: float, glow: float = 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.metallic = metallic
	m.roughness = roughness
	if glow > 0.0:
		m.emission_enabled = true
		m.emission = color
		m.emission_energy_multiplier = glow
	return m

func _ellipsoid(parent: Node3D, node_name: String, at: Vector3, size: Vector3, material: Material) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radius = 0.5
	mesh.height = 1.0
	mesh.radial_segments = 18
	mesh.rings = 12
	var instance := MeshInstance3D.new()
	instance.name = node_name
	instance.mesh = mesh
	instance.position = at
	instance.scale = size
	instance.material_override = material
	parent.add_child(instance)
	return instance

func _build_body() -> void:
	var chitin := _material(Color(0.055,0.095,0.065),0.48,0.3)
	var armor := _material(Color(0.12,0.18,0.10),0.62,0.24)
	var bio := _material(Color(0.24,0.62,0.12),0.25,0.3,1.8)
	body_mesh = _ellipsoid(self,"ScorpionThorax",Vector3(0,1.35,0),Vector3(2.1,0.85,2.65),chitin)
	_ellipsoid(self,"AbdomenArmor",Vector3(0,1.42,1.45),Vector3(1.65,0.72,1.65),armor)
	_ellipsoid(self,"HeadPlate",Vector3(0,1.45,-1.55),Vector3(1.35,0.58,0.9),armor)
	for side in [-1.0,1.0]:
		for eye in range(3):
			_ellipsoid(self,"Eye_%s_%d" % [str(side),eye],Vector3(side*(0.45+float(eye)*0.22),1.7,-2.03-float(eye%2)*0.12),Vector3(0.12,0.12,0.12),bio)

func _make_segment(node_name: String, radius: float, material: Material) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius*0.72
	mesh.bottom_radius = radius
	mesh.height = 1.0
	mesh.radial_segments = 10
	var instance := MeshInstance3D.new()
	instance.name = node_name
	instance.mesh = mesh
	instance.material_override = material
	add_child(instance)
	return instance

func _place_segment(segment: MeshInstance3D, a: Vector3, b: Vector3) -> void:
	var delta := b-a
	segment.position = (a+b)*0.5
	segment.quaternion = Quaternion(Vector3.UP, delta.normalized())
	segment.scale = Vector3.ONE
	segment.scale.y = maxf(0.05,delta.length())

func _build_legs() -> void:
	var chitin := _material(Color(0.045,0.075,0.05),0.52,0.28)
	var joint_mat := _material(Color(0.16,0.24,0.11),0.48,0.32)
	for side in [-1.0,1.0]:
		for index in range(4):
			var hip := Vector3(side*0.78,1.25,-1.35+float(index)*0.9)
			var upper := _make_segment("LegUpper_%s_%d" % [str(side),index],0.19,chitin)
			var lower := _make_segment("LegLower_%s_%d" % [str(side),index],0.135,joint_mat)
			var knee := _ellipsoid(self,"LegKnee_%s_%d" % [str(side),index],hip,Vector3(0.26,0.26,0.26),joint_mat)
			var foot := _ellipsoid(self,"LegFoot_%s_%d" % [str(side),index],hip,Vector3(0.22,0.14,0.34),chitin)
			leg_segments.append({"side":side,"index":index,"hip":hip,"upper":upper,"lower":lower,"knee":knee,"foot":foot,"phase":float(index)*0.5+(0.0 if side<0 else PI)})

func _build_claws() -> void:
	var armor := _material(Color(0.10,0.16,0.08),0.58,0.22)
	var edge := _material(Color(0.30,0.52,0.12),0.35,0.28,0.8)
	for side in [-1.0,1.0]:
		var arm := _make_segment("ClawArm_%s" % str(side),0.26,armor)
		var palm := _ellipsoid(self,"ClawPalm_%s" % str(side),Vector3(side*1.5,1.2,-2.6),Vector3(0.68,0.48,0.72),armor)
		var pincer_a := _make_segment("PincerA_%s" % str(side),0.12,edge)
		var pincer_b := _make_segment("PincerB_%s" % str(side),0.12,edge)
		claw_nodes.append(palm)
		claw_nodes.append(arm)
		claw_nodes.append(pincer_a)
		claw_nodes.append(pincer_b)

func _build_tail() -> void:
	var armor := _material(Color(0.09,0.14,0.075),0.58,0.26)
	var stinger := _material(Color(0.25,0.43,0.09),0.38,0.24,1.2)
	for i in range(6):
		var radius := 0.36-float(i)*0.038
		var segment := _ellipsoid(self,"TailSegment_%02d" % i,Vector3(0,1.9,2.2+float(i)*0.48),Vector3(radius,radius,radius*1.35),armor)
		tail_segments.append(segment)
	var tip := _ellipsoid(self,"VenomStinger",Vector3(0,3.8,5.3),Vector3(0.18,0.38,0.18),stinger)
	tip.rotation.x = -0.55

func _solve_two_bone(hip: Vector3, target: Vector3, upper_len: float, lower_len: float, side: float) -> Vector3:
	var offset := target-hip
	var distance := clampf(offset.length(),0.05,upper_len+lower_len-0.02)
	var direction := offset.normalized()
	var along := (upper_len*upper_len-lower_len*lower_len+distance*distance)/(2.0*distance)
	var height := sqrt(maxf(0.0,upper_len*upper_len-along*along))
	var bend := Vector3(side,0.0,0.0)
	return hip+direction*along+bend*height

func _process(delta: float) -> void:
	time_passed += delta
	for data in leg_segments:
		var side: float = data.side
		var index: int = data.index
		var hip: Vector3 = data.hip
		var phase: float = time_passed*2.2+float(data.phase)
		var stride := sin(phase)*0.42
		var lift := maxf(0.0,cos(phase))*0.32
		var foot_target := Vector3(side*(2.0+0.12*float(index)),0.16+lift,hip.z+stride+(float(index)-1.5)*0.08)
		var ray_from := to_global(Vector3(foot_target.x, foot_target.y + 4.0, foot_target.z))
		var ray_to := ray_from + Vector3.DOWN * 10.0
		var ray_query := PhysicsRayQueryParameters3D.create(ray_from, ray_to)
		var boss_root := get_parent() as CollisionObject3D
		if boss_root != null:
			ray_query.exclude = [boss_root.get_rid()]
		var ground_hit := get_world_3d().direct_space_state.intersect_ray(ray_query)
		if not ground_hit.is_empty():
			foot_target.y = to_local(ground_hit.position).y + 0.12
		var knee_point := _solve_two_bone(hip,foot_target,1.35,1.35,side)
		_place_segment(data.upper,hip,knee_point)
		_place_segment(data.lower,knee_point,foot_target)
		data.knee.position = knee_point
		data.foot.position = foot_target
		data.foot.rotation.y = side*0.18
	for i in range(tail_segments.size()):
		var t := float(i)/float(tail_segments.size())
		var point := Vector3(sin(time_passed*1.8-t*1.3)*0.28*(1.0+t),1.65+sin(time_passed*2.0-t)*0.18+t*1.45,2.05+t*3.0)
		tail_segments[i].position = point
		tail_segments[i].rotation.x = -0.2+sin(time_passed*1.8-t)*0.18
	if not claw_nodes.is_empty():
		for i in range(2):
			var side := -1.0 if i==0 else 1.0
			var base := Vector3(side*0.78,1.25,-1.55)
			var palm := claw_nodes[i*4]
			var end := Vector3(side*(1.65+sin(time_passed*1.7)*0.16),1.0+sin(time_passed*2.0)*0.12,-3.15)
			palm.position = end
			_place_segment(claw_nodes[i*4+1],base,end)
			_place_segment(claw_nodes[i*4+2],end+Vector3(side*0.18,0,-0.25),end+Vector3(side*0.48,-0.08,-0.82))
			_place_segment(claw_nodes[i*4+3],end+Vector3(side*0.18,0,0.25),end+Vector3(side*0.48,-0.08,0.82))
	body_mesh.position.y = 1.35+sin(time_passed*2.0)*0.06
