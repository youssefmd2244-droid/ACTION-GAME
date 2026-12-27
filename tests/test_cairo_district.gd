extends SceneTree

const DISTRICT_SCRIPT = preload("res://scripts/cairo_district_builder.gd")

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var failures := 0
	var district := Node3D.new()
	district.name = "CairoDistrictTest"
	district.set_script(DISTRICT_SCRIPT)
	root.add_child(district)
	await process_frame

	var landmark := district.get_node_or_null("LastNightCafe_Landmark")
	if landmark == null:
		push_error("Cairo district is missing the Last Night Cafe mission landmark.")
		failures += 1
	elif landmark.position.distance_to(Vector3(0, 0, -48)) > 0.01:
		push_error("Cafe mission landmark is not at the expected playable objective.")
		failures += 1

	var shopfronts := district.find_children("ShopFront_*", "Node3D", false, false)
	if shopfronts.size() != 8:
		push_error("Expected 8 shopfronts across both sides of the street; got %d." % shopfronts.size())
		failures += 1

	var signs := district.find_children("CairoStreetSign_*", "Node3D", false, false)
	if signs.size() != 2:
		push_error("Expected two Cairo street signs; got %d." % signs.size())
		failures += 1

	var scooters := district.find_children("ParkedScooter_*", "Node3D", false, false)
	if scooters.size() != 2:
		push_error("Expected two parked scooters as street-life landmarks; got %d." % scooters.size())
		failures += 1

	var cafe := district.get_node_or_null("LastNightCafe_Interior")
	if cafe == null:
		push_error("Last Night Cafe is missing its enterable interior.")
		failures += 1
	else:
		for required_node in ["CafeFloor", "CafeLeftWall", "CafeRightWall", "CafeBackWall", "CafeServiceCounter", "CafeTable_0", "CafeTable_1"]:
			if cafe.find_child(required_node, true, false) == null:
				push_error("Cafe interior is missing required gameplay space node: %s." % required_node)
				failures += 1
		var cafe_floor := cafe.find_child("CafeFloor", true, false) as MeshInstance3D
		if cafe_floor == null or cafe_floor.mesh == null:
			push_error("Cafe interior floor geometry is missing.")
			failures += 1

	var pickups := district.find_children("*Pickup", "Area3D", true, false)
	if pickups.size() != 2:
		push_error("Cafe should contain exactly two supply pickups; got %d." % pickups.size())
		failures += 1
	var pickup_types: Array[String] = []
	for pickup in pickups:
		pickup_types.append(str(pickup.get_meta("pickup_type", "")))
		var has_pickup_shape := false
		for pickup_child in pickup.get_children():
			if pickup_child is CollisionShape3D and pickup_child.shape != null:
				has_pickup_shape = true
		if not has_pickup_shape:
			push_error("Supply pickup %s has no interaction collision." % pickup.name)
			failures += 1
	if not ("ammo" in pickup_types and "medkit" in pickup_types):
		push_error("Cafe supplies must include both ammunition and a medkit.")
		failures += 1

	var collision_bodies := district.find_children("*_Collision", "StaticBody3D", true, false)
	if collision_bodies.size() < 8:
		push_error("Cairo district should include collision-backed shop facades and cover props.")
		failures += 1
	for body in collision_bodies:
		var has_valid_shape := false
		for child in body.get_children():
			if child is CollisionShape3D and child.shape != null:
				has_valid_shape = true
		if not has_valid_shape:
			push_error("Collision body %s has no valid CollisionShape3D." % body.name)
			failures += 1

	if failures == 0:
		print("PASS: Cairo district landmark, street dressing, and collision checks.")
	else:
		push_error("FAIL: %d Cairo district world checks failed." % failures)
	district.queue_free()
	await process_frame
	quit(0 if failures == 0 else 1)
