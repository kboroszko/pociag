# ROLE

You are a senior game developer, technical artist, 3D environment artist, and game architect.

Your task is to create a complete, working foundation for a mobile 3D puzzle game using Godot 4.x.

You have full access to the project filesystem and terminal. You should implement the project, create assets, run it, test it, and fix problems yourself.

DO NOT just provide instructions or describe what you would do.

Actually build the project.

Do not stop after creating a project structure. The final result must be a playable game.

# 1. GAME CONCEPT

Create a beautiful, stylized, low-poly 3D diorama puzzle game.

The game takes place on small floating islands, presented as miniature worlds.

Visual inspiration:
- Low-poly 3D environments.
- Cozy miniature dioramas.
- Stylized architecture.
- Small houses, trees, rocks, grass, paths, and water.
- Soft lighting and shadows.
- Pastel and natural color palettes.
- Orthographic/isometric camera.
- Beautiful miniature environments with a handcrafted appearance.

The initial prototype should contain:

- One floating island.
- One small human character.
- Several trees.
- A small house.
- Rocks and environmental decoration.
- Grass and terrain.
- A simple walking path.
- One playable level.

The character should be able to walk around the island.

The goal is to establish a reusable foundation for building many puzzle levels in the future.

# 2. TECHNOLOGY

Use:

- Godot 4.x Standard (not .NET). installed in /home/kajetan/Applications/Godot_v4.7.2-stable_linux.x86_64
- GDScript with static typing.
- Godot's Mobile renderer.
- Blender for 3D modeling.
- GLB/glTF for importing 3D assets.
- Git for version control.

Target platforms:
- Android.
- iOS.

The project must also run on Linux desktop for development and debugging.

Use native Godot functionality wherever possible.

Avoid unnecessary third-party dependencies.

# 3. PROJECT ARCHITECTURE

Create a clean, modular project structure.

Suggested structure:

res://
    project.godot

    scenes/
        main/
            main.tscn
        gameplay/
            game_world.tscn
            player.tscn
        environment/
            floating_island.tscn
            house.tscn
            tree.tscn
            rock.tscn
        ui/
            hud.tscn
            main_menu.tscn

    scripts/
        core/
            game_manager.gd
            scene_manager.gd
            save_manager.gd

        player/
            player_controller.gd
            player_animation.gd

        camera/
            camera_controller.gd

        world/
            world_generator.gd
            environment_controller.gd

        puzzle/
            puzzle_controller.gd
            puzzle_state.gd
            puzzle_rules.gd
            puzzle_validator.gd

        interaction/
            touch_controller.gd
            object_selector.gd

        ui/
            hud_controller.gd

    assets/
        models/
        materials/
        textures/
        animations/
        audio/

    data/
        levels/
            level_001.tres

    blender/
        scripts/
        source_models/
        exports/

    tests/

    tools/
        generate_assets.py

    docs/
        architecture.md
        asset_pipeline.md
        level_creation.md

    AGENTS.md

You can adjust this structure if there is a good architectural reason.

Keep systems modular and avoid unnecessary complexity.

# 4. 3D ASSET PIPELINE

This is an important requirement.

Build a reusable asset creation pipeline.

The goal is to make it easy to create additional 3D models and environments in the future.

Use Blender Python scripting to generate procedural low-poly assets where practical.

Create Blender scripts that can generate:

1. Low-poly trees.
2. Rocks.
3. Small houses.
4. Grass patches.
5. Floating island terrain.
6. Simple environmental decorations.
7. A stylized human character if practical.

Each model should have:
- Appropriate scale.
- Low polygon count.
- Simple geometry.
- Attractive proportions.
- Appropriate materials.
- Consistent visual style.

Create reusable materials:
- Grass green.
- Darker grass green.
- Earth brown.
- Stone gray.
- Wood brown.
- Roof colors.
- Water blue.
- Character materials.

Export models as GLB files.

Organize the Blender scripts so that running a single command can regenerate the procedural assets.

Example:

python3 blender/scripts/generate_all.py

The pipeline should:
1. Generate Blender objects.
2. Assign materials.
3. Organize objects into collections.
4. Export individual GLB assets.
5. Save editable Blender source files.

If Blender is unavailable, create the procedural geometry directly in Godot as a fallback.

Do not make the game dependent on manually created external assets.

# 5. VISUAL STYLE

Aim for a polished low-poly diorama aesthetic.

Important characteristics:

- Orthographic camera.
- Camera positioned above the world at an isometric angle.
- Small floating island with visible terrain layers.
- Rounded or beveled-looking geometry where appropriate.
- Stylized trees with simple geometric foliage.
- Small colorful houses.
- Clean silhouettes.
- Soft directional lighting.
- Ambient occlusion where supported.
- Soft shadows.
- Attractive ground materials.
- A visually interesting background.

