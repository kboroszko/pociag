class_name CountrysideScroller
extends Node3D
## Nighttime railway scroller outside the train carriage.
## Combines scrolling tracks, sparse roadside details (bushes, rocks, fences,
## railway signals, crossings, lone pines), subtle moonlit distant hills, and a
## quiet night sky with a low-poly moon and stars.

const SCENE_TRACK: PackedScene = preload("res://assets/models/rail_track_segment.glb")
const SCENE_NIGHT_GROUND: PackedScene = preload("res://assets/models/terrain_fg_chunk.glb")
const SCENE_BUSH: PackedScene = preload("res://assets/models/bush_cluster.glb")
const SCENE_FENCE: PackedScene = preload("res://assets/models/fence_post.glb")
const SCENE_ROCK_SMALL: PackedScene = preload("res://assets/models/rock_small.glb")
const SCENE_ROCK_CLUSTER: PackedScene = preload("res://assets/models/rock_cluster.glb")
const SCENE_GRASS: PackedScene = preload("res://assets/models/grass_patch.glb")
const SCENE_TREE_PINE: PackedScene = preload("res://assets/models/tree_pine.glb")
const SCENE_CROSSING: PackedScene = preload("res://assets/models/railway_crossing.glb")
const SCENE_SIGNAL: PackedScene = preload("res://assets/models/railway_signal.glb")

const SCENE_NIGHT_HILLS: PackedScene = preload("res://assets/models/night_hills.glb")
const SCENE_HOUSE: PackedScene = preload("res://assets/models/house.glb")
const SCENE_NIGHT_RIDGE_FAR: PackedScene = preload("res://assets/models/night_ridge_far.glb")
const SCENE_NIGHT_MOON: PackedScene = preload("res://assets/models/night_moon.glb")
const SCENE_NEXT_CARRIAGE: PackedScene = preload("res://assets/models/next_carriage.glb")

const EXTERIOR_LAYER_MASK: int = 2

const TRACK_LENGTH: float = 6.0
const TRACK_COUNT: int = 9 # 54m span
const TRACK_MIN_X: float = -24.0

const CHUNK_LENGTH: float = 10.0
const CHUNK_COUNT: int = 6 # 60m span
const CHUNK_MIN_X: float = -24.0
const CROSSING_INTERVAL_CHUNKS: int = 8

const MG_LENGTH: float = 16.0
const MG_COUNT: int = 6 # 96m span
const MG_MIN_X: float = -30.0

const BG_LENGTH: float = 24.0
const BG_COUNT: int = 4 # 96m span
const BG_MIN_X: float = -26.0

@export var train_speed: float = 12.0
@export var midground_speed_ratio: float = 0.34
@export var background_speed_ratio: float = 0.12

var _track_pool: Array[Node3D] = []
var _chunk_pool: Array[Dictionary] = []
var _mg_pool: Array[Dictionary] = []
var _bg_pool: Array[Node3D] = []
var _prev_carriage: Node3D
var _next_carriage: Node3D
var _is_built: bool = false
var _chunks_spawned: int = 0
var _mg_spawned: int = 0
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _ready() -> void:
	_rng.seed = 202612
	if not _is_built:
		build_world()
	configure_for_level(GameManager.current_level_id)


func build_world() -> void:
	if _is_built:
		return
	_is_built = true

	_build_track_pool()
	_build_coupled_carriages()
	_build_chunk_pool()
	_build_midground_hills()
	_build_far_ridge_and_moon()


func configure_for_level(level_id: String) -> void:
	if not _is_built:
		build_world()
	reset_coupled_positions()
	# Carriage 1 is the rear-most carriage (only next carriage ahead);
	# Carriage 2+ have coupled carriages both behind and ahead.
	var has_prev: bool = (level_id != "carriage_01")
	var has_next: bool = true
	if _prev_carriage != null:
		_prev_carriage.visible = has_prev
	if _next_carriage != null:
		_next_carriage.visible = has_next


func set_coupled_transition_mode(direction: int, pitch: float, target_level_id: String) -> void:
	if not _is_built:
		build_world()
	if direction > 0:
		if _next_carriage != null:
			_next_carriage.position.x = pitch + 8.15
			_next_carriage.visible = true
	elif direction < 0:
		if _prev_carriage != null:
			_prev_carriage.position.x = -pitch - 8.15
			_prev_carriage.visible = (target_level_id != "carriage_01")
		if _next_carriage != null:
			_next_carriage.position.x = 8.15
			_next_carriage.visible = true


