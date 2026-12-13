class_name GameWorld
extends Node3D
## Coordinates carriage loading, player locomotion, camera follow, proximity interaction,
## inventory hand sync, Carriage 2 atmospheric effects, Carriage 3 push/pull, and progression.

signal mitch_encounter_finished(wrestled: bool)

const MITCH_NPC_SCENE_PATH: String = "res://scenes/characters/mitch_npc.tscn"
const MITCH_DINING_FLAG: String = "mitch_dining_encounter_done"
const MITCH_TRIGGER_MIN_X: float = 1.5
const MITCH_TARGET_PLAYER_X: float = 3.2
const MITCH_FORCE_TRIGGER_SECONDS: float = 60.0
const MITCH_ANTICIPATION_WAIT_SECONDS: float = 2.0
const MITCH_WRESTLE_BASE_SECONDS: float = 0.35
const MITCH_WRESTLE_PER_TAP_SECONDS: float = 0.22
const MITCH_WRESTLE_MAX_SECONDS: float = 1.85

@onready var world_container: Node3D = $WorldContainer
@onready var environment_controller: EnvironmentController = $EnvironmentController
@onready var player: PlayerController = $Player
@onready var camera_controller: CameraController = $CameraRig
@onready var puzzle_controller: PuzzleController = $PuzzleController
@onready var touch_controller: TouchController = $TouchController
@onready var object_selector: ObjectSelector = $ObjectSelector
@onready var hud: HUDController = $HUD

var _level_def: LevelDefinition
var _active_carriage_root: Node3D
var _next_carriage_root: Node3D
var _gangway_node: Node3D
var _goal_node: Node3D
var _interactables: Array[InteractableObject] = []
var _objects_by_id: Dictionary = {}
var _extra_refs: Dictionary = {}
var _nearest_interactable: InteractableObject = null
var _is_leaving_carriage: bool = false

# Carriage 2 atmosphere state
var _sil_timer: float = 1.5
var _sil_visible: bool = false
var _mirror_linger_timer: float = 0.0
var _was_near_mirror: bool = false

# Carriage 5 Mitch encounter trigger state
var _mitch_trigger_pending: bool = false
var _mitch_trigger_timer: float = 0.0
var last_mitch_wrestle_taps: int = 0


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
	hud.prev_carriage_requested.connect(request_previous_carriage)
	hud.next_carriage_requested.connect(request_next_visited_carriage)
	hud.debug_skip_requested.connect(request_debug_skip_carriage)
	hud.interact_requested.connect(_on_interact_pressed)
	hud.inventory_selected.connect(_on_inventory_selected)
	hud.inspect_closed.connect(_on_inspect_closed)
	hud.puzzle_modal_action.connect(_on_puzzle_modal_action)
	hud.puzzle_modal_closed.connect(_on_puzzle_modal_closed)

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

	for child: Node in world_container.get_children():
		child.queue_free()
	_active_carriage_root = Node3D.new()
	_active_carriage_root.name = "ActiveCarriage"
	world_container.add_child(_active_carriage_root)

	var build_result: Dictionary = LevelLoader.build_level_into(_level_def, _active_carriage_root, false)
	_bind_carriage_build(_level_def, build_result)

	environment_controller.apply_mood(_level_def.lighting_mood)
	environment_controller.configure_for_level(_level_def.level_id)

	_apply_carriage_bounds(_level_def)

	var from_exit: bool = GameManager.consume_spawn_from_exit()
	var via_traversal: bool = GameManager.consume_entered_via_traversal()
	var spawn_pos: Vector3 = Vector3(6.1, 0.0, 0.0) if from_exit else _level_def.player_spawn
	var spawn_yaw: float = (-PI * 0.5) if from_exit else (PI * 0.5)
	player.reset_for_spawn(spawn_pos, spawn_yaw)
	player.set_lantern_energy(0.92 if _level_def.carriage_theme == "dark_luxury" else 0.0, 4.6)

	camera_controller.target_node = player
	camera_controller.snap_to_target()
	var axes: Dictionary = camera_controller.get_horizontal_axes()
	player.set_movement_axes(axes["forward"], axes["right"])

	var snapshot: Dictionary = _setup_carriage_puzzle_and_visuals(_level_def, spawn_pos, via_traversal)

	if _level_def.wakeup_on_start and not via_traversal and not from_exit and snapshot.is_empty():
		player.play_wakeup()

	_schedule_mitch_encounter_if_needed()


func _bind_carriage_build(level_def: LevelDefinition, build_result: Dictionary) -> void:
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
	if level_def.level_id == "carriage_03" and _objects_by_id.has("hidden_lever"):
		(_objects_by_id["hidden_lever"] as InteractableObject).is_interact_enabled = false

	# Hide Conductor Uniform inside trunk until opened
	if level_def.level_id == "carriage_03" and _objects_by_id.has("conductor_trunk"):
		var trunk_root: Node3D = (_objects_by_id["conductor_trunk"] as InteractableObject).get_parent() as Node3D
		if trunk_root != null:
			var uni_scene: PackedScene = CarriageBuilder.get_prop_scene("conductor_uniform")
			if uni_scene != null:
				var uni: Node3D = uni_scene.instantiate() as Node3D
				uni.name = "ConductorUniformInside"
				uni.position = Vector3(0.0, 0.34, 0.0)
				uni.visible = false
				trunk_root.add_child(uni)


	# Spawn idle Mitch in the middle of the debug inspection carriage
	if level_def.level_id == "debug_mitch" and _active_carriage_root != null:
		var mitch_scene: PackedScene = ResourceLoader.load(MITCH_NPC_SCENE_PATH) as PackedScene
		var mitch: MitchNPC = mitch_scene.instantiate() as MitchNPC if mitch_scene != null else null
		if mitch != null:
			mitch.position = Vector3(0.0, 0.0, 0.0)
			mitch.set_facing_yaw(-PI * 0.22)
			_active_carriage_root.add_child(mitch)


