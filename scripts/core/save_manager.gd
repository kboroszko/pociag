extends Node
## Manages persistent player progress and user settings stored in user://.

signal settings_changed(key: String, value: Variant)
signal progress_updated

const DEFAULT_SAVE_PATH: String = "user://save_data.json"

var _save_path: String = DEFAULT_SAVE_PATH
var _data: Dictionary = {}


func _ready() -> void:
	load_save()


func set_save_path(path: String) -> void:
	_save_path = path


func _create_default_data() -> Dictionary:
	return {
		"version": 1,
		"unlocked_levels": [GameConstants.INITIAL_LEVEL_ID],
		"completed_levels": [],
		"visited_levels": [GameConstants.INITIAL_LEVEL_ID],
		"story_flags": {},
		"settings": {
			"master_volume": 0.85,
			"music_volume": 0.55,
			"sfx_volume": 0.85,
			"music_enabled": true,
			"sfx_enabled": true,
			"camera_zoom": GameConstants.DEFAULT_CAMERA_ZOOM,
			"virtual_joystick_enabled": true,
		},
	}


func load_save() -> void:
	var defaults: Dictionary = _create_default_data()
	if not FileAccess.file_exists(_save_path):
		_data = defaults
		return

	var file: FileAccess = FileAccess.open(_save_path, FileAccess.READ)
	if file == null:
		push_warning("SaveManager: Could not open %s, using defaults." % _save_path)
		_data = defaults
		return

	var text: String = file.get_as_text()
	file.close()
	var parsed: Variant = JSON.parse_string(text)
	if typeof(parsed) != TYPE_DICTIONARY:
		push_warning("SaveManager: Invalid JSON in %s, resetting to defaults." % _save_path)
		_data = defaults
		return

	_data = defaults
	var loaded: Dictionary = parsed
	if loaded.has("unlocked_levels") and loaded["unlocked_levels"] is Array:
		_data["unlocked_levels"] = loaded["unlocked_levels"].duplicate()
	if loaded.has("completed_levels") and loaded["completed_levels"] is Array:
		_data["completed_levels"] = loaded["completed_levels"].duplicate()
	if loaded.has("visited_levels") and loaded["visited_levels"] is Array:
		_data["visited_levels"] = loaded["visited_levels"].duplicate()
	else:
		# Backward compatibility: any already-completed or initial level was visited
		var vis: Array = [GameConstants.INITIAL_LEVEL_ID]
		for cid: Variant in _data["completed_levels"]:
			if not vis.has(cid):
				vis.append(cid)
		_data["visited_levels"] = vis
	if loaded.has("settings") and loaded["settings"] is Dictionary:
		for key: String in loaded["settings"].keys():
			_data["settings"][key] = loaded["settings"][key]
	if loaded.has("story_flags") and loaded["story_flags"] is Dictionary:
		_data["story_flags"] = (loaded["story_flags"] as Dictionary).duplicate()

	if not (_data["unlocked_levels"] as Array).has(GameConstants.INITIAL_LEVEL_ID):
		(_data["unlocked_levels"] as Array).append(GameConstants.INITIAL_LEVEL_ID)
	if not (_data["visited_levels"] as Array).has(GameConstants.INITIAL_LEVEL_ID):
		(_data["visited_levels"] as Array).append(GameConstants.INITIAL_LEVEL_ID)


func save_game() -> bool:
	var file: FileAccess = FileAccess.open(_save_path, FileAccess.WRITE)
	if file == null:
		push_error("SaveManager: Failed to write save file at %s." % _save_path)
		return false
	file.store_string(JSON.stringify(_data, "\t"))
	file.close()
	return true


func reset_save() -> void:
	_data = _create_default_data()
	save_game()
	progress_updated.emit()


func unlock_level(level_id: String) -> void:
	var unlocked: Array = _data["unlocked_levels"]
	if not unlocked.has(level_id):
		unlocked.append(level_id)
		save_game()
		progress_updated.emit()


func mark_level_completed(level_id: String) -> void:
	var completed: Array = _data["completed_levels"]
	if not completed.has(level_id):
		completed.append(level_id)
		save_game()
		progress_updated.emit()


func mark_level_visited(level_id: String) -> void:
	var visited: Array = _data["visited_levels"]
	if not visited.has(level_id):
		visited.append(level_id)
		save_game()
		progress_updated.emit()


func is_level_unlocked(level_id: String) -> bool:
	return (_data["unlocked_levels"] as Array).has(level_id)


func is_level_completed(level_id: String) -> bool:
	return (_data["completed_levels"] as Array).has(level_id)


func is_level_visited(level_id: String) -> bool:
	return (_data["visited_levels"] as Array).has(level_id)


func get_visited_levels() -> Array[String]:
	var result: Array[String] = []
	for item: Variant in _data["visited_levels"]:
		result.append(str(item))
	return result


func get_unlocked_levels() -> Array[String]:
	var result: Array[String] = []
	for item: Variant in _data["unlocked_levels"]:
		result.append(str(item))
	return result


func get_completed_levels() -> Array[String]:
	var result: Array[String] = []
	for item: Variant in _data["completed_levels"]:
		result.append(str(item))
	return result


func get_setting(key: String, default_value: Variant = null) -> Variant:
	var settings: Dictionary = _data["settings"]
	return settings.get(key, default_value)


func set_setting(key: String, value: Variant) -> void:
	var settings: Dictionary = _data["settings"]
	settings[key] = value
	save_game()
	settings_changed.emit(key, value)


func get_story_flag(flag_name: String, default_value: Variant = false) -> Variant:
	var flags: Dictionary = _data.get("story_flags", {})
	return flags.get(flag_name, default_value)


func set_story_flag(flag_name: String, value: Variant = true) -> void:
	if not _data.has("story_flags") or not (_data["story_flags"] is Dictionary):
		_data["story_flags"] = {}
	(_data["story_flags"] as Dictionary)[flag_name] = value
	save_game()
