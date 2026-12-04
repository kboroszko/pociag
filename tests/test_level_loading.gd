class_name TestLevelLoading
extends RefCounted
## Verifies all three carriage LevelDefinition resources load and build cleanly.


static func run(t: TestAssert) -> void:
	for cid: String in GameConstants.CARRIAGE_ORDER:
		var level_def: LevelDefinition = LevelLoader.load_level_resource(cid)
		t.check(level_def != null, "%s.tres loads as LevelDefinition" % cid)
		if level_def == null:
			continue

		t.eq(level_def.level_id, cid, "Level ID matches %s" % cid)
		t.check(not level_def.level_name.is_empty(), "%s name is non-empty" % cid)
		t.check(level_def.puzzle_definition != null, "%s contains PuzzleDefinition" % cid)
		t.check(level_def.placed_objects.size() >= 8, "%s contains furniture and props" % cid)

		var container: Node3D = Node3D.new()
		var built: Dictionary = LevelLoader.build_level_into(level_def, container)
		t.check(built.get("shell") != null, "%s creates carriage shell" % cid)
		t.check(built.get("goal_node") != null, "%s creates exit door node" % cid)
		var interactables: Array = built.get("interactables", [])
		t.check(interactables.size() >= 6, "%s populates interactables" % cid)
		container.free()
