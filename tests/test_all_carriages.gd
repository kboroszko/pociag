class_name TestAllCarriages
extends RefCounted
## End-to-end automated playthrough and negative-case tests for Carriages 4 through 30
## plus pure evaluator tests.


static func run(tree: SceneTree, t: TestAssert) -> void:
	_test_evaluators(t)

	var world_scene: PackedScene = ResourceLoader.load(GameConstants.GAME_WORLD_SCENE) as PackedScene
	if world_scene == null:
		t.check(false, "GameWorld scene loads for 30-carriage test")
		return

	await _test_c04(tree, world_scene, t)
	await _test_c05(tree, world_scene, t)
	await _test_c06(tree, world_scene, t)
	await _test_c07(tree, world_scene, t)
	await _test_c08(tree, world_scene, t)
	await _test_c09(tree, world_scene, t)
	await _test_c10(tree, world_scene, t)
	await _test_c11(tree, world_scene, t)
	await _test_c12(tree, world_scene, t)
	await _test_c13(tree, world_scene, t)
	await _test_c14(tree, world_scene, t)
	await _test_c15(tree, world_scene, t)
	await _test_c16(tree, world_scene, t)
	await _test_c17(tree, world_scene, t)
	await _test_c18(tree, world_scene, t)
	await _test_c19(tree, world_scene, t)
	await _test_c20(tree, world_scene, t)
	await _test_c21(tree, world_scene, t)
	await _test_c22(tree, world_scene, t)
	await _test_c23(tree, world_scene, t)
	await _test_c24(tree, world_scene, t)
	await _test_c25(tree, world_scene, t)
	await _test_c26(tree, world_scene, t)
	await _test_c27(tree, world_scene, t)
	await _test_c28(tree, world_scene, t)
	await _test_c29(tree, world_scene, t)
	await _test_c30(tree, world_scene, t)
	await _test_regressions(tree, world_scene, t)


static func _test_evaluators(t: TestAssert) -> void:
	var w_bad: Dictionary = CarriagePuzzleEvaluators.evaluate_wiring({"Red": "GND"}, {"Red": "12V"})
	t.eq(bool(w_bad["valid_so_far"]), false, "Evaluator detects wrong wire")
	var w_ok: Dictionary = CarriagePuzzleEvaluators.evaluate_wiring({"Red": "12V"}, {"Red": "12V"})
	t.eq(bool(w_ok["complete"]), true, "Evaluator detects complete wiring")

	var c_res: Dictionary = CarriagePuzzleEvaluators.evaluate_coupled_lamps(
		[true, true, true, false],
		[[0, 1], [1, 2], [2, 3], [0, 2]],
		[false, false, false, false],
		[true, false, false, true]
	)
	t.eq(bool(c_res["solved"]), true, "Evaluator solves coupled signal switches")


static func _spawn(tree: SceneTree, world_scene: PackedScene, cid: String) -> GameWorld:
	GameManager.current_level_id = cid
	GameManager.set_game_state(GameManager.GameState.PLAYING)
	var w: GameWorld = world_scene.instantiate() as GameWorld
	tree.root.add_child(w)
	await tree.process_frame
	w.player.anim_controller.skip_wakeup()
	w.player.set_input_locked(false)
	return w


static func _cleanup(tree: SceneTree, w: GameWorld) -> void:
	w.hud.hide_puzzle_modal()
	w.hud.hide_inspect()
	w.queue_free()
	await tree.process_frame


static func _trig(w: GameWorld, obj_id: String) -> void:
	var io: InteractableObject = w._objects_by_id.get(obj_id) as InteractableObject
	if io == null:
		return
	CarriageLogic.handle_interaction(w._level_def.level_id, io, w.puzzle_controller, w.hud, w.player, w._objects_by_id, w._extra_refs, w)
	w.hud.hide_inspect()


static func _mod(w: GameWorld, act_id: String, payload: Dictionary = {}) -> void:
	CarriageLogic.handle_modal_action(w._level_def.level_id, act_id, payload, w.puzzle_controller, w.hud, w.player, w._objects_by_id, w._extra_refs, w)


static func _finish_exit(w: GameWorld, t: TestAssert, cid: String, next_cid: String = "") -> void:
	_trig(w, "exit_door")
	t.eq(w.puzzle_controller.state.is_completed, true, "%s completes cleanly" % cid)
	if not next_cid.is_empty():
		t.check(SaveManager.is_level_unlocked(next_cid), "%s unlocks %s" % [cid, next_cid])


