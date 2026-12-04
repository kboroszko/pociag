class_name WorldGenerator
extends RefCounted
## Deterministic procedural placement generator for floating-island dioramas.
## Keeps layout generation purely mathematical and independent of scene nodes.


static func generate_layout(config: Dictionary) -> Dictionary:
	var island_radius: float = float(config.get("island_size", GameConstants.DEFAULT_ISLAND_RADIUS))
	var seed_value: int = int(config.get("seed", 1001))
	var tree_count: int = int(config.get("tree_count", 8))
	var rock_count: int = int(config.get("rock_count", 5))
	var decoration_count: int = int(config.get("decoration_count", 15))
	var spawn_xz: Vector2 = config.get("player_spawn", Vector2(-4.5, 3.8))
	var path_points: Array = config.get("path_points", [])
	var fixed_objects: Array = config.get("placed_objects", [])

	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = seed_value

	# Collect exclusion circles: { "pos": Vector2, "radius": float }
	var blocked_zones: Array[Dictionary] = []
	blocked_zones.append({"pos": spawn_xz, "radius": 2.0})

	for obj: Variant in fixed_objects:
		if obj is Dictionary:
			var d: Dictionary = obj
			var pos_v: Vector3 = d.get("position", Vector3.ZERO)
			var clearance: float = float(d.get("clearance", 2.8))
			blocked_zones.append({"pos": Vector2(pos_v.x, pos_v.z), "radius": clearance})

	# Generate stepping stones along path_points
	var path_stones: Array[Dictionary] = []
	if path_points.size() >= 2:
		for seg_idx: int in range(path_points.size() - 1):
			var a: Vector2 = path_points[seg_idx]
			var b: Vector2 = path_points[seg_idx + 1]
			var seg_len: float = a.distance_to(b)
			var steps: int = maxi(2, int(round(seg_len / 1.15)))
			for s: int in range(steps + (1 if seg_idx == path_points.size() - 2 else 0)):
				var t: float = float(s) / float(steps)
				var pt: Vector2 = a.lerp(b, t)
				# Slight natural wobble perpendicular to path
				var dir: Vector2 = (b - a).normalized()
				var perp: Vector2 = Vector2(-dir.y, dir.x)
				var wobble: float = rng.randf_range(-0.14, 0.14) if (s > 0 and s < steps) else 0.0
				var stone_pos: Vector2 = pt + perp * wobble
				if stone_pos.length() <= island_radius - 1.2:
					path_stones.append({
						"pos": stone_pos,
						"rot_y": atan2(dir.x, dir.y) + rng.randf_range(-0.25, 0.25),
						"scale": rng.randf_range(0.88, 1.08),
					})

	var safe_radius: float = maxf(2.5, island_radius - 1.55)
	var trees: Array[Dictionary] = []
	var rocks: Array[Dictionary] = []
	var decorations: Array[Dictionary] = []

	# 1. Place trees
	for i: int in range(tree_count):
		var pos: Vector2 = _find_valid_point(rng, safe_radius, 1.25, blocked_zones, path_points, 1.45, 50)
		if pos == Vector2.INF:
			continue
		var variant: String = "tree_pine" if (i % 2 == 0) else "tree_round"
		var scale_val: float = rng.randf_range(0.85, 1.22)
		trees.append({
			"variant": variant,
			"pos": pos,
			"rot_y": rng.randf_range(0.0, TAU),
			"scale": scale_val,
		})
		blocked_zones.append({"pos": pos, "radius": 1.35 * scale_val})

	# 2. Place rocks
	for i: int in range(rock_count):
		var pos: Vector2 = _find_valid_point(rng, safe_radius, 0.85, blocked_zones, path_points, 1.25, 45)
		if pos == Vector2.INF:
			continue
		var variant: String = "rock_cluster" if (i % 3 == 0) else "rock_small"
		var scale_val: float = rng.randf_range(0.82, 1.20)
		rocks.append({
			"variant": variant,
			"pos": pos,
			"rot_y": rng.randf_range(0.0, TAU),
			"scale": scale_val,
		})
		blocked_zones.append({"pos": pos, "radius": 0.95 * scale_val})

	# 3. Place non-blocking grass patches and flowers
	var deco_zones: Array[Dictionary] = blocked_zones.duplicate()
	for i: int in range(decoration_count):
		var pos: Vector2 = _find_valid_point(rng, island_radius - 1.15, 0.35, deco_zones, path_points, 0.95, 35)
		if pos == Vector2.INF:
			continue
		var variant: String = "flower_tuft" if (i % 3 == 0) else "grass_patch"
		decorations.append({
			"variant": variant,
			"pos": pos,
			"rot_y": rng.randf_range(0.0, TAU),
			"scale": rng.randf_range(0.85, 1.30),
		})
		deco_zones.append({"pos": pos, "radius": 0.55})

	return {
		"seed": seed_value,
		"island_radius": island_radius,
		"trees": trees,
		"rocks": rocks,
		"decorations": decorations,
		"path_stones": path_stones,
	}


static func _find_valid_point(
	rng: RandomNumberGenerator,
	max_radius: float,
	min_clearance: float,
	blocked_zones: Array[Dictionary],
	path_points: Array,
	path_clearance: float,
	attempts: int
) -> Vector2:
	for _attempt: int in range(attempts):
		var angle: float = rng.randf_range(0.0, TAU)
		# Bias slightly outward toward perimeter so central play space feels inviting
		var r: float = sqrt(rng.randf_range(0.08, 1.0)) * max_radius
		var candidate: Vector2 = Vector2(cos(angle) * r, sin(angle) * r)

		if _is_point_blocked(candidate, min_clearance, blocked_zones, path_points, path_clearance):
			continue
		return candidate
	return Vector2.INF


static func _is_point_blocked(
	pt: Vector2,
	clearance: float,
	blocked_zones: Array[Dictionary],
	path_points: Array,
	path_clearance: float
) -> bool:
	for zone: Dictionary in blocked_zones:
		var z_pos: Vector2 = zone["pos"]
		var z_rad: float = float(zone["radius"])
		if pt.distance_to(z_pos) < (z_rad + clearance):
			return true

	if path_points.size() >= 2:
		for i: int in range(path_points.size() - 1):
			var a: Vector2 = path_points[i]
			var b: Vector2 = path_points[i + 1]
			var closest: Vector2 = Geometry2D.get_closest_point_to_segment(pt, a, b)
			if pt.distance_to(closest) < path_clearance:
				return true

	return false
