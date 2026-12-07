class_name PuzzleController
extends Node
## Manages puzzle execution, undo/redo history, move counting, hints, and completion.

signal state_updated(state: PuzzleState)
signal puzzle_completed(move_count: int)
signal action_rejected(reason: String)

var definition: PuzzleDefinition
var state: PuzzleState

var _undo_stack: Array[PuzzleState] = []
var _redo_stack: Array[PuzzleState] = []
var _hint_index: int = 0


func setup(puzzle_def: PuzzleDefinition, spawn_pos: Vector2) -> void:
	definition = puzzle_def
	state = PuzzleState.new()
	state.initialize_from_definition(puzzle_def, spawn_pos)
	_undo_stack.clear()
	_redo_stack.clear()
	_hint_index = 0
	state_updated.emit(state)


func restore_state(puzzle_def: PuzzleDefinition, saved_state: PuzzleState) -> void:
	definition = puzzle_def
	state = saved_state.clone()
	_undo_stack.clear()
	_redo_stack.clear()
	_hint_index = 0
	state_updated.emit(state)


func apply_action(action: PuzzleAction, record_undo: bool = true) -> bool:
	if definition == null or state == null:
		action_rejected.emit("PuzzleController is not initialized.")
		return false

	if not PuzzleRules.can_apply(state, action, definition):
		action_rejected.emit("Invalid puzzle action.")
		return false

	if record_undo:
		_undo_stack.append(state.clone())
		_redo_stack.clear()

	state = PuzzleRules.apply(state, action, definition)
	if PuzzleValidator.is_goal_reached(state, definition):
		state.is_completed = true

	state_updated.emit(state)
	if state.is_completed:
		puzzle_completed.emit(state.move_count)
	return true


func update_player_position(world_xz: Vector2) -> void:
	if state == null or state.is_completed or definition == null:
		return
	if state.player_logical_pos.distance_squared_to(world_xz) < 0.0004:
		return
	state.player_logical_pos = world_xz
	if PuzzleValidator.is_goal_reached(state, definition):
		state.is_completed = true
		state_updated.emit(state)
		puzzle_completed.emit(state.move_count)


func undo() -> bool:
	if _undo_stack.is_empty():
		return false
	_redo_stack.append(state.clone())
	state = _undo_stack.pop_back()
	state_updated.emit(state)
	return true


func redo() -> bool:
	if _redo_stack.is_empty():
		return false
	_undo_stack.append(state.clone())
	state = _redo_stack.pop_back()
	state_updated.emit(state)
	return true


func can_undo() -> bool:
	return not _undo_stack.is_empty()


func can_redo() -> bool:
	return not _redo_stack.is_empty()


func get_next_hint() -> String:
	if definition == null or definition.hints.is_empty():
		return ""
	var hint: String = definition.hints[_hint_index % definition.hints.size()]
	_hint_index += 1
	return hint
