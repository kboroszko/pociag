# Architecture Overview

Islet Bloom is structured around clean separation between data definitions, pure simulation/rules, and Godot 3D/UI presentation.

## Directory Layout

- `scenes/main/` — Entry scene (`main.tscn`) routing to the Main Menu.
- `scenes/ui/` — `main_menu.tscn` (with live rotating 3D diorama preview) and `hud.tscn` (touch joystick, zoom controls, pause modal, level-complete modal).
- `scenes/gameplay/` — `game_world.tscn` and `player.tscn`.
- `scenes/environment/` — Reusable prefab scenes (`floating_island.tscn`, `house.tscn`, `tree.tscn`, `rock.tscn`, `grass_patch.tscn`, `path_tile.tscn`) with primitive physics colliders.
- `scripts/core/` — Global autoloads (`SaveManager`, `SceneManager`, `AudioManager`, `GameManager`) and `GameConstants`.
- `scripts/level/` — `LevelDefinition` resource and `LevelLoader` scene builder.
- `scripts/world/` — Deterministic `WorldGenerator` (pure placement math), `EnvironmentController` (sky/lighting/hover), and `PropVariant`.
- `scripts/puzzle/` — Decoupled puzzle core (`PuzzleDefinition`, `PuzzleState`, `PuzzleAction`, `PuzzleRules`, `PuzzleValidator`, `PuzzleController`).
- `scripts/player/` — `PlayerController` (camera-axis-injected `CharacterBody3D` movement + island clamping) and `PlayerAnimation` (procedural jointed limb animation).
- `scripts/camera/` — `CameraController` (orthographic isometric rig with smooth player follow and zoom).
- `scripts/interaction/` — `TouchController` (tap & pinch gestures) and `ObjectSelector` (3D raycast selection).

## Data Flow

1. `GameManager.start_level(level_id)` loads `game_world.tscn`.
2. `GameWorld` calls `LevelLoader.load_level_resource(level_id)` and `LevelLoader.build_level_into(...)`.
3. `LevelLoader` instantiates fixed objects (like the cottage) and invokes `WorldGenerator.generate_layout(...)` with `level_def.world_seed` to place trees, rocks, stepping stones, and grass deterministically.
4. `GameWorld` passes camera horizontal axes to `PlayerController.set_movement_axes(...)`, keeping player locomotion independent of camera code.
5. `PlayerController` emits `position_updated(world_xz)`, which `GameWorld` forwards to `PuzzleController.update_player_position(world_xz)`.
6. When `PuzzleValidator.is_goal_reached(...)` returns `true`, `PuzzleController` emits `puzzle_completed`, triggering player celebration, save persistence, audio fanfare, and the level-complete UI.