Avoid:
- Realistic textures.
- Photorealism.
- Excessively detailed models.
- Default gray primitives as the final appearance.
- Flat, lifeless lighting.

Use a consistent art direction.

The world should look like a miniature handcrafted toy environment.

# 6. FLOATING ISLAND

Create a reusable floating island scene.

Requirements:

- Approximately circular or square island with beveled edges.
- Grass-covered upper surface.
- Visible earth/rock layers underneath.
- Slightly irregular silhouette.
- Small decorative rocks.
- Grass patches.
- Trees.
- A walking area.

The island should be visually attractive from the fixed orthographic camera.

Make the island size configurable.

The island must support placing additional objects through the level data system.

# 7. PLAYER CHARACTER

Create a simple stylized human character.

The character should:

- Have a recognizable head, body, arms, and legs.
- Have a low-poly appearance.
- Use attractive colors.
- Be appropriately scaled relative to the houses and trees.
- Have a visible walking animation.

Implement:

- Idle animation.
- Walking animation.
- Smooth movement.
- Rotation towards movement direction.
- Collision with the environment.
- Ground detection.

Use procedural geometry if no suitable character asset is available.

A simple but visually appealing character is preferable to a complicated unfinished model.

# 8. PLAYER MOVEMENT

Implement a movement system suitable for a mobile puzzle game.

Desktop controls:
- WASD.
- Arrow keys.

Mobile controls:
- On-screen virtual joystick or touch movement controls.

Requirements:

- Movement relative to the camera orientation.
- Smooth acceleration and deceleration.
- Collision detection.
- No falling through the island.
- Prevent movement outside the island.
- Character should rotate towards the movement direction.
- Character walking animation should match movement speed.

Use CharacterBody3D or another appropriate Godot movement system.

Keep movement logic independent from the camera implementation.

# 9. CAMERA

Create an orthographic camera controller.

Requirements:

- Isometric-style viewing angle.
- Smooth following of the player.
- Configurable zoom.
- Smooth camera movement.
- Camera should keep the island visible.
- Avoid clipping through terrain or objects.

The camera should provide a beautiful diorama presentation.

For the initial prototype, camera rotation can remain fixed.

# 10. WORLD GENERATION

Create a reusable world-generation system.

The system should be capable of generating an island from configuration data.

For example:

{
    "island_size": 10,
    "tree_count": 8,
    "rock_count": 5,
    "decoration_count": 15
}

Use deterministic random seeds.

The same seed should produce the same environment.

Ensure that:
- Trees do not spawn on top of houses.
- Objects do not spawn outside the island.
- The player spawn point is unobstructed.
- Decorative objects do not block important walking paths.

Keep world generation separate from gameplay logic.

# 11. LEVEL SYSTEM

Implement a data-driven level architecture.

Levels should be defined independently from their visual presentation.

Create a LevelDefinition Resource or equivalent.

It should support:

- Level identifier.
- Level name.
- Island configuration.
- Player spawn position.
- Object placement.
- Environmental decorations.
- Puzzle configuration.
- Win conditions.

Create exactly one initial level.

Level 001 should contain:

- One floating island.
- One player.
- One house.
- Several trees.
- Rocks and grass.
- A small walking path.

Create a basic objective:

"The player must walk to the house."

When the character reaches the house:
- Display a success message.
- Play a simple celebration animation.
- Show a level-completed UI.

This is only a placeholder objective to prove the level system works.

The architecture should make it easy to introduce actual puzzle mechanics later.

# 12. PUZZLE ARCHITECTURE

Create the foundations for a future puzzle system.

Implement separate components:

PuzzleDefinition
PuzzleState
PuzzleAction
PuzzleRules
PuzzleValidator
PuzzleController

Puzzle logic must not depend directly on visual scene nodes.

Use logical coordinates and data structures.

Support future features such as:

- Moving objects.
- Rotating objects.
- Connecting paths.
- Unlocking mechanisms.
- Interacting with buildings.
- Undo/redo.
- Move counters.
- Hints.

Do not overengineer these systems now.

Implement only what is needed for the initial playable level, but establish clean interfaces for future expansion.

# 13. USER INTERFACE

Create a simple, attractive mobile-friendly interface.

Initial screen:

- Game title.
- Play button.
- Settings button.

Gameplay screen:

- Minimal level name.
- Small objective indicator.
- Pause button.

Level completion:

- Success message.
- Replay button.
- Next level button (can be disabled).

