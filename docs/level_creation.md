# Level Creation Guide

Levels are defined as `LevelDefinition` resources (`.tres`) in `res://data/levels/`.

## Fields of `LevelDefinition`

- `level_id`: Unique string identifier (e.g., `"level_002"`).
- `level_name`: Human-readable name displayed on the HUD.
- `island_radius`: Radius of the floating island in meters (default `10.0`).
- `world_seed`: Deterministic integer seed for `WorldGenerator`.
- `tree_count` / `rock_count` / `decoration_count`: Procedural prop counts.
- `player_spawn`: `Vector3` spawn coordinate on the island (`y = 0.0`).
- `path_points`: `Array[Vector2]` waypoints in XZ plane along which stepping stones are placed and obstacles are cleared.
- `placed_objects`: `Array[Dictionary]` for fixed objects such as `"house"` or `"fence"`:
  ```gdscript
  {
      "type": "house",
      "position": Vector3(3.2, 0.0, -2.8),
      "rotation_y_deg": 22.0,
      "clearance": 3.1,
      "is_goal": true,
  }
  ```
- `puzzle_definition`: A `PuzzleDefinition` defining `puzzle_id`, `objective_text`, `goal_type`, `goal_position` (XZ `Vector2`), `goal_radius`, `initial_objects`, and `hints`.

## Registering a New Level

1. Save `res://data/levels/level_002.tres`.
2. Add `"level_002": "res://data/levels/level_002.tres"` to `GameConstants.LEVEL_CATALOG` in `scripts/core/game_constants.gd`.
3. Update `SaveManager` unlock logic if progressing sequentially from `level_001`.