static func _test_c04(tree: SceneTree, ws: PackedScene, t: TestAssert) -> void:
	var w: GameWorld = await _spawn(tree, ws, "carriage_04")
	_trig(w, "toolbox_wires")
	_trig(w, "locker_fuse")
	_trig(w, "generator")
	_trig(w, "control_panel")
	# Blow fuse with wrong wire first
	_mod(w, "wire_select_src", {"id": "Red"}); _mod(w, "wire_connect_dst", {"id": "GND"})
	_mod(w, "wire_submit")
	t.eq(bool(w.puzzle_controller.state.get_flag("c4_fuse_ok", true)), false, "C4: Wrong wire blows fuse")
	# Replace fuse and wire properly
	_mod(w, "replace_fuse")
	t.eq(bool(w.puzzle_controller.state.get_flag("c4_fuse_ok", false)), true, "C4: Spare fuse restores circuit")
	_mod(w, "wire_select_src", {"id": "Red"}); _mod(w, "wire_connect_dst", {"id": "12V"})
	_mod(w, "wire_select_src", {"id": "Blue"}); _mod(w, "wire_connect_dst", {"id": "GND"})
	_mod(w, "wire_select_src", {"id": "Amber"}); _mod(w, "wire_connect_dst", {"id": "AUX"})
	_mod(w, "wire_submit")
	await _finish_exit(w, t, "carriage_04", "carriage_05")
	await _cleanup(tree, w)


static func _test_c05(tree: SceneTree, ws: PackedScene, t: TestAssert) -> void:
	var w: GameWorld = await _spawn(tree, ws, "carriage_05")
	_trig(w, "locked_cabinet")
	w.puzzle_controller.apply_action(PuzzleAction.set_flag("c5_code", ["1", "2", "3", "4"]))
	_mod(w, "keypad_submit")
	t.check(not w.puzzle_controller.state.has_item("dining_key"), "C5: Wrong code rejected")
	w.puzzle_controller.apply_action(PuzzleAction.set_flag("c5_code", ["3", "7", "9", "1"]))
	_mod(w, "keypad_submit")
	t.check(w.puzzle_controller.state.has_item("dining_key"), "C5: Code 3791 unlocks key")
	await _finish_exit(w, t, "carriage_05", "carriage_06")
	await _cleanup(tree, w)


static func _test_c06(tree: SceneTree, ws: PackedScene, t: TestAssert) -> void:
	var w: GameWorld = await _spawn(tree, ws, "carriage_06")
	_trig(w, "flowerpot_2")
	_trig(w, "water_pump")
	# Target gate rotations: straight=0 (E-W), corner2=2 (S-W), corner3=0 (N-E)
	w.puzzle_controller.apply_action(PuzzleAction.set_flag("c6_gates", [0, 2, 0]))
	_trig(w, "fountain")
	_mod(w, "grid_action")
	t.check(w.puzzle_controller.state.has_item("greenhouse_key"), "C6: Fountain lifts Greenhouse Key")
	await _finish_exit(w, t, "carriage_06", "carriage_07")
	await _cleanup(tree, w)


static func _test_c07(tree: SceneTree, ws: PackedScene, t: TestAssert) -> void:
	var w: GameWorld = await _spawn(tree, ws, "carriage_07")
	_trig(w, "drawer_small"); _trig(w, "toolbox_med"); _trig(w, "cabinet_large")
	_trig(w, "workshop_machine")
	# Try wrong gear on shaft 0
	w.puzzle_controller.apply_action(PuzzleAction.select_item("gear_large"))
	_mod(w, "slot_tap", {"index": 0})
	t.check(w.puzzle_controller.state.has_item("gear_large"), "C7: Wrong shaft rejects Large Gear")
	w.puzzle_controller.apply_action(PuzzleAction.select_item("gear_small")); _mod(w, "slot_tap", {"index": 0})
	w.puzzle_controller.apply_action(PuzzleAction.select_item("gear_medium")); _mod(w, "slot_tap", {"index": 1})
	w.puzzle_controller.apply_action(PuzzleAction.select_item("gear_large")); _mod(w, "slot_tap", {"index": 2})
	_mod(w, "assembly_submit")
	await _finish_exit(w, t, "carriage_07", "carriage_08")
	await _cleanup(tree, w)


static func _test_c08(tree: SceneTree, ws: PackedScene, t: TestAssert) -> void:
	var w: GameWorld = await _spawn(tree, ws, "carriage_08")
	_trig(w, "clock_drawer"); _trig(w, "clock_sofa")
	w.puzzle_controller.apply_action(PuzzleAction.select_item("clock_hand")); _trig(w, "clock_2")
	w.puzzle_controller.apply_action(PuzzleAction.select_item("clock_hand_2")); _trig(w, "clock_4")
	_trig(w, "clock_1")
	w.puzzle_controller.apply_action(PuzzleAction.set_flag("c8_times", [3, 6, 9, 12]))
	_mod(w, "dial_submit")
	t.check(w.puzzle_controller.state.has_item("clock_key"), "C8: Synchronizing clocks yields key")
	await _finish_exit(w, t, "carriage_08", "carriage_09")
	await _cleanup(tree, w)


