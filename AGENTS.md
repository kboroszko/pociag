# AGENTS.md — AI Development Guide for Islet Bloom

This document gives AI coding agents and developers a quick, accurate map of the **Islet Bloom** Godot 4.x mobile 3D puzzle project.

## 1. Technology Stack & Conventions

- **Engine**: Godot 4.7.x Standard (GDScript, Mobile renderer, `res://project.godot`).
- **3D Pipeline**: Blender Python (`blender/scripts/`) exporting `.glb` files to `assets/models/`.
- **Typing**: Always use static GDScript typing (`var x: Type`, `func foo() -> ReturnType:`).
- **Modularity**: Keep logic small and decoupled:
  - Pure puzzle rules live in `scripts/puzzle/` and never import or touch `Node3D`.
  - Pure world placement math lives in `scripts/world/world_generator.gd`.
  - Visual scenes live in `scenes/`.
- **Avoid Class Shadowing**: Do not name classes after Godot native classes (e.g., use `TouchJoystick`, not `VirtualJoystick`).

## 2. Project Architecture

- **Autoloads** (registered in `project.godot`):
  - `SaveManager` (`scripts/core/save_manager.gd`) — JSON persistence at `user://save_data.json`.
  - `SceneManager` (`scripts/core/scene_manager.gd`) — Fade transitions between scenes.
  - `AudioManager` (`scripts/core/audio_manager.gd`) — Procedural fallback `AudioStreamWAV` tones + file loading from `res://assets/audio/`.
  - `GameManager` (`scripts/core/game_manager.gd`) — Game states (`MENU`, `PLAYING`, `PAUSED`, `LEVEL_COMPLETE`) and level catalog routing.
- **Core Gameplay**:
  - `scenes/main/main.tscn` (`scripts/main/main.gd`) -> boots to `scenes/ui/main_menu.tscn`.
  - `scenes/gameplay/game_world.tscn` (`scripts/gameplay/game_world.gd`) -> binds `LevelLoader`, `PlayerController`, `CameraController`, `PuzzleController`, `TouchController`, `ObjectSelector`, and `HUDController`.
- See [docs/architecture.md](docs/architecture.md) for full details.

## 3. Naming Conventions

- Directories & files: `snake_case` (`player_controller.gd`, `floating_island.tscn`).
- Classes: `PascalCase` via `class_name` (`LevelDefinition`, `PuzzleController`).
- Blender palette materials: `mat_<category>` (defined in `blender/scripts/materials.py`).
- Godot variant model children: `Model_<variant_name>` (switched by `PropVariant`).

## 4. Common Commands

- **Run the game**: `./scripts/run.sh`
- **Validate project & imports**: `./scripts/validate.sh`
- **Run automated tests**: `./scripts/test.sh`
- **Regenerate 3D assets**: `./scripts/generate_assets.sh` (or `python3 tools/generate_assets.py`)
- **Export Android APK**: `./scripts/export_android.sh`
- **Host APK for download (port 8888)**: `python3 tools/serve_apk.py`

## 5. Adding New Models

1. Create or update a generator module in `blender/scripts/` using materials from `materials.py`.
2. Register the new export in `blender/scripts/generate_all.py` and `EXPECTED_MODELS` in `tools/generate_assets.py`.
3. Run `./scripts/generate_assets.sh` to regenerate `.glb` files in `assets/models/` and update `blender/source_models/diorama_kit.blend`.
4. Wrap the `.glb` in a scene under `scenes/environment/` with lightweight primitive colliders (`BoxShape3D`, `CylinderShape3D`, `SphereShape3D`).
5. See [docs/asset_pipeline.md](docs/asset_pipeline.md).

## 6. Adding New Levels

1. Create a `LevelDefinition` resource at `res://data/levels/level_XXX.tres` with an embedded or external `PuzzleDefinition`.
2. Add `"level_XXX": "res://data/levels/level_XXX.tres"` to `GameConstants.LEVEL_CATALOG` (`scripts/core/game_constants.gd`).
3. See [docs/level_creation.md](docs/level_creation.md).

## 7. Adding New Puzzle Mechanics

1. Add new `ActionType` entries in `scripts/puzzle/puzzle_action.gd` if needed.
2. Implement rule validation and state transitions in `scripts/puzzle/puzzle_rules.gd`.
3. Add win-condition checks in `scripts/puzzle/puzzle_validator.gd` under `is_goal_reached`.
4. Keep `PuzzleController` (`scripts/puzzle/puzzle_controller.gd`) decoupled from 3D visuals; bind visual reactions in `GameWorld` (`scripts/gameplay/game_world.gd`) via `state_updated` / `puzzle_completed` signals.

## 8. Mobile Export (Android / iOS)

- Android preset is configured in `export_presets.cfg` (`com.isletbloom.game`, `arm64-v8a` + `x86_64`, Mobile renderer, ETC2/ASTC).
- To export an APK, install Godot 4.7.2 export templates and ensure Android SDK + JDK + debug keystore are configured in Godot Editor Settings, then run:
  `./scripts/export_android.sh` (or `EXPORT_MODE=release ./scripts/export_android.sh builds/islet_bloom_release.apk`).
- iOS export requires macOS + Xcode + Godot iOS export templates.

## 9. Git & Version Control

- **Always use local commits**: Commit completed, validated changes locally with clear commit messages (`git add ... && git commit -m "..."`).
- Do **not** push to remote repositories unless the user explicitly asks to push.
- Keep generated binaries (`builds/`, `.godot/`, `*.apk`) out of Git (configured in `.gitignore`).
