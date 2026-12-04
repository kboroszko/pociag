extends Node
## Real-renderer visual verification driver. Captures PNG screenshots of:
##   01_main_menu.png, 02_gameplay_start.png, 03_gameplay_walking.png, 04_level_complete.png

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
	await _wait_frames(2)

	# 2. Gameplay at spawn
	var world_scene: PackedScene = ResourceLoader.load(GameConstants.GAME_WORLD_SCENE) as PackedScene
	var world: GameWorld = world_scene.instantiate() as GameWorld
	get_tree().root.add_child(world)
	await _wait_frames(8)
	await _save_shot("02_gameplay_start.png")

	# 3. Walk toward the cottage doorstep using virtual joystick input
	# Doorstep is at (3.9, -0.9), player spawns at (-4.4, 3.8).
	# Drive virtual joystick toward target in camera-relative space dynamically!
	var step_count: int = 0
	var captured_walk: bool = false
	var goal_xz: Vector2 = Vector2(3.9, -0.9)

	while not world.puzzle_controller.state.is_completed and step_count < 360:
		var player_xz: Vector2 = Vector2(world.player.position.x, world.player.position.z)
		var to_goal: Vector2 = goal_xz - player_xz
		if to_goal.length() > 0.1:
			var axes: Dictionary = world.camera_controller.get_horizontal_axes()
			var fwd_3d: Vector3 = axes["forward"]
			var rgt_3d: Vector3 = axes["right"]
			var fwd_2d: Vector2 = Vector2(fwd_3d.x, fwd_3d.z).normalized()
			var rgt_2d: Vector2 = Vector2(rgt_3d.x, rgt_3d.z).normalized()
			var dir_2d: Vector2 = to_goal.normalized()
			var joy_x: float = dir_2d.dot(rgt_2d)
			var joy_y: float = -dir_2d.dot(fwd_2d)
			world.player.set_virtual_input(Vector2(joy_x, joy_y).normalized())

		await get_tree().physics_frame
		await get_tree().process_frame
		step_count += 1

		var post_xz: Vector2 = Vector2(world.player.position.x, world.player.position.z)
		if not captured_walk and post_xz.distance_to(goal_xz) < 6.2:
			captured_walk = true
			await _save_shot("03_gameplay_walking.png")

	world.player.set_virtual_input(Vector2.ZERO)
	var did_complete: bool = world.puzzle_controller.state.is_completed
	await _wait_frames(12)
	await _save_shot("04_level_complete.png")

	print("Visual verification completed in %d walk frames. Completed=%s" % [step_count, str(did_complete)])
	world.queue_free()
	if FileAccess.file_exists("user://visual_verify_save.json"):
		DirAccess.remove_absolute(ProjectSettings.globalize_path("user://visual_verify_save.json"))
	await _wait_frames(2)
	get_tree().quit(0 if did_complete else 1)


func _wait_frames(n: int) -> void:
	for _i: int in range(n):
		await get_tree().process_frame


func _save_shot(filename: String) -> void:
	await RenderingServer.frame_post_draw
	var img: Image = get_viewport().get_texture().get_image()
	var path: String = _out_dir.path_join(filename)
	img.save_png(path)
	print("Saved screenshot: %s" % path)
