class_name CarriageLogic
extends RefCounted
## Handles carriage-specific puzzle interactions, object state animations,
## Carriage 2 lighting/reflection/silhouette effects, and Carriage 3 push/pull + trolley mechanics.

static func get_context_icon(
	level_id: String,
	io: InteractableObject,
	state: PuzzleState,
	extra: Dictionary
) -> String:
	if io == null or state == null:
		return "inspect"
	var id: String = io.object_id
	var sel: String = state.selected_item
	var obj_state: Dictionary = state.get_object(id)

	if level_id in ["carriage_04", "carriage_05", "carriage_06", "carriage_07", "carriage_08", "carriage_09", "carriage_10", "carriage_11", "carriage_12", "carriage_13", "carriage_14", "carriage_15"]:
		return CarriageActs1To3Logic.get_context_icon(level_id, io, state)
	if not level_id in ["carriage_01", "carriage_02", "carriage_03"]:
		return CarriageActs4To6Logic.get_context_icon(level_id, io, state)

	match id:
		"loose_panel":
			if not bool(obj_state.get("unlocked", false)) and sel == "screwdriver":
				return "hand"
			return "inspect"
		"fuse_box":
			if not bool(obj_state.get("unlocked", false)) and sel == "fuse":
				return "hand"
			return "inspect"
		"glass_cabinet":
			if level_id == "carriage_02":
				if bool(state.get_flag("lights_on", false)) and not bool(obj_state.get("unlocked", false)) and sel == "heavy_weight":
					return "hand"
			return "inspect"
		"exit_door":
			if bool(obj_state.get("unlocked", false)):
				return "hand"
			if level_id == "carriage_01" and sel == "small_key":
				return "hand"
			if level_id == "carriage_02" and sel == "carriage2_key":
				return "hand"
			return "inspect"
		"entrance_door":
			if GameManager.can_enter_previous_level(level_id):
				return "hand"
			if level_id == GameConstants.INITIAL_LEVEL_ID:
				return "hand"
			return "inspect"
		"suitcase_1", "suitcase_2", "suitcase_3", "suitcase_4", "suitcase_c2_1", "suitcase_c2_2", "conductor_trunk":
			if not bool(obj_state.get("interacted", false)):
				return "hand"
			return "inspect"
		"heavy_weight":
			return "hand"
		"heavy_trunk":
			if not bool(state.get_flag("trunk_loaded", false)) and _is_trolley_near_trunk(io, extra):
				return "hand"
			return "inspect"
		"hidden_lever":
			if not bool(obj_state.get("interacted", false)):
				return "hand"
			return "inspect"
		"luggage_trolley", "crate_cargo", "crate_light":
			return "push_pull"
		_:
			return io.default_action_kind


static func _is_trolley_near_trunk(trunk_io: InteractableObject, extra: Dictionary) -> bool:
	var trolley_io: InteractableObject = extra.get("trolley_io") as InteractableObject
	if trolley_io == null or not is_instance_valid(trolley_io):
		return false
	var t_pos: Vector3 = trolley_io.global_position
	var k_pos: Vector3 = trunk_io.global_position
	return Vector2(t_pos.x, t_pos.z).distance_to(Vector2(k_pos.x, k_pos.z)) <= 1.85


