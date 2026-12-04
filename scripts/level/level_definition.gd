@tool
class_name LevelDefinition
extends Resource
## Data-driven definition for a single train carriage (or diorama level).

@export var level_id: String = "carriage_01"
@export var level_name: String = "Carriage 1 — The Awakening"
@export var carriage_theme: String = "luxury"
@export var lighting_mood: String = "luxury_warm"
@export var walk_bounds: Rect2 = Rect2(-7.1, -2.45, 14.2, 4.9)
@export var wakeup_on_start: bool = false
@export var island_radius: float = 10.0
@export var world_seed: int = 1001
@export var tree_count: int = 0
@export var rock_count: int = 0
@export var decoration_count: int = 0
@export var player_spawn: Vector3 = Vector3(-6.2, 0.0, 0.0)
@export var path_points: Array[Vector2] = []
@export var placed_objects: Array[Dictionary] = []
@export var puzzle_definition: PuzzleDefinition
