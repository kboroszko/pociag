class_name TestLevelLoading
extends RefCounted
## Verifies level resource loading and instantiating into a Node3D container.


static func run(t: TestAssert) -> void:
	var level_def: LevelDefinition = LevelLoader.load_level_resource(GameConstants.INITIAL_LEVEL_ID)
	t.check(level_def != null, "level_001.tres loads as LevelDefinition")
	if level_def == null:
		return

	t.eq(level_def.level_id, "level_001", "Level ID matches level_001")
	t.check(not level_def.level_name.is_empty(), "Level name is non-empty")
	t.check(level_def.puzzle_definition != null, "Level contains PuzzleDefinition")
	t.check(level_def.placed_objects.size() >= 1, "Level contains placed objects (house)")

	var container: Node3D = Node3D.new()
	var built: Dictionary = LevelLoader.build_level_into(level_def, container)
	t.check(built.get("island") != null, "LevelLoader creates floating island")
	t.check(built.get("goal_node") != null, "LevelLoader creates goal house node")
	t.check(container.get_child_count() > 5, "LevelLoader populates environment nodes")
	container.free()
