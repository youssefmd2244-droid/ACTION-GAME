extends SceneTree

var failures := 0

func _initialize() -> void:
	call_deferred("_run_smoke_tests")

func _check(condition: bool, message: String) -> void:
	if condition:
		print("PASS: ", message)
	else:
		failures += 1
		push_error("FAIL: " + message)

func _run_smoke_tests() -> void:
	var packed := load("res://main.tscn") as PackedScene
	_check(packed != null, "main scene loads")
	if packed == null:
		quit(1)
		return

	var game := packed.instantiate()
	root.add_child(game)

	var youssef := game.get("hero_youssef") as CharacterBody3D
	var togeet := game.get("hero_togeet") as CharacterBody3D
	_check(is_instance_valid(youssef), "Youssef playable character is created")
	_check(is_instance_valid(togeet), "Togeet playable character is created")
	_check(youssef != togeet, "two heroes are independent character bodies")
	if not is_instance_valid(youssef) or not is_instance_valid(togeet):
		quit(1)
		return

	var youssef_model := youssef.get_node_or_null("Youssef_Reference_Model") as Node3D
	var togeet_model := togeet.get_node_or_null("Togeet_Reference_Model") as Node3D
	_check(youssef_model != null and togeet_model != null, "both reference-locked hero models are present")
	for model in [youssef_model, togeet_model]:
		if model == null:
			continue
		var skeleton := model.find_child("Skeleton3D", true, false) as Skeleton3D
		_check(skeleton != null and skeleton.get_bone_count() >= 13, "hero has a 13-bone humanoid Skeleton3D")
		var animation_player := model.get_node_or_null("AnimationPlayer") as AnimationPlayer
		_check(animation_player != null, "hero animation player exists")
		if animation_player != null:
			for clip in ["idle", "walk", "run", "jump", "slide", "dodge", "melee", "melee_2", "melee_3", "hit_react", "reload", "shoot"]:
				_check(animation_player.has_animation(clip), "animation clip exists: " + clip)

	var controls := game.get("controls_layer") as CanvasLayer
	_check(controls != null, "mobile controls layer exists")
	if controls != null:
		for control_name in ["VirtualJoystick", "MovementModeButton", "HeroSwitchButton", "FireButton", "ReloadButton", "JumpButton", "PunchButton", "HeavyPunchButton", "SlideButton"]:
			_check(controls.get_node_or_null(control_name) != null, "mobile control exists: " + control_name)
		var joystick := controls.get_node_or_null("VirtualJoystick") as Control
		if joystick != null:
			_check(joystick.visible, "joystick is the default mobile movement mode")
			game.call("_toggle_movement_mode")
			_check(not joystick.visible, "D-pad mode can be selected")
			game.call("_toggle_movement_mode")
			_check(joystick.visible, "joystick mode can be restored")
	_check(game.get("boss_health_bar") != null, "boss health bar is created")
	_check(game.get("world_environment") != null, "world environment is created")
	_check(game.get("sun_light") != null, "directional sun light is created")
	var sahara := game.get_node_or_null("SaharaFrontier") as Node3D
	_check(sahara != null, "Sahara frontier is integrated into the main world")
	if sahara != null:
		_check(sahara.get_node_or_null("NoiseDisplacedDunes") != null, "simplex-noise dune terrain is generated")
		_check(sahara.get_node_or_null("DuneTerrainCollision") != null, "dune terrain has matching collision")
		_check(sahara.get_node_or_null("GPUWindblownSand") is GPUParticles3D, "GPU windblown sand particles are active")
		_check(sahara.get_node_or_null("OasisReflectiveWater") != null, "reflective oasis water is generated")
		_check(sahara.get_node_or_null("OasisPalmTrunks") is MultiMeshInstance3D, "oasis palms use GPU instancing")
		_check(sahara.get_node_or_null("VolumetricSandstormHorizon") != null, "animated sandstorm horizon is generated")
		_check(sahara.get_node_or_null("ArchFractureTrigger") is Area3D, "rock arch fracture trigger exists")
		var voronoi_cells := 0
		for arch_part in sahara.get_children():
			if str(arch_part.name).begins_with("VoronoiArchCell_"):
				voronoi_cells += 1
		_check(voronoi_cells >= 20, "arch is tessellated into fitted Voronoi fracture cells")
		_check(sahara.get_node_or_null("VerletSimulatedDesertBanner") != null, "Verlet cloth banner is generated")
		_check(sahara.get_node_or_null("FractalStormLightning") != null, "fractal lightning system is generated")
	var cinematic_pass := game.get_node_or_null("CinematicCairoPass") as Node3D
	_check(cinematic_pass != null, "cinematic Cairo pass is instantiated")
	var ground_traces := game.get_node_or_null("GroundTraceSystem") as Node3D
	_check(ground_traces != null, "reusable temporary ground trace system is instantiated")
	_check(game.get_node_or_null("VehicleFinishPass") != null, "parked vehicle mechanical finish pass is instantiated")
	var vehicle_finish := game.get_node_or_null("VehicleFinishPass")
	_check(vehicle_finish != null and int(vehicle_finish.get("detailed_vehicles")) > 0, "parked scooters receive mirrors, indicators and brake details")
	_check(game.get_node_or_null("WeaponMaterialFinishPass") != null, "weapon PBR finish pass is instantiated")
	var weapon_finish := game.get_node_or_null("WeaponMaterialFinishPass")
	_check(weapon_finish != null and int(weapon_finish.get("processed_parts")) > 0, "hero sidearm metal components receive reversible PBR finish")
	_check(game.get_node_or_null("DesertRockDetailPass") != null, "procedural desert rock detail pass is instantiated")
	var rock_detail := game.get_node_or_null("DesertRockDetailPass")
	_check(rock_detail != null and int(rock_detail.get("rock_count")) == 36, "36 seeded weathered rocks populate Sahara margins")
	_check(game.get_node_or_null("LocalReflectionPass") != null, "bounded local reflection probes are instantiated")
	_check(game.get_node_or_null("EnvironmentLodPass") != null, "environment distance LOD pass is instantiated")
	var lod_pass := game.get_node_or_null("EnvironmentLodPass")
	_check(lod_pass != null and int(lod_pass.get("processed_meshes")) > 0, "environment meshes receive conservative distance LOD")
	_check(game.get_node_or_null("AndroidPerformanceGovernor") != null, "Android auto-quality governor is instantiated")
	if ground_traces != null:
		ground_traces.call("add_slide_scuff", Vector3(0.0, 0.03, 0.0), Vector3(0.0, 0.0, -1.0))
		_check(ground_traces.get_child_count() >= 2, "slide action creates paired ground scuff marks")
		ground_traces.call("add_vehicle_skid", Vector3(0.0, 0.03, -2.0), Vector3(0.0, 0.0, -1.0), true)
		_check(ground_traces.get_child_count() >= 4, "desert vehicle skid creates paired temporary sand tracks")
	var visual_director := game.get_node_or_null("CairoVisualQualityDirector") as Node3D
	_check(visual_director != null, "prompt-driven Godot visual quality director is instantiated")
	if visual_director != null:
		_check(visual_director.get_node_or_null("CairoInstancedFacadeDetails") is MultiMeshInstance3D, "seeded Cairo facade details use MultiMesh instancing")
		_check(visual_director.get_node_or_null("CairoWeatherAccent") is CPUParticles3D, "scalable weather accent system exists")
		visual_director.call("set_level", 9)
		_check(int(visual_director.get("current_level")) == 9, "visual quality level 9 can be selected")
		var reflections := game.get_node_or_null("LocalReflectionPass")
		_check(reflections != null and reflections.get("probes").size() == 3, "three bounded local reflection probes are configured")
		if reflections != null:
			_check((reflections.get("probes") as Array).all(func(probe): return probe.visible), "local reflections enable at high visual quality")
		var lod_system := game.get_node_or_null("EnvironmentLodPass")
		_check(lod_system != null and int(lod_system.get("quality_level")) == 9, "distance LOD follows the selected visual quality tier")
		var wet_material := visual_director.get("wet_road_material") as ShaderMaterial
		_check(wet_material != null and wet_material.shader != null, "wet asphalt shader is integrated into the quality director")
		_check(wet_material != null and float(wet_material.get_shader_parameter("wetness")) > 0.0, "higher quality levels enable controlled road wetness")
		var linked_material_pass := game.get_node_or_null("EnvironmentMaterialDetailPass")
		_check(linked_material_pass != null and int(linked_material_pass.get("current_quality_level")) == 9, "visual quality selection updates environment PBR detail level")
		visual_director.call("set_level", 0)
		_check(int(visual_director.get("current_level")) == 0, "visual quality level 0 restores baseline settings")
	var material_detail_pass := game.get_node_or_null("EnvironmentMaterialDetailPass") as Node3D
	_check(material_detail_pass != null, "shared environment PBR material detail pass is instantiated")
	if material_detail_pass != null:
		_check(int(material_detail_pass.get("processed_mesh_count")) > 0, "environment meshes receive shared material detail variants")
		material_detail_pass.call("set_quality_level", 3)
		_check(int(material_detail_pass.get("current_quality_level")) == 3, "environment material detail enables at quality level 3")
		material_detail_pass.call("set_quality_level", 0)
		_check(int(material_detail_pass.get("current_quality_level")) == 0, "environment material detail restores original materials at baseline")
	_check(youssef_model.get_node_or_null("Youssef_Lapel_Pin") != null and togeet_model.get_node_or_null("Togeet_Chest_Harness_Left") != null, "reference-locked hero surface details remain intact")
	if cinematic_pass != null:
		_check(cinematic_pass.get_node_or_null("RainPuddle_00") != null, "cinematic wet-street reflections are generated")
		_check(cinematic_pass.get_node_or_null("WarmCafeKey") != null, "cinematic warm key light is generated")
		_check(cinematic_pass.get_node_or_null("CoolAlleyFill") != null, "cinematic cool fill light is generated")
		_check(cinematic_pass.get_node_or_null("CairoRainParticles") != null, "cinematic rain particle system is generated")
		_check(youssef_model.get_node_or_null("Youssef_Lapel_Pin") != null, "Youssef 3D tailoring details are attached")
		_check(togeet_model.get_node_or_null("Togeet_Chest_Harness_Left") != null, "Togeet 3D tactical harness details are attached")
	for action_name in ["move_forward", "move_back", "move_left", "move_right", "sprint", "jump"]:
		_check(InputMap.action_get_events(action_name).size() > 1, "keyboard and gamepad bindings exist: " + action_name)
	var cairo_district := game.get_node_or_null("CairoDowntownDistrict") as Node3D
	_check(cairo_district != null, "Cairo district detail scene is instantiated")
	if cairo_district != null:
		_check(cairo_district.get_node_or_null("LastNightCafe_Landmark") != null, "mission cafe landmark exists")
		var cafe_landmark := cairo_district.get_node_or_null("LastNightCafe_Landmark")
		var cafe_title := cafe_landmark.get_node_or_null("CafeTitle") as Label3D if cafe_landmark != null else null
		_check(cafe_title != null and cafe_title.text == "LAST NIGHT CAFE", "mission cafe sign has readable 3D title")
		var shop_sign_count := 0
		var shutter_detail_found := false
		for shop in cairo_district.get_children():
			if str(shop.name).begins_with("ShopFront_"):
				shop_sign_count += 1
				var shop_sign := shop.get_node_or_null("ShopSignText") as Label3D
				_check(shop_sign != null and shop_sign.text != "", "shop front has readable 3D sign: " + str(shop.name))
				if shop.get_node_or_null("ShutterSlat_00") != null:
					shutter_detail_found = true
		_check(shop_sign_count == 8, "all eight Cairo shop fronts have signs")
		_check(shutter_detail_found, "shop roller shutters have visible slat details")
		var awning_found := false
		for shop in cairo_district.get_children():
			if str(shop.name).begins_with("ShopFront_") and shop.get_node_or_null("AwningStripe_00") != null:
				awning_found = true
		_check(awning_found, "Cairo shop fabric awnings have striped details")
		var rooftop_found := false
		for child in cairo_district.get_children():
			if str(child.name).begins_with("CairoRooftopDetails_") and child.get_node_or_null("WaterTank") != null:
				rooftop_found = true
		_check(rooftop_found, "Cairo rooftop water tank details exist")
		_check(cairo_district.get_child_count() > 100, "Cairo district contains detailed street dressing")
		_check(cairo_district.get_node_or_null("ParkedScooter_00") != null, "parked scooter street prop exists")
		var scooter_model := cairo_district.get_node_or_null("ParkedScooter_00")
		_check(scooter_model != null and scooter_model.get_node_or_null("ScooterExhaust") != null and scooter_model.get_node_or_null("ScooterFrontFork_0.13") != null, "parked scooter has mechanical exhaust and fork detailing")
		var neon_shop := cairo_district.get_node_or_null("ShopFront_-1.0_00")
		_check(neon_shop != null and neon_shop.get_node_or_null("NeonOpenPanel") != null and neon_shop.get_node_or_null("NeonOpenText") != null, "Cairo storefronts include emissive neon accents")
		var neon_panel := neon_shop.get_node_or_null("NeonOpenPanel") as MeshInstance3D if neon_shop != null else null
		var neon_material := neon_panel.material_override as StandardMaterial3D if neon_panel != null else null
		_check(neon_material != null and neon_material.emission_enabled, "storefront neon panel uses an emissive PBR material")
		var scooter_detail := cairo_district.get_node_or_null("ParkedScooter_00")
		_check(scooter_detail != null and scooter_detail.get_node_or_null("ScooterHeadlamp") != null and scooter_detail.get_node_or_null("ScooterSeat") != null, "parked scooter has seat and headlamp details")
		_check(cairo_district.get_node_or_null("StreetRefuseBag_00") != null, "street clutter prop exists")
		var cable_found := false
		for child in cairo_district.get_children():
			if str(child.name).begins_with("OverheadUtilityCable_"):
				cable_found = true
		_check(cable_found, "overhead utility cable exists")
		_check(cairo_district.get_node_or_null("CrosswalkStripe_00") != null, "pedestrian crossing markings exist")
		_check(cairo_district.get_node_or_null("RoadDrain_Left_00") != null, "roadside drainage grates exist")
		_check(cairo_district.get_node_or_null("RoadManhole_00") != null, "road manhole covers exist")
		_check(cairo_district.get_node_or_null("CrosswalkTactilePad_Left") != null and cairo_district.get_node_or_null("CrosswalkTactilePad_Right") != null, "pedestrian crossing tactile warning pads exist")
		_check(cairo_district.get_node_or_null("CairoStreetSign_00") != null and cairo_district.get_node_or_null("CairoStreetSign_00/StreetName") != null, "Cairo street name signage exists")
		_check(cairo_district.get_node_or_null("StreetStopSign/StopText") != null, "street stop sign has readable label")
		_check(cairo_district.get_node_or_null("PedestrianSignal/SignalHousing") != null, "pedestrian crossing signal exists")
		_check(cairo_district.get_node_or_null("AsphaltRepairPatch_00") != null, "worn asphalt repair patches exist")
	var world_environment := game.get("world_environment") as WorldEnvironment
	_check(world_environment != null and world_environment.environment.sky != null, "procedural Cairo sky is configured")
	game.call("_apply_graphics_quality", "performance")
	var sun_light := game.get("sun_light") as DirectionalLight3D
	_check(sun_light != null and not sun_light.shadow_enabled, "performance profile disables expensive sun shadows")
	game.call("_apply_graphics_quality", "quality")
	_check(sun_light != null and sun_light.shadow_enabled, "quality profile enables sun shadows")
	game.call("_apply_graphics_quality", "balanced")
	var perf_snapshot: Dictionary = game.call("_get_graphics_performance_snapshot")
	_check(perf_snapshot.has("fps_average") and perf_snapshot.has("fps_min") and perf_snapshot.has("frame_time_ms_estimate") and perf_snapshot.has("sample_count"), "graphics performance snapshot exposes comparable telemetry fields")
	var perf_comparison: Dictionary = game.call("_get_graphics_performance_comparison")
	_check(perf_comparison.has("has_baseline") and perf_comparison.has("current"), "Android performance comparison reports baseline availability and current measurements")
	var wet_shader := load("res://scripts/wet_cairo_road.gdshader") as Shader
	_check(wet_shader != null, "wet asphalt shader resource imports")
	var art_shader := load("res://scripts/art_style_gallery.gdshader") as Shader
	_check(art_shader != null, "optional ten-style art shader imports")
	var style_preview := TextureRect.new()
	style_preview.set_script(load("res://scripts/art_style_gallery.gd"))
	root.add_child(style_preview)
	await process_frame
	for style_index in range(10):
		style_preview.call("set_art_style", style_index)
		_check(str(style_preview.call("get_style_name", style_index)) != "", "optional art style is selectable: %d" % style_index)
	var preview_material := style_preview.get("style_material") as ShaderMaterial
	_check(preview_material != null and preview_material.shader == art_shader, "ten-style preview component uses the optional UI-only shader")
	style_preview.queue_free()

	var locale_file := FileAccess.open("res://translations/locales.json", FileAccess.READ)
	_check(locale_file != null, "localization file opens")
	if locale_file != null:
		var locales = JSON.parse_string(locale_file.get_as_text())
		var ui: Dictionary = locales.get("ui", {})
		for locale in ui:
			for key in ["jump", "punch", "heavy", "slide", "run", "joystick", "dpad", "switch_hero", "boss"]:
				_check(ui[locale].has(key), "localized control key " + key + " exists for " + str(locale))

	game.call("_new_game")
	_check(bool(game.get("game_started")), "new game starts")
	_check(game.get("player") == youssef, "Youssef is the default active hero")
	game.call("_switch_hero")
	_check(game.get("player") == togeet and togeet.visible and not youssef.visible, "hero switch activates Togeet")
	game.call("_switch_hero")
	_check(game.get("player") == youssef and youssef.visible and not togeet.visible, "hero switch returns control to Youssef")
	game.set("mission_phase", "combat")
	game.call("_clear_enemies")
	game.call("_update_mission_progress")
	_check(str(game.get("mission_phase")) == "boss", "guard wave advances to boss phase")
	var enemies: Array = game.get("enemies")
	_check(enemies.size() == 1, "boss encounter spawns one boss")
	_check(enemies[0].get_node_or_null("RiggedEnemyModel") != null, "boss uses imported rigged humanoid model")
	var boss := enemies[0] as CharacterBody3D
	var boss_id := boss.get_instance_id()
	_check(bool(game.get("enemy_is_boss").get(boss_id, false)), "boss is registered as a boss")
	_check(int(game.get("enemy_boss_phases").get(boss_id, 0)) == 1, "boss starts in phase one")
	_check(game.get("enemy_attack_windups").has(boss_id), "boss telegraph timer is initialized")
	game.set("mission_phase", "combat")
	game.call("_clear_enemies")
	game.call("_build_enemies")
	var roles: Dictionary = game.get("enemy_roles")
	var found_roles := {}
	for role in roles.values():
		found_roles[role] = true
	_check(found_roles.has("runner") and found_roles.has("enforcer") and found_roles.has("flanker"), "enemy combat roles are assigned")
	var rigged_enemy_found := false
	for enemy in enemies:
		if is_instance_valid(enemy) and enemy.get_node_or_null("RiggedEnemyModel") != null:
			rigged_enemy_found = true
			var rig: Node = enemy.get_node_or_null("RiggedEnemyModel")
			_check(rig.find_child("Skeleton3D", true, false) is Skeleton3D, "enemy uses imported skinned 3D humanoid rig")
			break
	_check(rigged_enemy_found, "enemy squad uses imported CC0 rigged humanoid model")
	game.call("_clear_enemies")
	game.call("_update_mission_progress")
	_check(str(game.get("mission_phase")) == "boss", "boss phase can be spawned again after role checks")
	var boss_bar := game.get("boss_health_bar") as ProgressBar
	_check(boss_bar != null and boss_bar.visible, "boss health bar appears during boss phase")
	game.call("_clear_enemies")
	game.set("mission_phase", "sahara_approach")
	var active_player := game.get("player") as CharacterBody3D
	active_player.global_position = Vector3(0, 1, -207)
	game.call("_update_mission_progress")
	_check(str(game.get("mission_phase")) == "sahara_boss", "Sahara approach starts the new scorpion boss encounter")
	enemies = game.get("enemies")
	_check(enemies.size() == 1 and enemies[0].name == "The_Dune_Warden", "Dune Warden boss is spawned as a campaign enemy")
	if enemies.size() == 1:
		var scorpion_visual := enemies[0].get_node_or_null("ScorpionBossVisual") as Node3D
		_check(scorpion_visual != null, "Dune Warden procedural scorpion visual is attached")
		if scorpion_visual != null:
			_check(scorpion_visual.get_node_or_null("ScorpionThorax") != null, "scorpion armored body is generated")
			var ik_leg_found := false
			for scorpion_part in scorpion_visual.get_children():
				if str(scorpion_part.name).begins_with("LegUpper_"):
					ik_leg_found = true
			_check(ik_leg_found, "scorpion two-bone IK leg segments are generated")
		_check(int(game.get("enemy_health").get(enemies[0].get_instance_id(), 0)) == 80, "Dune Warden has its extended boss health pool")
	game.call("_clear_enemies")
	game.set("mission_phase", "boss")
	game.call("_spawn_boss")
	game.call("_save_game")
	_check(FileAccess.file_exists("user://save_slot_1.json"), "save slot is written")
	game.call("_continue_game")
	_check(str(game.get("mission_phase")) == "boss", "saved boss phase is restored")
	enemies = game.get("enemies")
	_check(enemies.size() == 1, "loading boss save restores the boss")
	game.call("_toggle_pause")
	_check(paused, "pause menu pauses the game tree")
	game.call("_resume_game")
	_check(not paused, "resume unpauses the game tree")

	game.queue_free()
	if failures == 0:
		print("ALL SMOKE TESTS PASSED")
		quit(0)
	else:
		push_error("SMOKE TEST FAILURES: " + str(failures))
		quit(1)