func _apply_carriage_bounds(level_def: LevelDefinition) -> void:
	if level_def.carriage_theme != "island" and not level_def.carriage_theme.is_empty():
		player.set_walk_bounds(level_def.walk_bounds)
		camera_controller.set_follow_bounds(Rect2(-3.2, -0.6, 6.4, 1.2))
	else:
		player.set_island_walk_radius(level_def.island_radius - GameConstants.ISLAND_WALK_MARGIN)


func _setup_carriage_puzzle_and_visuals(level_def: LevelDefinition, spawn_pos: Vector3, via_traversal: bool) -> Dictionary:
	var level_id: String = level_def.level_id
	var snapshot: Dictionary = GameManager.get_carriage_snapshot(level_id)
	if level_def.puzzle_definition != null:
		if not snapshot.is_empty() and snapshot.get("state") is PuzzleState:
			puzzle_controller.restore_state(level_def.puzzle_definition, snapshot["state"] as PuzzleState)
			_restore_visuals_from_state(snapshot)
		else:
			puzzle_controller.setup(
				level_def.puzzle_definition,
				Vector2(spawn_pos.x, spawn_pos.z)
			)
			if via_traversal and SaveManager.is_level_completed(level_id):
				puzzle_controller.apply_action(PuzzleAction.unlock("exit_door"), false)
				_apply_completed_fallback_flags(level_id)
				_restore_visuals_from_state({})
		var obj_txt: String = level_def.puzzle_definition.objective_text
		if bool(puzzle_controller.state.get_object("exit_door").get("unlocked", false)):
			obj_txt = "Exit unlocked — step through or explore."
		hud.set_level_info(level_def.level_name, obj_txt)
	else:
		hud.set_level_info(level_def.level_name, "Explore the carriage.")

	hud.set_carriage_nav(
		GameManager.can_enter_previous_level(level_id),
		GameManager.can_enter_visited_next_level(level_id, puzzle_controller.state)
	)
	return snapshot


func _process(delta: float) -> void:
	if GameManager.current_state != GameManager.GameState.PLAYING:
		return
	if _is_leaving_carriage:
		return

	if _mitch_trigger_pending:
		_mitch_trigger_timer += delta
		var near_end: bool = player.position.x >= MITCH_TRIGGER_MIN_X
		if (near_end and _mitch_trigger_timer >= 0.35) or _mitch_trigger_timer >= MITCH_FORCE_TRIGGER_SECONDS:
			_mitch_trigger_pending = false
			play_mitch_dining_encounter()
			return

	_update_nearest_interactable()
	_update_carriage2_effects(delta)
	_update_ambient_carriage_animations(delta)


func _update_nearest_interactable() -> void:
	if puzzle_controller == null or puzzle_controller.state == null:
		return
	if hud.is_inspect_open() or hud.is_puzzle_modal_open():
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


func _update_ambient_carriage_animations(delta: float) -> void:
	if _level_def == null or puzzle_controller == null or puzzle_controller.state == null:
		return
	var lid: String = _level_def.level_id
	var st: PuzzleState = puzzle_controller.state

	if (lid == "carriage_07" and bool(st.get_flag("machine_repaired", false))) or (lid == "carriage_30" and bool(st.get_flag("c30_sections", [false])[0])):
		var gear_wheels: Array = _extra_refs.get("gear_wheels", [])
		for gi: int in range(gear_wheels.size()):
			var gw: Variant = gear_wheels[gi]
			if gw is Node3D and is_instance_valid(gw):
				(gw as Node3D).rotation.z += delta * (2.2 if gi % 2 == 0 else -1.8)

	if lid == "carriage_17" and not bool(st.get_flag("c17_cams_ok", false)):
		for ci: int in [1, 2]:
			var cam_h: Node3D = _extra_refs.get("cam_%d" % ci) as Node3D
			if cam_h != null and is_instance_valid(cam_h):
				cam_h.rotation.y = sin(Time.get_ticks_msec() * 0.0014 + float(ci)) * 0.45

	if lid == "carriage_15" and bool(st.get_flag("stars_aligned", false)):
		var rings: Array = _extra_refs.get("orrery_rings", [])
		for ri: int in range(rings.size()):
			var ring: Variant = rings[ri]
			if ring is Node3D and is_instance_valid(ring):
				(ring as Node3D).rotation.y += delta * (0.4 * float(ri + 1))

	if lid == "carriage_30":
		var crys: Node3D = _extra_refs.get("master_crystal") as Node3D
		if crys != null and is_instance_valid(crys):
			crys.rotation.y += delta * 0.85


func _update_carriage2_effects(delta: float) -> void:
	if _level_def == null or _level_def.level_id != "carriage_02" or puzzle_controller == null or puzzle_controller.state == null:
		return

	# 1. Passenger silhouette appearing briefly outside back window while dark
	var sil: Node3D = _extra_refs.get("window_silhouette") as Node3D
	if sil != null and is_instance_valid(sil):
		var lights_on: bool = bool(puzzle_controller.state.get_flag("lights_on", false))
		if lights_on:
			sil.visible = false
			var sil_io: InteractableObject = _objects_by_id.get("window_silhouette") as InteractableObject
			if sil_io != null:
				sil_io.is_interact_enabled = false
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
	if mirror != null and ghost != null and is_instance_valid(mirror) and is_instance_valid(ghost):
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
	if _is_leaving_carriage:
		return
	if event.is_action_pressed("pause"):
		if hud.is_puzzle_modal_open():
			hud.hide_puzzle_modal()
		elif hud.is_inspect_open():
			hud.hide_inspect()
		else:
			_on_pause_toggled()
		return

	if event.is_action_pressed("interact") and GameManager.current_state == GameManager.GameState.PLAYING:
		if hud.is_puzzle_modal_open():
			return
		elif hud.is_inspect_open():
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
	if not _is_leaving_carriage and not hud.is_inspect_open() and not hud.is_puzzle_modal_open() and GameManager.current_state == GameManager.GameState.PLAYING:
		player.set_input_locked(false)


