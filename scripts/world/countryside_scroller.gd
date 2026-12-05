class_name CountrysideScroller
extends Node3D
## Manages the 3-layer parallax moving countryside outside the train carriage.
## Uses pre-allocated ring buffers (object pooling) for seamless zero-allocation scrolling.

const SCENE_TRACK: PackedScene = preload("res://assets/models/rail_track_segment.glb")
const SCENE_FG_TERRAIN: PackedScene = preload("res://assets/models/terrain_fg_chunk.glb")
const SCENE_POLE: PackedScene = preload("res://assets/models/telegraph_pole.glb")
const SCENE_BUSH: PackedScene = preload("res://assets/models/bush_cluster.glb")
const SCENE_FENCE: PackedScene = preload("res://assets/models/fence_post.glb")
const SCENE_TREE_PINE: PackedScene = preload("res://assets/models/tree_pine.glb")
const SCENE_TREE_ROUND: PackedScene = preload("res://assets/models/tree_round.glb")
const SCENE_ROCK_SMALL: PackedScene = preload("res://assets/models/rock_small.glb")
const SCENE_ROCK_CLUSTER: PackedScene = preload("res://assets/models/rock_cluster.glb")
const SCENE_GRASS: PackedScene = preload("res://assets/models/grass_patch.glb")
const SCENE_FLOWER: PackedScene = preload("res://assets/models/flower_tuft.glb")

const SCENE_MG_HILLS: PackedScene = preload("res://assets/models/midground_hills.glb")
const SCENE_HOUSE: PackedScene = preload("res://assets/models/house.glb")
const SCENE_BARN: PackedScene = preload("res://assets/models/barn.glb")
const SCENE_FARM_FIELD: PackedScene = preload("res://assets/models/farm_field_patch.glb")

const SCENE_MOUNTAINS: PackedScene = preload("res://assets/models/mountain_range.glb")
const SCENE_CLOUD: PackedScene = preload("res://assets/models/cloud_cluster.glb")

const EXTERIOR_LAYER_MASK: int = 2

const TRACK_LENGTH: float = 6.0
const TRACK_COUNT: int = 9 # 54m span
const TRACK_MIN_X: float = -24.0

const FG_CHUNK_LENGTH: float = 10.0
const FG_CHUNK_COUNT: int = 6 # 60m span
const FG_MIN_X: float = -24.0

const MG_CHUNK_LENGTH: float = 14.0
const MG_CHUNK_COUNT: int = 6 # 84m span
const MG_MIN_X: float = -28.0

const BG_CHUNK_LENGTH: float = 22.0
const BG_CHUNK_COUNT: int = 4 # 88m span
const BG_MIN_X: float = -26.0

const CLOUD_COUNT: int = 8
const CLOUD_SPAN: float = 80.0
const CLOUD_MIN_X: float = -24.0

@export var train_speed: float = 13.5
@export var midground_speed_ratio: float = 0.42
@export var background_speed_ratio: float = 0.13
@export var cloud_speed: float = 1.05

var _track_pool: Array[Node3D] = []
var _fg_pool: Array[Node3D] = []
var _mg_pool: Array[Node3D] = []
var _bg_pool: Array[Node3D] = []
var _cloud_pool: Array[Dictionary] = []

var _sky_mesh: MeshInstance3D
var _sky_shader_mat: ShaderMaterial
var _is_built: bool = false
var _elapsed: float = 0.0
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _ready() -> void:
	_rng.seed = 202612
	if not _is_built:
		build_world()


func build_world() -> void:
	if _is_built:
		return
	_is_built = true

	_build_sky_backdrop()
	_build_track_pool()
	_build_foreground_pool()
	_build_midground_pool()
	_build_background_pool()
	_build_cloud_pool()


func set_sky_mood(mood: String) -> void:
	if _sky_shader_mat == null:
		return
	if mood == "dark_suspense":
		_sky_shader_mat.set_shader_parameter("top_color", Color(0.05, 0.09, 0.20))
		_sky_shader_mat.set_shader_parameter("horizon_color", Color(0.14, 0.21, 0.36))
	else:
		_sky_shader_mat.set_shader_parameter("top_color", Color(0.28, 0.60, 0.92))
		_sky_shader_mat.set_shader_parameter("horizon_color", Color(0.72, 0.88, 0.98))


