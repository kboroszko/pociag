class_name PuzzleRules
extends RefCounted
## Pure validation and transition rules for applying PuzzleAction to PuzzleState.


static func can_apply(state: PuzzleState, action: PuzzleAction, definition: PuzzleDefinition) -> bool:
	if state == null or action == null or definition == null:
		return false
	if state.is_completed:
		return false

	match action.action_type:
		PuzzleAction.ActionType.MOVE_PLAYER:
			return action.target_pos.length() <= definition.boundary_radius + 0.5
		PuzzleAction.ActionType.MOVE_OBJECT:
			if not state.objects.has(action.target_id):
				return false
			var obj: Dictionary = state.objects[action.target_id]
			if not bool(obj.get("movable", false)):
				return false
			var current_pos: Vector2 = obj.get("pos", Vector2.ZERO)
			var next_pos: Vector2 = current_pos + action.delta_pos
			return next_pos.length() <= definition.boundary_radius
		PuzzleAction.ActionType.ROTATE_OBJECT:
			if not state.objects.has(action.target_id):
				return false
			var obj: Dictionary = state.objects[action.target_id]
			return bool(obj.get("rotatable", false))
		PuzzleAction.ActionType.INTERACT, PuzzleAction.ActionType.UNLOCK, PuzzleAction.ActionType.CONNECT_PATH:
			return state.objects.has(action.target_id)

	return false


static func apply(state: PuzzleState, action: PuzzleAction, definition: PuzzleDefinition) -> PuzzleState:
	var next_state: PuzzleState = state.clone()
	if not can_apply(next_state, action, definition):
		return next_state

	match action.action_type:
		PuzzleAction.ActionType.MOVE_PLAYER:
			next_state.player_logical_pos = action.target_pos
		PuzzleAction.ActionType.MOVE_OBJECT:
			var obj_m: Dictionary = next_state.objects[action.target_id]
			var pos: Vector2 = obj_m.get("pos", Vector2.ZERO)
			obj_m["pos"] = pos + action.delta_pos
		PuzzleAction.ActionType.ROTATE_OBJECT:
			var obj_r: Dictionary = next_state.objects[action.target_id]
			var rot: int = int(obj_r.get("rotation", 0))
			obj_r["rotation"] = posmod(rot + action.delta_rotation, 4)
		PuzzleAction.ActionType.INTERACT:
			var obj_i: Dictionary = next_state.objects[action.target_id]
			obj_i["interacted"] = true
		PuzzleAction.ActionType.UNLOCK:
			var obj_u: Dictionary = next_state.objects[action.target_id]
			obj_u["unlocked"] = true
		PuzzleAction.ActionType.CONNECT_PATH:
			var obj_c: Dictionary = next_state.objects[action.target_id]
			obj_c["connected"] = bool(action.metadata.get("connected", true))

	if action.count_as_move:
		next_state.move_count += 1

	return next_state