Use Godot Control nodes.

Make the interface adapt to different screen aspect ratios.

Use touch-friendly button sizes.

Avoid generic default-looking UI.

# 14. SAVE SYSTEM

Create a simple save system.

Save:

- Unlocked levels.
- Completed levels.
- Current settings.
- Audio preferences.

Use JSON or Godot's appropriate save mechanism.

Ensure save data is stored in user://.

# 15. AUDIO

Add basic audio architecture.

Support:

- Background music.
- Walking sounds.
- Interaction sounds.
- Level completion sound.

If no audio assets are available, create the audio system with placeholder support.

Do not leave broken audio references.

# 16. TESTING

Create automated tests for:

- Player movement logic where practical.
- Level loading.
- Puzzle state.
- Puzzle validation.
- World generation determinism.

Use GdUnit4 if it can be installed and configured reliably.

Otherwise, create lightweight test scripts that can run with Godot headless mode.

Create a validation command.

For example:

godot --headless --path . --editor --quit

Also create a command to run tests.

Ensure the project imports all resources without errors.

# 17. AI DEVELOPMENT SUPPORT

Create a detailed AGENTS.md file.

It should explain:

- Project architecture.
- Naming conventions.
- How to add new models.
- How to regenerate assets.
- How to add new levels.
- How to add puzzle mechanics.
- How to run the game.
- How to run tests.
- How to export for mobile.

Create documentation:

docs/architecture.md
docs/asset_pipeline.md
docs/level_creation.md

The project should be easy for future AI coding agents to understand and modify.

Prefer small, modular scripts.

Avoid enormous scripts that handle multiple responsibilities.

# 18. MOBILE OPTIMIZATION

Design for Android and iOS from the beginning.

Requirements:

- Touch-first input architecture.
- Mobile-friendly rendering.
- Low polygon counts.
- Efficient materials.
- Avoid unnecessary real-time lights.
- Avoid expensive post-processing.
- Avoid unnecessary physics simulation.
- Support different screen aspect ratios.
- Use appropriate texture sizes.

The game must remain playable at mobile resolutions.

# 19. BUILD AND AUTOMATION SCRIPTS

Create shell scripts:

scripts/run.sh
scripts/test.sh
scripts/generate_assets.sh
scripts/validate.sh

The scripts should:

- Check whether required tools are installed.
- Provide useful error messages.
- Run the appropriate commands.
- Return meaningful exit codes.

Do not assume absolute paths to tools.

# 20. IMPLEMENTATION WORKFLOW

Work in the following order:

PHASE 1:
- Inspect the environment.
- Check whether Godot and Blender are installed.
- Initialize the Godot project.
- Create the project architecture.

PHASE 2:
- Create procedural Blender assets.
- Export GLB models.
- Import them into Godot.
- Configure materials.

PHASE 3:
- Build the floating island.
- Create the player character.
- Implement walking and animations.
- Implement camera behavior.

PHASE 4:
- Implement level loading.
- Implement the initial objective.
- Implement UI.
- Implement save system.

PHASE 5:
- Implement tests.
- Validate the project.
- Fix errors.

PHASE 6:
- Run the game.
- Capture a screenshot if possible.
- Inspect the visual result.
- Fix visual problems.
- Verify that the player can walk around the island and complete the objective.

Do not skip validation.

If you encounter missing tools, use reasonable alternatives and document them.

# 21. DEFINITION OF DONE

The project is considered complete only when:

1. Godot can open the project.
2. All assets import successfully.
3. The game launches without errors.
4. The floating island is visually attractive.
5. The character is visible.
6. The character can walk around the island.
7. The camera follows the character smoothly.
8. The player can reach the house.
9. The level completion screen appears.
10. The UI works.
11. The project structure is documented.
12. The asset generation pipeline works.
13. The level system can support additional levels.
14. Automated validation passes.
15. Android export is configured as far as the installed SDK permits.

Do not claim something works unless you have actually tested it.

# 22. FINAL INSTRUCTIONS

Work autonomously.

Make reasonable design decisions without asking unnecessary questions.

Prioritize a polished, working prototype over unnecessary abstractions.

If a feature is too ambitious, implement a simpler working version rather than leaving it unfinished.

Use procedural geometry when necessary.

Do not leave TODOs for essential functionality.

Do not merely create placeholder files.

Actually implement the systems.

At the end, provide:

1. Summary of what you built.
2. Project directory structure.
3. Instructions to run the game.
4. Instructions to regenerate Blender assets.
5. Instructions to add a new level.
6. Known limitations.
7. Test results.
8. Screenshot of the running game, if possible.

START BUILDING THE PROJECT NOW.
