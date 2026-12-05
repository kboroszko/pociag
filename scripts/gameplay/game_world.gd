class_name GameWorld
extends Node3D
## Coordinates carriage loading, player locomotion, camera follow, proximity interaction,
## inventory hand sync, Carriage 2 atmospheric effects, Carriage 3 push/pull, and progression.

@onready var world_container: Node3D = $WorldContainer
@onready var environment_controller: EnvironmentController = $EnvironmentController
@onready var player: PlayerController = $Player
@onready var camera_controller: CameraController = $CameraRig
@onready var puzzle_controller: PuzzleController = $PuzzleController
@onready var touch_controller: TouchController = $TouchController
@onready var object_selector: ObjectSelector = $ObjectSelector
@onready var hud: HUDController = $HUD

var _level_def: LevelDefinition
var _goal_node: Node3D
var _interactables: Array[InteractableObject] = []
var _objects_by_id: Dictionary = {}
var _extra_refs: Dictionary = {}
var _nearest_interactable: InteractableObject = null

# Carriage 2 atmosphere state
var _sil_timer: float = 1.5
var _sil_visible: bool = false
var _mirror_linger_timer: float = 0.0
var _was_near_mirror: bool = false


func _ready() -> void:
	_connect_signals()
	_load_active_level()


func _connect_signals() -> void:
	hud.virtual_move_changed.connect(func(dir: Vector2) -> void: player.set_virtual_input(dir))
	hud.pause_requested.connect(_on_pause_toggled)
	hud.resume_requested.connect(_on_pause_toggled)
	hud.restart_requested.connect(func() -> void: GameManager.restart_current_level())
	hud.next_level_requested.connect(func() -> void: GameManager.start_next_level())
	hud.main_menu_requested.connect(func() -> void: GameManager.go_to_main_menu())
	hud.hint_requested.connect(_on_hint_requested)
	hud.interact_requested.connect(_on_interact_pressed)
	hud.inventory_selected.connect(_on_inventory_selected)
	hud.inspect_closed.connect(_on_inspect_closed)

	player.position_updated.connect(_on_player_moved)
	player.push_move_requested.connect(_on_push_move_requested)
	puzzle_controller.state_updated.connect(_on_puzzle_state_updated)
	puzzle_controller.puzzle_completed.connect(_on_puzzle_completed)

	touch_controller.pinch_zoom_detected.connect(func(delta_z: float) -> void: camera_controller.adjust_zoom(delta_z))
	touch_controller.tap_detected.connect(_on_screen_tapped)
	object_selector.object_selected.connect(_on_object_selected)


