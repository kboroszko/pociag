extends Node
## Real-renderer visual verification driver for Nocturne Express (landscape 960x540).
## Captures PNG screenshots of Main Menu, Carriage 1, Inspect Modal, Carriage 2 (Dark & Lit), and Carriage 3.

var _out_dir: String = "."


func _ready() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):
			_out_dir = arg.substr(6)
	DirAccess.make_dir_recursive_absolute(_out_dir)

	SaveManager.set_save_path("user://visual_verify_save.json")
	SaveManager.reset_save()
	call_deferred("_run_capture")


func _run_capture() -> void:
	# 1. Main Menu
	var menu_scene: PackedScene = ResourceLoader.load(GameConstants.MAIN_MENU_SCENE) as PackedScene
	var menu: Node = menu_scene.instantiate()
	get_tree().root.add_child(menu)
	await _wait_frames(8)
	await _save_shot("01_main_menu.png")
	menu.queue_free()
	await _wait_frames(3)

	var world_scene: PackedScene = ResourceLoader.load(GameConstants.GAME_WORLD_SCENE) as PackedScene

	# 2. Carriage 1 — The Awakening (after waking up, near suitcase/panel)
	GameManager.current_level_id = "carriage_01"
	GameManager.set_game_state(GameManager.GameState.PLAYING)
	var w1: GameWorld = world_scene.instantiate() as GameWorld
	get_tree().root.add_child(w1)
	await _wait_frames(6)
	w1.player.anim_controller.skip_wakeup()
	w1.player.set_input_locked(false)
	w1.player.position = Vector3(-0.2, 0.0, -1.6)
	w1.camera_controller.snap_to_target()
	await _wait_frames(6)
	await _save_shot("02_carriage1_start.png")

	# Pickup screwdriver so it renders in inventory + player hand, then inspect scratched photograph
	var s3: InteractableObject = w1._objects_by_id.get("suitcase_3") as InteractableObject
	CarriageLogic.handle_interaction("carriage_01", s3, w1.puzzle_controller, w1.hud, w1.player, w1._objects_by_id, w1._extra_refs, w1)
	var pf: InteractableObject = w1._objects_by_id.get("photo_frame") as InteractableObject
	CarriageLogic.handle_interaction("carriage_01", pf, w1.puzzle_controller, w1.hud, w1.player, w1._objects_by_id, w1._extra_refs, w1)
	await _wait_frames(5)
	await _save_shot("03_carriage1_inspect.png")
	w1.queue_free()
	await _wait_frames(3)

	# 3. Carriage 2 — Dark & Lit
	GameManager.current_level_id = "carriage_02"
	GameManager.set_game_state(GameManager.GameState.PLAYING)
	var w2: GameWorld = world_scene.instantiate() as GameWorld
	get_tree().root.add_child(w2)
	w2.player.position = Vector3(-3.8, 0.0, -1.6)
	w2.camera_controller.snap_to_target()
	await _wait_frames(8)
	await _save_shot("04_carriage2_dark.png")

	var sc2: InteractableObject = w2._objects_by_id.get("suitcase_c2_2") as InteractableObject
	CarriageLogic.handle_interaction("carriage_02", sc2, w2.puzzle_controller, w2.hud, w2.player, w2._objects_by_id, w2._extra_refs, w2)
	var fb: InteractableObject = w2._objects_by_id.get("fuse_box") as InteractableObject
	CarriageLogic.handle_interaction("carriage_02", fb, w2.puzzle_controller, w2.hud, w2.player, w2._objects_by_id, w2._extra_refs, w2)
	await _wait_frames(45)
	await _save_shot("05_carriage2_lit.png")
	w2.queue_free()
	await _wait_frames(3)

	# 4. Carriage 3 — The Baggage Car
	GameManager.current_level_id = "carriage_03"
	GameManager.set_game_state(GameManager.GameState.PLAYING)
	var w3: GameWorld = world_scene.instantiate() as GameWorld
	get_tree().root.add_child(w3)
	w3.player.position = Vector3(-0.6, 0.0, 0.2)
	w3.camera_controller.snap_to_target()
	await _wait_frames(8)
	await _save_shot("06_carriage3_baggage.png")
	w3.queue_free()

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
