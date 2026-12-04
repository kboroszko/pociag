@tool
class_name PuzzleDefinition
extends Resource
## Data-only definition of a puzzle's logical layout, rules, and win condition.

@export var puzzle_id: String = "puzzle_001"
@export var objective_text: String = "Walk to the cottage"
@export var goal_type: String = "reach_building"
@export var goal_position: Vector2 = Vector2(3.5, -2.5)
@export var goal_radius: float = 2.1
@export var boundary_radius: float = 9.0
@export var initial_objects: Array[Dictionary] = []
@export var hints: Array[String] = ["Follow the stepping-stone path to the cottage."]
