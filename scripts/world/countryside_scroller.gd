class_name CountrysideScroller
extends Node3D
## Minimalist nighttime railway scroller outside the train carriage.
## Renders continuous scrolling tracks and sparse roadside details (bushes, rocks,
## short fences, and occasional railway crossings) using pre-allocated pools.

const SCENE_TRACK: PackedScene = preload("res://assets/models/rail_track_segment.glb")
const SCENE_NIGHT_GROUND: PackedScene = preload("res://assets/models/terrain_fg_chunk.glb")
const SCENE_BUSH: PackedScene = preload("res://assets/models/bush_cluster.glb")
const SCENE_FENCE: PackedScene = preload("res://assets/models/fence_post.glb")
const SCENE_ROCK_SMALL: PackedScene = preload("res://assets/models/rock_small.glb")
const SCENE_ROCK_CLUSTER: PackedScene = preload("res://assets/models/rock_cluster.glb")
const SCENE_GRASS: PackedScene = preload("res://assets/models/grass_patch.glb")
const SCENE_CROSSING: PackedScene = preload("res://assets/models/railway_crossing.glb")

const EXTERIOR_LAYER_MASK: int = 2

const TRACK_LENGTH: float = 6.0
const TRACK_COUNT: int = 9 # 54m span
const TRACK_MIN_X: float = -24.0

const CHUNK_LENGTH: float = 10.0
const CHUNK_COUNT: int = 6 # 60m span
const CHUNK_MIN_X: float = -24.0
const CROSSING_INTERVAL_CHUNKS: int = 7

@export var train_speed: float = 12.0

var _track_pool: Array[Node3D] = []
var _chunk_pool: Array[Dictionary] = []
var _is_built: bool = false
var _chunks_spawned: int = 0
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _ready() -> void:
	_rng.seed = 202612
	if not _is_built:
		build_world()


func build_world() -> void:
	if _is_built:
		return
	_is_built = true

	_build_track_pool()
	_build_chunk_pool()


func _process(delta: float) -> void:
	if not _is_built:
		return
	if GameManager.current_state == GameManager.GameState.PAUSED:
		return

	var dx: float = train_speed * delta
	var track_span: float = float(TRACK_COUNT) * TRACK_LENGTH
	for seg: Node3D in _track_pool:
		seg.position.x -= dx
		if seg.position.x < TRACK_MIN_X:
			seg.position.x += track_span

	var chunk_span: float = float(CHUNK_COUNT) * CHUNK_LENGTH
	for entry: Dictionary in _chunk_pool:
		var root: Node3D = entry["root"] as Node3D
		root.position.x -= dx
		if root.position.x < CHUNK_MIN_X:
			root.position.x += chunk_span
			_configure_chunk(entry)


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

		# Pre-allocated sparse feature variants inside each chunk (toggled on wrap)
		var bush_group := Node3D.new()
		bush_group.name = "Variant_Bush"
		var bush: Node3D = SCENE_BUSH.instantiate() as Node3D
		bush.position = Vector3(-1.2, -1.02, -4.8)
		bush.scale = Vector3(0.95, 0.95, 0.95)
		_prepare_exterior_node(bush)
		bush_group.add_child(bush)
		var grass_b: Node3D = SCENE_GRASS.instantiate() as Node3D
		grass_b.position = Vector3(1.8, -1.04, 4.6)
		_prepare_exterior_node(grass_b)
		bush_group.add_child(grass_b)
		root.add_child(bush_group)

		var rock_group := Node3D.new()
		rock_group.name = "Variant_Rock"
		var rock_c: Node3D = SCENE_ROCK_CLUSTER.instantiate() as Node3D
		rock_c.position = Vector3(0.8, -1.04, -5.0)
		rock_c.scale = Vector3(0.85, 0.85, 0.85)
		_prepare_exterior_node(rock_c)
		rock_group.add_child(rock_c)
		var rock_s: Node3D = SCENE_ROCK_SMALL.instantiate() as Node3D
		rock_s.position = Vector3(-2.1, -1.06, 4.7)
		rock_s.scale = Vector3(0.75, 0.75, 0.75)
		_prepare_exterior_node(rock_s)
		rock_group.add_child(rock_s)
		root.add_child(rock_group)

		var fence_group := Node3D.new()
		fence_group.name = "Variant_Fence"
		for fx: float in [-1.2, 0.0, 1.2]:
			var fp: Node3D = SCENE_FENCE.instantiate() as Node3D
			fp.position = Vector3(fx, -1.02, -4.5)
			_prepare_exterior_node(fp)
			fence_group.add_child(fp)
		root.add_child(fence_group)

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
			"crossing": crossing_node,
		}
		_chunk_pool.append(entry)
		_configure_chunk(entry, i)


func _configure_chunk(entry: Dictionary, initial_idx: int = -1) -> void:
	_chunks_spawned += 1
	var bush: Node3D = entry["bush"] as Node3D
	var rock: Node3D = entry["rock"] as Node3D
	var fence: Node3D = entry["fence"] as Node3D
	var crossing: Node3D = entry["crossing"] as Node3D

	bush.visible = false
	rock.visible = false
	fence.visible = false
	crossing.visible = false

	# Place one railway crossing visible early on (index 2) and periodically thereafter
	var is_crossing: bool = (initial_idx == 2) or (initial_idx < 0 and _chunks_spawned % CROSSING_INTERVAL_CHUNKS == 0)
	if is_crossing:
		crossing.visible = true
		return

	# Keep most stretches clean and sparse so details pass by naturally from time to time
	var roll: int = _rng.randi_range(0, 5)
	match roll:
		0:
			bush.visible = true
			bush.position.x = _rng.randf_range(-1.8, 1.8)
		1:
			rock.visible = true
			rock.position.x = _rng.randf_range(-1.8, 1.8)
		2:
			fence.visible = true
		_:
			# Open moonlit railway stretch
			pass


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
