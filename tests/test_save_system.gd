class_name TestSaveSystem
extends RefCounted
## Verifies JSON save/load persistence in user:// using a temporary test path.


static func run(t: TestAssert) -> void:
	var test_path: String = "user://test_save_data.json"
	if FileAccess.file_exists(test_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(test_path))

	var save_mgr: Node = load("res://scripts/core/save_manager.gd").new()
	save_mgr.set_save_path(test_path)
	save_mgr.load_save()

	t.check(save_mgr.is_level_unlocked(GameConstants.INITIAL_LEVEL_ID), "Initial level unlocked by default")
	t.eq(save_mgr.is_level_completed("level_001"), false, "Initial level starts uncompleted")

	save_mgr.mark_level_completed("level_001")
	save_mgr.set_setting("music_enabled", false)

	var save_mgr2: Node = load("res://scripts/core/save_manager.gd").new()
	save_mgr2.set_save_path(test_path)
	save_mgr2.load_save()

	t.eq(save_mgr2.is_level_completed("level_001"), true, "Completed level persisted across reload")
	t.eq(save_mgr2.get_setting("music_enabled", true), false, "Settings persisted across reload")

	save_mgr.free()
	save_mgr2.free()
	if FileAccess.file_exists(test_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(test_path))
