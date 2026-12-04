class_name GameWorld
extends Node3D
## Coordinates level loading, player spawn, camera following, touch selection, and puzzle completion.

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
var _goal_ring: MeshInstance3D
var _pulse_time: float = 0.0


func _ready() -> void:
	_connect_signals()
	_load_active_level()


func _connect_signals() -> void:
	hud.virtual_move_changed.connect(func(dir: Vector2) -> void: player.set_virtual_input(dir))
	hud.pause_requested.connect(_on_pause_toggled)
	hud.resume_requested.connect(_on_pause_toggled)
	hud.restart_requested.connect(func() -> void: GameManager.restart_current_level())
	hud.main_menu_requested.connect(func() -> void: GameManager.go_to_main_menu())
	hud.zoom_in_requested.connect(func() -> void: camera_controller.adjust_zoom(-1.5))
	hud.zoom_out_requested.connect(func() -> void: camera_controller.adjust_zoom(1.5))
	hud.hint_requested.connect(_on_hint_requested)

	player.position_updated.connect(_on_player_moved)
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
	if _goal_node != null:
		_goal_ring = _goal_node.find_child("DoorGoalRing", true, false) as MeshInstance3D

	player.set_island_walk_radius(_level_def.island_radius - GameConstants.ISLAND_WALK_MARGIN)
	player.reset_for_spawn(_level_def.player_spawn)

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
		hud.set_level_info(_level_def.level_name, "Explore the island")


func _process(delta: float) -> void:
	if _goal_ring != null:
		_pulse_time += delta * 2.8
		var s: float = 1.0 + sin(_pulse_time) * 0.1
		_goal_ring.scale = Vector3(s, 0.3, s)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		_on_pause_toggled()


func _on_pause_toggled() -> void:
	if GameManager.current_state == GameManager.GameState.LEVEL_COMPLETE:
		return
	GameManager.toggle_pause()
	hud.set_paused_visible(GameManager.current_state == GameManager.GameState.PAUSED)


func _on_player_moved(world_xz: Vector2) -> void:
	puzzle_controller.update_player_position(world_xz)


func _on_puzzle_completed(_move_count: int) -> void:
	player.play_celebration()
	if _goal_ring != null:
		_goal_ring.visible = false
	GameManager.complete_current_level()
	var has_next: bool = GameManager.has_next_level(_level_def.level_id)
	hud.show_level_complete(_level_def.level_name, has_next)


func _on_hint_requested() -> void:
	var hint: String = puzzle_controller.get_next_hint()
	if not hint.is_empty():
		hud.show_toast(hint)


func _on_screen_tapped(screen_pos: Vector2) -> void:
	if GameManager.current_state != GameManager.GameState.PLAYING:
		return
	object_selector.try_select_at(screen_pos)


func _on_object_selected(target: Node3D) -> void:
	if target == _goal_node:
		hud.show_toast("Cozy Cottage — Walk to the glowing doorstep!", 2.5)