func reset_coupled_positions() -> void:
	if _prev_carriage != null:
		_prev_carriage.position.x = -8.15
	if _next_carriage != null:
		_next_carriage.position.x = 8.15


func _build_coupled_carriages() -> void:
	_prev_carriage = SCENE_NEXT_CARRIAGE.instantiate() as Node3D
	_prev_carriage.name = "CoupledPrevCarriage"
	_prev_carriage.position = Vector3(-8.15, 0.0, 0.0)
	_prev_carriage.rotation.y = PI
	_prepare_exterior_node(_prev_carriage)
	add_child(_prev_carriage)

	_next_carriage = SCENE_NEXT_CARRIAGE.instantiate() as Node3D
	_next_carriage.name = "CoupledNextCarriage"
	_next_carriage.position = Vector3(8.15, 0.0, 0.0)
	_prepare_exterior_node(_next_carriage)
	add_child(_next_carriage)


func _process(delta: float) -> void:
	if not _is_built:
		return
	if GameManager.current_state == GameManager.GameState.PAUSED:
		return

	var dx_fg: float = train_speed * delta
	var dx_mg: float = train_speed * midground_speed_ratio * delta
	var dx_bg: float = train_speed * background_speed_ratio * delta

	var track_span: float = float(TRACK_COUNT) * TRACK_LENGTH
	for seg: Node3D in _track_pool:
		seg.position.x -= dx_fg
		if seg.position.x < TRACK_MIN_X:
			seg.position.x += track_span

	var chunk_span: float = float(CHUNK_COUNT) * CHUNK_LENGTH
	for entry: Dictionary in _chunk_pool:
		var root: Node3D = entry["root"] as Node3D
		root.position.x -= dx_fg
		if root.position.x < CHUNK_MIN_X:
			root.position.x += chunk_span
			_configure_chunk(entry)

	var mg_span: float = float(MG_COUNT) * MG_LENGTH
	for mg_entry: Dictionary in _mg_pool:
		var mg_root: Node3D = mg_entry["root"] as Node3D
		mg_root.position.x -= dx_mg
		if mg_root.position.x < MG_MIN_X:
			mg_root.position.x += mg_span
			_configure_midground(mg_entry)

	var bg_span: float = float(BG_COUNT) * BG_LENGTH
	for ridge: Node3D in _bg_pool:
		ridge.position.x -= dx_bg
		if ridge.position.x < BG_MIN_X:
			ridge.position.x += bg_span


func _build_track_pool() -> void:
	var track_root := Node3D.new()
	track_root.name = "TrackLayer"
	add_child(track_root)

	for i: int in range(TRACK_COUNT):
		var seg: Node3D = SCENE_TRACK.instantiate() as Node3D
		seg.name = "Track_%d" % i
		seg.position = Vector3(TRACK_MIN_X + float(i) * TRACK_LENGTH, -1.01, 0.0)
		_prepare_exterior_node(seg)
		track_root.add_child(seg)
		_track_pool.append(seg)