func _on_inspect_closed() -> void:
	if GameManager.current_state == GameManager.GameState.PLAYING and not hud.is_puzzle_modal_open():
		player.set_input_locked(false)


func _on_puzzle_modal_action(action_id: String, payload: Dictionary) -> void:
	if _level_def == null:
		return
	CarriageLogic.handle_modal_action(
		_level_def.level_id,
		action_id,
		payload,
		puzzle_controller,
		hud,
		player,
		_objects_by_id,
		_extra_refs,
		self
	)


func _on_puzzle_modal_closed() -> void:
	if GameManager.current_state == GameManager.GameState.PLAYING and not hud.is_inspect_open():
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
	var player_half := Vector2(0.28, 0.28)
	var wb: Rect2 = _level_def.walk_bounds
	var g_bounds := Rect2(wb.position - Vector2(0.25, 0.30), wb.size + Vector2(0.50, 0.60))

	# Try X then Z axis separately for smooth wall sliding
	for axis: int in [0, 1]:
		var step: Vector2 = Vector2(delta_xz.x, 0.0) if axis == 0 else Vector2(0.0, delta_xz.y)
		if is_zero_approx(step.length_squared()):
			continue
		var cur_p: Vector2 = Vector2(player.position.x, player.position.z)
		var next_p: Vector2 = cur_p + step
		var cur_g: Vector2 = Vector2(grabbed.position.x, grabbed.position.z)
		var next_g: Vector2 = cur_g + step

		if next_p.x < wb.position.x and next_p.x < cur_p.x:
			continue
		if next_p.x > wb.end.x and next_p.x > cur_p.x:
			continue
		if next_p.y < wb.position.y and next_p.y < cur_p.y:
			continue
		if next_p.y > wb.end.y and next_p.y > cur_p.y:
			continue
		if next_g.x - half_ext.x < g_bounds.position.x and next_g.x < cur_g.x:
			continue
		if next_g.x + half_ext.x > g_bounds.end.x and next_g.x > cur_g.x:
			continue
		if next_g.y - half_ext.y < g_bounds.position.y and next_g.y < cur_g.y:
			continue
		if next_g.y + half_ext.y > g_bounds.end.y and next_g.y > cur_g.y:
			continue
		if _collides_any_static(next_g, half_ext, grabbed):
			continue
		if _collides_any_static(next_p, player_half, grabbed):
			continue

		player.position.x = next_p.x
		player.position.z = next_p.y
		grabbed.position.x = next_g.x
		grabbed.position.z = next_g.y

	if _level_def.level_id in ["carriage_03", "carriage_09"]:
		CarriageLogic.evaluate_push_plates(_level_def.level_id, puzzle_controller, _objects_by_id, _extra_refs, hud, self)


func _collides_any_static(center_xz: Vector2, half_ext: Vector2, ignore_node: Node3D) -> bool:
	var obstacles: Array = _extra_refs.get("static_obstacles", [])
	for obs_var: Variant in obstacles:
		var obs: Dictionary = obs_var as Dictionary
		var p: Node3D = obs.get("node") as Node3D
		var sb: StaticBody3D = obs.get("body") as StaticBody3D
		if p == null or not is_instance_valid(p) or p == ignore_node or p.get_parent() == ignore_node:
			continue
		if sb != null and is_instance_valid(sb) and sb.collision_layer == 0:
			continue
		var off: Vector2 = obs.get("offset", Vector2.ZERO)
		var o_pos: Vector2 = Vector2(p.global_position.x, p.global_position.z) + off
		var o_half: Vector2 = obs.get("half", Vector2(0.45, 0.45))
		if absf(center_xz.x - o_pos.x) < (half_ext.x + o_half.x) and absf(center_xz.y - o_pos.y) < (half_ext.y + o_half.y):
			return true
	return false


func _on_puzzle_completed(_move_count: int) -> void:
	if _is_leaving_carriage or _level_def == null:
		return
	var next_id: String = GameManager.get_next_level_id(_level_def.level_id, puzzle_controller.state)
	GameManager.complete_current_level(puzzle_controller.state)
	_save_current_snapshot()
	if not next_id.is_empty():
		if get_tree().current_scene == self:
			await _transition_to_carriage(next_id, 1, false)
	else:
		player.play_celebration()
		hud.show_level_complete(_level_def.level_name, false)


func request_previous_carriage() -> void:
	if _is_leaving_carriage or _level_def == null:
		return
	if not GameManager.can_enter_previous_level(_level_def.level_id):
		return
	var prev_id: String = GameManager.get_previous_level_id(_level_def.level_id)
	if prev_id.is_empty():
		return
	if get_tree().current_scene == self:
		await _transition_to_carriage(prev_id, -1, true)


func request_next_visited_carriage() -> void:
	if _is_leaving_carriage or _level_def == null:
		return
	if not GameManager.can_enter_visited_next_level(_level_def.level_id, puzzle_controller.state):
		return
	var next_id: String = GameManager.get_visited_next_level_id(_level_def.level_id, puzzle_controller.state)
	if next_id.is_empty():
		return
	if get_tree().current_scene == self:
		await _transition_to_carriage(next_id, 1, false)


func transition_to_carriage_seamless(target_id: String, is_backward: bool = false) -> void:
	var direction: int = -1 if is_backward else 1
	await _transition_to_carriage(target_id, direction, is_backward)


