"""Master Blender asset generation script for Islet Bloom.

Run via:
    blender --background --python blender/scripts/generate_all.py
or via:
    python3 tools/generate_assets.py
"""

import os
import sys
import shutil
import bpy

SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
PROJECT_ROOT = os.path.abspath(os.path.join(SCRIPT_DIR, "..", ".."))
if SCRIPT_DIR not in sys.path:
    sys.path.insert(0, SCRIPT_DIR)

from materials import create_all_materials
from mesh_utils import reset_scene, export_objects_glb
from island_gen import generate_floating_island
from tree_gen import generate_pine_tree, generate_round_tree
from rock_gen import generate_rock_small, generate_rock_cluster
from house_gen import generate_house
from props_gen import (
    generate_grass_patch,
    generate_path_stone,
    generate_flower_tuft,
    generate_fence_post,
)
from character_gen import generate_character
from train_gen import (
    generate_velvet_sofa,
    generate_train_table,
    generate_train_lamp,
    generate_train_cabinet,
    generate_train_suitcase,
    generate_train_door,
    generate_train_wall_panel,
    generate_train_fuse_box,
    generate_crate_wood,
    generate_crate_heavy,
    generate_train_trolley,
    generate_train_trunk,
    generate_train_lever,
    generate_small_props,
)
from countryside_gen import (
    generate_rail_track_segment,
    generate_terrain_fg_chunk,
    generate_bush_cluster,
    generate_railway_crossing,
    generate_railway_signal,
    generate_night_hills,
    generate_night_ridge_far,
    generate_night_moon,
    generate_next_carriage,
)


def main() -> None:
    reset_scene()
    create_all_materials()

    exports_dir = os.path.join(PROJECT_ROOT, "blender", "exports")
    models_dir = os.path.join(PROJECT_ROOT, "assets", "models")
    source_dir = os.path.join(PROJECT_ROOT, "blender", "source_models")
    os.makedirs(exports_dir, exist_ok=True)
    os.makedirs(models_dir, exist_ok=True)
    os.makedirs(source_dir, exist_ok=True)

    asset_registry: list[tuple[str, list[bpy.types.Object], tuple[float, float, float]]] = []

    island_objs = generate_floating_island(radius=10.0, seed=42)
    asset_registry.append(("floating_island", island_objs, (0.0, 0.0, 0.0)))

    pine_obj = generate_pine_tree(seed=101)
    asset_registry.append(("tree_pine", [pine_obj], (14.0, 4.0, 0.0)))

    round_obj = generate_round_tree(seed=202)
    asset_registry.append(("tree_round", [round_obj], (14.0, 0.0, 0.0)))

    rock_small_obj = generate_rock_small(seed=301)
    asset_registry.append(("rock_small", [rock_small_obj], (14.0, -4.0, 0.0)))

    rock_cluster_obj = generate_rock_cluster(seed=302)
    asset_registry.append(("rock_cluster", [rock_cluster_obj], (14.0, -7.0, 0.0)))

    house_obj = generate_house()
    asset_registry.append(("house", [house_obj], (18.0, 2.0, 0.0)))

    grass_obj = generate_grass_patch(seed=401)
    asset_registry.append(("grass_patch", [grass_obj], (18.0, -3.0, 0.0)))

    path_obj = generate_path_stone(seed=402)
    asset_registry.append(("path_stone", [path_obj], (18.0, -5.0, 0.0)))

    flower_obj = generate_flower_tuft(seed=403)
    asset_registry.append(("flower_tuft", [flower_obj], (18.0, -7.0, 0.0)))

    fence_obj = generate_fence_post()
    asset_registry.append(("fence_post", [fence_obj], (21.0, -3.0, 0.0)))

    char_objs = generate_character()
    asset_registry.append(("character", char_objs, (21.0, 2.0, 0.0)))

    # Orient Express & Baggage Car assets
    asset_registry.append(("train_velvet_sofa", [generate_velvet_sofa()], (26.0, 4.0, 0.0)))
    asset_registry.append(("train_table", [generate_train_table()], (26.0, 1.5, 0.0)))
    asset_registry.append(("train_lamp", [generate_train_lamp()], (26.0, -0.5, 0.0)))
    asset_registry.append(("train_cabinet", generate_train_cabinet(), (26.0, -3.5, 0.0)))
    asset_registry.append(("train_suitcase", generate_train_suitcase(), (29.0, 4.0, 0.0)))
    asset_registry.append(("train_door", generate_train_door(), (29.0, 1.5, 0.0)))
    asset_registry.append(("train_wall_panel", generate_train_wall_panel(), (29.0, -1.5, 0.0)))
    asset_registry.append(("train_fuse_box", generate_train_fuse_box(), (29.0, -4.0, 0.0)))
    asset_registry.append(("train_crate_wood", [generate_crate_wood()], (32.0, 4.0, 0.0)))
    asset_registry.append(("train_crate_heavy", [generate_crate_heavy()], (32.0, 1.5, 0.0)))
    asset_registry.append(("train_trolley", [generate_train_trolley()], (32.0, -1.5, 0.0)))
    asset_registry.append(("train_trunk", generate_train_trunk(), (32.0, -4.0, 0.0)))
    asset_registry.append(("train_lever", generate_train_lever(), (35.0, 4.0, 0.0)))

    small_props = generate_small_props()
    y_cursor = 2.0
    for prop_name, prop_objs in small_props.items():
        asset_registry.append((prop_name, prop_objs, (35.0, y_cursor, 0.0)))
        y_cursor -= 1.2

    # Minimal night railway exterior assets
    asset_registry.append(("rail_track_segment", [generate_rail_track_segment()], (40.0, 4.0, 0.0)))
    asset_registry.append(("terrain_fg_chunk", [generate_terrain_fg_chunk()], (44.0, -8.0, 0.0)))
    asset_registry.append(("bush_cluster", [generate_bush_cluster()], (40.0, -5.0, 0.0)))
    asset_registry.append(("railway_crossing", [generate_railway_crossing()], (40.0, -10.0, 0.0)))
    asset_registry.append(("railway_signal", [generate_railway_signal()], (40.0, -15.0, 0.0)))
    asset_registry.append(("night_hills", [generate_night_hills()], (56.0, 4.0, 0.0)))
    asset_registry.append(("night_ridge_far", [generate_night_ridge_far()], (76.0, 4.0, 0.0)))
    asset_registry.append(("night_moon", [generate_night_moon()], (76.0, -8.0, 0.0)))
    asset_registry.append(("next_carriage", [generate_next_carriage()], (96.0, 0.0, 0.0)))

    # Export every asset centered at world origin before laying out the showcase .blend
    for asset_name, objs, _layout_pos in asset_registry:
        export_path = os.path.join(exports_dir, f"{asset_name}.glb")
        game_model_path = os.path.join(models_dir, f"{asset_name}.glb")
        export_objects_glb(objs, export_path)
        shutil.copy2(export_path, game_model_path)
        print(f"[generate_all] Exported {asset_name}.glb")

    # Arrange assets neatly in the editable .blend source kit
    for _asset_name, objs, layout_pos in asset_registry:
        ox, oy, oz = layout_pos
        for obj in objs:
            obj.location.x += ox
            obj.location.y += oy
            obj.location.z += oz

    blend_path = os.path.join(source_dir, "diorama_kit.blend")
    bpy.ops.wm.save_as_mainfile(filepath=blend_path)
    print(f"[generate_all] Saved editable Blender kit: {blend_path}")


if __name__ == "__main__":
    main()
