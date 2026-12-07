extends Node
## Coordinates overall game flow, current level selection, carriage traversal,
## per-carriage state persistence, and pause/completion state.

enum GameState {
	MENU,
	PLAYING,
	PAUSED,
	LEVEL_COMPLETE,
}

signal game_state_changed(new_state: GameState)
signal level_started(level_id: String)
signal level_completed(level_id: String)

var current_state: GameState = GameState.MENU
var current_level_id: String = GameConstants.INITIAL_LEVEL_ID

var _carriage_snapshots: Dictionary = {}
var _spawn_from_exit: bool = false
var _entered_via_traversal: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func start_level(level_id: String = GameConstants.INITIAL_LEVEL_ID, from_exit: bool = false, via_traversal: bool = false) -> void:
	current_level_id = level_id
	_spawn_from_exit = from_exit
	_entered_via_traversal = via_traversal
	SaveManager.mark_level_visited(level_id)
	set_game_state(GameState.PLAYING)
	get_tree().paused = false
	AudioManager.start_music()
	var title: String = str(GameConstants.CARRIAGE_TITLES.get(level_id, level_id))
	var res_path: String = get_level_path(level_id)
	SceneManager.change_scene_with_loading(GameConstants.GAME_WORLD_SCENE, "Entering %s" % title, res_path)
	level_started.emit(level_id)


func restart_current_level() -> void:
	clear_carriage_snapshot(current_level_id)
	start_level(current_level_id, false, false)


func go_to_main_menu(fade_duration: float = 0.22) -> void:
	get_tree().paused = false
	set_game_state(GameState.MENU)
	SceneManager.change_scene(GameConstants.MAIN_MENU_SCENE, fade_duration)


func toggle_pause() -> void:
	if current_state == GameState.PLAYING:
		set_game_state(GameState.PAUSED)
		get_tree().paused = true
	elif current_state == GameState.PAUSED:
		set_game_state(GameState.PLAYING)
		get_tree().paused = false


func set_paused(paused: bool) -> void:
	if current_state == GameState.LEVEL_COMPLETE or current_state == GameState.MENU:
		return
	get_tree().paused = paused
	set_game_state(GameState.PAUSED if paused else GameState.PLAYING)


func complete_current_level() -> void:
	if current_state == GameState.LEVEL_COMPLETE:
		return
	set_game_state(GameState.LEVEL_COMPLETE)
	SaveManager.mark_level_completed(current_level_id)
	SaveManager.mark_level_visited(current_level_id)
	var next_id: String = get_next_level_id(current_level_id)
	if not next_id.is_empty():
		SaveManager.unlock_level(next_id)
	AudioManager.play_level_complete()
	level_completed.emit(current_level_id)


func set_game_state(new_state: GameState) -> void:
	if current_state == new_state:
		return
	current_state = new_state
	game_state_changed.emit(new_state)


func get_level_path(level_id: String) -> String:
	return str(GameConstants.LEVEL_CATALOG.get(level_id, ""))


func has_next_level(level_id: String) -> bool:
	return not get_next_level_id(level_id).is_empty()


func get_next_level_id(level_id: String) -> String:
	var idx: int = GameConstants.CARRIAGE_ORDER.find(level_id)
	if idx >= 0 and idx + 1 < GameConstants.CARRIAGE_ORDER.size():
		return GameConstants.CARRIAGE_ORDER[idx + 1]
	return ""


func get_previous_level_id(level_id: String) -> String:
	var idx: int = GameConstants.CARRIAGE_ORDER.find(level_id)
	if idx > 0:
		return GameConstants.CARRIAGE_ORDER[idx - 1]
	return ""


func has_previous_level(level_id: String) -> bool:
	return not get_previous_level_id(level_id).is_empty()


func can_enter_previous_level(level_id: String) -> bool:
	var prev_id: String = get_previous_level_id(level_id)
	if prev_id.is_empty():
		return false
	return SaveManager.is_level_visited(prev_id)


func can_enter_visited_next_level(level_id: String) -> bool:
	var next_id: String = get_next_level_id(level_id)
	if next_id.is_empty():
		return false
	return SaveManager.is_level_visited(next_id) and SaveManager.is_level_unlocked(next_id)


func start_next_level() -> void:
	var next_id: String = get_next_level_id(current_level_id)
	if not next_id.is_empty():
		start_level(next_id, false, true)


func enter_next_level() -> void:
	start_next_level()


func enter_previous_level() -> void:
	var prev_id: String = get_previous_level_id(current_level_id)
	if not prev_id.is_empty() and can_enter_previous_level(current_level_id):
		start_level(prev_id, true, true)


func save_carriage_snapshot(level_id: String, state: PuzzleState, object_positions: Dictionary = {}, trunk_loaded_transform: bool = false) -> void:
	if level_id.is_empty() or state == null:
		return
	var copy: PuzzleState = state.clone()
	# Keep exit_door unlocked if solved, but clear exit_entered/is_completed so returning allows passing forward again
	copy.flags["exit_entered"] = false
	copy.is_completed = false
	_carriage_snapshots[level_id] = {
		"state": copy,
		"positions": object_positions.duplicate(true),
		"trunk_loaded": trunk_loaded_transform,
	}


func get_carriage_snapshot(level_id: String) -> Dictionary:
	if _carriage_snapshots.has(level_id):
		return _carriage_snapshots[level_id] as Dictionary
	return {}


func clear_carriage_snapshot(level_id: String) -> void:
	_carriage_snapshots.erase(level_id)


func clear_all_snapshots() -> void:
	_carriage_snapshots.clear()


func consume_spawn_from_exit() -> bool:
	var val: bool = _spawn_from_exit
	_spawn_from_exit = false
	return val


func consume_entered_via_traversal() -> bool:
	var val: bool = _entered_via_traversal
	_entered_via_traversal = false
	return val
