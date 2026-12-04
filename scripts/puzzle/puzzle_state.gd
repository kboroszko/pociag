class_name PuzzleState
extends RefCounted
## Pure logical state of an active puzzle, independent of 3D scene nodes.

var player_logical_pos: Vector2 = Vector2.ZERO
var objects: Dictionary = {}
var inventory: Array[String] = []
var selected_item: String = ""
var flags: Dictionary = {}
var move_count: int = 0
var is_completed: bool = false
var completed_objectives: Array[String] = []


func initialize_from_definition(definition: PuzzleDefinition, spawn_pos: Vector2) -> void:
	player_logical_pos = spawn_pos
	objects.clear()
	for obj_def: Dictionary in definition.initial_objects:
		var obj_id: String = str(obj_def.get("id", ""))
		if obj_id.is_empty():
			continue
		objects[obj_id] = obj_def.duplicate(true)
	inventory.clear()
	selected_item = ""
	flags.clear()
	move_count = 0
	is_completed = false
	completed_objectives.clear()


func clone() -> PuzzleState:
	var copy: PuzzleState = PuzzleState.new()
	copy.player_logical_pos = player_logical_pos
	copy.objects = objects.duplicate(true)
	copy.inventory = inventory.duplicate()
	copy.selected_item = selected_item
	copy.flags = flags.duplicate(true)
	copy.move_count = move_count
	copy.is_completed = is_completed
	copy.completed_objectives = completed_objectives.duplicate()
	return copy


func get_object(obj_id: String) -> Dictionary:
	if objects.has(obj_id):
		return objects[obj_id] as Dictionary
	return {}


func has_item(item_id: String) -> bool:
	return inventory.has(item_id)


func get_flag(key: String, default_val: Variant = false) -> Variant:
	return flags.get(key, default_val)
