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
			game.call("_toggle_movement_mode")
			_check(joystick.visible, "joystick mode can be enabled")
			game.call("_toggle_movement_mode")
			_check(not joystick.visible, "D-pad mode can be restored")
	_check(game.get("boss_health_bar") != null, "boss health bar is created")
	_check(game.get("world_environment") != null, "world environment is created")
	_check(game.get("sun_light") != null, "directional sun light is created")
	_check(game.get("combat_sfx_streams").size() == 7, "procedural combat sound cues are initialized")
	_check(game.get("combat_sfx_players").size() == 4, "combat sound pool is initialized")
	_check(game.has_method("_apply_weapon_recoil"), "weapon recoil feedback method exists")
	_check(game.has_method("_trigger_combat_camera_impact"), "combat camera impact method exists")
	_check(game.has_method("_flash_enemy_hit"), "enemy hit flash method exists")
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
	var street_lights: Array = game.get("street_lights")
	var active_street_lights := 0
	for street_light in street_lights:
		if is_instance_valid(street_light):
			_check(not street_light.visible, "performance profile disables additional street lighting")
	game.call("_apply_graphics_quality", "quality")
	_check(sun_light != null and sun_light.shadow_enabled, "quality profile enables sun shadows")
	active_street_lights = 0
	for street_light in street_lights:
		if is_instance_valid(street_light) and street_light.visible:
			active_street_lights += 1
	_check(active_street_lights == 6, "quality profile enables all six Cairo street lights")
	game.call("_apply_graphics_quality", "balanced")
	active_street_lights = 0
	for street_light in street_lights:
		if is_instance_valid(street_light) and street_light.visible:
			active_street_lights += 1
	_check(active_street_lights == 2, "balanced profile enables only two Cairo street lights")

	var locale_file := FileAccess.open("res://translations/locales.json", FileAccess.READ)
	_check(locale_file != null, "localization file opens")
	if locale_file != null:
		var locales = JSON.parse_string(locale_file.get_as_text())
		var ui: Dictionary = locales.get("ui", {})
		for locale in ui:
			for key in ["jump", "punch", "heavy", "slide", "run", "joystick", "dpad", "switch_hero", "boss"]:
				_check(ui[locale].has(key), "localized control key " + key + " exists for " + str(locale))

	game.call("_spawn_boss_hazard_sequence")
	_check((game.get("active_boss_hazards") as Array).size() == 3, "final boss attack creates three telegraphed arena hazards")
	game.call("_new_game")
	_check(bool(game.get("game_started")), "new game starts")
	_check((game.get("active_boss_hazards") as Array).is_empty(), "new game clears previous boss arena hazards")
	_check(not is_instance_valid(game.get("rooftop_reveal")), "new game clears the previous rooftop reveal")
	_check(game.get("player") == youssef, "Youssef is the default active hero")
	game.call("_switch_hero")
	_check(game.get("player") == togeet and togeet.visible and not youssef.visible, "hero switch activates Togeet")
	game.call("_switch_hero")
	_check(game.get("player") == youssef and youssef.visible and not togeet.visible, "hero switch returns control to Youssef")
	_check(game.has_method("_spawn_accountant_boss"), "The Accountant has a dedicated chapter boss encounter")
	_check(game.has_method("_accountant_drone_damage"), "Surveillance drone damage scales by difficulty")
	_check(game.has_method("_accountant_drone_warning"), "Drone strikes have a visible ground warning")
	_check(game.has_method("_update_accountant_drones"), "Surveillance drones have an active combat update")
	_check(int(game.call("_accountant_drone_damage", "story")) < int(game.call("_accountant_drone_damage", "extreme")), "Drone strike damage scales with difficulty")
	_check(game.has_method("_spawn_nour_boss"), "Nour chapter encounter has a dedicated spawn routine")
	_check(game.has_method("_nour_smoke_reposition_target"), "Nour smoke escape uses a dedicated reposition calculation")
	_check(game.has_method("_spawn_nour_smoke_burst"), "Nour has a visible smoke burst effect")
	var smoke_escape: Vector3 = game.call("_nour_smoke_reposition_target", Vector3(0, 0, 0), Vector3(0, 0, 5), 1.0)
	_check(smoke_escape.distance_to(Vector3.ZERO) > 4.0, "Nour smoke escape relocates her away from the player")
	game.call("_clear_enemies")
	game.call("_spawn_nour_boss")
	var nour_enemies: Array = game.get("enemies")
	_check(nour_enemies.size() == 1, "Nour encounter spawns exactly one boss")
	var nour_boss: CharacterBody3D = nour_enemies[0] as CharacterBody3D if not nour_enemies.is_empty() else null
	_check(nour_boss != null and str(nour_boss.get_meta("villain_id", "")) == "nour", "spawned boss carries Nour identity")
	_check(nour_boss != null and str(nour_boss.get_meta("boss_archetype", "")) == "smoke_assassin", "spawned Nour uses smoke assassin archetype")
	game.call("_clear_enemies")
	game.call("_spawn_accountant_boss")
	var accountant_enemies: Array = game.get("enemies")
	var accountant_drones: Array = game.get("active_accountant_drones")
	_check(accountant_enemies.size() == 1, "Accountant encounter spawns exactly one boss")
	var accountant_boss: CharacterBody3D = accountant_enemies[0] as CharacterBody3D if not accountant_enemies.is_empty() else null
	_check(accountant_boss != null and str(accountant_boss.get_meta("villain_id", "")) == "the_accountant", "spawned boss carries Accountant identity")
	_check(accountant_boss != null and str(accountant_boss.get_meta("boss_archetype", "")) == "drone_controller", "Accountant uses drone controller archetype")
	_check(accountant_drones.size() == 3, "Accountant encounter creates three active surveillance drones")
	game.call("_clear_accountant_drones")
	_check((game.get("active_accountant_drones") as Array).is_empty(), "Accountant drone cleanup clears the active network")
	game.call("_clear_enemies")
	_check(game.has_method("_side_mission_contract_profile"), "optional Cairo side mission contract is available")
	_check(game.has_method("_villain_roster_profile"), "campaign villain roster is available")
	_check(game.has_method("_side_mission_reward"), "side mission reward calculation is available")
	var dispatch: Dictionary = game.call("_side_mission_contract_profile")
	var future_villain: Dictionary = game.call("_villain_roster_profile", "nour")
	var drone_villain: Dictionary = game.call("_villain_roster_profile", "the_accountant")
	_check(str(dispatch.id) == "lost_dispatch" and int(dispatch.clue_count) == 3, "Lost Dispatch side mission requires three clues")
	_check(str(future_villain.archetype) == "smoke_assassin" and int(future_villain.chapter) == 6, "Nour has a distinct future chapter and combat identity")
	_check(str(drone_villain.signature) == "surveillance_drone_network", "The Accountant has a distinct boss signature")
	_check(int(game.call("_side_mission_reward", 2)) == 0 and int(game.call("_side_mission_reward", 3)) == 30, "side mission grants ammo only after all clues")
	_check((game.get("side_evidence_markers") as Array).size() == 3, "three optional evidence beacons are created in Cairo")
	_check(game.has_method("_mission_chapter_profile"), "chapter director exposes chapter profiles")
	_check(game.has_method("_mission_objective_text"), "chapter director localizes mission objectives")
	var first_chapter: Dictionary = game.call("_mission_chapter_profile", "approach_cafe", 1)
	var second_wave_chapter: Dictionary = game.call("_mission_chapter_profile", "combat", 2)
	var boss_chapter: Dictionary = game.call("_mission_chapter_profile", "boss", 2)
	_check(int(first_chapter.chapter) == 1 and str(first_chapter.title_en).contains("LAST CALL"), "first story chapter profile is stable")
	_check(int(second_wave_chapter.chapter) == 3 and str(second_wave_chapter.objective_ar).contains("التعزيزات"), "second enemy wave has its own chapter objective")
	_check(int(boss_chapter.chapter) == 4 and str(boss_chapter.objective_en).contains("Fouad"), "boss encounter is a distinct story chapter")
	game.set("mission_phase", "combat")
	game.set("mission_wave_index", 1)
	game.call("_clear_enemies")
	game.call("_update_mission_progress")
	_check(int(game.get("mission_wave_index")) == 2 and str(game.get("mission_phase")) == "combat", "first guard wave advances to the reinforcement wave")
	_check((game.get("enemies") as Array).size() == 4, "reinforcement wave spawns a fresh squad")
	var reinforcement_armor: Dictionary = game.get("enemy_armor")
	var armored_reinforcement_found := false
	for armor_value in reinforcement_armor.values():
		if int(armor_value) >= 5:
			armored_reinforcement_found = true
	_check(armored_reinforcement_found, "reinforcement wave includes a tougher armored enforcer")
	game.call("_clear_enemies")
	game.call("_update_mission_progress")
	_check(str(game.get("mission_phase")) == "boss", "reinforcement wave advances to the boss chapter")
	var enemies: Array = game.get("enemies")
	_check(enemies.size() == 1, "boss encounter spawns one boss")
	var boss := enemies[0] as CharacterBody3D
	var boss_id := boss.get_instance_id()
	_check(bool(game.get("enemy_is_boss").get(boss_id, false)), "boss is registered as a boss")
	_check(int(game.get("enemy_boss_phases").get(boss_id, 0)) == 1, "boss starts in phase one")
	_check(game.get("enemy_attack_windups").has(boss_id), "boss telegraph timer is initialized")
	_check(boss.get_node_or_null("BossPhaseLight") is OmniLight3D, "boss phase transition light is created")
	_check(boss.get_node_or_null("BossAttackWarning") is MeshInstance3D, "boss ground attack warning is created")
	_check(game.has_method("_boss_phase_for_health"), "three boss health phases are configured")
	_check(game.has_method("_boss_attack_reach"), "boss attacks expose separate danger radii")
	_check(game.has_method("_spawn_boss_hazard_sequence"), "final boss phase can spawn arena hazard sequences")
	_check(game.has_method("_update_boss_hazards"), "arena hazards have a dedicated update lifecycle")
	_check(game.has_method("_boss_hazard_contains_player"), "arena hazard radius checks are available")
	_check(game.has_method("_spawn_rooftop_reveal"), "mission ending can reveal Togeet on the rooftop")
	_check(game.has_method("_begin_ending_dialogue"), "mission ending has a dialogue sequence")
	_check(game.has_method("_ending_dialogue_for_locale"), "mission ending dialogue supports locale lookup")
	var ending_lines: Array = game.call("_ending_dialogue_for_locale", "ar_EG")
	_check(ending_lines.size() == 3 and str(ending_lines[1]).contains("توجيت"), "Egyptian Arabic ending contains three story beats")
	game.call("_spawn_rooftop_reveal")
	var rooftop_reveal := game.get("rooftop_reveal") as Node3D
	_check(rooftop_reveal != null and rooftop_reveal.get_node_or_null("Togeet_Rooftop_Reveal") != null, "mission ending instantiates the reference Togeet model")
	game.call("_spawn_rooftop_reveal")
	_check(game.get("rooftop_reveal") == rooftop_reveal, "rooftop reveal is not duplicated on repeated calls")
	_check(game.has_method("_next_dialogue"), "ending dialogue can advance interactively")
	_check(game.get("active_boss_hazards") is Array, "arena hazard collection is initialized")
	game.set("mission_phase", "combat")
	game.call("_clear_enemies")
	game.call("_build_enemies")
	var roles: Dictionary = game.get("enemy_roles")
	var found_roles := {}
	for role in roles.values():
		found_roles[role] = true
	_check(found_roles.has("runner") and found_roles.has("enforcer") and found_roles.has("flanker"), "enemy combat roles are assigned")
	game.call("_clear_enemies")
	game.call("_update_mission_progress")
	_check(str(game.get("mission_phase")) == "boss", "boss phase can be spawned again after role checks")
	var boss_bar := game.get("boss_health_bar") as ProgressBar
	_check(boss_bar != null and boss_bar.visible, "boss health bar appears during boss phase")
	game.call("_save_game")
	_check(FileAccess.file_exists("user://save_slot_1.json"), "save slot is written")
	var saved_payload: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("user://save_slot_1.json"))
	_check(int(saved_payload.get("version", 0)) == 5 and str(saved_payload.get("completion_kind", "")) == "", "save format v5 records the completion route field")
	game.call("_continue_game")
	_check(str(game.get("mission_phase")) == "boss", "saved boss phase is restored")
	enemies = game.get("enemies")
	_check(enemies.size() == 1, "loading boss save restores the boss")
	game.set("mission_phase", "side_boss")
	game.set("mission_completion_kind", "")
	game.set("side_evidence_collected", 3)
	game.set("side_evidence_complete", true)
	game.call("_save_game")
	game.call("_clear_enemies")
	game.call("_continue_game")
	enemies = game.get("enemies")
	_check(str(game.get("mission_phase")) == "side_boss" and enemies.size() == 1, "loading a Nour encounter save restores the side boss")
	if not enemies.is_empty():
		_check(str(enemies[0].get_meta("villain_id", "")) == "nour", "restored side boss keeps Nour identity")
	_check(bool(game.get("side_evidence_complete")) and int(game.get("side_evidence_collected")) == 3, "Nour save preserves completed evidence collection")
	game.set("mission_phase", "accountant_boss")
	game.call("_save_game")
	game.call("_clear_enemies")
	game.call("_continue_game")
	enemies = game.get("enemies")
	_check(str(game.get("mission_phase")) == "accountant_boss" and enemies.size() == 1, "loading an Accountant save restores the drone controller boss")
	_check((game.get("active_accountant_drones") as Array).size() == 3, "loading Accountant save restores the three surveillance drones")
	var previous_rooftop := game.get("rooftop_reveal") as Node3D
	if is_instance_valid(previous_rooftop):
		previous_rooftop.queue_free()
	game.set("rooftop_reveal", null)
	game.set("mission_phase", "complete")
	game.set("mission_completion_kind", "side_mission")
	game.call("_save_game")
	game.call("_clear_enemies")
	game.call("_continue_game")
	_check(str(game.get("mission_completion_kind")) == "side_mission" and not is_instance_valid(game.get("rooftop_reveal")), "completed side mission save does not replay the campaign rooftop reveal")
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
