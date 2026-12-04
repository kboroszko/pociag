class_name PuzzleValidator
extends RefCounted
## Evaluates win conditions and progress on a PuzzleState against a PuzzleDefinition.


static func is_goal_reached(state: PuzzleState, definition: PuzzleDefinition) -> bool:
	if state == null or definition == null:
		return false

	match definition.goal_type:
		"reach_building":
			var dist: float = state.player_logical_pos.distance_to(definition.goal_position)
			if dist > definition.goal_radius:
				return false
			# If a target building entry exists, respect its unlocked state
			for obj_id: String in state.objects.keys():
				var obj: Dictionary = state.objects[obj_id]
				if str(obj.get("kind", "")) == "goal_building":
					return bool(obj.get("unlocked", true))
			return true

		"unlock_mechanism":
			if state.objects.is_empty():
				return false
			for obj_id: String in state.objects.keys():
				var obj: Dictionary = state.objects[obj_id]
				if bool(obj.get("requires_unlock", false)) and not bool(obj.get("unlocked", false)):
					return false
			return true

		"connect_paths":
			if state.objects.is_empty():
				return false
			for obj_id: String in state.objects.keys():
				var obj: Dictionary = state.objects[obj_id]
				if bool(obj.get("requires_connection", false)) and not bool(obj.get("connected", false)):
					return false
			return true

	return false


static func get_distance_to_goal(state: PuzzleState, definition: PuzzleDefinition) -> float:
	if state == null or definition == null:
		return 0.0
	return maxf(0.0, state.player_logical_pos.distance_to(definition.goal_position) - definition.goal_radius)