static func _test_c09(tree: SceneTree, ws: PackedScene, t: TestAssert) -> void:
	var w: GameWorld = await _spawn(tree, ws, "carriage_09")
	var pairs: Dictionary = {"crate_star": "plat_a", "crate_moon": "plat_b", "crate_sun": "plat_c", "crate_anchor": "plat_d"}
	for cid: String in pairs.keys():
		var c_node: Node3D = (w._objects_by_id[cid] as InteractableObject).get_parent() as Node3D
		var p_node: Node3D = (w._objects_by_id[pairs[cid]] as InteractableObject).get_parent() as Node3D
		c_node.position = p_node.position
	CarriageLogic.evaluate_push_plates("carriage_09", w.puzzle_controller, w._objects_by_id, w._extra_refs, w.hud, w)
	t.check(w.puzzle_controller.state.has_item("storage_key"), "C9: Sorting crates yields Storage Key")
	await _finish_exit(w, t, "carriage_09", "carriage_10")
	await _cleanup(tree, w)


static func _test_c10(tree: SceneTree, ws: PackedScene, t: TestAssert) -> void:
	var w: GameWorld = await _spawn(tree, ws, "carriage_10")
	_trig(w, "parts_drawer"); _trig(w, "shelf_box"); _trig(w, "mini_loco_prop")
	_trig(w, "railway_table")
	_mod(w, "grid_tap", {"x": 2, "y": 0})
	_mod(w, "grid_tap", {"x": 3, "y": 1})
	# Path: (0,1)->(1,1) corner(3:W-N)->(1,0) corner(1:E-S)->(2,0) straight(0:E-W)->(3,0) corner(2:S-W)->(3,1) straight(1:N-S)->(3,2) sink
	w.puzzle_controller.apply_action(PuzzleAction.set_flag("c10_rots", [1, 2, 3, 1]))
	_mod(w, "grid_action")
	t.eq(bool(w.puzzle_controller.state.get_flag("loco_activated", false)), true, "C10: Locomotive activates switch")
	await _finish_exit(w, t, "carriage_10", "carriage_11")
	await _cleanup(tree, w)


static func _test_c11(tree: SceneTree, ws: PackedScene, t: TestAssert) -> void:
	var w: GameWorld = await _spawn(tree, ws, "carriage_11")
	_trig(w, "library_cabinet")
	w.puzzle_controller.apply_action(PuzzleAction.set_flag("c11_syms", ["COMP", "OWL", "CRWN", "LANT", "ROSE"]))
	_mod(w, "keypad_submit")
	t.check(w.puzzle_controller.state.has_item("library_key"), "C11: Chronological symbols yield key")
	await _finish_exit(w, t, "carriage_11", "carriage_12")
	await _cleanup(tree, w)


static func _test_c12(tree: SceneTree, ws: PackedScene, t: TestAssert) -> void:
	var w: GameWorld = await _spawn(tree, ws, "carriage_12")
	_trig(w, "heating_stove")
	w.puzzle_controller.apply_action(PuzzleAction.set_flag("c12_mix", [3, 2, 1, 4]))
	_mod(w, "dial_submit")
	await _finish_exit(w, t, "carriage_12", "carriage_13")
	await _cleanup(tree, w)


static func _test_c13(tree: SceneTree, ws: PackedScene, t: TestAssert) -> void:
	var w: GameWorld = await _spawn(tree, ws, "carriage_13")
	_trig(w, "aquarium_panel")
	w.puzzle_controller.apply_action(PuzzleAction.set_flag("c13_valves", [3, 1, 2]))
	_mod(w, "dial_submit")
	t.check(w.puzzle_controller.state.has_item("aquarium_key"), "C13: Balanced tanks yield key")
	await _finish_exit(w, t, "carriage_13", "carriage_14")
	await _cleanup(tree, w)


static func _test_c14(tree: SceneTree, ws: PackedScene, t: TestAssert) -> void:
	var w: GameWorld = await _spawn(tree, ws, "carriage_14")
	_trig(w, "piano")
	for note: String in ["C", "E", "G", "A", "E"]:
		_mod(w, "piano_key", {"note": note})
	t.check(w.puzzle_controller.state.has_item("music_key"), "C14: Melody C-E-G-A-E yields key")
	await _finish_exit(w, t, "carriage_14", "carriage_15")
	await _cleanup(tree, w)