func _process(delta: float) -> void:
	if not _is_built:
		return
	if GameManager.current_state == GameManager.GameState.PAUSED:
		return

	_elapsed += delta
	var dx_fg: float = train_speed * delta
	var dx_mg: float = train_speed * midground_speed_ratio * delta
	var dx_bg: float = train_speed * background_speed_ratio * delta
	var dx_cloud: float = cloud_speed * delta

	_scroll_ring(_track_pool, dx_fg, TRACK_MIN_X, TRACK_COUNT * TRACK_LENGTH)
	_scroll_ring(_fg_pool, dx_fg, FG_MIN_X, FG_CHUNK_COUNT * FG_CHUNK_LENGTH)
	_scroll_ring(_mg_pool, dx_mg, MG_MIN_X, MG_CHUNK_COUNT * MG_CHUNK_LENGTH)
	_scroll_ring(_bg_pool, dx_bg, BG_MIN_X, BG_CHUNK_COUNT * BG_CHUNK_LENGTH)

	for item: Dictionary in _cloud_pool:
		var node: Node3D = item["node"] as Node3D
		node.position.x -= dx_cloud
		if node.position.x < CLOUD_MIN_X:
			node.position.x += CLOUD_SPAN
		var base_y: float = float(item["base_y"])
		var phase: float = float(item["phase"])
		node.position.y = base_y + sin(_elapsed * 0.45 + phase) * 0.14


func _scroll_ring(pool: Array[Node3D], dx: float, min_x: float, total_span: float) -> void:
	for chunk: Node3D in pool:
		chunk.position.x -= dx
		if chunk.position.x < min_x:
			chunk.position.x += total_span


func _build_sky_backdrop() -> void:
	var shader := Shader.new()
	shader.code = """
shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;

uniform vec4 top_color : source_color = vec4(0.28, 0.60, 0.92, 1.0);
uniform vec4 horizon_color : source_color = vec4(0.72, 0.88, 0.98, 1.0);

void fragment() {
	float t = clamp(1.0 - UV.y, 0.0, 1.0);
	vec3 col = mix(horizon_color.rgb, top_color.rgb, pow(t, 0.78));
	ALBEDO = col;
}
"""
	_sky_shader_mat = ShaderMaterial.new()
	_sky_shader_mat.shader = shader

	var quad := QuadMesh.new()
	quad.size = Vector2(120.0, 44.0)
	_sky_mesh = MeshInstance3D.new()
	_sky_mesh.name = "SkyBackdrop"
	_sky_mesh.mesh = quad
	_sky_mesh.material_override = _sky_shader_mat
	_sky_mesh.position = Vector3(14.0, -14.0, -39.0)
	_sky_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_sky_mesh.layers = EXTERIOR_LAYER_MASK
	add_child(_sky_mesh)


func _build_track_pool() -> void:
	var track_root := Node3D.new()
	track_root.name = "TrackLayer"
	add_child(track_root)

	for i: int in range(TRACK_COUNT):
		var seg: Node3D = SCENE_TRACK.instantiate() as Node3D
		seg.name = "Track_%d" % i
		seg.position = Vector3(TRACK_MIN_X + float(i) * TRACK_LENGTH, -1.01, 0.0)
		_prepare_exterior_node(seg, false)
		track_root.add_child(seg)
		_track_pool.append(seg)