func _transition_to_carriage(target_id: String, direction: int, is_backward: bool) -> void:
	if _is_leaving_carriage or _level_def == null or target_id.is_empty():
		return
	_is_leaving_carriage = true
	player.set_in_carriage_transition(true)
	camera_controller.set_transition_lock(true)
	if _nearest_interactable != null and is_instance_valid(_nearest_interactable):
		_nearest_interactable.set_highlighted(false)
		_nearest_interactable = null
	hud.hide_inspect()
	hud.hide_puzzle_modal()
	# 1. Disappear controls first
	hud.set_transition_controls_visible(false)
	_save_current_snapshot()

	var target_def: LevelDefinition = LevelLoader.load_level_resource(target_id)
	if target_def == null:
		hud.set_transition_controls_visible(true)
		camera_controller.set_transition_lock(false)
		player.set_in_carriage_transition(false)
		_is_leaving_carriage = false
		player.set_input_locked(false)
		return

	GameManager.commit_seamless_transition(target_id, is_backward)

	var pitch: float = CarriageBuilder.CARRIAGE_PITCH
	var offset_x: float = float(direction) * pitch
	_next_carriage_root = Node3D.new()
	_next_carriage_root.name = "NextCarriage"
	_next_carriage_root.position = Vector3(offset_x, 0.0, 0.0)
	world_container.add_child(_next_carriage_root)

	var next_build: Dictionary = LevelLoader.build_level_into(target_def, _next_carriage_root, false)
	var next_extra: Dictionary = next_build.get("extra", {})
	var gangway_x: float = float(direction) * (CarriageBuilder.CARRIAGE_LENGTH * 0.5 + CarriageBuilder.GANGWAY_LENGTH * 0.5)
	_gangway_node = CarriageBuilder.build_gangway(world_container, gangway_x)

	environment_controller.set_coupled_transition_mode(direction, pitch, target_id)

	# Open connecting doors on both carriages so avatar walks cleanly through
	if direction > 0:
		_set_door_open(_extra_refs, "exit_door_node", false)
		_set_door_open(next_extra, "entrance_door_node", true)
	else:
		_set_door_open(_extra_refs, "entrance_door_node", false)
		_set_door_open(next_extra, "exit_door_node", true)

	var local_spawn: Vector3 = Vector3(6.1, 0.0, 0.0) if is_backward else target_def.player_spawn
	var world_target_spawn: Vector3 = Vector3(offset_x, 0.0, 0.0) + local_spawn

	# Bind incoming carriage state & visuals before the camera slide so restored lights/props are visible during slide
	_level_def = target_def
	_bind_carriage_build(target_def, next_build)
	_setup_carriage_puzzle_and_visuals(target_def, local_spawn, true)
	if is_backward:
		_set_door_open(_extra_refs, "exit_door_node", true)

	var door_x_curr: float = float(direction) * 7.8
	var door_x_next: float = offset_x - float(direction) * 7.8
	var waypoints: Array[Vector3] = [
		Vector3(door_x_curr, 0.0, 0.0),
		Vector3(gangway_x, 0.0, 0.0),
		Vector3(door_x_next, 0.0, 0.0),
		world_target_spawn,
	]

	var cam_doorway_focus: Vector3 = Vector3(float(direction) * (CarriageBuilder.CARRIAGE_LENGTH * 0.5), camera_controller.global_position.y, 0.0)
	var target_cam_focus: Vector3 = Vector3(offset_x, 0.0, 0.0) + camera_controller.compute_focus_for_point(Vector2(local_spawn.x, local_spawn.z))

	if DisplayServer.get_name() != "headless":
		var wait_tw: Tween = create_tween()
		wait_tw.tween_interval(0.25)
		await wait_tw.finished

	# 2. Move camera slowly to frame the connecting doorway/gangway while avatar starts walking
	environment_controller.transition_to_mood(target_def.lighting_mood, 2.4)
	player.tween_lantern_energy(0.92 if target_def.carriage_theme == "dark_luxury" else 0.0, 4.6, 1.8)
	var done_state: Dictionary = {"walk": false, "cam": false}
	_run_transition_camera(cam_doorway_focus, 1.25, done_state)
	_run_transition_walk(waypoints, 3.1, done_state)
	while not bool(done_state["walk"]) or not bool(done_state["cam"]):
		await get_tree().process_frame

	# 3. Move camera slowly to settle on the target carriage
	await camera_controller.slide_to_world_pos(target_cam_focus, 1.35)

	# Origin-Shifting Treadmill: shift new carriage, player, and camera back to x = 0
	_next_carriage_root.position.x = 0.0
	player.shift_origin(offset_x)
	camera_controller.shift_origin(offset_x)

	if _active_carriage_root != null and is_instance_valid(_active_carriage_root):
		_active_carriage_root.queue_free()
	if _gangway_node != null and is_instance_valid(_gangway_node):
		_gangway_node.queue_free()
	_active_carriage_root = _next_carriage_root
	_active_carriage_root.name = "ActiveCarriage"
	_next_carriage_root = null
	_gangway_node = null

	environment_controller.configure_for_level(target_id)
	_apply_carriage_bounds(target_def)

	# Close the doorway behind the player unless it's an unlocked exit door
	if direction > 0:
		_set_door_closed(_extra_refs, "entrance_door_node")

	player.set_in_carriage_transition(false)
	camera_controller.set_transition_lock(false)

	# 5. Reappear controls once camera settles
	if DisplayServer.get_name() != "headless":
		var end_tw: Tween = create_tween()
		end_tw.tween_interval(0.15)
		await end_tw.finished
	hud.set_transition_controls_visible(true)
	_is_leaving_carriage = false
	player.set_input_locked(false)
	_schedule_mitch_encounter_if_needed()


