class_name TestPuzzleSystem
extends RefCounted
## Verifies PuzzleState, PuzzleRules, PuzzleValidator, and PuzzleController undo/redo & win logic.


static func run(t: TestAssert) -> void:
	var pdef: PuzzleDefinition = PuzzleDefinition.new()
	pdef.puzzle_id = "test_puzzle"
	pdef.goal_type = "reach_building"
	pdef.goal_position = Vector2(4.0, 0.0)
	pdef.goal_radius = 1.5
	pdef.boundary_radius = 9.0
	pdef.initial_objects = [
		{
			"id": "crate_1",
			"kind": "crate",
			"pos": Vector2(1.0, 1.0),
			"movable": true,
			"rotatable": true,
			"rotation": 0,
		},
		{
			"id": "cottage",
			"kind": "goal_building",
			"pos": Vector2(4.0, 0.0),
			"unlocked": true,
		},
	]

	var ctrl: PuzzleController = PuzzleController.new()
	ctrl.setup(pdef, Vector2(-4.0, 0.0))

	t.eq(ctrl.state.is_completed, false, "Puzzle starts incomplete")
	t.eq(ctrl.state.move_count, 0, "Initial move count is 0")
	t.eq(PuzzleValidator.is_goal_reached(ctrl.state, pdef), false, "Goal not reached at spawn")

	# Move movable object + test undo/redo
	var moved: bool = ctrl.apply_action(PuzzleAction.move_object("crate_1", Vector2(1.0, 0.0)))
	t.check(moved, "Movable object action succeeds")
	t.eq(ctrl.state.move_count, 1, "Move count increments to 1")
	t.eq(ctrl.state.get_object("crate_1")["pos"], Vector2(2.0, 1.0), "Crate moved logically")

	var rotated: bool = ctrl.apply_action(PuzzleAction.rotate_object("crate_1", 1))
	t.check(rotated, "Rotatable object action succeeds")
	t.eq(ctrl.state.get_object("crate_1")["rotation"], 1, "Crate rotated 90 degrees")

	t.check(ctrl.undo(), "Undo succeeds")
	t.eq(ctrl.state.get_object("crate_1")["rotation"], 0, "Undo restores rotation")
	t.check(ctrl.redo(), "Redo succeeds")
	t.eq(ctrl.state.get_object("crate_1")["rotation"], 1, "Redo reapplies rotation")

	# Out-of-bounds move rejected
	var bad_move: bool = ctrl.apply_action(PuzzleAction.move_player(Vector2(25.0, 0.0)))
	t.eq(bad_move, false, "Out-of-bounds player position rejected")

	# Reaching goal completes puzzle
	ctrl.update_player_position(Vector2(3.5, 0.0))
	t.eq(ctrl.state.is_completed, true, "Reaching goal radius completes puzzle")
	t.eq(PuzzleValidator.is_goal_reached(ctrl.state, pdef), true, "Validator confirms goal reached")

	# Hint cycling
	t.check(not ctrl.get_next_hint().is_empty(), "Hint returns non-empty string")
	ctrl.free()
