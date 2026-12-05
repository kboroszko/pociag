class_name CarriagePuzzleEvaluators
extends RefCounted
## Pure puzzle evaluation & simulation helpers (no Node3D dependencies)
## reused across all 30 carriages.

# Directions: 0 = North (-Y in 2D grid / -Z in 3D), 1 = East (+X), 2 = South (+Y), 3 = West (-X)
const DIR_OFFSETS: Array[Vector2i] = [
	Vector2i(0, -1),
	Vector2i(1, 0),
	Vector2i(0, 1),
	Vector2i(-1, 0),
]


## Evaluates whether a combination array (digits, symbols, letters, or note names) matches target.
static func matches_sequence(actual: Array, expected: Array) -> bool:
	if actual.size() != expected.size():
		return false
	for i: int in range(expected.size()):
		if str(actual[i]) != str(expected[i]):
			return false
	return true


## Evaluates wire/terminal connections: mapping {source_id: target_id} vs expected.
## Returns {"complete": bool, "valid_so_far": bool, "wrong_pair": String}.
static func evaluate_wiring(connections: Dictionary, expected: Dictionary) -> Dictionary:
	for src: Variant in connections.keys():
		var src_k: String = str(src)
		var dst_v: String = str(connections[src])
		if dst_v.is_empty():
			continue
		if not expected.has(src_k) or str(expected[src_k]) != dst_v:
			return {"complete": false, "valid_so_far": false, "wrong_pair": src_k}
	var all_done: bool = true
	for exp_src: Variant in expected.keys():
		if str(connections.get(str(exp_src), "")) != str(expected[exp_src]):
			all_done = false
			break
	return {"complete": all_done, "valid_so_far": true, "wrong_pair": ""}


## Computes port openings for a rotatable tile given base_type ("straight", "corner", "tee", "cross")
## and rotation steps (0..3 clockwise 90 deg).
static func get_tile_ports(base_type: String, rotation: int) -> Array[int]:
	var base: Array[int] = []
	match base_type:
		"straight":
			base = [1, 3] # East-West at rot=0; North-South at rot=1
		"corner":
			base = [0, 1] # North-East at rot=0
		"tee":
			base = [0, 1, 3] # North-East-West at rot=0
		"cross":
			base = [0, 1, 2, 3]
		"source":
			base = [1] # Flows East by default
		"sink":
			base = [3] # Accepts from West by default
		_:
			base = []
	var out: Array[int] = []
	var rot: int = posmod(rotation, 4)
	for d: int in base:
		out.append(posmod(d + rot, 4))
	return out


## Solves a 2D pipe/track grid routing puzzle via BFS from start_cell to goal_cell.
## grid: Array of rows, each cell Dictionary {"type": String, "rot": int, "present": bool (default true)}
## Returns {"connected": bool, "visited": Array[Vector2i]}.
static func trace_grid_route(grid: Array, cols: int, rows: int, start_cell: Vector2i, goal_cell: Vector2i) -> Dictionary:
	var visited: Array[Vector2i] = []
	if start_cell.x < 0 or start_cell.x >= cols or start_cell.y < 0 or start_cell.y >= rows:
		return {"connected": false, "visited": visited}

	var queue: Array[Vector2i] = [start_cell]
	var seen: Dictionary = {start_cell: true}

	while not queue.is_empty():
		var cur: Vector2i = queue.pop_front()
		visited.append(cur)
		var cell: Dictionary = grid[cur.y][cur.x] as Dictionary
		if not bool(cell.get("present", true)):
			continue
		var ports: Array[int] = get_tile_ports(str(cell.get("type", "")), int(cell.get("rot", 0)))
		for dir_idx: int in ports:
			var nxt: Vector2i = cur + DIR_OFFSETS[dir_idx]
			if nxt.x < 0 or nxt.x >= cols or nxt.y < 0 or nxt.y >= rows:
				continue
			if seen.has(nxt):
				continue
			var nxt_cell: Dictionary = grid[nxt.y][nxt.x] as Dictionary
			if not bool(nxt_cell.get("present", true)):
				continue
			var opp_dir: int = posmod(dir_idx + 2, 4)
			var nxt_ports: Array[int] = get_tile_ports(str(nxt_cell.get("type", "")), int(nxt_cell.get("rot", 0)))
			if nxt_ports.has(opp_dir):
				seen[nxt] = true
				queue.append(nxt)

	return {"connected": seen.has(goal_cell), "visited": visited}


