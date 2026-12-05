class_name PuzzleAction
extends RefCounted
## Represents a discrete or logical player/puzzle action for rules and undo/redo.

enum ActionType {
	MOVE_PLAYER,
	MOVE_OBJECT,
	ROTATE_OBJECT,
	INTERACT,
	UNLOCK,
	CONNECT_PATH,
	PICKUP_ITEM,
	SELECT_ITEM,
	USE_ITEM,
	SET_FLAG,
	SET_OBJECT_PROP,
}

var action_type: ActionType = ActionType.MOVE_PLAYER
var target_id: String = ""
var target_pos: Vector2 = Vector2.ZERO
var delta_pos: Vector2 = Vector2.ZERO
var delta_rotation: int = 0
var count_as_move: bool = true
var metadata: Dictionary = {}


static func move_player(to_pos: Vector2, increment_move: bool = false) -> PuzzleAction:
	var act: PuzzleAction = PuzzleAction.new()
	act.action_type = ActionType.MOVE_PLAYER
	act.target_pos = to_pos
	act.count_as_move = increment_move
	return act


static func move_object(obj_id: String, delta: Vector2) -> PuzzleAction:
	var act: PuzzleAction = PuzzleAction.new()
	act.action_type = ActionType.MOVE_OBJECT
	act.target_id = obj_id
	act.delta_pos = delta
	return act


static func rotate_object(obj_id: String, steps: int = 1) -> PuzzleAction:
	var act: PuzzleAction = PuzzleAction.new()
	act.action_type = ActionType.ROTATE_OBJECT
	act.target_id = obj_id
	act.delta_rotation = steps
	return act


static func interact(obj_id: String) -> PuzzleAction:
	var act: PuzzleAction = PuzzleAction.new()
	act.action_type = ActionType.INTERACT
	act.target_id = obj_id
	return act


static func unlock(obj_id: String) -> PuzzleAction:
	var act: PuzzleAction = PuzzleAction.new()
	act.action_type = ActionType.UNLOCK
	act.target_id = obj_id
	return act


static func connect_path(obj_id: String, connected: bool = true) -> PuzzleAction:
	var act: PuzzleAction = PuzzleAction.new()
	act.action_type = ActionType.CONNECT_PATH
	act.target_id = obj_id
	act.metadata = {"connected": connected}
	return act


static func pickup_item(item_id: String, source_id: String = "") -> PuzzleAction:
	var act: PuzzleAction = PuzzleAction.new()
	act.action_type = ActionType.PICKUP_ITEM
	act.target_id = source_id
	act.metadata = {"item_id": item_id}
	return act


static func select_item(item_id: String) -> PuzzleAction:
	var act: PuzzleAction = PuzzleAction.new()
	act.action_type = ActionType.SELECT_ITEM
	act.metadata = {"item_id": item_id}
	act.count_as_move = false
	return act


static func use_item(item_id: String, target_obj_id: String, consume: bool = true) -> PuzzleAction:
	var act: PuzzleAction = PuzzleAction.new()
	act.action_type = ActionType.USE_ITEM
	act.target_id = target_obj_id
	act.metadata = {"item_id": item_id, "consume": consume}
	return act


static func set_flag(flag_key: String, value: Variant) -> PuzzleAction:
	var act: PuzzleAction = PuzzleAction.new()
	act.action_type = ActionType.SET_FLAG
	act.target_id = flag_key
	act.metadata = {"value": value}
	act.count_as_move = false
	return act


static func set_object_prop(obj_id: String, prop_key: String, value: Variant, increment_move: bool = false) -> PuzzleAction:
	var act: PuzzleAction = PuzzleAction.new()
	act.action_type = ActionType.SET_OBJECT_PROP
	act.target_id = obj_id
	act.metadata = {"key": prop_key, "value": value}
	act.count_as_move = increment_move
	return act