func _build_chunk_pool() -> void:
	var ground_root := Node3D.new()
	ground_root.name = "NightGroundLayer"
	add_child(ground_root)

	for i: int in range(CHUNK_COUNT):
		var root := Node3D.new()
		root.name = "GroundChunk_%d" % i
		root.position = Vector3(CHUNK_MIN_X + float(i) * CHUNK_LENGTH, 0.0, 0.0)
		ground_root.add_child(root)

		var ground: Node3D = SCENE_NIGHT_GROUND.instantiate() as Node3D
		ground.position = Vector3(0.0, -0.80, 0.0)
		_prepare_exterior_node(ground)
		root.add_child(ground)

		# Variant 1: Bush & grass tuft
		var bush_group := Node3D.new()
		bush_group.name = "Variant_Bush"
		var bush: Node3D = SCENE_BUSH.instantiate() as Node3D
		bush.position = Vector3(-1.0, -0.90, -4.8)
		bush.scale = Vector3(1.0, 1.0, 1.0)
		_prepare_exterior_node(bush)
		bush_group.add_child(bush)
		var grass_b: Node3D = SCENE_GRASS.instantiate() as Node3D
		grass_b.position = Vector3(1.8, -1.04, 4.6)
		_prepare_exterior_node(grass_b)
		bush_group.add_child(grass_b)
		root.add_child(bush_group)

		# Variant 2: Rocks
		var rock_group := Node3D.new()
		rock_group.name = "Variant_Rock"
		var rock_c: Node3D = SCENE_ROCK_CLUSTER.instantiate() as Node3D
		rock_c.position = Vector3(0.6, -0.92, -5.0)
		rock_c.scale = Vector3(0.90, 0.90, 0.90)
		_prepare_exterior_node(rock_c)
		rock_group.add_child(rock_c)
		var rock_s: Node3D = SCENE_ROCK_SMALL.instantiate() as Node3D
		rock_s.position = Vector3(-2.1, -1.06, 4.7)
		rock_s.scale = Vector3(0.75, 0.75, 0.75)
		_prepare_exterior_node(rock_s)
		rock_group.add_child(rock_s)
		root.add_child(rock_group)

		# Variant 3: Short wooden fence + grass
		var fence_group := Node3D.new()
		fence_group.name = "Variant_Fence"
		for fx: float in [-1.2, 0.0, 1.2]:
			var fp: Node3D = SCENE_FENCE.instantiate() as Node3D
			fp.position = Vector3(fx, -0.90, -4.5)
			_prepare_exterior_node(fp)
			fence_group.add_child(fp)
		root.add_child(fence_group)

		# Variant 4: Vintage semaphore signal post
		var signal_node: Node3D = SCENE_SIGNAL.instantiate() as Node3D
		signal_node.name = "Variant_Signal"
		signal_node.position = Vector3(0.0, -0.94, -4.3)
		_prepare_exterior_node(signal_node)
		root.add_child(signal_node)

		# Variant 5: Lone pine silhouette & bush
		var pine_group := Node3D.new()
		pine_group.name = "Variant_LonePine"
		var pine: Node3D = SCENE_TREE_PINE.instantiate() as Node3D
		pine.position = Vector3(0.4, -0.84, -6.1)
		pine.scale = Vector3(0.95, 0.95, 0.95)
		_prepare_exterior_node(pine)
		pine_group.add_child(pine)
		var bush_p: Node3D = SCENE_BUSH.instantiate() as Node3D
		bush_p.position = Vector3(-1.3, -0.88, -5.4)
		bush_p.scale = Vector3(0.75, 0.75, 0.75)
		_prepare_exterior_node(bush_p)
		pine_group.add_child(bush_p)
		root.add_child(pine_group)

		# Variant 6: Railway crossing
		var crossing_node: Node3D = SCENE_CROSSING.instantiate() as Node3D
		crossing_node.name = "Variant_Crossing"
		crossing_node.position = Vector3(0.0, -0.99, 0.0)
		_prepare_exterior_node(crossing_node)
		root.add_child(crossing_node)

		var entry: Dictionary = {
			"root": root,
			"bush": bush_group,
			"rock": rock_group,
			"fence": fence_group,
			"signal": signal_node,
			"pine": pine_group,
			"crossing": crossing_node,
		}
		_chunk_pool.append(entry)
		_configure_chunk(entry, i)


func _configure_chunk(entry: Dictionary, initial_idx: int = -1) -> void:
	_chunks_spawned += 1
	var bush: Node3D = entry["bush"] as Node3D
	var rock: Node3D = entry["rock"] as Node3D
	var fence: Node3D = entry["fence"] as Node3D
	var sig: Node3D = entry["signal"] as Node3D
	var pine: Node3D = entry["pine"] as Node3D
	var crossing: Node3D = entry["crossing"] as Node3D

	bush.visible = false
	rock.visible = false
	fence.visible = false
	sig.visible = false
	pine.visible = false
	crossing.visible = false

	var is_crossing: bool = (initial_idx == 2) or (initial_idx < 0 and _chunks_spawned % CROSSING_INTERVAL_CHUNKS == 0)
	if is_crossing:
		crossing.visible = true
		return

	if initial_idx == 4:
		sig.visible = true
		return
	if initial_idx == 3:
		bush.visible = true
		return
	if initial_idx == 5:
		rock.visible = true
		return

	var roll: int = _rng.randi_range(0, 6)
	match roll:
		0, 1:
			bush.visible = true
			bush.position.x = _rng.randf_range(-1.8, 1.8)
		2:
			rock.visible = true
			rock.position.x = _rng.randf_range(-1.8, 1.8)
		3:
			fence.visible = true
		4:
			sig.visible = true
		5:
			pine.visible = true
			pine.position.x = _rng.randf_range(-1.5, 1.5)
		_:
			pass


