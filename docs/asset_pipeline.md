# 3D Asset Pipeline

All 3D models in Islet Bloom are generated procedurally using Blender Python (`blender/scripts/`) so the visual style remains uniform, low-poly, and easy to extend.

## Structure

- `blender/scripts/materials.py` — Shared pastel diorama Principled BSDF palette (`PALETTE`).
- `blender/scripts/mesh_utils.py` — BMesh helpers, collection management, flat shading, and glTF/GLB export (`export_yup=True`).
- `blender/scripts/island_gen.py` — Generates `floating_island.glb` (grass cap, beveled rim, earth layer, rocky spire, floating pebbles).
- `blender/scripts/tree_gen.py` — Generates `tree_pine.glb` and `tree_round.glb`.
- `blender/scripts/rock_gen.py` — Generates `rock_small.glb` and `rock_cluster.glb`.
- `blender/scripts/house_gen.py` — Generates `house.glb` (stone plinth, cream plaster, timber beams, terracotta gable roof, chimney, door, glowing windows).
- `blender/scripts/props_gen.py` — Generates `grass_patch.glb`, `path_stone.glb`, `flower_tuft.glb`, and `fence_post.glb`.
- `blender/scripts/character_gen.py` — Generates `character.glb` with 6 separately jointed objects (`Body`, `Head`, `ArmLeft`, `ArmRight`, `LegLeft`, `LegRight`) pivoted at anatomical joints for Godot animation.
- `blender/scripts/generate_all.py` — Runs all generators, exports `.glb` files to `blender/exports/` and `assets/models/`, and saves `blender/source_models/diorama_kit.blend`.

## Regenerating Assets

```bash
./scripts/generate_assets.sh
```

Or directly:

```bash
python3 tools/generate_assets.py
```

`blender/.gdignore` ensures Godot ignores raw `.blend` files and only imports the exported `.glb` assets in `res://assets/models/`.