static func _test_c15(tree: SceneTree, ws: PackedScene, t: TestAssert) -> void:
	var w: GameWorld = await _spawn(tree, ws, "carriage_15")
	_trig(w, "orrery")
	w.puzzle_controller.apply_action(PuzzleAction.set_flag("c15_rings", [0, 1, 2, 3]))
	_mod(w, "dial_submit")
	t.check(w.puzzle_controller.state.has_item("observatory_key"), "C15: Star alignment yields key")
	await _finish_exit(w, t, "carriage_15", "carriage_16")
	await _cleanup(tree, w)


static func _test_c16(tree: SceneTree, ws: PackedScene, t: TestAssert) -> void:
	var w: GameWorld = await _spawn(tree, ws, "carriage_16")
	_trig(w, "basket_delicate"); _trig(w, "basket_linen"); _trig(w, "basket_wool")
	w.puzzle_controller.apply_action(PuzzleAction.set_flag("c16_cfg", [[0, 0], [2, 2], [1, 1]]))
	# Out-of-order attempt on Washer 2 must fail
	_trig(w, "washer_2"); _mod(w, "dial_submit")
	t.eq(bool(w.puzzle_controller.state.get_flag("c16_done", false)), false, "C16: Out-of-order washer rejected")
	_trig(w, "washer_1"); _mod(w, "dial_submit")
	_trig(w, "washer_2"); _mod(w, "dial_submit")
	_trig(w, "washer_3"); _mod(w, "dial_submit")
	t.check(w.puzzle_controller.state.has_item("laundry_key"), "C16: Sequential washers yield key")
	await _finish_exit(w, t, "carriage_16", "carriage_17")
	await _cleanup(tree, w)


static func _test_c17(tree: SceneTree, ws: PackedScene, t: TestAssert) -> void:
	var w: GameWorld = await _spawn(tree, ws, "carriage_17")
	_trig(w, "camera_panel")
	w.puzzle_controller.apply_action(PuzzleAction.set_flag("c17_cam_dirs", [3, 3]))
	_mod(w, "dial_submit")
	_trig(w, "sensor_box")
	w.puzzle_controller.apply_action(PuzzleAction.set_flag("c17_conns", {"CamFeed": "BYPASS", "Motion": "OFF", "DoorMag": "OPEN"}))
	_mod(w, "wire_submit")
	_trig(w, "guard_desk")
	_trig(w, "vent_panel")
	t.check(w.puzzle_controller.state.has_item("keycard"), "C17: Vent yields keycard")
	_trig(w, "alarm_console")
	await _finish_exit(w, t, "carriage_17", "carriage_18")
	await _cleanup(tree, w)


static func _test_c18(tree: SceneTree, ws: PackedScene, t: TestAssert) -> void:
	var w: GameWorld = await _spawn(tree, ws, "carriage_18")
	_trig(w, "w10_prop"); _trig(w, "w20_crate")
	_trig(w, "elevator_rig")
	_mod(w, "add_10"); _mod(w, "add_20")
	_mod(w, "cw_up"); _mod(w, "cw_up") # 10 + 10 + 10 = 30 kg
	_mod(w, "ride_up")
	t.check(w.puzzle_controller.state.has_item("elevator_key"), "C18: Balanced elevator lifts to key")
	await _finish_exit(w, t, "carriage_18", "carriage_19")
	await _cleanup(tree, w)


static func _test_c19(tree: SceneTree, ws: PackedScene, t: TestAssert) -> void:
	var w: GameWorld = await _spawn(tree, ws, "carriage_19")
	for i: int in range(1, 7):
		_trig(w, "frag_%d" % i)
	_trig(w, "evidence_table")
	w.puzzle_controller.apply_action(PuzzleAction.set_flag("c19_strips", [1, 2, 2]))
	_mod(w, "dial_submit")
	t.eq(bool(w.puzzle_controller.state.get_flag("c19_doc_built", false)), true, "C19: Reconstructed document strips")
	_trig(w, "archive_terminal")
	w.puzzle_controller.apply_action(PuzzleAction.set_flag("c19_code", ["8", "4", "2", "6"]))
	_mod(w, "keypad_submit")
	await _finish_exit(w, t, "carriage_19", "carriage_20")
	await _cleanup(tree, w)


