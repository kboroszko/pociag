@tool
class_name LevelDefinition
extends Resource
## Data-driven definition for a single floating-island diorama level.

@export var level_id: String = "level_001"
@export var level_name: String = "Sunlit Meadow"
@export var island_radius: float = 10.0
@export var world_seed: int = 1001
@export var tree_count: int = 8
@export var rock_count: int = 5
@export var decoration_count: int = 18
@export var player_spawn: Vector3 = Vector3(-4.5, 0.0, 3.8)
@export var path_points: Array[Vector2] = []
@export var placed_objects: Array[Dictionary] = []
@export var puzzle_definition: PuzzleDefinition