## Raytraces a 2D light/mirror/splitter grid (Carriage 28).
## Cells: {"kind": "empty"|"wall"|"emitter"|"mirror"|"splitter"|"sensor", "dir": int (0..3), "rot": int}
## Mirror reflection:
##   rot % 2 == 0 ("/" diagonal): N(0)<->E(1), S(2)<->W(3)
##   rot % 2 == 1 ("\\" diagonal): N(0)<->W(3), S(2)<->E(1)
## Splitter: passes beam straight AND splits 90 deg clockwise (or perpendicular).
## Returns {"segments": Array[Dictionary], "lit_sensors": Array[Vector2i], "all_lit": bool}.
static func trace_light_beams(grid: Array, cols: int, rows: int, required_sensors: Array[Vector2i]) -> Dictionary:
	var segments: Array[Dictionary] = []
	var lit_sensors: Array[Vector2i] = []
	var queue: Array[Dictionary] = []
	var visited_rays: Dictionary = {}

	for y: int in range(rows):
		for x: int in range(cols):
			var c: Dictionary = grid[y][x] as Dictionary
			if str(c.get("kind", "")) == "emitter":
				queue.append({"cell": Vector2i(x, y), "dir": int(c.get("dir", 1))})

	while not queue.is_empty():
		var ray: Dictionary = queue.pop_front()
		var cur: Vector2i = ray["cell"]
		var d: int = int(ray["dir"])
		var ray_key: String = "%d,%d,%d" % [cur.x, cur.y, d]
		if visited_rays.has(ray_key):
			continue
		visited_rays[ray_key] = true

		var nxt: Vector2i = cur + DIR_OFFSETS[d]
		if nxt.x < 0 or nxt.x >= cols or nxt.y < 0 or nxt.y >= rows:
			continue
		var nxt_cell: Dictionary = grid[nxt.y][nxt.x] as Dictionary
		var kind: String = str(nxt_cell.get("kind", "empty"))
		if kind == "wall":
			segments.append({"from": cur, "to": nxt, "hit_wall": true})
			continue

		segments.append({"from": cur, "to": nxt, "hit_wall": false})

		match kind:
			"empty", "emitter":
				queue.append({"cell": nxt, "dir": d})
			"sensor":
				if not lit_sensors.has(nxt):
					lit_sensors.append(nxt)
				# Sensors absorb beam
			"mirror":
				var m_rot: int = int(nxt_cell.get("rot", 0)) % 2
				var out_d: int = d
				if m_rot == 0:
					# "/" mirror: 0<->1, 2<->3
					out_d = [1, 0, 3, 2][d]
				else:
					# "\\" mirror: 0<->3, 2<->1
					out_d = [3, 2, 1, 0][d]
				queue.append({"cell": nxt, "dir": out_d})
			"splitter":
				if bool(nxt_cell.get("present", true)):
					var s_rot: int = posmod(int(nxt_cell.get("rot", 0)), 2)
					queue.append({"cell": nxt, "dir": d})
					var split_d: int = [1, 0, 3, 2][d] if s_rot == 0 else [3, 2, 1, 0][d]
					queue.append({"cell": nxt, "dir": split_d})
				else:
					queue.append({"cell": nxt, "dir": d})

	var all_lit: bool = not required_sensors.is_empty()
	for req: Vector2i in required_sensors:
		if not lit_sensors.has(req):
			all_lit = false
			break

	return {"segments": segments, "lit_sensors": lit_sensors, "all_lit": all_lit}


## Evaluates XOR / coupled switch-to-lamp matrix (Carriage 22).
## switch_states: Array[bool], coupling_matrix: Array of Array[int] (each row = lamp indices toggled by switch i)
## base_lamps: Array[bool], target_lamps: Array[bool]
static func evaluate_coupled_lamps(
	switch_states: Array,
	coupling_matrix: Array,
	base_lamps: Array,
	target_lamps: Array
) -> Dictionary:
	var lamps: Array[bool] = []
	for b: Variant in base_lamps:
		lamps.append(bool(b))

	for sw_i: int in range(mini(switch_states.size(), coupling_matrix.size())):
		if bool(switch_states[sw_i]):
			var targets: Array = coupling_matrix[sw_i] as Array
			for lamp_idx_v: Variant in targets:
				var li: int = int(lamp_idx_v)
				if li >= 0 and li < lamps.size():
					lamps[li] = not lamps[li]

	var solved: bool = lamps.size() == target_lamps.size()
	if solved:
		for i: int in range(lamps.size()):
			if lamps[i] != bool(target_lamps[i]):
				solved = false
				break
	return {"lamps": lamps, "solved": solved}


## Computes coupled valve values for Aquarium / Boiler / Cold Storage.
## Each valve setting (0..max_step) adds weighted contributions to target gauges.
static func compute_weighted_gauges(valve_values: Array, weights_per_gauge: Array, base_values: Array) -> Array[float]:
	var result: Array[float] = []
	for g_i: int in range(base_values.size()):
		var total: float = float(base_values[g_i])
		if g_i < weights_per_gauge.size():
			var row: Array = weights_per_gauge[g_i] as Array
			for v_i: int in range(mini(valve_values.size(), row.size())):
				total += float(valve_values[v_i]) * float(row[v_i])
		result.append(total)
	return result


static func all_gauges_in_range(gauges: Array[float], targets: Array, tolerance: float = 0.5) -> bool:
	if gauges.size() != targets.size():
		return false
	for i: int in range(gauges.size()):
		if absf(gauges[i] - float(targets[i])) > tolerance:
			return false
	return true