func _build_foreground_pool() -> void:
	var fg_root := Node3D.new()
	fg_root.name = "ForegroundLayer"
	add_child(fg_root)

	for i: int in range(FG_CHUNK_COUNT):
		var chunk := Node3D.new()
		chunk.name = "FGChunk_%d" % i
		chunk.position = Vector3(FG_MIN_X + float(i) * FG_CHUNK_LENGTH, 0.0, 0.0)
		fg_root.add_child(chunk)

		var terrain: Node3D = SCENE_FG_TERRAIN.instantiate() as Node3D
		terrain.position = Vector3(0.0, -0.80, 0.0)
		_prepare_exterior_node(terrain, false)
		chunk.add_child(terrain)

		# Continuous railway telegraph poles along the back embankment
		var pole: Node3D = SCENE_POLE.instantiate() as Node3D
		pole.position = Vector3(0.0, -0.92, -4.15)
		_prepare_exterior_node(pole, true)
		chunk.add_child(pole)

		# Wooden fences along segments
		if i % 2 == 0:
			for fx_off: float in [-3.6, -2.4, -1.2, 0.0, 1.2, 2.4, 3.6]:
				var fence: Node3D = SCENE_FENCE.instantiate() as Node3D
				fence.position = Vector3(fx_off, -0.82, -4.65)
				_prepare_exterior_node(fence, true)
				chunk.add_child(fence)
		else:
			# Front-side low wooden fence snippet in bottom corners
			for fx_off: float in [-1.8, -0.6, 0.6]:
				var f_front: Node3D = SCENE_FENCE.instantiate() as Node3D
				f_front.position = Vector3(fx_off, -1.16, 4.35)
				f_front.scale = Vector3(0.85, 0.85, 0.85)
				_prepare_exterior_node(f_front, false)
				chunk.add_child(f_front)

		# Foreground trees (close to railway, casting shadows across windows)
		var tree_spots: Array[Dictionary] = _get_fg_tree_spots(i)
		for spot: Dictionary in tree_spots:
			var is_pine: bool = bool(spot["pine"])
			var tree: Node3D = (SCENE_TREE_PINE if is_pine else SCENE_TREE_ROUND).instantiate() as Node3D
			tree.position = spot["pos"] as Vector3
			var sc: float = float(spot["scale"])
			tree.scale = Vector3(sc, sc, sc)
			tree.rotation.y = float(spot["rot"])
			_prepare_exterior_node(tree, true)
			chunk.add_child(tree)

		# Bushes, rocks, grass tufts & flowers
		for b_idx: int in range(3):
			var bush: Node3D = SCENE_BUSH.instantiate() as Node3D
			bush.position = Vector3(-3.5 + float(b_idx) * 3.4 + _rng.randf_range(-0.6, 0.6), -0.74, _rng.randf_range(-6.0, -4.6))
			var bsc: float = _rng.randf_range(0.75, 1.15)
			bush.scale = Vector3(bsc, bsc, bsc)
			bush.rotation.y = _rng.randf_range(0.0, TAU)
			_prepare_exterior_node(bush, true)
			chunk.add_child(bush)

		# Low front-side ground accents (never blocking carriage view)
		for d_idx: int in range(3):
			var deco: Node3D = (SCENE_FLOWER if (d_idx + i) % 2 == 0 else SCENE_GRASS).instantiate() as Node3D
			deco.position = Vector3(-3.2 + float(d_idx) * 3.1, -1.24, _rng.randf_range(4.4, 6.2))
			var dsc: float = _rng.randf_range(0.85, 1.2)
			deco.scale = Vector3(dsc, dsc, dsc)
			_prepare_exterior_node(deco, false)
			chunk.add_child(deco)

		if i % 2 == 1:
			var rock: Node3D = (SCENE_ROCK_CLUSTER if i % 3 == 0 else SCENE_ROCK_SMALL).instantiate() as Node3D
			rock.position = Vector3(_rng.randf_range(-2.5, 2.5), -1.16, 4.8)
			rock.scale = Vector3(0.75, 0.75, 0.75)
			_prepare_exterior_node(rock, false)
			chunk.add_child(rock)

		_fg_pool.append(chunk)


func _get_fg_tree_spots(chunk_idx: int) -> Array[Dictionary]:
	match chunk_idx % 3:
		0:
			return [
				{"pos": Vector3(-3.2, -0.72, -5.5), "pine": false, "scale": 1.02, "rot": 0.4},
				{"pos": Vector3(1.8, -0.70, -5.9), "pine": true, "scale": 1.12, "rot": 1.2},
				{"pos": Vector3(3.9, -0.74, -5.1), "pine": false, "scale": 0.86, "rot": 2.3},
			]
		1:
			return [
				{"pos": Vector3(-2.4, -0.70, -5.8), "pine": true, "scale": 1.15, "rot": 0.8},
				{"pos": Vector3(-0.3, -0.72, -5.2), "pine": true, "scale": 0.90, "rot": 2.1},
				{"pos": Vector3(3.1, -0.70, -5.6), "pine": false, "scale": 1.04, "rot": 0.2},
			]
		_:
			return [
				{"pos": Vector3(-3.8, -0.72, -5.2), "pine": false, "scale": 0.94, "rot": 1.7},
				{"pos": Vector3(0.9, -0.70, -5.9), "pine": true, "scale": 1.14, "rot": 0.5},
			]


