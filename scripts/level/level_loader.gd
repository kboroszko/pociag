class_name LevelLoader
extends Node
## Instantiates a LevelDefinition into the 3D world using WorldGenerator and scene prefabs.

const FLOATING_ISLAND_SCENE: PackedScene = preload("res://scenes/environment/floating_island.tscn")
const HOUSE_SCENE: PackedScene = preload("res://scenes/environment/house.tscn")
const TREE_SCENE: PackedScene = preload("res://scenes/environment/tree.tscn")
const ROCK_SCENE: PackedScene = preload("res://scenes/environment/rock.tscn")
const GRASS_PATCH_SCENE: PackedScene = preload("res://scenes/environment/grass_patch.tscn")
const PATH_TILE_SCENE: PackedScene = preload("res://scenes/environment/path_tile.tscn")

const FLOWER_TUFT_MODEL: PackedScene = preload("res://assets/models/flower_tuft.glb")
const FENCE_POST_MODEL: PackedScene = preload("res://assets/models/fence_post.glb")


static func load_level_resource(level_id: String) -> LevelDefinition:
	var path: String = str(GameConstants.LEVEL_CATALOG.get(level_id, ""))
	if path.is_empty() or not ResourceLoader.exists(path):
		push_error("LevelLoader: Unknown or missing level_id '%s'" % level_id)
		return null
	var res: Resource = ResourceLoader.load(path)
	if res is LevelDefinition:
		return res as LevelDefinition
	push_error("LevelLoader: Resource at %s is not a LevelDefinition." % path)
	return null


static func build_level_into(level_def: LevelDefinition, world_root: Node3D, clear_existing: bool = true) -> Dictionary:
	if clear_existing:
		for child: Node in world_root.get_children():
			child.queue_free()

	if level_def.carriage_theme != "island" and not level_def.carriage_theme.is_empty():
		return CarriageBuilder.build_carriage(level_def, world_root)

	# Fallback: Floating island base (for legacy/unit test diorama levels)
	var island: Node3D = FLOATING_ISLAND_SCENE.instantiate() as Node3D
	island.name = "FloatingIsland"
	var island_scale: float = level_def.island_radius / GameConstants.DEFAULT_ISLAND_RADIUS
	island.scale = Vector3(island_scale, 1.0, island_scale)
	world_root.add_child(island)

	# 2. Fixed objects from level definition (e.g., house)
	var goal_node: Node3D = null
	var selectable_objects: Array[Node3D] = []

	for obj_def: Dictionary in level_def.placed_objects:
		var kind: String = str(obj_def.get("type", ""))
		var pos: Vector3 = obj_def.get("position", Vector3.ZERO)
		var rot_deg: float = float(obj_def.get("rotation_y_deg", 0.0))

		if kind == "house":
			var house: Node3D = HOUSE_SCENE.instantiate() as Node3D
			house.position = pos
			house.rotation.y = deg_to_rad(rot_deg)
			world_root.add_child(house)
			selectable_objects.append(house)
			if bool(obj_def.get("is_goal", false)):
				goal_node = house
		elif kind == "fence":
			var fence: Node3D = FENCE_POST_MODEL.instantiate() as Node3D
			fence.position = pos
			fence.rotation.y = deg_to_rad(rot_deg)
			world_root.add_child(fence)

	# 3. Deterministic procedural layout for trees, rocks, path stones, grass, flowers
	var layout: Dictionary = WorldGenerator.generate_layout({
		"island_size": level_def.island_radius,
		"seed": level_def.world_seed,
		"tree_count": level_def.tree_count,
		"rock_count": level_def.rock_count,
		"decoration_count": level_def.decoration_count,
		"player_spawn": Vector2(level_def.player_spawn.x, level_def.player_spawn.z),
		"path_points": level_def.path_points,
		"placed_objects": level_def.placed_objects,
	})

	for stone: Dictionary in layout["path_stones"]:
		var stone_node: Node3D = PATH_TILE_SCENE.instantiate() as Node3D
		var p: Vector2 = stone["pos"]
		stone_node.position = Vector3(p.x, 0.01, p.y)
		stone_node.rotation.y = float(stone["rot_y"])
		var s: float = float(stone["scale"])
		stone_node.scale = Vector3(s, 1.0, s)
		world_root.add_child(stone_node)

	for tree_data: Dictionary in layout["trees"]:
		var tree_node: Node3D = TREE_SCENE.instantiate() as Node3D
		var p: Vector2 = tree_data["pos"]
		tree_node.position = Vector3(p.x, 0.0, p.y)
		tree_node.rotation.y = float(tree_data["rot_y"])
		var s: float = float(tree_data["scale"])
		tree_node.scale = Vector3(s, s, s)
		if tree_node.has_method("set_variant"):
			tree_node.call("set_variant", str(tree_data["variant"]))
		world_root.add_child(tree_node)

	for rock_data: Dictionary in layout["rocks"]:
		var rock_node: Node3D = ROCK_SCENE.instantiate() as Node3D
		var p: Vector2 = rock_data["pos"]
		rock_node.position = Vector3(p.x, 0.0, p.y)
		rock_node.rotation.y = float(rock_data["rot_y"])
		var s: float = float(rock_data["scale"])
		rock_node.scale = Vector3(s, s, s)
		if rock_node.has_method("set_variant"):
			rock_node.call("set_variant", str(rock_data["variant"]))
		world_root.add_child(rock_node)

	for deco_data: Dictionary in layout["decorations"]:
		var p: Vector2 = deco_data["pos"]
		var deco_node: Node3D
		if str(deco_data["variant"]) == "flower_tuft":
			deco_node = FLOWER_TUFT_MODEL.instantiate() as Node3D
		else:
			deco_node = GRASS_PATCH_SCENE.instantiate() as Node3D
		deco_node.position = Vector3(p.x, 0.0, p.y)
		deco_node.rotation.y = float(deco_data["rot_y"])
		var s: float = float(deco_data["scale"])
		deco_node.scale = Vector3(s, s, s)
		world_root.add_child(deco_node)

	return {
		"island": island,
		"goal_node": goal_node,
		"selectable_objects": selectable_objects,
		"layout": layout,
	}