## Plays the automated rear caboose balcony cutscene on carriage_01.
func play_rear_balcony_routine() -> void:
	if _is_leaving_carriage or _level_def == null:
		return
	_is_leaving_carriage = true
	player.set_in_carriage_transition(true)
	camera_controller.set_transition_lock(true)
	if _nearest_interactable != null and is_instance_valid(_nearest_interactable):
		_nearest_interactable.set_highlighted(false)
		_nearest_interactable = null
	hud.hide_inspect()
	hud.hide_puzzle_modal()
	hud.set_transition_controls_visible(false)

	_set_door_open(_extra_refs, "entrance_door_node", false)
	if DisplayServer.get_name() != "headless":
		var door_tw: Tween = create_tween()
		door_tw.tween_interval(0.25)
		await door_tw.finished

	var saved_zoom: float = camera_controller.get_desired_zoom()
	var saved_rot: Vector3 = camera_controller.get_default_rotation_deg()

	var out_waypoints: Array[Vector3] = [Vector3(-7.8, 0.0, 0.0), Vector3(-9.2, 0.0, 0.0)]
	var cam_balcony_pos: Vector3 = Vector3(-9.0, 1.05, 0.0)
	var cam_balcony_rot: Vector3 = Vector3(-13.5, -12.0, 0.0)
	var cam_balcony_zoom: float = 6.0
	var out_done: Dictionary = {"walk": false, "cam": false}
	_run_transition_camera_tilt(cam_balcony_pos, cam_balcony_rot, cam_balcony_zoom, 1.25, out_done)
	_run_transition_walk(out_waypoints, 2.8, out_done)
	while not bool(out_done["walk"]) or not bool(out_done["cam"]):
		await get_tree().process_frame

	if DisplayServer.get_name() != "headless":
		var pause_tw: Tween = create_tween()
		pause_tw.tween_interval(1.3)
		await pause_tw.finished

	var in_waypoints: Array[Vector3] = [Vector3(-7.8, 0.0, 0.0), Vector3(-6.2, 0.0, 0.0)]
	var return_cam_pos: Vector3 = camera_controller.compute_focus_for_point(Vector2(-6.2, 0.0))
	var in_done: Dictionary = {"walk": false, "cam": false}
	_run_transition_camera_tilt(return_cam_pos, saved_rot, saved_zoom, 1.15, in_done)
	_run_transition_walk(in_waypoints, 2.8, in_done)
	while not bool(in_done["walk"]) or not bool(in_done["cam"]):
		await get_tree().process_frame

	_set_door_closed(_extra_refs, "entrance_door_node")

	if DisplayServer.get_name() != "headless":
		var end_tw: Tween = create_tween()
		end_tw.tween_interval(0.2)
		await end_tw.finished

	player.set_in_carriage_transition(false)
	camera_controller.set_transition_lock(false)
	player.set_input_locked(false)
	_is_leaving_carriage = false
	hud.set_transition_controls_visible(true)


func _schedule_mitch_encounter_if_needed() -> void:
	_mitch_trigger_pending = false
	_mitch_trigger_timer = 0.0
	if _level_def == null or _level_def.level_id != "carriage_05":
		return
	if SaveManager.get_story_flag(MITCH_DINING_FLAG, false):
		return
	if puzzle_controller != null and puzzle_controller.state != null and bool(puzzle_controller.state.get_flag(MITCH_DINING_FLAG, false)):
		return
	_mitch_trigger_pending = true
	_mitch_trigger_timer = 0.0


