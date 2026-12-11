class_name CarriageResolver
extends RefCounted
## Dynamically resolves the next carriage ID from the current carriage, puzzle state,
## and registered branching rules, with linear CARRIAGE_ORDER fallback.

static var _branch_overrides: Dictionary = {}
static var _branch_rules: Dictionary = {}


static func set_branch_override(from_id: String, to_id: String) -> void:
	if from_id.is_empty():
		return
	if to_id.is_empty():
		_branch_overrides.erase(from_id)
	else:
		_branch_overrides[from_id] = to_id


static func clear_branch_overrides() -> void:
	_branch_overrides.clear()


static func register_branch_rule(from_id: String, rule: Callable) -> void:
	if from_id.is_empty() or not rule.is_valid():
		return
	_branch_rules[from_id] = rule


static func clear_branch_rules() -> void:
	_branch_rules.clear()


static func resolve_next_carriage(
	current_id: String,
	puzzle_state: PuzzleState = null,
	context: Dictionary = {}
) -> String:
	if current_id.is_empty():
		return ""

	# 1. Explicit context override (e.g., player chose a specific door/branch)
	var ctx_target: String = str(context.get("branch_target", ""))
	if _is_valid_carriage(ctx_target):
		return ctx_target

	# 2. PuzzleState flag override (e.g., puzzle outcome sets "branch_target" or "next_carriage_override")
	if puzzle_state != null:
		var flag_target: String = str(puzzle_state.get_flag("branch_target", ""))
		if flag_target.is_empty():
			flag_target = str(puzzle_state.get_flag("next_carriage_override", ""))
		if _is_valid_carriage(flag_target):
			return flag_target

	# 3. Registered callable rule for this carriage
	if _branch_rules.has(current_id):
		var rule: Callable = _branch_rules[current_id] as Callable
		if rule.is_valid():
			var rule_target: String = str(rule.call(current_id, puzzle_state, context))
			if _is_valid_carriage(rule_target):
				return rule_target

	# 4. Explicit static branch override
	if _branch_overrides.has(current_id):
		var ov_target: String = str(_branch_overrides[current_id])
		if _is_valid_carriage(ov_target):
			return ov_target

	# 5. Default linear progression via CARRIAGE_ORDER
	var idx: int = GameConstants.CARRIAGE_ORDER.find(current_id)
	if idx >= 0 and idx + 1 < GameConstants.CARRIAGE_ORDER.size():
		return GameConstants.CARRIAGE_ORDER[idx + 1]
	return ""


static func _is_valid_carriage(level_id: String) -> bool:
	return not level_id.is_empty() and GameConstants.LEVEL_CATALOG.has(level_id)
