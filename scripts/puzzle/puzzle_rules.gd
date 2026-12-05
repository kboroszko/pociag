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
		PuzzleAction.ActionType.PICKUP_ITEM:
			var item_id: String = str(action.metadata.get("item_id", ""))
			if item_id.is_empty():
				return false
			if state.inventory.has(item_id):
				return false
			return state.inventory.size() < GameConstants.INVENTORY_SLOT_COUNT
		PuzzleAction.ActionType.SELECT_ITEM:
			var item_id: String = str(action.metadata.get("item_id", ""))
			return item_id.is_empty() or state.inventory.has(item_id)
		PuzzleAction.ActionType.USE_ITEM:
			var item_id: String = str(action.metadata.get("item_id", ""))
			if item_id.is_empty() or not state.inventory.has(item_id):
				return false
			return action.target_id.is_empty() or state.objects.has(action.target_id)
		PuzzleAction.ActionType.SET_FLAG:
			return not action.target_id.is_empty()
		PuzzleAction.ActionType.SET_OBJECT_PROP:
			return not action.target_id.is_empty() and state.objects.has(action.target_id) and not str(action.metadata.get("key", "")).is_empty()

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
		PuzzleAction.ActionType.PICKUP_ITEM:
			var item_id: String = str(action.metadata.get("item_id", ""))
			if not item_id.is_empty() and not next_state.inventory.has(item_id):
				next_state.inventory.append(item_id)
				if next_state.selected_item.is_empty():
					next_state.selected_item = item_id
			if not action.target_id.is_empty() and next_state.objects.has(action.target_id):
				var src: Dictionary = next_state.objects[action.target_id]
				src["collected"] = true
		PuzzleAction.ActionType.SELECT_ITEM:
			var item_id: String = str(action.metadata.get("item_id", ""))
			next_state.selected_item = item_id
		PuzzleAction.ActionType.USE_ITEM:
			var item_id: String = str(action.metadata.get("item_id", ""))
			var consume: bool = bool(action.metadata.get("consume", true))
			if consume:
				next_state.inventory.erase(item_id)
				if next_state.selected_item == item_id:
					next_state.selected_item = ""
			if not action.target_id.is_empty() and next_state.objects.has(action.target_id):
				var target_obj: Dictionary = next_state.objects[action.target_id]
				target_obj["used_item"] = item_id
				target_obj["unlocked"] = true
		PuzzleAction.ActionType.SET_FLAG:
			next_state.flags[action.target_id] = action.metadata.get("value", true)
		PuzzleAction.ActionType.SET_OBJECT_PROP:
			var obj_p: Dictionary = next_state.objects[action.target_id]
			var key: String = str(action.metadata.get("key", ""))
			obj_p[key] = action.metadata.get("value", null)

	if action.count_as_move:
		next_state.move_count += 1

	return next_state
