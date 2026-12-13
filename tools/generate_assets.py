#!/usr/bin/env python3
"""Regenerate all procedural 3D assets using Blender in headless mode."""

import os
import shutil
import subprocess
import sys

PROJECT_ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
BLENDER_SCRIPT = os.path.join(PROJECT_ROOT, "blender", "scripts", "generate_all.py")
MODELS_DIR = os.path.join(PROJECT_ROOT, "assets", "models")

EXPECTED_MODELS = [
    "floating_island.glb",
    "house.glb",
    "tree_pine.glb",
    "tree_round.glb",
    "rock_small.glb",
    "rock_cluster.glb",
    "grass_patch.glb",
    "path_stone.glb",
    "flower_tuft.glb",
    "fence_post.glb",
    "character.glb",
    "mitch.glb",
    "train_velvet_sofa.glb",
    "train_table.glb",
    "train_lamp.glb",
    "train_cabinet.glb",
    "train_suitcase.glb",
    "train_door.glb",
    "train_wall_panel.glb",
    "train_fuse_box.glb",
    "train_crate_wood.glb",
    "train_crate_heavy.glb",
    "train_trolley.glb",
    "train_trunk.glb",
    "train_lever.glb",
    "prop_coffee_cups.glb",
    "prop_newspaper.glb",
    "prop_wristwatch.glb",
    "prop_photo_frame.glb",
    "prop_heavy_weight.glb",
    "prop_key.glb",
    "prop_screwdriver.glb",
    "prop_fuse.glb",
    "prop_ticket.glb",
    "prop_conductor_uniform.glb",
    "train_generator.glb",
    "train_control_panel.glb",
    "train_dining_table.glb",
    "train_planter.glb",
    "train_fountain.glb",
    "train_valve.glb",
    "train_machine.glb",
    "train_clock.glb",
    "train_bookshelf.glb",
    "train_piano.glb",
    "train_orrery.glb",
    "train_aquarium.glb",
    "train_washer.glb",
    "train_boiler.glb",
    "train_printing_press.glb",
    "train_easel.glb",
    "train_lab_bench.glb",
    "train_mirror_stand.glb",
    "train_frozen_lock.glb",
    "train_master_core.glb",
    "prop_wires.glb",
    "prop_gear.glb",
    "prop_clock_hand.glb",
    "prop_track_piece.glb",
    "prop_mini_loco.glb",
    "prop_pipe.glb",
    "prop_keycard.glb",
    "prop_flask.glb",
    "prop_flask_blue.glb",
    "prop_flask_amber.glb",
    "prop_blueprint.glb",
    "prop_lens.glb",
    "rail_track_segment.glb",
    "terrain_fg_chunk.glb",
    "bush_cluster.glb",
    "railway_crossing.glb",
    "railway_signal.glb",
    "night_hills.glb",
    "night_ridge_far.glb",
    "night_moon.glb",
    "next_carriage.glb",
]


def find_blender() -> str | None:
    """Locate Blender binary from environment or PATH."""
    env_bin = os.environ.get("BLENDER_BIN")
    if env_bin and os.path.isfile(env_bin) and os.access(env_bin, os.X_OK):
        return env_bin
    for candidate in ("blender", "/snap/bin/blender", "/usr/bin/blender", "/usr/local/bin/blender"):
        found = shutil.which(candidate) if "/" not in candidate else (candidate if os.path.isfile(candidate) else None)
        if found:
            return found
    return None


def main() -> int:
    blender_bin = find_blender()
    if blender_bin is None:
        print("ERROR: Blender executable not found on PATH or standard locations.", file=sys.stderr)
        print("Install Blender or set BLENDER_BIN=/path/to/blender.", file=sys.stderr)
        return 1

    if not os.path.isfile(BLENDER_SCRIPT):
        print(f"ERROR: Missing generator script: {BLENDER_SCRIPT}", file=sys.stderr)
        return 1

    print(f"Using Blender: {blender_bin}")
    cmd = [blender_bin, "--background", "--python-exit-code", "1", "--python", BLENDER_SCRIPT]
    result = subprocess.run(cmd, cwd=PROJECT_ROOT, check=False)
    if result.returncode != 0:
        print(f"ERROR: Blender asset generation failed with exit code {result.returncode}.", file=sys.stderr)
        return result.returncode

    missing = [m for m in EXPECTED_MODELS if not os.path.isfile(os.path.join(MODELS_DIR, m))]
    if missing:
        print(f"ERROR: Missing expected GLB exports: {missing}", file=sys.stderr)
        return 1

    print(f"Successfully generated {len(EXPECTED_MODELS)} GLB assets in {MODELS_DIR}.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