func _load_active_level() -> void:
	var level_id: String = GameManager.current_level_id
	_level_def = LevelLoader.load_level_resource(level_id)
	if _level_def == null:
		push_error("GameWorld: Failed to load level '%s'" % level_id)
		return

	var build_result: Dictionary = LevelLoader.build_level_into(_level_def, world_container)
	_goal_node = build_result.get("goal_node") as Node3D
	_interactables.clear()
	for item: Variant in build_result.get("interactables", []):
		if item is InteractableObject:
			_interactables.append(item as InteractableObject)
	_objects_by_id = build_result.get("objects_by_id", {})
	_extra_refs = build_result.get("extra", {})
	_extra_refs["env_controller"] = environment_controller
	if _objects_by_id.has("luggage_trolley"):
		_extra_refs["trolley_io"] = _objects_by_id["luggage_trolley"]

	# Hide Carriage 3's hidden lever from interaction until heavy trunk is moved
	if _level_def.level_id == "carriage_03" and _objects_by_id.has("hidden_lever"):
		(_objects_by_id["hidden_lever"] as InteractableObject).is_interact_enabled = false

	# Hide Conductor Uniform inside trunk until opened
	if _level_def.level_id == "carriage_03" and _objects_by_id.has("conductor_trunk"):
		var trunk_root: Node3D = (_objects_by_id["conductor_trunk"] as InteractableObject).get_parent() as Node3D
		if trunk_root != null:
			var uni_scene: PackedScene = CarriageBuilder.get_prop_scene("conductor_uniform")
			if uni_scene != null:
				var uni: Node3D = uni_scene.instantiate() as Node3D
				uni.name = "ConductorUniformInside"
				uni.position = Vector3(0.0, 0.34, 0.0)
				uni.visible = false
				trunk_root.add_child(uni)

	environment_controller.apply_mood(_level_def.lighting_mood)
	environment_controller.configure_for_level(_level_def.level_id)

	if _level_def.carriage_theme in ["luxury", "dark_luxury", "baggage"]:
		player.set_walk_bounds(_level_def.walk_bounds)
		camera_controller.set_follow_bounds(Rect2(-3.2, -0.6, 6.4, 1.2))
	else:
		player.set_island_walk_radius(_level_def.island_radius - GameConstants.ISLAND_WALK_MARGIN)

	player.reset_for_spawn(_level_def.player_spawn, PI * 0.5)
	player.set_lantern_energy(0.92 if _level_def.carriage_theme == "dark_luxury" else 0.0, 4.6)

	camera_controller.target_node = player
	camera_controller.snap_to_target()
	var axes: Dictionary = camera_controller.get_horizontal_axes()
	player.set_movement_axes(axes["forward"], axes["right"])

	if _level_def.puzzle_definition != null:
		puzzle_controller.setup(
			_level_def.puzzle_definition,
			Vector2(_level_def.player_spawn.x, _level_def.player_spawn.z)
		)
		hud.set_level_info(_level_def.level_name, _level_def.puzzle_definition.objective_text)
	else:
		hud.set_level_info(_level_def.level_name, "Explore the carriage.")

	if _level_def.wakeup_on_start:
		player.play_wakeup()


func _process(delta: float) -> void:
	if GameManager.current_state != GameManager.GameState.PLAYING:
		return

	_update_nearest_interactable()
	_update_carriage2_effects(delta)


func _update_nearest_interactable() -> void:
	if hud.is_inspect_open():
		if _nearest_interactable != null:
			_nearest_interactable.set_highlighted(false)
			_nearest_interactable = null
		hud.set_interact_prompt(false)
		return

	if player.is_grabbing():
		var grabbed: Node3D = player.get_grab_target()
		var badge_pos: Vector2 = Vector2.ZERO
		var show_b: bool = false
		if grabbed != null and camera_controller.camera != null:
			badge_pos = camera_controller.camera.unproject_position(grabbed.global_position + Vector3(0.0, 1.3, 0.0))
			show_b = true
		hud.set_interact_prompt(true, "release", badge_pos, show_b)
		return

	var best: InteractableObject = null
	var best_dist: float = INF
	var p_pos: Vector3 = player.global_position

	for io: InteractableObject in _interactables:
		if not is_instance_valid(io) or not io.is_interact_enabled:
			continue
		var d: float = io.get_distance_xz(p_pos)
		if d <= io.interaction_radius and d < best_dist:
			best_dist = d
			best = io

	if best != _nearest_interactable:
		if _nearest_interactable != null and is_instance_valid(_nearest_interactable):
			_nearest_interactable.set_highlighted(false)
		_nearest_interactable = best
		if _nearest_interactable != null:
			_nearest_interactable.set_highlighted(true)

	if _nearest_interactable != null:
		var icon_kind: String = CarriageLogic.get_context_icon(
			_level_def.level_id if _level_def != null else "",
			_nearest_interactable,
			puzzle_controller.state,
			_extra_refs
		)
		var screen_pos: Vector2 = Vector2.ZERO
		if camera_controller.camera != null:
			screen_pos = camera_controller.camera.unproject_position(_nearest_interactable.get_badge_world_pos())
		hud.set_interact_prompt(true, icon_kind, screen_pos, true)
	else:
		hud.set_interact_prompt(false)


