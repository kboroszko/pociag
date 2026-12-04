extends Node
## Headless automated test runner scene script (loads autoloads cleanly).
## Execute with:
##   godot --headless --path . tests/test_runner.tscn


func _ready() -> void:
	call_deferred("_run_all")


func _run_all() -> void:
	# Isolate SaveManager from user's real save file during automated tests
	SaveManager.set_save_path("user://test_runner_save.json")
	SaveManager.reset_save()

	var t: TestAssert = TestAssert.new()

	print("=== Running Islet Bloom Automated Test Suite ===")
	_run_suite("WorldGenerator", TestWorldGen.run, t)
	_run_suite("LevelLoading", TestLevelLoading.run, t)
	_run_suite("PuzzleSystem", TestPuzzleSystem.run, t)
	_run_suite("PlayerMovement", TestPlayerMovement.run, t)
	_run_suite("SaveSystem", TestSaveSystem.run, t)
	_run_scene_smoke_test(t)

	# Clean up test save file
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


func _run_scene_smoke_test(t: TestAssert) -> void:
	var before: int = t.failures.size()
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
	if world_scene != null:
		var world_inst: GameWorld = world_scene.instantiate() as GameWorld
		t.check(world_inst != null, "GameWorld instantiates cleanly")
		if world_inst != null:
			get_tree().root.add_child(world_inst)
			t.check(world_inst.player != null, "GameWorld binds player")
			t.check(world_inst.puzzle_controller != null, "GameWorld binds puzzle_controller")
			world_inst.puzzle_controller.update_player_position(Vector2(3.9, -0.9))
			t.eq(world_inst.puzzle_controller.state.is_completed, true, "Walking to cottage completes level_001")
			world_inst.queue_free()

	var added: int = t.failures.size() - before
	print("  [%s] SceneSmokeTest" % ["PASS" if added == 0 else "FAIL"])
