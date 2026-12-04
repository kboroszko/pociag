# Islet Bloom

A stylized low-poly 3D floating-island diorama puzzle game built with **Godot 4.7.x (Mobile renderer)** and a procedural **Blender Python** 3D asset pipeline.

---

## Features

- **Stylized Low-Poly Diorama**: Multi-layered floating island (grass cap, beveled rim, earth cliff band, rocky underside, floating pebbles), cozy cottage with glowing windows, pine and broadleaf trees, rock clusters, grass tufts, flowers, and stepping-stone paths.
- **Jointed Character & Locomotion**: Stylized low-poly traveler (`Body`, `Head`, `ArmLeft`, `ArmRight`, `LegLeft`, `LegRight`) with procedural idle breathing, speed-scaled walking animation, footstep audio triggers, facing rotation, island edge clamping, and a celebration animation upon completing a level.
- **Orthographic Isometric Camera**: Smooth bounded player follow with configurable zoom (mouse wheel, pinch-to-zoom, and HUD `+` / `-` buttons).
- **Touch-First & Desktop Controls**: Works seamlessly with keyboard (`WASD` / Arrow keys) and an on-screen `TouchJoystick`, plus tap-to-inspect raycasting.
- **Data-Driven Levels & Deterministic World Generation**: `LevelDefinition` resources (`.tres`) paired with seed-based `WorldGenerator` layouts that prevent trees/rocks from blocking player spawns, buildings, or walking paths.
- **Decoupled Puzzle Core**: Pure GDScript puzzle architecture (`PuzzleDefinition`, `PuzzleState`, `PuzzleAction`, `PuzzleRules`, `PuzzleValidator`, `PuzzleController`) with undo/redo, move counters, and hints, isolated from 3D scene nodes.
- **Save & Audio Systems**: JSON persistence in `user://save_data.json` (`SaveManager`) and procedural `AudioStreamWAV` fallback music/SFX (`AudioManager`) with automatic override loading from `assets/audio/`.

---

## Prerequisites & Environment Setup

| Tool | Tested Version | Purpose |
| --- | --- | --- |
| **Godot Engine (Standard)** | `4.7.2.stable` | Game runtime, headless validation, and automated tests |
| **Blender** | `5.3.0` | Procedural 3D model generation & `.glb` export |
| **Python** | `3.14.4` | Asset pipeline wrapper (`tools/generate_assets.py`) |
| **Android SDK** *(optional)* | Platforms `35–37`, Build-Tools `36.0.0`, NDK `28.2.13676358` | Android APK/AAB export |

The helper scripts in `scripts/` locate `godot4`/`godot`, `blender`, and `python3` automatically from `PATH` (or via `GODOT_BIN` / `BLENDER_BIN` environment variables, with a fallback check in `~/Applications/` for Godot and `/snap/bin/blender` for Blender).

```bash
# Example if Godot or Blender are not on PATH:
export GODOT_BIN=/path/to/Godot_v4.7.2-stable_linux.x86_64
export BLENDER_BIN=/path/to/blender
```

---

## Quick Start

### 1. Run the Game

```bash
./scripts/run.sh
```

Or pass custom arguments directly to Godot (for example, to run the visual verification scene):

```bash
./scripts/run.sh tests/visual_verify.tscn -- --out=/tmp/islet_shots
```

### 2. Controls

- **Move (Desktop)**: `W` `A` `S` `D` or **Arrow keys**
- **Move (Mobile / Touch)**: On-screen **virtual joystick** (bottom-left; mouse-drag supported via touch emulation)
- **Inspect Object**: Click / tap on objects such as the cottage
- **Camera Zoom**: Mouse wheel, two-finger pinch, or HUD `+` / `-` buttons
- **Pause**: `Esc` or HUD `II` button
- **Hint**: HUD `?` button

### 3. Validate Project & Run Automated Tests

```bash
# Validate resource imports and GDScript compilation (headless)
./scripts/validate.sh

# Run the full automated test suite (85 checks across 6 suites)
./scripts/test.sh
```

The test suite (`tests/test_runner.tscn`) covers:
- `TestWorldGen` — deterministic seeds, island bounds, and spawn/house/path clearance
- `TestLevelLoading` — loading `level_001.tres` and instantiating the 3D island/cottage/props
- `TestPuzzleSystem` — `PuzzleState`, `PuzzleRules`, `PuzzleValidator`, `PuzzleController`, undo/redo, and hints
- `TestPlayerMovement` — camera-relative velocity math and island boundary clamping
- `TestSaveSystem` — JSON save/load persistence in `user://`
- `SceneSmokeTest` — instantiating `main_menu.tscn` and `game_world.tscn` and verifying level completion on reaching the cottage

### 4. Regenerate 3D Assets with Blender

```bash
./scripts/generate_assets.sh
```

Or run the Python wrapper directly:

```bash
python3 tools/generate_assets.py
```

This runs `blender/scripts/generate_all.py` in headless Blender to regenerate all 11 `.glb` models in `assets/models/` (and `blender/exports/`) and save the editable scene kit at `blender/source_models/diorama_kit.blend`.

---

## Project Structure

