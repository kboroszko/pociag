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
var _carriage_history: Array[String] = []
var _last_forward_from: Dictionary = {}
var _spawn_from_exit: bool = false
var _entered_via_traversal: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func start_level(level_id: String = GameConstants.INITIAL_LEVEL_ID, from_exit: bool = false, via_traversal: bool = false) -> void:
	if not via_traversal:
		_carriage_history.clear()
		_last_forward_from.clear()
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


func complete_current_level(puzzle_state: PuzzleState = null, context: Dictionary = {}) -> void:
	if current_state == GameState.LEVEL_COMPLETE:
		return
	set_game_state(GameState.LEVEL_COMPLETE)
	SaveManager.mark_level_completed(current_level_id)
	SaveManager.mark_level_visited(current_level_id)
	var next_id: String = get_next_level_id(current_level_id, puzzle_state, context)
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


func has_next_level(level_id: String, puzzle_state: PuzzleState = null, context: Dictionary = {}) -> bool:
	return not get_next_level_id(level_id, puzzle_state, context).is_empty()


func get_next_level_id(level_id: String, puzzle_state: PuzzleState = null, context: Dictionary = {}) -> String:
	var st: PuzzleState = puzzle_state
	if st == null and _carriage_snapshots.has(level_id):
		var snap: Dictionary = _carriage_snapshots[level_id] as Dictionary
		if snap.get("state") is PuzzleState:
			st = snap["state"] as PuzzleState
	return CarriageResolver.resolve_next_carriage(level_id, st, context)


func get_visited_next_level_id(level_id: String, puzzle_state: PuzzleState = null) -> String:
	if _last_forward_from.has(level_id):
		var remembered: String = str(_last_forward_from[level_id])
		if not remembered.is_empty() and SaveManager.is_level_visited(remembered) and SaveManager.is_level_unlocked(remembered):
			return remembered
	return get_next_level_id(level_id, puzzle_state)


func get_previous_level_id(level_id: String) -> String:
	if not _carriage_history.is_empty() and level_id == current_level_id:
		return _carriage_history[_carriage_history.size() - 1]
	var idx: int = GameConstants.CARRIAGE_ORDER.find(level_id)
	if idx > 0:
		return GameConstants.CARRIAGE_ORDER[idx - 1]
	return ""


func has_previous_level(level_id: String) -> bool:
	return not get_previous_level_id(level_id).is_empty()


func can_enter_previous_level(level_id: String) -> bool:
	if not _carriage_history.is_empty() and level_id == current_level_id:
		return true
	var prev_id: String = get_previous_level_id(level_id)
	if prev_id.is_empty():
		return false
	return SaveManager.is_level_visited(prev_id)


func can_enter_visited_next_level(level_id: String, puzzle_state: PuzzleState = null) -> bool:
	var next_id: String = get_visited_next_level_id(level_id, puzzle_state)
	if next_id.is_empty():
		return false
	return SaveManager.is_level_visited(next_id) and SaveManager.is_level_unlocked(next_id)


func push_carriage_history(from_id: String, to_id: String) -> void:
	if not from_id.is_empty():
		_carriage_history.append(from_id)
	if not from_id.is_empty() and not to_id.is_empty():
		_last_forward_from[from_id] = to_id


func pop_carriage_history() -> String:
	if _carriage_history.is_empty():
		return ""
	return _carriage_history.pop_back()


func get_carriage_history() -> Array[String]:
	return _carriage_history.duplicate()


func clear_carriage_history() -> void:
	_carriage_history.clear()
	_last_forward_from.clear()


func commit_seamless_transition(target_id: String, is_backward: bool) -> void:
	if target_id.is_empty():
		return
	if is_backward:
		if not _carriage_history.is_empty():
			_carriage_history.pop_back()
	else:
		push_carriage_history(current_level_id, target_id)
	current_level_id = target_id
	SaveManager.mark_level_visited(target_id)
	SaveManager.unlock_level(target_id)
	set_game_state(GameState.PLAYING)
	level_started.emit(target_id)


func start_next_level() -> void:
	var next_id: String = get_next_level_id(current_level_id)
	if not next_id.is_empty():
		push_carriage_history(current_level_id, next_id)
		start_level(next_id, false, true)


func enter_next_level() -> void:
	start_next_level()


func enter_previous_level() -> void:
	var prev_id: String = get_previous_level_id(current_level_id)
	if not prev_id.is_empty() and can_enter_previous_level(current_level_id):
		if not _carriage_history.is_empty():
			_carriage_history.pop_back()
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
