extends Node
## Headless automated test runner scene script (loads autoloads cleanly).
## Execute with:
##   godot --headless --path . tests/test_runner.tscn


func _ready() -> void:
	call_deferred("_run_all")


func _run_all() -> void:
	SaveManager.set_save_path("user://test_runner_save.json")
	SaveManager.reset_save()

	var t: TestAssert = TestAssert.new()

	print("=== Running Nocturne Express Automated Test Suite ===")
	_run_suite("WorldGenerator", TestWorldGen.run, t)
	_run_suite("LevelLoading", TestLevelLoading.run, t)
	_run_suite("PuzzleSystem", TestPuzzleSystem.run, t)
	_run_suite("PlayerMovement", TestPlayerMovement.run, t)
	_run_suite("SaveSystem", TestSaveSystem.run, t)
	await _run_carriage_progression_tests(t)
	await _run_all_30_carriages_suite(t)
	await TestSeamlessWorld.run(get_tree(), t)

	if FileAccess.file_exists("user://test_runner_save.json"):
		DirAccess.remove_absolute(ProjectSettings.globalize_path("user://test_runner_save.json"))

	print("=== Summary: %d checks run, %d failures ===" % [t.checks_run, t.failures.size()])
	await get_tree().process_frame
	if not t.failures.is_empty():
		for msg: String in t.failures:
			push_error("FAIL: %s" % msg)
		get_tree().quit(1)
	else:
		print("ALL TESTS PASSED")
		get_tree().quit(0)


func _run_suite(suite_name: String, fn: Callable, t: TestAssert) -> void:
	var before: int = t.failures.size()
	fn.call(t)
	var added: int = t.failures.size() - before
	print("  [%s] %s" % ["PASS" if added == 0 else "FAIL", suite_name])