```text
.
├── AGENTS.md                   # AI & developer guide
├── README.md                   # This file
├── export_presets.cfg          # Android mobile export configuration
├── icon.svg                    # Application icon
├── project.godot               # Godot 4.7 project config, inputs, autoloads
├── assets/
│   ├── audio/                  # Optional .wav/.ogg overrides for AudioManager
│   ├── materials/
│   ├── models/                 # 11 exported .glb assets imported by Godot
│   └── textures/
├── blender/
│   ├── .gdignore               # Prevents Godot from importing raw .blend files
│   ├── exports/                # Intermediate GLB exports
│   ├── scripts/                # Procedural Blender generators & palette
│   └── source_models/          # Editable diorama_kit.blend
├── data/levels/
│   └── level_001.tres          # Level 1: Sunlit Meadow
├── docs/
│   ├── architecture.md         # Scene/script architecture & data flow
│   ├── asset_pipeline.md       # Blender material & export pipeline
│   └── level_creation.md       # Guide for creating new LevelDefinition levels
├── scenes/
│   ├── environment/            # floating_island, house, tree, rock, grass_patch, path_tile
│   ├── gameplay/               # game_world.tscn, player.tscn
│   ├── main/                   # main.tscn (entry point)
│   └── ui/                     # main_menu.tscn, hud.tscn
├── scripts/
│   ├── export_android.sh       # Build Android debug/release APK
│   ├── generate_assets.sh      # Asset regeneration wrapper
│   ├── run.sh                  # Launch game
│   ├── test.sh                 # Headless automated test runner
│   ├── validate.sh             # Headless import & script validator
│   ├── camera/                 # camera_controller.gd
│   ├── core/                   # game_constants, game_manager, scene_manager, save_manager, audio_manager
│   ├── gameplay/               # game_world.gd
│   ├── interaction/            # touch_controller.gd, object_selector.gd
│   ├── level/                  # level_definition.gd, level_loader.gd
│   ├── main/                   # main.gd
│   ├── player/                 # player_controller.gd, player_animation.gd
│   ├── puzzle/                 # puzzle_definition, puzzle_state, puzzle_action, puzzle_rules, puzzle_validator, puzzle_controller
│   ├── ui/                     # main_menu_controller, hud_controller, virtual_joystick (TouchJoystick), ui_theme, menu_backdrop
│   └── world/                  # world_generator.gd, environment_controller.gd, prop_variant.gd
├── tests/                      # Automated GDScript tests & visual verification scene
└── tools/
    └── generate_assets.py      # Blender CLI launcher & export verifier
```

---

## Extending the Game

- **Add a New Level**: Create a `LevelDefinition` resource in `data/levels/` and register it in `GameConstants.LEVEL_CATALOG` (`scripts/core/game_constants.gd`). See [docs/level_creation.md](docs/level_creation.md).
- **Add New 3D Models**: Add a generator in `blender/scripts/` using materials from `materials.py`, register it in `generate_all.py` and `tools/generate_assets.py`, run `./scripts/generate_assets.sh`, and wrap the `.glb` in `scenes/environment/`. See [docs/asset_pipeline.md](docs/asset_pipeline.md).
- **Add Puzzle Mechanics**: Extend `PuzzleAction.ActionType`, `PuzzleRules`, and `PuzzleValidator` in `scripts/puzzle/`, then bind visual reactions in `GameWorld` (`scripts/gameplay/game_world.gd`). See [docs/architecture.md](docs/architecture.md) and [AGENTS.md](AGENTS.md).

---

## Mobile Export (Android / iOS)

### Android Export

The Android preset is configured in [export_presets.cfg](export_presets.cfg) (`com.isletbloom.game`, `arm64-v8a` + `x86_64`, Mobile renderer, ETC2/ASTC).

#### 1. Prerequisites

1. **Godot 4.7.2 Export Templates**: Download `Godot_v4.7.2-stable_export_templates.tpz` and extract `templates/*` into `~/.local/share/godot/export_templates/4.7.2.stable/`:
   ```bash
   mkdir -p ~/.local/share/godot/export_templates/4.7.2.stable
   curl -fL "https://github.com/godotengine/godot/releases/download/4.7.2-stable/Godot_v4.7.2-stable_export_templates.tpz" -o /tmp/templates.tpz
   unzip -oj /tmp/templates.tpz "templates/*" -d ~/.local/share/godot/export_templates/4.7.2.stable/
   rm -f /tmp/templates.tpz
   ```
2. **Android SDK & JDK**: Point Godot Editor Settings (`~/.config/godot/editor_settings-4.7.tres` or **Editor -> Editor Settings -> Export -> Android**) to:
   - `export/android/android_sdk_path` -> `~/Android/Sdk`
   - `export/android/java_sdk_path` -> Android Studio's bundled JDK (e.g. `~/develop/android-studio/jbr`)
3. **Debug Keystore**: Ensure `~/.local/share/godot/keystores/debug.keystore` exists (you can copy `~/.android/debug.keystore` created by Android Studio, or generate one with `keytool`):
   ```bash
   mkdir -p ~/.local/share/godot/keystores
   cp ~/.android/debug.keystore ~/.local/share/godot/keystores/debug.keystore
   ```

#### 2. Build the APK

Export a signed debug APK (`builds/islet_bloom.apk`) using the helper script:

```bash
./scripts/export_android.sh
```

To export a release APK (after configuring a release keystore in `export_presets.cfg` or Editor Settings):

```bash
EXPORT_MODE=release ./scripts/export_android.sh builds/islet_bloom_release.apk
```

#### 3. Run in the Android Emulator

1. List available Android Virtual Devices (AVDs) and start one with hardware GPU acceleration:
   ```bash
   ~/Android/Sdk/emulator/emulator -list-avds
   ~/Android/Sdk/emulator/emulator -avd Medium_Phone_API_37.0 -gpu host &
   adb wait-for-device
   ```
2. Install and launch the exported APK:
   ```bash
   adb install -r builds/islet_bloom.apk
   adb shell monkey -p com.isletbloom.game -c android.intent.category.LAUNCHER 1
   ```
3. Inspect logs if needed:
   ```bash
   adb logcat -s godot:* AndroidRuntime:E
   ```

### iOS Export

- iOS export requires macOS, Xcode, and the Godot 4.7.2 iOS export template (`ios.zip`).
