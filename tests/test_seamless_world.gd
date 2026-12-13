class_name TestSeamlessWorld
extends RefCounted
## Automated tests for CarriageResolver, branching history stack, HUD transition
## control hiding/restoring, and the origin-shifting treadmill in GameWorld.


static func run(tree: SceneTree, t: TestAssert) -> void:
	var before: int = t.failures.size()

	_test_carriage_resolver(t)
	await _test_seamless_treadmill_and_branching(tree, t)
	await _test_rear_balcony_cutscene(tree, t)

	var added: int = t.failures.size() - before
	print("  [%s] SeamlessWorldAndBranching" % ["PASS" if added == 0 else "FAIL"])


static func _test_carriage_resolver(t: TestAssert) -> void:
	CarriageResolver.clear_branch_overrides()
	CarriageResolver.clear_branch_rules()

	# 1. Default linear fallback
	t.eq(CarriageResolver.resolve_next_carriage("carriage_01"), "carriage_02", "Resolver: Default next from C1 is C2")
	t.eq(CarriageResolver.resolve_next_carriage("carriage_30"), "", "Resolver: C30 has no next carriage")

	# 2. Static branch override
	CarriageResolver.set_branch_override("carriage_01", "carriage_04")
	t.eq(CarriageResolver.resolve_next_carriage("carriage_01"), "carriage_04", "Resolver: Static override branches C1 -> C4")
	CarriageResolver.clear_branch_overrides()

	# 3. PuzzleState flag override
	var ps := PuzzleState.new()
	ps.flags["branch_target"] = "carriage_05"
	t.eq(CarriageResolver.resolve_next_carriage("carriage_01", ps), "carriage_05", "Resolver: PuzzleState flag branches C1 -> C5")

	# 4. Registered callable rule
	CarriageResolver.register_branch_rule("carriage_02", func(_cid: String, st: PuzzleState, _ctx: Dictionary) -> String:
		if st != null and bool(st.get_flag("lights_on", false)):
			return "carriage_06"
		return "carriage_03"
	)
	var ps2 := PuzzleState.new()
	t.eq(CarriageResolver.resolve_next_carriage("carriage_02", ps2), "carriage_03", "Resolver: Rule selects C3 when lights off")
	ps2.flags["lights_on"] = true
	t.eq(CarriageResolver.resolve_next_carriage("carriage_02", ps2), "carriage_06", "Resolver: Rule selects C6 when lights on")
	CarriageResolver.clear_branch_rules()


static func _test_seamless_treadmill_and_branching(tree: SceneTree, t: TestAssert) -> void:
	SaveManager.reset_save()
	GameManager.clear_all_snapshots()
	GameManager.clear_carriage_history()
	CarriageResolver.clear_branch_overrides()
	CarriageResolver.clear_branch_rules()

	var world_scene: PackedScene = ResourceLoader.load(GameConstants.GAME_WORLD_SCENE) as PackedScene
	t.check(world_scene != null, "Seamless: GameWorld scene loads")
	if world_scene == null:
		return

	GameManager.current_level_id = "carriage_01"
	GameManager.set_game_state(GameManager.GameState.PLAYING)
	var w: GameWorld = world_scene.instantiate() as GameWorld
	tree.root.add_child(w)
	await tree.process_frame

	w.player.anim_controller.skip_wakeup()
	w.player.set_input_locked(false)

	# Verify HUD hide/restore helper
	w.hud.set_transition_controls_visible(false)
	t.eq(w.hud.is_transition_controls_hidden(), true, "HUD: Transition controls flag hidden")
	t.eq(w.hud.top_card.visible, false, "HUD: TopCard hidden during transition")
	t.eq(w.hud.inventory_bar.visible, false, "HUD: InventoryBar hidden during transition")
	t.eq(w.hud.joystick.visible, false, "HUD: Joystick hidden during transition")
	w.hud.set_transition_controls_visible(true)
	t.eq(w.hud.is_transition_controls_hidden(), false, "HUD: Transition controls flag restored")
	t.eq(w.hud.top_card.visible, true, "HUD: TopCard restored after transition")
	t.eq(w.hud.inventory_bar.visible, true, "HUD: InventoryBar restored after transition")

	# Modify Carriage 1 state (collect screwdriver)
	var suitcase_io: InteractableObject = w._objects_by_id.get("suitcase_3") as InteractableObject
	if suitcase_io != null:
		w.player.position = suitcase_io.global_position
		w._nearest_interactable = suitcase_io
		w._on_interact_pressed()
	t.check(w.puzzle_controller.state.has_item("screwdriver"), "Seamless: C1 screwdriver collected before branching")

	# Branch Carriage 1 -> Carriage 4 seamlessly
	CarriageResolver.set_branch_override("carriage_01", "carriage_04")
	var resolved_next: String = GameManager.get_next_level_id("carriage_01", w.puzzle_controller.state)
	t.eq(resolved_next, "carriage_04", "Seamless: Resolver picks C4 from C1")

	await w.transition_to_carriage_seamless(resolved_next, false)
	await tree.process_frame

	t.eq(GameManager.current_level_id, "carriage_04", "Seamless: Current level is now C4")
	t.eq(GameManager.get_carriage_history(), ["carriage_01"], "Seamless: History stack recorded C1")
	t.eq(GameManager.get_previous_level_id("carriage_04"), "carriage_01", "Seamless: Previous from C4 resolves to C1 (not C3)")
	t.check(is_zero_approx(w._active_carriage_root.position.x), "Treadmill: Active C4 shifted back to x = 0")
	t.eq(w.world_container.get_child_count(), 1, "Treadmill: Old carriage and gangway unloaded")
	t.check(w.player.position.x < 0.0, "Treadmill: Player placed at C4 west spawn after origin shift")
	var expected_cam_x: float = w.camera_controller.compute_focus_for_point(Vector2(w.player.position.x, w.player.position.z)).x
	t.check(absf(w.camera_controller.global_position.x - expected_cam_x) < 0.05, "Treadmill: Camera origin shifted cleanly with player")
	t.eq(w.hud.is_transition_controls_hidden(), false, "Seamless: HUD controls restored after C4 settle")
	t.eq(w.hud.top_card.visible, true, "Seamless: TopCard visible in C4")
	t.eq(w.hud.prev_carriage_btn.visible, true, "Seamless: Prev button visible in C4")

	# Step back from Carriage 4 -> should return to Carriage 1 with state preserved
	var back_id: String = GameManager.get_previous_level_id("carriage_04")
	await w.transition_to_carriage_seamless(back_id, true)
	await tree.process_frame

	t.eq(GameManager.current_level_id, "carriage_01", "Seamless: Stepped back from C4 to exact origin C1")
	t.eq(GameManager.get_carriage_history().size(), 0, "Seamless: History stack popped on return")
	t.check(is_zero_approx(w._active_carriage_root.position.x), "Treadmill: Returned C1 shifted back to x = 0")
	t.eq(w.world_container.get_child_count(), 1, "Treadmill: C4 and gangway unloaded on return")
	t.check(w.player.position.x > 5.0, "Treadmill: Player placed at C1 east doorway after backward traversal")
	t.check(w.puzzle_controller.state.has_item("screwdriver"), "Seamless: C1 preserved screwdriver state after round-trip")
	t.eq(GameManager.can_enter_visited_next_level("carriage_01", w.puzzle_controller.state), true, "Seamless: C1 remembers visited branch C4")
	t.eq(GameManager.get_visited_next_level_id("carriage_01", w.puzzle_controller.state), "carriage_04", "Seamless: Forward button targets visited C4")

	CarriageResolver.clear_branch_overrides()
	w.queue_free()
	await tree.process_frame