func _run_carriage_progression_tests(t: TestAssert) -> void:
	var before: int = t.failures.size()

	# Main Menu smoke check
	var main_menu_scene: PackedScene = ResourceLoader.load(GameConstants.MAIN_MENU_SCENE) as PackedScene
	t.check(main_menu_scene != null, "Main menu PackedScene loads")
	if main_menu_scene != null:
		var menu_inst: Node = main_menu_scene.instantiate()
		t.check(menu_inst != null, "Main menu instantiates cleanly")
		if menu_inst != null:
			get_tree().root.add_child(menu_inst)
			menu_inst.queue_free()

	var world_scene: PackedScene = ResourceLoader.load(GameConstants.GAME_WORLD_SCENE) as PackedScene
	t.check(world_scene != null, "GameWorld PackedScene loads")
	if world_scene == null:
		print("  [FAIL] CarriageProgression")
		return

	# --- 1. Carriage 1 Full Progression ---
	GameManager.current_level_id = "carriage_01"
	GameManager.set_game_state(GameManager.GameState.PLAYING)
	var w1: GameWorld = world_scene.instantiate() as GameWorld
	get_tree().root.add_child(w1)
	await get_tree().process_frame
	t.check(w1.player != null and w1.hud != null, "Carriage 1 GameWorld initializes")
	w1.player.anim_controller.skip_wakeup()
	w1.player.set_input_locked(false)

	# Open suitcase_3 -> get screwdriver
	_trigger_obj(w1, "suitcase_3")
	t.check(w1.puzzle_controller.state.has_item("screwdriver"), "C1: Screwdriver collected from suitcase_3")
	t.eq(w1.player.get_held_item_id(), "screwdriver", "C1: Held item appears in player's hand")

	# Remove loose_panel with screwdriver -> get small_key
	_trigger_obj(w1, "loose_panel")
	t.check(w1.puzzle_controller.state.has_item("small_key"), "C1: Small key obtained from loose panel")
	t.eq(w1.player.get_held_item_id(), "small_key", "C1: Small key appears in player's hand")

	# Unlock exit_door with small_key -> completes Carriage 1
	_trigger_obj(w1, "exit_door")
	t.eq(w1.puzzle_controller.state.is_completed, true, "C1: Completing exit door finishes Carriage 1")
	t.check(SaveManager.is_level_unlocked("carriage_02"), "C1: Completion unlocks Carriage 2")
	w1.queue_free()
	await get_tree().process_frame

	# --- 2. Carriage 2 Full Progression ---
	GameManager.current_level_id = "carriage_02"
	GameManager.set_game_state(GameManager.GameState.PLAYING)
	var w2: GameWorld = world_scene.instantiate() as GameWorld
	get_tree().root.add_child(w2)
	await get_tree().process_frame
	t.eq(bool(w2.puzzle_controller.state.get_flag("lights_on", false)), false, "C2: Starts in darkness")

	# Collect fuse from suitcase_c2_2 and restore fuse_box
	_trigger_obj(w2, "suitcase_c2_2")
	t.check(w2.puzzle_controller.state.has_item("fuse"), "C2: Fuse collected from suitcase")
	_trigger_obj(w2, "fuse_box")
	t.eq(bool(w2.puzzle_controller.state.get_flag("lights_on", false)), true, "C2: Lights turn on after fuse inserted")

	# Pickup heavy_weight and break glass_cabinet
	_trigger_obj(w2, "heavy_weight")
	t.check(w2.puzzle_controller.state.has_item("heavy_weight"), "C2: Heavy Brass Weight collected")

	# Verify InventoryBar touch + synthesized mouse tap selects and keeps heavy_weight selected
	w2.puzzle_controller.apply_action(PuzzleAction.select_item(""))
	t.eq(w2.puzzle_controller.state.selected_item, "", "C2: Deselected before tap test")
	var slot_center: Vector2 = w2.hud.inventory_bar._slot_rect(0).get_center()
	var touch_ev := InputEventScreenTouch.new()
	touch_ev.pressed = true
	touch_ev.position = slot_center
	w2.hud.inventory_bar._gui_input(touch_ev)
	var synth_mouse := InputEventMouseButton.new()
	synth_mouse.pressed = true
	synth_mouse.button_index = MOUSE_BUTTON_LEFT
	synth_mouse.device = InputEvent.DEVICE_ID_EMULATION
	synth_mouse.position = slot_center
	w2.hud.inventory_bar._gui_input(synth_mouse)
	t.eq(w2.puzzle_controller.state.selected_item, "heavy_weight", "C2: Tapping inventory slot keeps heavy_weight selected")

	_trigger_obj(w2, "glass_cabinet")
	t.check(w2.puzzle_controller.state.has_item("carriage2_key"), "C2: Carriage key collected from broken cabinet")

	# Unlock exit_door
	_trigger_obj(w2, "exit_door")
	t.eq(w2.puzzle_controller.state.is_completed, true, "C2: Exit door completes Carriage 2")
	t.check(SaveManager.is_level_unlocked("carriage_03"), "C2: Completion unlocks Carriage 3")
	w2.queue_free()
	await get_tree().process_frame

	# --- 3. Carriage 3 Full Progression ---
	GameManager.current_level_id = "carriage_03"
	GameManager.set_game_state(GameManager.GameState.PLAYING)
	var w3: GameWorld = world_scene.instantiate() as GameWorld
	get_tree().root.add_child(w3)
	await get_tree().process_frame

	var lever_io: InteractableObject = w3._objects_by_id.get("hidden_lever") as InteractableObject
	t.check(lever_io != null and not lever_io.is_interact_enabled, "C3: Hidden lever starts blocked by heavy trunk")

	# Move luggage_trolley beside heavy_trunk and load trunk
	var trolley_io: InteractableObject = w3._objects_by_id.get("luggage_trolley") as InteractableObject
	var trunk_io: InteractableObject = w3._objects_by_id.get("heavy_trunk") as InteractableObject
	(trolley_io.get_parent() as Node3D).position = Vector3(2.8, 0.0, -1.2)
	_trigger_obj(w3, "heavy_trunk")
	t.eq(bool(w3.puzzle_controller.state.get_flag("trunk_loaded", false)), true, "C3: Heavy trunk loaded onto trolley")
	t.check(lever_io.is_interact_enabled, "C3: Hidden lever revealed after trunk loaded")

	# Pull hidden_lever
	_trigger_obj(w3, "hidden_lever")
	t.eq(bool(w3.puzzle_controller.state.get_flag("lever_active", false)), true, "C3: Hidden lever activated")
	t.eq(bool(w3.puzzle_controller.state.get_object("exit_door").get("unlocked", false)), false, "C3: Exit still locked before pressure platform")

	# Push light crate onto platform -> should NOT activate
	var light_io: InteractableObject = w3._objects_by_id.get("crate_light") as InteractableObject
	(light_io.get_parent() as Node3D).position = Vector3(4.8, 0.0, 1.05)
	CarriageLogic.evaluate_pressure_plate(w3.puzzle_controller, w3._objects_by_id, w3._extra_refs, w3.hud, w3)
	t.eq(bool(w3.puzzle_controller.state.get_flag("plate_active", false)), false, "C3: Light crate insufficient for pressure platform")

	# Push heavy cargo crate onto platform -> activates platform & unlocks exit!
	var cargo_io: InteractableObject = w3._objects_by_id.get("crate_cargo") as InteractableObject
	(cargo_io.get_parent() as Node3D).position = Vector3(4.8, 0.0, 1.05)
	CarriageLogic.evaluate_pressure_plate(w3.puzzle_controller, w3._objects_by_id, w3._extra_refs, w3.hud, w3)
	t.eq(bool(w3.puzzle_controller.state.get_flag("plate_active", false)), true, "C3: Cargo crate activates pressure platform")
	t.eq(bool(w3.puzzle_controller.state.get_object("exit_door").get("unlocked", false)), true, "C3: Exit door unlocks when both mechanisms engaged")

	_trigger_obj(w3, "exit_door")
	t.eq(w3.puzzle_controller.state.is_completed, true, "C3: Exit door completes Carriage 3")
	w3.queue_free()
	await get_tree().process_frame

	var added: int = t.failures.size() - before
	print("  [%s] CarriageProgression" % ["PASS" if added == 0 else "FAIL"])


func _run_all_30_carriages_suite(t: TestAssert) -> void:
	var before: int = t.failures.size()
	await TestAllCarriages.run(get_tree(), t)
	var added: int = t.failures.size() - before
	print("  [%s] All30Carriages" % ["PASS" if added == 0 else "FAIL"])


func _trigger_obj(world: GameWorld, obj_id: String) -> void:
	var io: InteractableObject = world._objects_by_id.get(obj_id) as InteractableObject
	if io == null:
		return
	CarriageLogic.handle_interaction(
		world._level_def.level_id,
		io,
		world.puzzle_controller,
		world.hud,
		world.player,
		world._objects_by_id,
		world._extra_refs,
		world
	)
	world.hud.hide_inspect()