## Plays the scripted first encounter with Mitch in Carriage 5 (Dining Car).
func play_mitch_dining_encounter() -> void:
	if _is_leaving_carriage or _level_def == null or _level_def.level_id != "carriage_05":
		return
	if SaveManager.get_story_flag(MITCH_DINING_FLAG, false):
		return
	if puzzle_controller != null and puzzle_controller.state != null and bool(puzzle_controller.state.get_flag(MITCH_DINING_FLAG, false)):
		return

	_mitch_trigger_pending = false
	last_mitch_wrestle_taps = 0
	SaveManager.set_story_flag(MITCH_DINING_FLAG, true)
	if puzzle_controller != null and puzzle_controller.state != null:
		puzzle_controller.state.flags[MITCH_DINING_FLAG] = true

	# Collapse any open modals or grab state before locking controls
	player.clear_grab_target()
	hud.hide_inspect()
	hud.hide_puzzle_modal()
	if GameManager.current_state == GameManager.GameState.PAUSED:
		GameManager.set_paused(false)
		hud.set_paused_visible(false)

	_is_leaving_carriage = true
	player.set_in_carriage_transition(true)
	camera_controller.set_transition_lock(true)
	if _nearest_interactable != null and is_instance_valid(_nearest_interactable):
		_nearest_interactable.set_highlighted(false)
		_nearest_interactable = null
	hud.set_transition_controls_visible(false)

	var is_headless: bool = DisplayServer.get_name() == "headless"

	# Move player closer toward the end of the car/aisle if not already there
	if player.position.x < MITCH_TRIGGER_MIN_X or absf(player.position.z) > 0.9:
		var target_x: float = maxf(player.position.x, MITCH_TARGET_PLAYER_X)
		await player.walk_along_path([Vector3(target_x, 0.0, 0.0)], 3.6)

	# Turn player toward the rear door and pan camera during the 2s anticipation beat
	if player.visual_root != null:
		if is_headless:
			player.visual_root.rotation.y = -PI * 0.5
		else:
			var turn_tw: Tween = create_tween()
			turn_tw.tween_property(player.visual_root, "rotation:y", -PI * 0.5, 0.3).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	var focus_target: Vector3 = camera_controller.compute_focus_for_point(Vector2(player.position.x - 1.2, 0.0))
	await camera_controller.slide_to_world_pos(focus_target, 0.85)
	if not is_headless:
		var wait_tw: Tween = create_tween()
		wait_tw.tween_interval(MITCH_ANTICIPATION_WAIT_SECONDS)
		await wait_tw.finished

	_set_door_open(_extra_refs, "entrance_door_node", false)
	var mitch_scene: PackedScene = ResourceLoader.load(MITCH_NPC_SCENE_PATH) as PackedScene
	var mitch: MitchNPC = mitch_scene.instantiate() as MitchNPC if mitch_scene != null else null
	if mitch != null and _active_carriage_root != null:
		mitch.position = Vector3(-8.0, 0.0, 0.0)
		mitch.set_facing_yaw(PI * 0.5)
		_active_carriage_root.add_child(mitch)

	if not is_headless:
		var door_tw: Tween = create_tween()
		door_tw.tween_interval(0.22)
		await door_tw.finished

	var intercept_x: float = clampf(player.position.x - 0.72, -6.5, 4.5)
	var intercept_z: float = clampf(player.position.z, -0.8, 0.8)

	if mitch != null and intercept_x > -5.5:
		await mitch.sprint_along_path([Vector3(-6.2, 0.0, intercept_z * 0.25)], 4.4)

	hud.show_wrestle_qte(0.06 if is_headless else 4.0)

	if mitch != null:
		await mitch.sprint_along_path([Vector3(intercept_x, 0.0, intercept_z)], 4.4)

	if is_headless:
		while hud.is_wrestle_qte_active():
			await get_tree().process_frame

	var tap_count: int = hud.get_wrestle_qte_taps()
	last_mitch_wrestle_taps = tap_count
	hud.hide_wrestle_qte()

	var side_z: float = 0.95 if player.position.z >= 0.0 else -0.95
	var mitch_pass_z: float = -0.25 if side_z > 0.0 else 0.25

	var wrestled: bool = tap_count > 0
	if wrestled:
		var wrestle_duration: float = minf(
			MITCH_WRESTLE_BASE_SECONDS + float(tap_count) * MITCH_WRESTLE_PER_TAP_SECONDS,
			MITCH_WRESTLE_MAX_SECONDS
		)
		if player.visual_root != null:
			player.visual_root.rotation.y = atan2(-1.0, 0.0)
		if mitch != null:
			mitch.set_facing_yaw(PI * 0.5)
			mitch.set_struggling(true)
		if player.anim_controller != null:
			player.anim_controller.set_wrestling(true)
		if not is_headless:
			var struggle_tw: Tween = create_tween()
			struggle_tw.tween_interval(wrestle_duration)
			await struggle_tw.finished
		if player.anim_controller != null:
			player.anim_controller.set_wrestling(false)
		if mitch != null:
			mitch.set_struggling(false)
			mitch.play_shove()
		player.play_knockdown()
		if is_headless:
			player.position.z = side_z
		else:
			var knock_tw: Tween = create_tween()
			knock_tw.set_parallel(true)
			knock_tw.tween_property(player, "position:x", minf(player.position.x + 0.25, 5.5), 0.26).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			knock_tw.tween_property(player, "position:z", side_z, 0.26).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			var fall_tw: Tween = create_tween()
			fall_tw.tween_interval(0.45)
			await fall_tw.finished
	else:
		if mitch != null:
			mitch.play_shove()
		player.play_knockdown()
		if is_headless:
			player.position.z = side_z
		else:
			var push_tw: Tween = create_tween()
			push_tw.set_parallel(true)
			push_tw.tween_property(player, "position:x", minf(player.position.x + 0.25, 5.5), 0.26).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			push_tw.tween_property(player, "position:z", side_z, 0.26).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			var shove_tw: Tween = create_tween()
			shove_tw.tween_interval(0.45)
			await shove_tw.finished

	_set_door_open(_extra_refs, "exit_door_node", false)
	if mitch != null:
		await mitch.sprint_along_path([Vector3(player.position.x + 0.8, 0.0, mitch_pass_z), Vector3(5.2, 0.0, 0.0), Vector3(8.4, 0.0, 0.0)], 5.4)
		if is_instance_valid(mitch):
			mitch.queue_free()

	_set_door_closed(_extra_refs, "entrance_door_node")
	if puzzle_controller == null or puzzle_controller.state == null or not bool(puzzle_controller.state.get_object("exit_door").get("unlocked", false)):
		_set_door_closed(_extra_refs, "exit_door_node")

	if is_headless:
		if player.anim_controller != null:
			player.anim_controller.skip_wakeup()
	else:
		player.play_wakeup()
		if player.anim_controller != null:
			await player.anim_controller.wakeup_finished

	await camera_controller.slide_to_world_pos(
		camera_controller.compute_focus_for_point(Vector2(player.position.x, player.position.z)),
		0.45
	)

	player.set_in_carriage_transition(false)
	camera_controller.set_transition_lock(false)
	player.set_input_locked(false)
	_is_leaving_carriage = false
	hud.set_transition_controls_visible(true)
	mitch_encounter_finished.emit(wrestled)


func _run_transition_walk(waypoints: Array[Vector3], speed: float, done_state: Dictionary) -> void:
	await player.walk_along_path(waypoints, speed)
	done_state["walk"] = true


func _run_transition_camera(target_pos: Vector3, duration: float, done_state: Dictionary) -> void:
	await camera_controller.slide_to_world_pos(target_pos, duration)
	done_state["cam"] = true


func _run_transition_camera_tilt(target_pos: Vector3, target_rot_deg: Vector3, target_zoom: float, duration: float, done_state: Dictionary) -> void:
	await camera_controller.slide_and_tilt_to(target_pos, target_rot_deg, target_zoom, duration)
	done_state["cam"] = true