static func handle_interaction(
	level_id: String,
	io: InteractableObject,
	puzzle_ctrl: PuzzleController,
	hud: HUDController,
	player: PlayerController,
	objects_by_id: Dictionary,
	extra: Dictionary,
	host: Node
) -> void:
	if io == null or puzzle_ctrl == null or puzzle_ctrl.state == null:
		return

	var id: String = io.object_id
	var state: PuzzleState = puzzle_ctrl.state
	var sel: String = state.selected_item
	var obj_state: Dictionary = state.get_object(id)

	# 1. Push/pull grabbables (Carriage 3)
	if io.is_pushable:
		if player.get_grab_target() == io.get_parent():
			player.clear_grab_target()
			AudioManager.play_ui_click()
		else:
			player.set_grab_target(io.get_parent() as Node3D)
			AudioManager.play_interact()
			if id == "luggage_trolley" and not bool(state.get_flag("trunk_loaded", false)):
				hud.show_toast("Wheel the trolley next to the heavy trunk to load it.", 2.4)
			elif level_id == "carriage_09":
				hud.show_toast("%s — %s" % [io.display_name, io.description], 3.0)
		return

	# 2. Suitcases & generic containers (open lid animation + optional item pickup)
	var is_generic_container: bool = bool(obj_state.get("is_container", false))
	if is_generic_container or id in ["suitcase_1", "suitcase_2", "suitcase_3", "suitcase_4", "suitcase_c2_1", "suitcase_c2_2", "conductor_trunk"]:
		if not bool(obj_state.get("interacted", false)):
			puzzle_ctrl.apply_action(PuzzleAction.interact(id))
			_animate_lid_open(io.get_parent() as Node3D, host)
			AudioManager.play_interact()
			var pickup_id: String = str(obj_state.get("pickup_item", ""))
			if not pickup_id.is_empty():
				puzzle_ctrl.apply_action(PuzzleAction.pickup_item(pickup_id, id))
				puzzle_ctrl.apply_action(PuzzleAction.select_item(pickup_id))
				var pickup_name: String = str(obj_state.get("pickup_name", pickup_id))
				hud.show_toast("Found %s!" % pickup_name, 2.6)
				_update_objective(level_id, puzzle_ctrl.state, hud)
			else:
				hud.show_inspect(io.display_name, io.description, io.art_id)
		else:
			hud.show_inspect(io.display_name, io.description, io.art_id)
		return

	# 3. Direct ground/table item pickups (e.g. Heavy Brass Weight or any pickup_item prop)
	var direct_pickup: String = str(obj_state.get("direct_pickup", ""))
	if id == "heavy_weight" or not direct_pickup.is_empty():
		var item_to_take: String = "heavy_weight" if id == "heavy_weight" else direct_pickup
		var item_title: String = "Heavy Brass Weight" if id == "heavy_weight" else str(obj_state.get("pickup_name", io.display_name))
		if not bool(obj_state.get("collected", false)):
			puzzle_ctrl.apply_action(PuzzleAction.pickup_item(item_to_take, id))
			puzzle_ctrl.apply_action(PuzzleAction.select_item(item_to_take))
			AudioManager.play_interact()
			var parent_node: Node3D = io.get_parent() as Node3D
			if parent_node != null:
				parent_node.visible = false
				for ch: Node in parent_node.get_children():
					if ch is StaticBody3D:
						(ch as StaticBody3D).collision_layer = 0
			io.is_interact_enabled = false
			hud.show_toast("Picked up %s." % item_title, 2.4)
			_update_objective(level_id, puzzle_ctrl.state, hud)
		return

	# 3b. Delegate Carriage 4-30 custom mechanisms before exit_door
	if not level_id in ["carriage_01", "carriage_02", "carriage_03"]:
		var handled: bool = CarriageActs1To3Logic.handle_interaction(level_id, io, puzzle_ctrl, hud, player, objects_by_id, extra, host)
		if not handled:
			handled = CarriageActs4To6Logic.handle_interaction(level_id, io, puzzle_ctrl, hud, player, objects_by_id, extra, host)
		if handled:
			return

	# 4. Loose Wooden Wall Panel (Carriage 1)
	if id == "loose_panel":
		if bool(obj_state.get("unlocked", false)):
			hud.show_inspect("Empty Wall Recess", "The mahogany panel lies open. You already took the brass key from its hook.", "wall_panel")
			return
		if sel == "screwdriver":
			puzzle_ctrl.apply_action(PuzzleAction.use_item("screwdriver", id, true))
			puzzle_ctrl.apply_action(PuzzleAction.pickup_item("small_key", id))
			puzzle_ctrl.apply_action(PuzzleAction.select_item("small_key"))
			AudioManager.play_interact()
			_animate_panel_remove(io.get_parent() as Node3D, host)
			hud.show_toast("Removed the loose panel and found a Small Brass Key!", 3.0)
			_update_objective(level_id, puzzle_ctrl.state, hud)
		else:
			var desc: String = io.description
			if state.has_item("screwdriver"):
				desc += "\n\nSelect the Screwdriver in your inventory bar to unscrew the panel."
			hud.show_inspect(io.display_name, desc, io.art_id)
		return

	# 5. Fuse Box (Carriage 2)
	if id == "fuse_box":
		if bool(obj_state.get("unlocked", false)):
			hud.show_inspect("Electrical Fuse Box", "All porcelain fuses are seated. Warm electricity hums steadily through the carriage.", "fuse_box")
			return
		if sel == "fuse":
			puzzle_ctrl.apply_action(PuzzleAction.use_item("fuse", id, true))
			puzzle_ctrl.apply_action(PuzzleAction.set_flag("lights_on", true))
			AudioManager.play_interact()
			_restore_carriage_lights(io.get_parent() as Node3D, extra, player, host)
			hud.show_toast("Electricity restored! The carriage lights turn on.", 3.0)
			_update_objective(level_id, puzzle_ctrl.state, hud)
		else:
			var desc: String = io.description
			if state.has_item("fuse"):
				desc += "\n\nSelect the Replacement Fuse in your inventory to restore power."
			hud.show_inspect(io.display_name, desc, io.art_id)
		return

	# 6. Glass Display Cabinet (Carriage 1 & Carriage 2)
	if id == "glass_cabinet":
		if level_id == "carriage_02":
			if not bool(state.get_flag("lights_on", false)):
				hud.show_inspect("Dark Display Cabinet", "In the gloom, something metallic glints faintly behind thick glass. Restore the lights first.", "cabinet")
				return
			if bool(obj_state.get("unlocked", false)):
				hud.show_inspect("Shattered Glass Cabinet", "Broken glass crunches inside the cabinet frame. You already took the carriage key.", "cabinet")
				return
			if sel == "heavy_weight":
				puzzle_ctrl.apply_action(PuzzleAction.use_item("heavy_weight", id, true))
				puzzle_ctrl.apply_action(PuzzleAction.pickup_item("carriage2_key", id))
				puzzle_ctrl.apply_action(PuzzleAction.select_item("carriage2_key"))
				AudioManager.play_interact()
				_shatter_cabinet_glass(io.get_parent() as Node3D)
				hud.show_toast("Shattered the glass and retrieved the Carriage Key!", 3.0)
				_update_objective(level_id, puzzle_ctrl.state, hud)
				return
			var cab_desc: String = "A gleaming brass carriage key hangs behind thick reinforced glass. The latch is jammed shut."
			if state.has_item("heavy_weight"):
				cab_desc += "\n\nSelect the Heavy Brass Weight in your inventory to break the glass."
			else:
				cab_desc += "\n\nFind something heavy enough to shatter the glass."
			hud.show_inspect(io.display_name, cab_desc, "cabinet")
			return
		# Carriage 1 decorative locked cabinet
		hud.show_inspect(io.display_name, io.description, io.art_id)
		return

	# 7. Heavy Trunk (Carriage 3: load onto trolley or inspect child's drawing)
	if id == "heavy_trunk":
		if not bool(state.get_flag("trunk_loaded", false)) and _is_trolley_near_trunk(io, extra):
			puzzle_ctrl.apply_action(PuzzleAction.set_flag("trunk_loaded", true))
			AudioManager.play_interact()
			_load_trunk_onto_trolley(io, extra, objects_by_id, host)
			hud.show_toast("Loaded the heavy trunk onto the luggage trolley!", 2.8)
			_update_objective(level_id, puzzle_ctrl.state, hud)
		else:
			hud.show_inspect(io.display_name, io.description, io.art_id)
		return

	# 8. Hidden Lever (Carriage 3)
	if id == "hidden_lever":
		if not bool(obj_state.get("interacted", false)):
			puzzle_ctrl.apply_action(PuzzleAction.interact(id))
			puzzle_ctrl.apply_action(PuzzleAction.set_flag("lever_active", true))
			AudioManager.play_interact()
			_animate_lever_pull(io.get_parent() as Node3D, host)
			_evaluate_carriage3_exit(puzzle_ctrl, objects_by_id, hud, host)
		else:
			hud.show_inspect("Mechanical Lever", "The brass lever is pulled down, engaging the exit lock linkage.", "lever")
		return

	# 9. Entrance Door (return to previous visited carriage, or rear balcony on carriage_01)
	if id == "entrance_door":
		if GameManager.can_enter_previous_level(level_id):
			_open_and_enter_previous(io.get_parent() as Node3D, host)
		elif level_id == GameConstants.INITIAL_LEVEL_ID and host != null and host.has_method("play_rear_balcony_routine"):
			AudioManager.play_interact()
			host.call("play_rear_balcony_routine")
		else:
			AudioManager.play_ui_click()
			hud.show_inspect(io.display_name, io.description, io.art_id)
		return

	# 10. Exit Door (all carriages)
	if id == "exit_door":
		if bool(obj_state.get("unlocked", false)):
			_open_and_enter_exit(puzzle_ctrl, io.get_parent() as Node3D, host)
			return

		var req_key: String = ""
		if level_id == "carriage_01":
			req_key = "small_key"
		elif level_id == "carriage_02":
			req_key = "carriage2_key"
		else:
			req_key = CarriageActs1To3Logic.get_required_exit_key(level_id)
			if req_key.is_empty():
				req_key = CarriageActs4To6Logic.get_required_exit_key(level_id)

		if not req_key.is_empty() and sel == req_key:
			puzzle_ctrl.apply_action(PuzzleAction.use_item(req_key, "exit_door", true))
			_open_and_enter_exit(puzzle_ctrl, io.get_parent() as Node3D, host)
			return

		var door_desc: String = io.description
		if not req_key.is_empty() and state.has_item(req_key):
			door_desc += "\n\nSelect the Key in your inventory bar to unlock this door."
		elif level_id == "carriage_03":
			var lev: bool = bool(state.get_flag("lever_active", false))
			var plt: bool = bool(state.get_flag("plate_active", false))
			door_desc = "Heavy mechanical bolts seal the baggage car door.\nLever: %s  |  Floor Platform: %s" % [
				"Engaged" if lev else "Locked",
				"Engaged" if plt else "Needs Weight",
			]
		hud.show_inspect(io.display_name, door_desc, "door")
		return

	# 10. Default: Inspect storytelling/decorative object
	AudioManager.play_ui_click()
	hud.show_inspect(io.display_name, io.description, io.art_id)


