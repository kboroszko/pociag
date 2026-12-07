extends Node
## Real-renderer visual verification driver for Nocturne Express (landscape 960x540).
## Captures PNG screenshots across all 6 Acts, PuzzleModal UI, and the 30-carriage Main Menu.

var _out_dir: String = "."


func _ready() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):
			_out_dir = arg.substr(6)
	DirAccess.make_dir_recursive_absolute(_out_dir)

	SaveManager.set_save_path("user://visual_verify_save.json")
	SaveManager.reset_save()
	for cid: String in GameConstants.CARRIAGE_ORDER:
		SaveManager.unlock_level(cid)
	call_deferred("_run_capture")


func _run_capture() -> void:
	# 1. Main Menu (30-Carriage Act Selector)
	var menu_scene: PackedScene = ResourceLoader.load(GameConstants.MAIN_MENU_SCENE) as PackedScene
	var menu: Node = menu_scene.instantiate()
	get_tree().root.add_child(menu)
	await _wait_frames(8)
	await _save_shot("01_main_menu.png")
	menu.queue_free()
	await _wait_frames(3)

	var world_scene: PackedScene = ResourceLoader.load(GameConstants.GAME_WORLD_SCENE) as PackedScene
	var shots: Array[Dictionary] = [
		{"cid": "carriage_01", "file": "02_c01_awakening.png", "pos": Vector3(-1.0, 0.0, 0.2)},
		{"cid": "carriage_04", "file": "03_c04_maintenance.png", "pos": Vector3(-1.5, 0.0, 0.4)},
		{"cid": "carriage_05", "file": "04_c05_dining.png", "pos": Vector3(-1.2, 0.0, 0.2)},
		{"cid": "carriage_06", "file": "05_c06_greenhouse.png", "pos": Vector3(0.8, 0.0, 0.2)},
		{"cid": "carriage_07", "file": "06_c07_workshop.png", "pos": Vector3(-1.2, 0.0, 0.2)},
		{"cid": "carriage_08", "file": "07_c08_clockmaker.png", "pos": Vector3(0.0, 0.0, 0.2)},
		{"cid": "carriage_11", "file": "08_c11_library.png", "pos": Vector3(-0.2, 0.0, 0.2)},
		{"cid": "carriage_13", "file": "09_c13_aquarium.png", "pos": Vector3(0.0, 0.0, 0.2)},
		{"cid": "carriage_15", "file": "10_c15_observatory.png", "pos": Vector3(-0.8, 0.0, 0.4)},
		{"cid": "carriage_23", "file": "11_c23_cold_storage.png", "pos": Vector3(0.0, 0.0, 0.2)},
		{"cid": "carriage_24", "file": "12_c24_gallery.png", "pos": Vector3(-1.0, 0.0, 0.2)},
		{"cid": "carriage_25", "file": "13_c25_laboratory.png", "pos": Vector3(0.0, 0.0, 0.2)},
		{"cid": "carriage_28", "file": "14_c28_mirror.png", "pos": Vector3(-0.8, 0.0, 0.2)},
		{"cid": "carriage_30", "file": "15_c30_final.png", "pos": Vector3(-2.4, 0.0, 0.2)},
	]

	for s: Dictionary in shots:
		GameManager.current_level_id = str(s["cid"])
		GameManager.set_game_state(GameManager.GameState.PLAYING)
		var w: GameWorld = world_scene.instantiate() as GameWorld
		get_tree().root.add_child(w)
		await _wait_frames(5)
		w.player.anim_controller.skip_wakeup()
		w.player.set_input_locked(false)
		w.player.position = s["pos"]
		w.camera_controller.snap_to_target()
		await _wait_frames(6)
		await _save_shot(str(s["file"]))
		if str(s["cid"]) == "carriage_28":
			var mc: InteractableObject = w._objects_by_id.get("mirror_console") as InteractableObject
			CarriageLogic.handle_interaction("carriage_28", mc, w.puzzle_controller, w.hud, w.player, w._objects_by_id, w._extra_refs, w)
			await _wait_frames(5)
			await _save_shot("12_puzzle_modal_mirror.png")
		w.queue_free()
		await _wait_frames(3)

	if FileAccess.file_exists("user://visual_verify_save.json"):
		DirAccess.remove_absolute(ProjectSettings.globalize_path("user://visual_verify_save.json"))
	await _wait_frames(2)
	get_tree().quit(0)


func _wait_frames(n: int) -> void:
	for _i: int in range(n):
		await get_tree().process_frame


func _save_shot(filename: String) -> void:
	await RenderingServer.frame_post_draw
	var img: Image = get_viewport().get_texture().get_image()
	var path: String = _out_dir.path_join(filename)
	img.save_png(path)
	print("Saved screenshot: %s" % path)