func _set_door_open(extra: Dictionary, door_key: String, instant: bool) -> void:
	var door_node: Node3D = extra.get(door_key) as Node3D
	if door_node == null or not is_instance_valid(door_node):
		return
	var leaf: Node3D = door_node.find_child("DoorLeaf", true, false) as Node3D
	if leaf == null:
		return
	if instant or DisplayServer.get_name() == "headless":
		leaf.rotation.y = deg_to_rad(-82.0)
	else:
		var tw: Tween = leaf.create_tween()
		tw.tween_property(leaf, "rotation:y", deg_to_rad(-82.0), 0.28).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func _set_door_closed(extra: Dictionary, door_key: String) -> void:
	var door_node: Node3D = extra.get(door_key) as Node3D
	if door_node == null or not is_instance_valid(door_node):
		return
	var leaf: Node3D = door_node.find_child("DoorLeaf", true, false) as Node3D
	if leaf == null:
		return
	if DisplayServer.get_name() == "headless":
		leaf.rotation.y = 0.0
	else:
		var tw: Tween = leaf.create_tween()
		tw.tween_property(leaf, "rotation:y", 0.0, 0.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)


func request_debug_skip_carriage() -> void:
	if _is_leaving_carriage or _level_def == null or puzzle_controller == null:
		return
	hud.hide_inspect()
	hud.hide_puzzle_modal()
	if GameManager.current_state == GameManager.GameState.PAUSED:
		GameManager.set_paused(false)
		hud.set_paused_visible(false)
	var lid: String = _level_def.level_id
	_apply_completed_fallback_flags(lid)
	if puzzle_controller.state != null and puzzle_controller.state.objects.has("exit_door"):
		puzzle_controller.apply_action(PuzzleAction.unlock("exit_door"), false)
		puzzle_controller.apply_action(PuzzleAction.set_flag("exit_entered", true), false)
	else:
		_on_puzzle_completed(0)


func _save_current_snapshot() -> void:
	if _level_def == null or puzzle_controller == null or puzzle_controller.state == null:
		return
	var positions: Dictionary = {}
	for obj_id: String in _objects_by_id.keys():
		var io: InteractableObject = _objects_by_id[obj_id] as InteractableObject
		if io == null or not is_instance_valid(io):
			continue
		if io.is_pushable or obj_id in ["heavy_trunk", "blocking_cargo"]:
			var p_node: Node3D = io.get_parent() as Node3D
			if p_node != null:
				positions[obj_id] = p_node.position
	var trunk_loaded: bool = bool(puzzle_controller.state.get_flag("trunk_loaded", false))
	GameManager.save_carriage_snapshot(_level_def.level_id, puzzle_controller.state, positions, trunk_loaded)


func _apply_completed_fallback_flags(level_id: String) -> void:
	if puzzle_controller == null or puzzle_controller.state == null:
		return
	var st: PuzzleState = puzzle_controller.state
	match level_id:
		"carriage_02":
			st.flags["lights_on"] = true
			if st.objects.has("glass_cabinet"):
				st.objects["glass_cabinet"]["unlocked"] = true
		"carriage_03":
			st.flags["lever_active"] = true
			st.flags["plate_active"] = true
		"carriage_04":
			st.flags["circuit_complete"] = true
		"carriage_06":
			st.flags["fountain_risen"] = true
		"carriage_07":
			st.flags["machine_repaired"] = true
		"carriage_10":
			st.flags["loco_activated"] = true
		"carriage_23":
			st.flags["c23_done"] = true
		"carriage_30":
			st.flags["c30_sections"] = [true, true, true, true, true, true]