func _build_midground_pool() -> void:
	var mg_root := Node3D.new()
	mg_root.name = "MidgroundLayer"
	add_child(mg_root)

	for i: int in range(MG_CHUNK_COUNT):
		var chunk := Node3D.new()
		chunk.name = "MGChunk_%d" % i
		chunk.position = Vector3(MG_MIN_X + float(i) * MG_CHUNK_LENGTH, -11.00, -14.5)
		mg_root.add_child(chunk)

		var hills: Node3D = SCENE_MG_HILLS.instantiate() as Node3D
		_prepare_exterior_node(hills, false)
		chunk.add_child(hills)

		# Populate midground hills with alternating pine forests, villages, and farms
		var pattern: int = i % 3
		if pattern == 0:
			# Pine forest hillside
			for t_idx: int in range(7):
				var tx: float = -5.4 + float(t_idx) * 1.85 + _rng.randf_range(-0.3, 0.3)
				var tz: float = _rng.randf_range(-2.6, 2.2)
				var tree: Node3D = (SCENE_TREE_PINE if t_idx % 4 != 0 else SCENE_TREE_ROUND).instantiate() as Node3D
				tree.position = Vector3(tx, 1.05, tz)
				var sc: float = _rng.randf_range(0.75, 1.05)
				tree.scale = Vector3(sc, sc, sc)
				tree.rotation.y = _rng.randf_range(0.0, TAU)
				_prepare_exterior_node(tree, false)
				chunk.add_child(tree)
		elif pattern == 1:
			# Small rural village with cozy cottages & trees
			for h_idx: int in range(2):
				var house: Node3D = SCENE_HOUSE.instantiate() as Node3D
				house.position = Vector3(-3.0 + float(h_idx) * 5.2, 1.15, -0.4 + float(h_idx) * 1.1)
				house.scale = Vector3(0.72, 0.72, 0.72)
				house.rotation.y = -0.25 if h_idx == 0 else 0.35
				_prepare_exterior_node(house, false)
				chunk.add_child(house)
			for t_idx: int in range(4):
				var tree2: Node3D = SCENE_TREE_ROUND.instantiate() as Node3D
				tree2.position = Vector3(-5.2 + float(t_idx) * 3.4, 1.05, _rng.randf_range(-2.2, 1.8))
				tree2.scale = Vector3(0.82, 0.82, 0.82)
				_prepare_exterior_node(tree2, false)
				chunk.add_child(tree2)
		else:
			# Farm with barn, golden field & trees
			var field: Node3D = SCENE_FARM_FIELD.instantiate() as Node3D
			field.position = Vector3(-2.6, 1.15, 0.3)
			field.scale = Vector3(0.78, 0.78, 0.78)
			_prepare_exterior_node(field, false)
			chunk.add_child(field)

			var barn: Node3D = SCENE_BARN.instantiate() as Node3D
			barn.position = Vector3(3.2, 1.15, -0.5)
			barn.scale = Vector3(0.74, 0.74, 0.74)
			barn.rotation.y = -0.2
			_prepare_exterior_node(barn, false)
			chunk.add_child(barn)

			for t_idx: int in range(3):
				var p_tree: Node3D = SCENE_TREE_PINE.instantiate() as Node3D
				p_tree.position = Vector3(-5.5 + float(t_idx) * 5.2, 1.05, -2.2)
				p_tree.scale = Vector3(0.85, 0.85, 0.85)
				_prepare_exterior_node(p_tree, false)
				chunk.add_child(p_tree)

		_mg_pool.append(chunk)


func _build_background_pool() -> void:
	var bg_root := Node3D.new()
	bg_root.name = "BackgroundLayer"
	add_child(bg_root)

	for i: int in range(BG_CHUNK_COUNT):
		var mtn: Node3D = SCENE_MOUNTAINS.instantiate() as Node3D
		mtn.name = "BGChunk_%d" % i
		mtn.position = Vector3(BG_MIN_X + float(i) * BG_CHUNK_LENGTH, -18.80, -25.5)
		mtn.scale = Vector3(1.0, 0.72, 0.82)
		_prepare_exterior_node(mtn, false)
		bg_root.add_child(mtn)
		_bg_pool.append(mtn)


func _build_cloud_pool() -> void:
	var cloud_root := Node3D.new()
	cloud_root.name = "CloudLayer"
	add_child(cloud_root)

	for i: int in range(CLOUD_COUNT):
		var cloud: Node3D = SCENE_CLOUD.instantiate() as Node3D
		cloud.name = "Cloud_%d" % i
		var base_y: float = _rng.randf_range(-19.2, -18.0)
		cloud.position = Vector3(
			CLOUD_MIN_X + float(i) * (CLOUD_SPAN / float(CLOUD_COUNT)) + _rng.randf_range(-1.5, 1.5),
			base_y,
			_rng.randf_range(-33.0, -30.0)
		)
		var sc: float = _rng.randf_range(0.95, 1.45)
		cloud.scale = Vector3(sc * 1.25, sc * 0.80, sc)
		_prepare_exterior_node(cloud, false)
		cloud_root.add_child(cloud)
		_cloud_pool.append({
			"node": cloud,
			"base_y": base_y,
			"phase": float(i) * 0.9,
		})


func _prepare_exterior_node(root: Node3D, cast_shadows: bool) -> void:
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		if cur is MeshInstance3D:
			var mi: MeshInstance3D = cur as MeshInstance3D
			mi.layers = EXTERIOR_LAYER_MASK
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if cast_shadows else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for ch: Node in cur.get_children():
			stack.append(ch)