static func _test_c20(tree: SceneTree, ws: PackedScene, t: TestAssert) -> void:
	var w: GameWorld = await _spawn(tree, ws, "carriage_20")
	_trig(w, "pipe_bin_1"); _trig(w, "pipe_bin_2"); _trig(w, "pipe_bin_3")
	w.puzzle_controller.apply_action(PuzzleAction.select_item("pipe_1")); _trig(w, "leak_pipe_1")
	w.puzzle_controller.apply_action(PuzzleAction.select_item("pipe_2")); _trig(w, "leak_pipe_2")
	w.puzzle_controller.apply_action(PuzzleAction.select_item("pipe_3")); _trig(w, "leak_pipe_3")
	t.check(not w.puzzle_controller.state.has_item("pipe_1") and not w.puzzle_controller.state.has_item("pipe_3"), "C20: Pipe connectors consumed")
	_trig(w, "boiler_console")
	w.puzzle_controller.apply_action(PuzzleAction.set_flag("c20_valves", [3, 2, 3]))
	_mod(w, "dial_submit")
	await _finish_exit(w, t, "carriage_20", "carriage_21")
	await _cleanup(tree, w)


static func _test_c21(tree: SceneTree, ws: PackedScene, t: TestAssert) -> void:
	var w: GameWorld = await _spawn(tree, ws, "carriage_21")
	for i: int in range(1, 6):
		_trig(w, "block_%d" % i)
	_trig(w, "printing_press")
	w.puzzle_controller.apply_action(PuzzleAction.set_flag("c21_letters", ["S", "T", "E", "A", "M"]))
	_mod(w, "keypad_submit")
	_trig(w, "exit_door")
	w.puzzle_controller.apply_action(PuzzleAction.set_flag("c21_code", ["5", "8", "2", "1"]))
	_mod(w, "keypad_submit")
	await _finish_exit(w, t, "carriage_21", "carriage_22")
	await _cleanup(tree, w)


static func _test_c22(tree: SceneTree, ws: PackedScene, t: TestAssert) -> void:
	var w: GameWorld = await _spawn(tree, ws, "carriage_22")
	_trig(w, "signal_console")
	_mod(w, "toggle_switch", {"index": 0})
	_mod(w, "toggle_switch", {"index": 1})
	_mod(w, "toggle_switch", {"index": 2})
	await _finish_exit(w, t, "carriage_22", "carriage_23")
	await _cleanup(tree, w)


static func _test_c23(tree: SceneTree, ws: PackedScene, t: TestAssert) -> void:
	var w: GameWorld = await _spawn(tree, ws, "carriage_23")
	_trig(w, "ice_crate_1"); _trig(w, "ice_crate_2")
	w.puzzle_controller.apply_action(PuzzleAction.select_item("pipe_1")); _trig(w, "cooling_unit")
	w.puzzle_controller.apply_action(PuzzleAction.select_item("pipe_2")); _trig(w, "cooling_unit")
	t.check(not w.puzzle_controller.state.has_item("pipe_1") and not w.puzzle_controller.state.has_item("pipe_2"), "C23: Coolant pipes consumed")
	w.puzzle_controller.apply_action(PuzzleAction.set_flag("c23_valves", [3, 2, 2]))
	_mod(w, "dial_submit")
	await _finish_exit(w, t, "carriage_23", "carriage_24")
	await _cleanup(tree, w)


static func _test_c24(tree: SceneTree, ws: PackedScene, t: TestAssert) -> void:
	var w: GameWorld = await _spawn(tree, ws, "carriage_24")
	for i: int in range(1, 7):
		_trig(w, "pfrag_%d" % i)
	_trig(w, "easel_1"); _trig(w, "easel_2"); _trig(w, "easel_3")
	_trig(w, "gallery_vault")
	w.puzzle_controller.apply_action(PuzzleAction.set_flag("c24_syms", ["CRWN", "CHAL", "FETH"]))
	_mod(w, "keypad_submit")
	await _finish_exit(w, t, "carriage_24", "carriage_25")
	await _cleanup(tree, w)


static func _test_c25(tree: SceneTree, ws: PackedScene, t: TestAssert) -> void:
	var w: GameWorld = await _spawn(tree, ws, "carriage_25")
	_trig(w, "lab_bench")
	_mod(w, "add_comp", {"id": "Ether"})
	_mod(w, "add_comp", {"id": "Cobalt"})
	_mod(w, "add_comp", {"id": "Amber"})
	_mod(w, "ignite")
	await _finish_exit(w, t, "carriage_25", "carriage_26")
	await _cleanup(tree, w)


