class_name TestWorldGen
extends RefCounted
## Verifies deterministic world generation and spatial placement constraints.


static func run(t: TestAssert) -> void:
	var config: Dictionary = {
		"island_size": 10.0,
		"seed": 2026,
		"tree_count": 8,
		"rock_count": 5,
		"decoration_count": 16,
		"player_spawn": Vector2(-4.4, 3.8),
		"path_points": [Vector2(-4.2, 3.5), Vector2(-1.4, 2.2), Vector2(1.4, 0.6), Vector2(3.8, -0.9)],
		"placed_objects": [
			{"type": "house", "position": Vector3(3.2, 0.0, -2.8), "clearance": 3.1},
		],
	}

	var layout_a: Dictionary = WorldGenerator.generate_layout(config)
	var layout_b: Dictionary = WorldGenerator.generate_layout(config)

	t.eq(layout_a["trees"], layout_b["trees"], "Same seed produces identical trees")
	t.eq(layout_a["rocks"], layout_b["rocks"], "Same seed produces identical rocks")
	t.eq(layout_a["decorations"], layout_b["decorations"], "Same seed produces identical decorations")
	t.eq(layout_a["path_stones"], layout_b["path_stones"], "Same seed produces identical path stones")

	var diff_config: Dictionary = config.duplicate(true)
	diff_config["seed"] = 9999
	var layout_c: Dictionary = WorldGenerator.generate_layout(diff_config)
	t.check(layout_a["trees"] != layout_c["trees"], "Different seed changes tree placement")

	var house_xz: Vector2 = Vector2(3.2, -2.8)
	var spawn_xz: Vector2 = Vector2(-4.4, 3.8)
	for tree: Dictionary in layout_a["trees"]:
		var pos: Vector2 = tree["pos"]
		t.check(pos.length() < 9.5, "Tree stays inside island bounds")
		t.check(pos.distance_to(house_xz) >= 3.0, "Tree does not overlap house")
		t.check(pos.distance_to(spawn_xz) >= 2.0, "Tree does not block player spawn")

	for rock: Dictionary in layout_a["rocks"]:
		var pos: Vector2 = rock["pos"]
		t.check(pos.length() < 9.5, "Rock stays inside island bounds")
		t.check(pos.distance_to(house_xz) >= 2.8, "Rock does not overlap house")
		t.check(pos.distance_to(spawn_xz) >= 2.0, "Rock does not block player spawn")