func _update_carriage2_effects(delta: float) -> void:
	if _level_def == null or _level_def.level_id != "carriage_02":
		return

	# 1. Passenger silhouette appearing briefly outside back window while dark
	var sil: Node3D = _extra_refs.get("window_silhouette") as Node3D
	if sil != null and is_instance_valid(sil):
		var lights_on: bool = bool(puzzle_controller.state.get_flag("lights_on", false))
		if lights_on:
			sil.visible = false
		else:
			_sil_timer -= delta
			if _sil_timer <= 0.0:
				_sil_visible = not _sil_visible
				sil.visible = _sil_visible
				_sil_timer = 2.6 if _sil_visible else 4.2
			if _sil_visible:
				sil.position.x = sin(_sil_timer * 1.4) * 0.35

	# 2. Lingering reflection in tall vanity mirror
	var mirror: Node3D = _extra_refs.get("mirror_node") as Node3D
	var ghost: Node3D = _extra_refs.get("mirror_ghost") as Node3D
	if mirror != null and ghost != null and is_instance_valid(mirror):
		var dist_m: float = Vector2(player.global_position.x, player.global_position.z).distance_to(
			Vector2(mirror.global_position.x, mirror.global_position.z)
		)
		var near_now: bool = dist_m <= 2.35
		if near_now:
			_was_near_mirror = true
			_mirror_linger_timer = 1.65
			ghost.visible = true
			ghost.position.x = clampf(player.global_position.x - mirror.global_position.x, -0.32, 0.32)
		elif _was_near_mirror:
			_mirror_linger_timer -= delta
			if _mirror_linger_timer <= 0.0:
				_was_near_mirror = false
				ghost.visible = false


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		if hud.is_inspect_open():
			hud.hide_inspect()
		else:
			_on_pause_toggled()
		return

	if event.is_action_pressed("interact") and GameManager.current_state == GameManager.GameState.PLAYING:
		if hud.is_inspect_open():
			hud.hide_inspect()
		else:
			_on_interact_pressed()


func _on_pause_toggled() -> void:
	if GameManager.current_state == GameManager.GameState.LEVEL_COMPLETE:
		return
	GameManager.toggle_pause()
	hud.set_paused_visible(GameManager.current_state == GameManager.GameState.PAUSED)


func _on_interact_pressed() -> void:
	if GameManager.current_state != GameManager.GameState.PLAYING:
		return
	if hud.is_inspect_open():
		hud.hide_inspect()
		return
	if player.is_grabbing():
		player.clear_grab_target()
		AudioManager.play_ui_click()
		return
	if _nearest_interactable == null:
		return
	player.set_input_locked(true)
	CarriageLogic.handle_interaction(
		_level_def.level_id,
		_nearest_interactable,
		puzzle_controller,
		hud,
		player,
		_objects_by_id,
		_extra_refs,
		self
	)
	if not hud.is_inspect_open() and GameManager.current_state == GameManager.GameState.PLAYING:
		player.set_input_locked(false)


func _on_inspect_closed() -> void:
	if GameManager.current_state == GameManager.GameState.PLAYING:
		player.set_input_locked(false)


func _on_inventory_selected(item_id: String) -> void:
	if puzzle_controller.state == null:
		return
	puzzle_controller.apply_action(PuzzleAction.select_item(item_id))


func _on_puzzle_state_updated(state: PuzzleState) -> void:
	if state == null:
		return
	hud.set_inventory(state.inventory, state.selected_item)
	var prop_scene: PackedScene = CarriageBuilder.get_prop_scene(state.selected_item)
	player.set_held_item(state.selected_item, prop_scene)


func _on_player_moved(world_xz: Vector2) -> void:
	puzzle_controller.update_player_position(world_xz)