static func _test_c26(tree: SceneTree, ws: PackedScene, t: TestAssert) -> void:
	var w: GameWorld = await _spawn(tree, ws, "carriage_26")
	_trig(w, "lock_1")
	w.puzzle_controller.apply_action(PuzzleAction.set_flag("c26_sub_0", ["3", "4"]))
	_mod(w, "keypad_submit")
	_trig(w, "lock_2")
	w.puzzle_controller.apply_action(PuzzleAction.set_flag("c26_sub_1_w", {"Red": "LIVE", "Blue": "COIL"}))
	_mod(w, "wire_submit")
	_trig(w, "lock_3")
	w.puzzle_controller.apply_action(PuzzleAction.set_flag("c26_sub_2", [3, 15]))
	_mod(w, "dial_submit")
	_trig(w, "lock_4")
	_mod(w, "toggle_switch", {"index": 0})
	_trig(w, "lock_5")
	w.puzzle_controller.apply_action(PuzzleAction.set_flag("c26_sub_4", ["4", "4"]))
	_mod(w, "keypad_submit")
	t.eq((w.puzzle_controller.state.get_flag("c26_solved", []) as Array).count(true), 5, "C26: All 5 distinct compartment locks solved")
	_trig(w, "exit_door")
	w.puzzle_controller.apply_action(PuzzleAction.set_flag("c26_door_code", ["9", "4", "7", "1", "2"]))
	_mod(w, "keypad_submit")
	await _finish_exit(w, t, "carriage_26", "carriage_27")
	await _cleanup(tree, w)


static func _test_c27(tree: SceneTree, ws: PackedScene, t: TestAssert) -> void:
	var w: GameWorld = await _spawn(tree, ws, "carriage_27")
	_trig(w, "chest_weight"); _trig(w, "chest_gear")
	w.puzzle_controller.apply_action(PuzzleAction.select_item("heavy_weight")); _trig(w, "stage_2")
	w.puzzle_controller.apply_action(PuzzleAction.select_item("drive_gear")); _trig(w, "stage_3")
	t.check(not w.puzzle_controller.state.has_item("heavy_weight") and not w.puzzle_controller.state.has_item("drive_gear"), "C27: Weight and Drive Gear consumed")
	# Jam out of order then reset
	_trig(w, "stage_3")
	t.eq(bool(w.puzzle_controller.state.get_flag("c27_jammed", false)), true, "C27: Out-of-order jams cleanly")
	_trig(w, "reset_lever")
	t.eq(bool(w.puzzle_controller.state.get_flag("c27_jammed", false)), false, "C27: Reset lever clears jam")
	_trig(w, "stage_1"); _trig(w, "stage_2"); _trig(w, "stage_3"); _trig(w, "stage_4")
	await _finish_exit(w, t, "carriage_27", "carriage_28")
	await _cleanup(tree, w)


static func _test_c28(tree: SceneTree, ws: PackedScene, t: TestAssert) -> void:
	var w: GameWorld = await _spawn(tree, ws, "carriage_28")
	_trig(w, "lens_pedestal")
	_trig(w, "mirror_console")
	_mod(w, "grid_tap", {"x": 1, "y": 1})
	w.puzzle_controller.apply_action(PuzzleAction.set_flag("c28_rots", [1, 0, 0, 1]))
	_mod(w, "grid_action")
	await _finish_exit(w, t, "carriage_28", "carriage_29")
	await _cleanup(tree, w)


static func _test_c29(tree: SceneTree, ws: PackedScene, t: TestAssert) -> void:
	var w: GameWorld = await _spawn(tree, ws, "carriage_29")
	_trig(w, "power_console")
	w.puzzle_controller.apply_action(PuzzleAction.set_flag("c29_pconns", {"Power": "MAIN", "Brake": "24V", "Nav": "COMP"}))
	_mod(w, "wire_submit")
	_trig(w, "brake_console")
	w.puzzle_controller.apply_action(PuzzleAction.set_flag("c29_bval", [2, 3]))
	_mod(w, "dial_submit")
	_trig(w, "nav_console")
	w.puzzle_controller.apply_action(PuzzleAction.set_flag("c29_nav_dirs", ["N", "E", "N"]))
	_mod(w, "keypad_submit")
	_trig(w, "throttle_console")
	w.puzzle_controller.apply_action(PuzzleAction.set_flag("c29_code", ["4", "8", "2", "9"]))
	_mod(w, "keypad_submit")
	await _finish_exit(w, t, "carriage_29", "carriage_30")
	await _cleanup(tree, w)