func _restore_visuals_from_state(snapshot: Dictionary) -> void:
	var st: PuzzleState = puzzle_controller.state
	if st == null or _level_def == null:
		return

	# Restore saved positions for movable objects
	var saved_pos: Dictionary = snapshot.get("positions", {}) as Dictionary
	var trunk_loaded: bool = bool(st.get_flag("trunk_loaded", false))
	for obj_id: String in saved_pos.keys():
		if trunk_loaded and obj_id == "heavy_trunk":
			continue
		var io: InteractableObject = _objects_by_id.get(obj_id) as InteractableObject
		if io != null and is_instance_valid(io):
			var p_node: Node3D = io.get_parent() as Node3D
			if p_node != null:
				p_node.position = saved_pos[obj_id] as Vector3

	# Restore trunk on trolley in Carriage 3
	if trunk_loaded and _objects_by_id.has("heavy_trunk"):
		var trunk_io: InteractableObject = _objects_by_id["heavy_trunk"] as InteractableObject
		var trolley_io: InteractableObject = _extra_refs.get("trolley_io") as InteractableObject
		if trunk_io != null and trolley_io != null:
			var t_node: Node3D = trunk_io.get_parent() as Node3D
			var tr_node: Node3D = trolley_io.get_parent() as Node3D
			if t_node != null and tr_node != null:
				t_node.reparent(tr_node)
				t_node.rotation = Vector3.ZERO
				t_node.position = Vector3(0.05, 0.29, 0.0)
				var solid: StaticBody3D = t_node.find_child("SolidBody", false, false) as StaticBody3D
				if solid != null:
					solid.collision_layer = 0
				trunk_io.is_interact_enabled = false
		if _objects_by_id.has("hidden_lever"):
			(_objects_by_id["hidden_lever"] as InteractableObject).is_interact_enabled = true

	# Restore exit door open visual if unlocked
	if bool(st.get_object("exit_door").get("unlocked", false)) and _objects_by_id.has("exit_door"):
		var exit_root: Node3D = (_objects_by_id["exit_door"] as InteractableObject).get_parent() as Node3D
		if exit_root != null:
			var leaf: Node3D = exit_root.find_child("DoorLeaf", true, false) as Node3D
			if leaf != null:
				leaf.rotation.y = deg_to_rad(-82.0)

	# Restore direct pickups & opened containers & unlocked panels
	for obj_id: String in st.objects.keys():
		var ost: Dictionary = st.get_object(obj_id)
		var io: InteractableObject = _objects_by_id.get(obj_id) as InteractableObject
		if io == null or not is_instance_valid(io):
			continue
		var root: Node3D = io.get_parent() as Node3D
		if bool(ost.get("collected", false)) and root != null:
			root.visible = false
			for ch: Node in root.get_children():
				if ch is StaticBody3D:
					(ch as StaticBody3D).collision_layer = 0
			io.is_interact_enabled = false
		if bool(ost.get("interacted", false)) and root != null:
			var lid: Node3D = root.find_child("SuitcaseLid", true, false) as Node3D
			if lid == null:
				lid = root.find_child("TrunkLid", true, false) as Node3D
			if lid != null:
				lid.rotation.x = deg_to_rad(-95.0)
			var uni: Node3D = root.find_child("ConductorUniformInside", true, false) as Node3D
			if uni != null:
				uni.visible = true
		if obj_id in ["loose_panel", "vent_panel"] and bool(ost.get("unlocked", false)) and root != null:
			var front: Node3D = root.find_child("PanelFront", true, false) as Node3D
			if front != null:
				front.visible = false
			var key_m: Node3D = root.find_child("HiddenKeyMesh", true, false) as Node3D
			if key_m != null:
				key_m.visible = false

	# Carriage-specific restored visuals
	if _level_def.level_id == "carriage_02":
		if bool(st.get_flag("lights_on", false)):
			var fuse_io: InteractableObject = _objects_by_id.get("fuse_box") as InteractableObject
			CarriageLogic._restore_carriage_lights(fuse_io.get_parent() as Node3D if fuse_io != null else null, _extra_refs, player, null)
		if bool(st.get_object("glass_cabinet").get("unlocked", false)) and _objects_by_id.has("glass_cabinet"):
			CarriageLogic._shatter_cabinet_glass((_objects_by_id["glass_cabinet"] as InteractableObject).get_parent() as Node3D)
	elif _level_def.level_id == "carriage_03":
		if bool(st.get_flag("lever_active", false)) and _objects_by_id.has("hidden_lever"):
			var h: Node3D = ((_objects_by_id["hidden_lever"] as InteractableObject).get_parent() as Node3D).find_child("LeverHandle", true, false) as Node3D
			if h != null:
				h.rotation.x = deg_to_rad(32.0)
		if bool(st.get_flag("plate_active", false)):
			var pad: Node3D = _extra_refs.get("plate_pad") as Node3D
			var ind: MeshInstance3D = _extra_refs.get("plate_indicator") as MeshInstance3D
			if pad != null:
				pad.position.y = 0.022
			if ind != null and ind.material_override is StandardMaterial3D:
				var sm: StandardMaterial3D = ind.material_override as StandardMaterial3D
				sm.albedo_color = Color(0.28, 0.88, 0.38)
				sm.emission = Color(0.28, 0.88, 0.38)
	elif _level_def.level_id == "carriage_04" and bool(st.get_flag("circuit_complete", false)):
		CarriageActs1To3Logic._set_beacon_green(_extra_refs.get("generator_beacon"))
	elif _level_def.level_id == "carriage_06" and bool(st.get_flag("fountain_risen", false)):
		var fw: Node3D = _extra_refs.get("fountain_water") as Node3D
		if fw != null:
			fw.visible = true
			fw.position.y = 0.56
	elif _level_def.level_id == "carriage_07" and bool(st.get_flag("machine_repaired", false)):
		var b_io: InteractableObject = _objects_by_id.get("blocking_cargo") as InteractableObject
		if b_io != null:
			(b_io.get_parent() as Node3D).position.z = -1.95
	elif _level_def.level_id == "carriage_10" and bool(st.get_flag("loco_activated", false)):
		var ln: Node3D = _extra_refs.get("mini_loco_node") as Node3D
		if ln != null:
			ln.visible = true
			ln.position = Vector3(0.75, 0.72, 0.25)
	elif _level_def.level_id == "carriage_23" and bool(st.get_flag("c23_done", false)):
		var ice: Node3D = _extra_refs.get("frozen_lock_ice") as Node3D
		if ice != null:
			ice.visible = false
	elif _level_def.level_id == "carriage_30":
		var secs: Array = st.get_flag("c30_sections", [false, false, false, false, false, false])
		for si: int in range(mini(secs.size(), 6)):
			if bool(secs[si]):
				var seg: MeshInstance3D = _extra_refs.get("core_seg_%d" % si) as MeshInstance3D
				if seg != null:
					var gm := StandardMaterial3D.new()
					gm.albedo_color = Color(0.98, 0.84, 0.30)
					gm.emission_enabled = true
					gm.emission = Color(0.98, 0.84, 0.30)
					gm.emission_energy_multiplier = 2.0
					seg.material_override = gm


func _on_hint_requested() -> void:
	var hint: String = puzzle_controller.get_next_hint()
	if not hint.is_empty():
		hud.show_toast(hint, 3.4)


func _on_screen_tapped(screen_pos: Vector2) -> void:
	if GameManager.current_state != GameManager.GameState.PLAYING or hud.is_inspect_open() or hud.is_puzzle_modal_open():
		return
	var hit_node: Node3D = object_selector.try_select_at(screen_pos)
	if player.is_grabbing() and hit_node == player.get_grab_target():
		player.clear_grab_target()
		AudioManager.play_ui_click()
		return
	if hit_node != null and _nearest_interactable != null and hit_node == _nearest_interactable.get_parent():
		_on_interact_pressed()


func _on_object_selected(_target: Node3D) -> void:
	pass