static func handle_modal_action(
	level_id: String,
	action_id: String,
	payload: Dictionary,
	puzzle_ctrl: PuzzleController,
	hud: HUDController,
	_player: PlayerController,
	objects_by_id: Dictionary,
	extra: Dictionary,
	host: Node
) -> void:
	if CarriageActs1To3Logic.handle_modal_action(level_id, action_id, payload, puzzle_ctrl, hud, objects_by_id, extra, host):
		return
	CarriageActs4To6Logic.handle_modal_action(level_id, action_id, payload, puzzle_ctrl, hud, objects_by_id, extra, host)


static func evaluate_push_plates(
	level_id: String,
	puzzle_ctrl: PuzzleController,
	objects_by_id: Dictionary,
	extra: Dictionary,
	hud: HUDController,
	host: Node
) -> void:
	if level_id == "carriage_03":
		evaluate_pressure_plate(puzzle_ctrl, objects_by_id, extra, hud, host)
	elif level_id == "carriage_09":
		CarriageActs1To3Logic.evaluate_storage_platforms(puzzle_ctrl, objects_by_id, extra, hud)


static func _open_and_enter_exit(puzzle_ctrl: PuzzleController, door_node: Node3D, _host: Node) -> void:
	AudioManager.play_interact()
	if door_node != null:
		var leaf: Node3D = door_node.find_child("DoorLeaf", true, false) as Node3D
		if leaf != null:
			var tw: Tween = leaf.create_tween()
			tw.tween_property(leaf, "rotation:y", deg_to_rad(-82.0), 0.45).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	puzzle_ctrl.apply_action(PuzzleAction.set_flag("exit_entered", true))