static func _test_c30(tree: SceneTree, ws: PackedScene, t: TestAssert) -> void:
	var w: GameWorld = await _spawn(tree, ws, "carriage_30")
	_trig(w, "station_gears")
	w.puzzle_controller.apply_action(PuzzleAction.set_flag("c30_g", [2, 4, 3]))
	_mod(w, "dial_submit")
	_trig(w, "station_circuit")
	w.puzzle_controller.apply_action(PuzzleAction.set_flag("c30_wconns", {"HV": "CORE", "GND": "SHIELD", "SIG": "LOCK"}))
	_mod(w, "wire_submit")
	_trig(w, "station_valves")
	w.puzzle_controller.apply_action(PuzzleAction.set_flag("c30_v", [2, 2]))
	_mod(w, "dial_submit")
	_trig(w, "station_clocks")
	w.puzzle_controller.apply_action(PuzzleAction.set_flag("c30_cl", [12, 6]))
	_mod(w, "dial_submit")
	_trig(w, "station_weights")
	w.puzzle_controller.apply_action(PuzzleAction.set_flag("c30_wt", [35, 35]))
	_mod(w, "dial_submit")
	_trig(w, "station_crest")
	w.puzzle_controller.apply_action(PuzzleAction.set_flag("c30_crest", ["CRWN", "STAR", "KEY", "SUN"]))
	_mod(w, "keypad_submit")
	await _finish_exit(w, t, "carriage_30")
	await _cleanup(tree, w)


