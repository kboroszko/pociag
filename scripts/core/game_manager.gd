extends Node
## Coordinates overall game flow, current level selection, and pause/completion state.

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


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func start_level(level_id: String = GameConstants.INITIAL_LEVEL_ID) -> void:
	current_level_id = level_id
	set_game_state(GameState.PLAYING)
	get_tree().paused = false
	AudioManager.start_music()
	SceneManager.change_scene(GameConstants.GAME_WORLD_SCENE)
	level_started.emit(level_id)


func restart_current_level() -> void:
	start_level(current_level_id)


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


func start_next_level() -> void:
	var next_id: String = get_next_level_id(current_level_id)
	if not next_id.is_empty():
		start_level(next_id)