static func _test_rear_balcony_cutscene(tree: SceneTree, t: TestAssert) -> void:
	SaveManager.reset_save()
	GameManager.clear_all_snapshots()
	GameManager.clear_carriage_history()

	var world_scene: PackedScene = ResourceLoader.load(GameConstants.GAME_WORLD_SCENE) as PackedScene
	if world_scene == null:
		return

	GameManager.current_level_id = "carriage_01"
	GameManager.set_game_state(GameManager.GameState.PLAYING)
	var w: GameWorld = world_scene.instantiate() as GameWorld
	tree.root.add_child(w)
	await tree.process_frame

	w.player.anim_controller.skip_wakeup()
	w.player.set_input_locked(false)

	var balcony_node: Node3D = w._extra_refs.get("rear_balcony_node") as Node3D
	t.check(balcony_node != null and is_instance_valid(balcony_node), "RearBalcony: Built on carriage_01")
	if balcony_node != null:
		t.check(balcony_node.find_child("BalconyDeck", true, false) != null, "RearBalcony: Has BalconyDeck")
		t.check(balcony_node.find_child("BalconyLight", true, false) is OmniLight3D, "RearBalcony: Has BalconyLight")

	var ent_io: InteractableObject = w._objects_by_id.get("entrance_door") as InteractableObject
	t.check(ent_io != null, "RearBalcony: entrance_door interactable exists")
	if ent_io != null:
		t.eq(ent_io.default_action_kind, "hand", "RearBalcony: entrance_door default_action_kind is hand")
		t.eq(ent_io.display_name, "Rear Balcony", "RearBalcony: entrance_door display_name is Rear Balcony")
		t.eq(
			CarriageLogic.get_context_icon("carriage_01", ent_io, w.puzzle_controller.state, w._extra_refs),
			"hand",
			"RearBalcony: get_context_icon returns hand on carriage_01"
		)

	var orig_rot: Vector3 = w.camera_controller.rotation_degrees
	var orig_zoom: float = w.camera_controller.get_desired_zoom()

	await w.play_rear_balcony_routine()
	await tree.process_frame

	t.check(absf(w.player.position.x - (-6.2)) < 0.05, "RearBalcony: Player returned inside to x = -6.2")
	t.eq(w._is_leaving_carriage, false, "RearBalcony: _is_leaving_carriage reset")
	t.eq(w.hud.is_transition_controls_hidden(), false, "RearBalcony: HUD controls restored")
	t.eq(w.camera_controller.is_transition_sliding(), false, "RearBalcony: Camera transition lock released")
	t.check(w.camera_controller.rotation_degrees.distance_to(orig_rot) < 0.05, "RearBalcony: Camera rotation restored")
	t.check(absf(w.camera_controller.get_desired_zoom() - orig_zoom) < 0.05, "RearBalcony: Camera zoom restored")

	var ent_door_node: Node3D = w._extra_refs.get("entrance_door_node") as Node3D
	if ent_door_node != null:
		var leaf: Node3D = ent_door_node.find_child("DoorLeaf", true, false) as Node3D
		if leaf != null:
			t.check(is_zero_approx(leaf.rotation.y), "RearBalcony: Entrance door closed after routine")

	w.queue_free()
	await tree.process_frame