static func _test_regressions(tree: SceneTree, ws: PackedScene, t: TestAssert) -> void:
	# 1. VirtualJoystick resets when hidden mid-drag
	var w3: GameWorld = await _spawn(tree, ws, "carriage_03")
	var joy: TouchJoystick = w3.hud.joystick
	var touch := InputEventScreenTouch.new()
	touch.index = 0
	touch.pressed = true
	touch.position = joy.size * 0.5 + Vector2(30.0, 0.0)
	joy._gui_input(touch)
	t.check(joy.get_direction().length() > 0.1, "Reg: Joystick registers drag")
	w3.hud.show_inspect("Test", "Hide joystick mid-drag", "inspect")
	await tree.process_frame
	t.eq(joy.get_direction(), Vector2.ZERO, "Reg: Joystick resets direction when hidden mid-drag")
	w3.hud.hide_inspect()

	# 2. Push/pull blocks player from entering heavy crate collider
	var cargo: Node3D = (w3._objects_by_id["crate_cargo"] as InteractableObject).get_parent() as Node3D
	w3.player.position = Vector3(cargo.position.x + 1.0, 0.0, cargo.position.z)
	w3.player.set_grab_target(cargo)
	for _step: int in range(40):
		w3._on_push_move_requested(Vector2(0.15, 0.0))
	var heavy2: Node3D = (w3._objects_by_id["crate_heavy_2"] as InteractableObject).get_parent() as Node3D
	t.check(absf(w3.player.position.x - heavy2.position.x) >= 0.70, "Reg: Push/pull prevents player from walking inside heavy crate")
	w3.player.clear_grab_target()
	await _cleanup(tree, w3)

	# 3. No completion modal when advancing to next carriage; loading bar exists
	t.check(SceneManager.get_loading_bar() != null, "Nav: SceneManager provides ProgressBar loading bar")
	GameManager.clear_all_snapshots()
	SaveManager.reset_save()
	var w1: GameWorld = await _spawn(tree, ws, "carriage_01")
	_trig(w1, "suitcase_3")
	_trig(w1, "loose_panel")
	_trig(w1, "exit_door")
	t.eq(w1.hud.complete_overlay.visible, false, "Nav: No modal with buttons shown when moving to next carriage")
	w1._save_current_snapshot()
	await _cleanup(tree, w1)

	# 4. Back-and-forth traversal & state preservation between visited carriages
	SaveManager.mark_level_visited("carriage_02")
	var w2: GameWorld = await _spawn(tree, ws, "carriage_02")
	t.check(GameManager.can_enter_previous_level("carriage_02"), "Nav: Can return from Carriage 2 to visited Carriage 1")
	t.eq(CarriageLogic.get_context_icon("carriage_02", w2._objects_by_id["entrance_door"] as InteractableObject, w2.puzzle_controller.state, w2._extra_refs), "hand", "Nav: Entrance door shows hand icon for visited previous carriage")
	t.eq(w2.hud.prev_carriage_btn.visible, true, "Nav: HUD < button visible for visited previous carriage")
	t.eq(w2.hud.next_carriage_btn.visible, false, "Nav: HUD > button hidden when next carriage not yet visited")
	_trig(w2, "suitcase_c2_2")
	t.check(w2.puzzle_controller.state.has_item("fuse"), "Nav: Carriage 2 state updated before going back")
	w2._save_current_snapshot()
	await _cleanup(tree, w2)

	# Simulate returning to Carriage 1 from Exit side
	GameManager._spawn_from_exit = true
	GameManager._entered_via_traversal = true
	var w1_back: GameWorld = await _spawn(tree, ws, "carriage_01")
	t.check(w1_back.player.position.x > 5.0, "Nav: Returning backwards spawns player near East exit door")
	t.check(bool(w1_back.puzzle_controller.state.get_object("exit_door").get("unlocked", false)), "Nav: Carriage 1 exit door stays unlocked on return")
	t.eq(w1_back.hud.next_carriage_btn.visible, true, "Nav: HUD > button visible when Carriage 2 was already visited")
	await _cleanup(tree, w1_back)

	# Return forward to Carriage 2 and confirm progress preserved
	GameManager._spawn_from_exit = false
	GameManager._entered_via_traversal = true
	var w2_back: GameWorld = await _spawn(tree, ws, "carriage_02")
	t.check(w2_back.puzzle_controller.state.has_item("fuse"), "Nav: Carriage 2 preserves picked-up fuse after round-trip")
	await _cleanup(tree, w2_back)

	# 4b. Edge cases: returning to completed c07 without snapshot & c23 thaw visual
	GameManager.clear_carriage_snapshot("carriage_07")
	SaveManager.mark_level_completed("carriage_07")
	GameManager._spawn_from_exit = true
	GameManager._entered_via_traversal = true
	var w7_back: GameWorld = await _spawn(tree, ws, "carriage_07")
	var bc_node: Node3D = (w7_back._objects_by_id["blocking_cargo"] as InteractableObject).get_parent() as Node3D
	t.check(bc_node.position.z < -1.0, "Nav: Completed C7 without snapshot moves blocking_cargo clear of East spawn")
	t.check(Vector2(w7_back.player.position.x, w7_back.player.position.z).distance_to(Vector2(bc_node.position.x, bc_node.position.z)) > 1.2, "Nav: C7 East return spawn clear of blocking_cargo")
	await _cleanup(tree, w7_back)

	GameManager.clear_carriage_snapshot("carriage_23")
	SaveManager.mark_level_completed("carriage_23")
	GameManager._spawn_from_exit = true
	GameManager._entered_via_traversal = true
	var w23_back: GameWorld = await _spawn(tree, ws, "carriage_23")
	var ice_node: Node3D = w23_back._extra_refs.get("frozen_lock_ice") as Node3D
	t.check(ice_node != null and not ice_node.visible, "Nav: Completed C23 keeps frozen_lock_ice hidden on return")
	await _cleanup(tree, w23_back)

	# 4c. Debug skip button unlocks exit and advances progression without solving puzzle
	SaveManager.reset_save()
	GameManager.clear_all_snapshots()
	var w_dbg: GameWorld = await _spawn(tree, ws, "carriage_04")
	t.check(w_dbg.hud.debug_skip_btn != null and w_dbg.hud.debug_skip_btn.visible, "Debug: DBG >> button visible on HUD")
	w_dbg.hud.debug_skip_btn.pressed.emit()
	t.eq(w_dbg.puzzle_controller.state.is_completed, true, "Debug: DBG >> completes carriage_04 without solving puzzle")
	t.check(SaveManager.is_level_unlocked("carriage_05"), "Debug: DBG >> unlocks carriage_05")
	t.eq(w_dbg.hud.complete_overlay.visible, false, "Debug: DBG >> does not show completion modal")
	await _cleanup(tree, w_dbg)

	# 5. Variation checks: cupboards not all in the same spot & profiles vary
	var cab_positions: Dictionary = {}
	var layout_signatures: Dictionary = {}
	for cid: String in GameConstants.CARRIAGE_ORDER:
		var ldef: LevelDefinition = LevelLoader.load_level_resource(cid)
		var c_num: int = CarriageVariations.parse_carriage_number(cid)
		var prof: Dictionary = CarriageVariations.get_profile(c_num, ldef.carriage_theme)
		layout_signatures["%s|%s|%s" % [prof["floor_style"], prof["carpet_style"], prof["window_layout"]]] = true
		for obj_d: Dictionary in ldef.placed_objects:
			if str(obj_d.get("type", "")) == "cabinet":
				var p: Vector3 = obj_d.get("position", Vector3.ZERO)
				cab_positions["%.1f,%.1f,%.0f" % [p.x, p.z, float(obj_d.get("rotation_y_deg", 0.0))]] = true
	t.check(cab_positions.size() >= 10, "Variations: Cupboards placed in >=10 distinct positions/orientations (got %d)" % cab_positions.size())
	t.check(layout_signatures.size() >= 12, "Variations: Carriages use >=12 distinct architectural floor/carpet/window combinations (got %d)" % layout_signatures.size())