func _build_midground_hills() -> void:
	var mg_layer := Node3D.new()
	mg_layer.name = "NightMidgroundLayer"
	add_child(mg_layer)

	for i: int in range(MG_COUNT):
		var root := Node3D.new()
		root.name = "NightHills_%d" % i
		root.position = Vector3(MG_MIN_X + float(i) * MG_LENGTH, -9.4, -14.5)
		mg_layer.add_child(root)

		var hills: Node3D = SCENE_NIGHT_HILLS.instantiate() as Node3D
		_prepare_exterior_node(hills)
		root.add_child(hills)

		# Occasional tiny warm-lit cottage nestled on the dark hills
		var cottage: Node3D = SCENE_HOUSE.instantiate() as Node3D
		cottage.name = "DistantCottage"
		cottage.position = Vector3(1.5, 0.95, 0.2)
		cottage.scale = Vector3(0.52, 0.52, 0.52)
		cottage.rotation.y = -0.25
		_prepare_exterior_node(cottage)
		root.add_child(cottage)

		# Sparse distant pine pair
		var pine_pair := Node3D.new()
		pine_pair.name = "DistantPines"
		for p_idx: int in range(2):
			var p: Node3D = SCENE_TREE_PINE.instantiate() as Node3D
			p.position = Vector3(-3.2 + float(p_idx) * 2.1, 0.90, -0.8 + float(p_idx) * 0.9)
			p.scale = Vector3(0.68, 0.68, 0.68)
			_prepare_exterior_node(p)
			pine_pair.add_child(p)
		root.add_child(pine_pair)

		var mg_entry: Dictionary = {
			"root": root,
			"cottage": cottage,
			"pines": pine_pair,
		}
		_mg_pool.append(mg_entry)
		_configure_midground(mg_entry, i)


func _configure_midground(entry: Dictionary, initial_idx: int = -1) -> void:
	_mg_spawned += 1
	var cottage: Node3D = entry["cottage"] as Node3D
	var pines: Node3D = entry["pines"] as Node3D
	cottage.visible = false
	pines.visible = false

	if initial_idx == 1 or (initial_idx < 0 and _mg_spawned % 4 == 0):
		cottage.visible = true
	elif initial_idx == 2 or (initial_idx < 0 and _mg_spawned % 3 == 1):
		pines.visible = true


func _build_far_ridge_and_moon() -> void:
	var bg_layer := Node3D.new()
	bg_layer.name = "NightBackgroundLayer"
	add_child(bg_layer)

	for i: int in range(BG_COUNT):
		var ridge: Node3D = SCENE_NIGHT_RIDGE_FAR.instantiate() as Node3D
		ridge.name = "NightRidge_%d" % i
		ridge.position = Vector3(BG_MIN_X + float(i) * BG_LENGTH, -17.1, -24.5)
		ridge.scale = Vector3(1.0, 0.72, 0.80)
		_prepare_exterior_node(ridge)
		bg_layer.add_child(ridge)
		_bg_pool.append(ridge)

	# Quiet low-poly moon and faint stars in upper sky (clear of HUD badges)
	var moon: Node3D = SCENE_NIGHT_MOON.instantiate() as Node3D
	moon.name = "NightMoon"
	moon.position = Vector3(10.8, -20.8, -31.5)
	moon.rotation.y = deg_to_rad(22.0)
	_prepare_exterior_node(moon)
	bg_layer.add_child(moon)


func _prepare_exterior_node(root: Node3D) -> void:
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		if cur is MeshInstance3D:
			var mi: MeshInstance3D = cur as MeshInstance3D
			mi.layers = EXTERIOR_LAYER_MASK
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for ch: Node in cur.get_children():
			stack.append(ch)