func _on_push_move_requested(delta_xz: Vector2) -> void:
	var grabbed: Node3D = player.get_grab_target()
	if grabbed == null or not is_instance_valid(grabbed) or _level_def == null:
		return

	var grabbed_io: InteractableObject = grabbed.find_child("Interactable", false, false) as InteractableObject
	var half_ext: Vector2 = grabbed_io.collision_half_extents if grabbed_io != null else Vector2(0.5, 0.5)
	var wb: Rect2 = _level_def.walk_bounds

	# Try X then Z axis separately for smooth wall sliding
	for axis: int in [0, 1]:
		var step: Vector2 = Vector2(delta_xz.x, 0.0) if axis == 0 else Vector2(0.0, delta_xz.y)
		if is_zero_approx(step.length_squared()):
			continue
		var cur_p: Vector2 = Vector2(player.position.x, player.position.z)
		var next_p: Vector2 = cur_p + step
		var next_g: Vector2 = Vector2(grabbed.position.x, grabbed.position.z) + step

		if next_p.x < wb.position.x and next_p.x < cur_p.x:
			continue
		if next_p.x > wb.end.x and next_p.x > cur_p.x:
			continue
		if next_p.y < wb.position.y and next_p.y < cur_p.y:
			continue
		if next_p.y > wb.end.y and next_p.y > cur_p.y:
			continue
		if next_g.x - half_ext.x < -7.35 or next_g.x + half_ext.x > 7.35:
			continue
		if next_g.y - half_ext.y < -2.75 or next_g.y + half_ext.y > 2.75:
			continue
		if _collides_any_static(next_g, half_ext, grabbed):
			continue

		player.position.x = next_p.x
		player.position.z = next_p.y
		grabbed.position.x = next_g.x
		grabbed.position.z = next_g.y

	if _level_def.level_id == "carriage_03":
		CarriageLogic.evaluate_pressure_plate(puzzle_controller, _objects_by_id, _extra_refs, hud, self)


func _collides_any_static(center_xz: Vector2, half_ext: Vector2, ignore_node: Node3D) -> bool:
	for io: InteractableObject in _interactables:
		if not is_instance_valid(io):
			continue
		var p: Node3D = io.get_parent() as Node3D
		if p == null or p == ignore_node or p.get_parent() == ignore_node:
			continue
		if io.object_id in ["entrance_door", "exit_door", "pressure_plate", "hidden_lever", "luggage_rack"]:
			continue
		if io.object_id in ["label_personal", "label_unclaimed", "conductor_trunk"]:
			var o_pos: Vector2 = Vector2(p.position.x, p.position.z)
			if absf(center_xz.x - o_pos.x) < (half_ext.x + 0.50) and absf(center_xz.y - o_pos.y) < (half_ext.y + 0.40):
				return true
			continue
		if io.object_id in ["crate_cargo", "crate_light", "crate_heavy_1", "crate_heavy_2", "luggage_trolley", "heavy_trunk"]:
			if io.object_id == "heavy_trunk" and p.get_parent() != ignore_node.get_parent():
				continue
			var o_pos2: Vector2 = Vector2(p.global_position.x, p.global_position.z)
			var o_half: Vector2 = io.collision_half_extents
			if absf(center_xz.x - o_pos2.x) < (half_ext.x + o_half.x) and absf(center_xz.y - o_pos2.y) < (half_ext.y + o_half.y):
				return true
	return false


func _on_puzzle_completed(_move_count: int) -> void:
	player.play_celebration()
	GameManager.complete_current_level()
	var has_next: bool = GameManager.has_next_level(_level_def.level_id)
	hud.show_level_complete(_level_def.level_name, has_next)


func _on_hint_requested() -> void:
	var hint: String = puzzle_controller.get_next_hint()
	if not hint.is_empty():
		hud.show_toast(hint, 3.4)


func _on_screen_tapped(screen_pos: Vector2) -> void:
	if GameManager.current_state != GameManager.GameState.PLAYING or hud.is_inspect_open():
		return
	var hit_node: Node3D = object_selector.try_select_at(screen_pos)
	if hit_node != null and _nearest_interactable != null and hit_node == _nearest_interactable.get_parent():
		_on_interact_pressed()


func _on_object_selected(_target: Node3D) -> void:
	pass