static func _open_and_enter_previous(door_node: Node3D, host: Node) -> void:
	AudioManager.play_interact()
	if door_node != null:
		var leaf: Node3D = door_node.find_child("DoorLeaf", true, false) as Node3D
		if leaf != null:
			var tw: Tween = leaf.create_tween()
			tw.tween_property(leaf, "rotation:y", deg_to_rad(-82.0), 0.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	if host != null and host.has_method("request_previous_carriage"):
		host.call("request_previous_carriage")


static func _animate_lid_open(root: Node3D, _host: Node) -> void:
	if root == null:
		return
	var lid: Node3D = root.find_child("SuitcaseLid", true, false) as Node3D
	if lid == null:
		lid = root.find_child("TrunkLid", true, false) as Node3D
	if lid != null:
		var tw: Tween = lid.create_tween()
		tw.tween_property(lid, "rotation:x", deg_to_rad(-95.0), 0.38).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	# If conductor trunk, reveal uniform inside
	var uniform_node: Node3D = root.find_child("ConductorUniformInside", true, false) as Node3D
	if uniform_node != null:
		uniform_node.visible = true


static func _animate_panel_remove(root: Node3D, _host: Node) -> void:
	if root == null:
		return
	var front: Node3D = root.find_child("PanelFront", true, false) as Node3D
	if front != null:
		var tw: Tween = front.create_tween()
		tw.tween_property(front, "position:y", -0.8, 0.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.finished.connect(func() -> void:
			if is_instance_valid(front):
				front.visible = false
		)
	var key_mesh: Node3D = root.find_child("HiddenKeyMesh", true, false) as Node3D
	if key_mesh != null:
		key_mesh.visible = false


static func _restore_carriage_lights(fuse_root: Node3D, extra: Dictionary, player: PlayerController, host: Node) -> void:
	if fuse_root != null:
		var door: Node3D = fuse_root.find_child("FuseBoxDoor", true, false) as Node3D
		if door != null and host != null:
			var tw: Tween = host.create_tween()
			tw.tween_property(door, "rotation:y", deg_to_rad(-95.0), 0.32)
		var bulb: MeshInstance3D = fuse_root.find_child("FuseStatusBulb", true, false) as MeshInstance3D
		if bulb != null:
			var mat := StandardMaterial3D.new()
			mat.albedo_color = Color(0.35, 0.95, 0.45)
			mat.emission_enabled = true
			mat.emission = Color(0.35, 0.95, 0.45)
			mat.emission_energy_multiplier = 2.0
			bulb.material_override = mat

	var env_ctrl: EnvironmentController = extra.get("env_controller") as EnvironmentController
	if env_ctrl != null:
		env_ctrl.apply_mood("luxury_warm")
	if player != null:
		player.set_lantern_energy(0.0)

	var lights: Array = extra.get("carriage_lights", [])
	for l: Variant in lights:
		if l is OmniLight3D and is_instance_valid(l):
			var omni: OmniLight3D = l as OmniLight3D
			if host != null:
				var tw: Tween = host.create_tween()
				tw.tween_property(omni, "light_energy", 1.35, 0.65)
			else:
				omni.light_energy = 1.35

	var bulbs: Array = extra.get("lamp_bulbs", [])
	for b: Variant in bulbs:
		if b is MeshInstance3D and is_instance_valid(b):
			var mi: MeshInstance3D = b as MeshInstance3D
			if mi.material_override is StandardMaterial3D:
				var sm: StandardMaterial3D = mi.material_override as StandardMaterial3D
				sm.emission_energy_multiplier = 1.6


static func _shatter_cabinet_glass(cab_root: Node3D) -> void:
	if cab_root == null:
		return
	var glass: Node3D = cab_root.find_child("CabinetGlass", true, false) as Node3D
	if glass != null:
		glass.visible = false
	var contents: Node3D = cab_root.find_child("CabinetContents", true, false) as Node3D
	if contents != null:
		contents.visible = false


static func _load_trunk_onto_trolley(trunk_io: InteractableObject, extra: Dictionary, objects_by_id: Dictionary, host: Node) -> void:
	var trolley_io: InteractableObject = extra.get("trolley_io") as InteractableObject
	if trolley_io == null:
		return
	var trunk_node: Node3D = trunk_io.get_parent() as Node3D
	var trolley_node: Node3D = trolley_io.get_parent() as Node3D
	if trunk_node == null or trolley_node == null:
		return

	trunk_node.reparent(trolley_node)
	trunk_node.rotation = Vector3.ZERO
	var solid: StaticBody3D = trunk_node.find_child("SolidBody", false, false) as StaticBody3D
	if solid != null:
		solid.collision_layer = 0
	if host != null:
		var tw: Tween = host.create_tween()
		tw.tween_property(trunk_node, "position", Vector3(0.05, 0.29, 0.0), 0.30).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	else:
		trunk_node.position = Vector3(0.05, 0.29, 0.0)
	trunk_io.is_interact_enabled = false

	# Reveal the hidden lever behind where the trunk sat
	var lever_io: InteractableObject = objects_by_id.get("hidden_lever") as InteractableObject
	if lever_io != null:
		lever_io.is_interact_enabled = true


static func _animate_lever_pull(lever_root: Node3D, host: Node) -> void:
	if lever_root == null or host == null:
		return
	var handle: Node3D = lever_root.find_child("LeverHandle", true, false) as Node3D
	if handle != null:
		var tw: Tween = host.create_tween()
		tw.tween_property(handle, "rotation:x", deg_to_rad(32.0), 0.32).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


static func evaluate_pressure_plate(
	puzzle_ctrl: PuzzleController,
	objects_by_id: Dictionary,
	extra: Dictionary,
	hud: HUDController,
	host: Node
) -> void:
	if puzzle_ctrl == null or puzzle_ctrl.state == null:
		return
	var plate_io: InteractableObject = objects_by_id.get("pressure_plate") as InteractableObject
	var cargo_io: InteractableObject = objects_by_id.get("crate_cargo") as InteractableObject
	var light_io: InteractableObject = objects_by_id.get("crate_light") as InteractableObject
	if plate_io == null or cargo_io == null:
		return

	var plate_xz := Vector2(plate_io.global_position.x, plate_io.global_position.z)
	var cargo_xz := Vector2(cargo_io.global_position.x, cargo_io.global_position.z)
	var cargo_on: bool = cargo_xz.distance_to(plate_xz) <= 0.72
	var was_on: bool = bool(puzzle_ctrl.state.get_flag("plate_active", false))

	if cargo_on != was_on:
		puzzle_ctrl.apply_action(PuzzleAction.set_flag("plate_active", cargo_on))
		var pad: Node3D = extra.get("plate_pad") as Node3D
		var ind: MeshInstance3D = extra.get("plate_indicator") as MeshInstance3D
		if pad != null:
			pad.position.y = 0.022 if cargo_on else 0.05
		if ind != null and ind.material_override is StandardMaterial3D:
			var sm: StandardMaterial3D = ind.material_override as StandardMaterial3D
			var col: Color = Color(0.28, 0.88, 0.38) if cargo_on else Color(0.75, 0.18, 0.14)
			sm.albedo_color = col
			sm.emission = col
		if cargo_on:
			AudioManager.play_interact()
		_evaluate_carriage3_exit(puzzle_ctrl, objects_by_id, hud, host)
	elif not cargo_on and light_io != null:
		var light_xz := Vector2(light_io.global_position.x, light_io.global_position.z)
		if light_xz.distance_to(plate_xz) <= 0.68 and not bool(puzzle_ctrl.state.get_flag("light_warned", false)):
			puzzle_ctrl.apply_action(PuzzleAction.set_flag("light_warned", true))
			hud.show_toast("That small crate is too light to trigger the platform!", 2.5)


static func _evaluate_carriage3_exit(
	puzzle_ctrl: PuzzleController,
	objects_by_id: Dictionary,
	hud: HUDController,
	host: Node
) -> void:
	var state: PuzzleState = puzzle_ctrl.state
	var lev: bool = bool(state.get_flag("lever_active", false))
	var plt: bool = bool(state.get_flag("plate_active", false))
	if lev and plt:
		if not bool(state.get_object("exit_door").get("unlocked", false)):
			puzzle_ctrl.apply_action(PuzzleAction.unlock("exit_door"))
			AudioManager.play_level_complete()
			hud.show_toast("Mechanical bolts retract — the exit door is unlocked!", 3.0)
	elif lev:
		hud.show_toast("Lever engaged! Now weigh down the floor platform.", 2.6)
	elif plt:
		hud.show_toast("Floor platform engaged! Find and pull the hidden lever.", 2.6)
	_update_objective("carriage_03", puzzle_ctrl.state, hud)


static func _update_objective(level_id: String, state: PuzzleState, hud: HUDController) -> void:
	if state == null or hud == null:
		return
	match level_id:
		"carriage_01":
			if bool(state.get_object("exit_door").get("unlocked", false)):
				hud.set_objective("Step through the unlocked door.")
			elif state.has_item("small_key"):
				hud.set_objective("Unlock the exit door with the small key.")
			elif state.has_item("screwdriver"):
				hud.set_objective("Find a loose panel to unscrew.")
			else:
				hud.set_objective("Search the suitcases for tools.")
		"carriage_02":
			if bool(state.get_object("exit_door").get("unlocked", false)):
				hud.set_objective("Step through to the baggage car.")
			elif state.has_item("carriage2_key"):
				hud.set_objective("Unlock the exit door with the key.")
			elif bool(state.get_flag("lights_on", false)):
				hud.set_objective("Break the glass cabinet to reach the key.")
			elif state.has_item("fuse"):
				hud.set_objective("Insert the fuse into the wall fuse box.")
			else:
				hud.set_objective("Search the luggage for a replacement fuse.")
		"carriage_03":
			if bool(state.get_object("exit_door").get("unlocked", false)):
				hud.set_objective("Open the exit door to complete the chapter.")
			elif bool(state.get_flag("lever_active", false)) and not bool(state.get_flag("plate_active", false)):
				hud.set_objective("Place a heavy crate on the floor platform.")
			elif bool(state.get_flag("plate_active", false)) and not bool(state.get_flag("lever_active", false)):
				hud.set_objective("Move the heavy trunk and pull the hidden lever.")
			else:
				hud.set_objective("Activate the lever and the floor platform.")
