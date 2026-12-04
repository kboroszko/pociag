"""Shared stylized low-poly materials for the Islet Bloom Blender pipeline."""

import bpy


PALETTE = {
    "mat_grass": ((0.24, 0.56, 0.22, 1.0), 0.88, 0.0),
    "mat_grass_dark": ((0.14, 0.39, 0.17, 1.0), 0.90, 0.0),
    "mat_grass_light": ((0.37, 0.68, 0.27, 1.0), 0.82, 0.0),
    "mat_earth": ((0.42, 0.24, 0.15, 1.0), 0.94, 0.0),
    "mat_earth_dark": ((0.29, 0.16, 0.10, 1.0), 0.96, 0.0),
    "mat_stone": ((0.48, 0.51, 0.54, 1.0), 0.86, 0.0),
    "mat_stone_dark": ((0.32, 0.35, 0.38, 1.0), 0.90, 0.0),
    "mat_wood": ((0.38, 0.21, 0.12, 1.0), 0.85, 0.0),
    "mat_wood_light": ((0.60, 0.39, 0.22, 1.0), 0.82, 0.0),
    "mat_wall_cream": ((0.92, 0.86, 0.77, 1.0), 0.88, 0.0),
    "mat_roof_terracotta": ((0.76, 0.27, 0.19, 1.0), 0.80, 0.0),
    "mat_window_glow": ((1.00, 0.84, 0.40, 1.0), 0.35, 0.40),
    "mat_water": ((0.24, 0.62, 0.78, 1.0), 0.20, 0.0),
    "mat_flower_petal": ((0.92, 0.40, 0.44, 1.0), 0.74, 0.0),
    "mat_flower_gold": ((0.94, 0.72, 0.24, 1.0), 0.72, 0.0),
    "mat_char_skin": ((0.92, 0.71, 0.56, 1.0), 0.76, 0.0),
    "mat_char_tunic": ((0.18, 0.42, 0.58, 1.0), 0.80, 0.0),
    "mat_char_pants": ((0.13, 0.18, 0.25, 1.0), 0.86, 0.0),
    "mat_char_hat": ((0.86, 0.67, 0.28, 1.0), 0.82, 0.0),
    "mat_char_boots": ((0.28, 0.17, 0.11, 1.0), 0.78, 0.0),
}


def get_or_create_material(name: str) -> bpy.types.Material:
    """Return an existing material or create a new Principled BSDF material."""
    if name in bpy.data.materials:
        return bpy.data.materials[name]

    color, roughness, emission_strength = PALETTE.get(
        name, ((0.8, 0.8, 0.8, 1.0), 0.8, 0.0)
    )
    mat = bpy.data.materials.new(name=name)
    mat.use_nodes = True
    nodes = mat.node_tree.nodes
    bsdf = nodes.get("Principled BSDF")
    if bsdf is not None:
        bsdf.inputs["Base Color"].default_value = color
        bsdf.inputs["Roughness"].default_value = roughness
        if "Emission Color" in bsdf.inputs and emission_strength > 0.0:
            bsdf.inputs["Emission Color"].default_value = color
            bsdf.inputs["Emission Strength"].default_value = emission_strength
    return mat


def create_all_materials() -> dict[str, bpy.types.Material]:
    """Create all palette materials and return them by name."""
    return {name: get_or_create_material(name) for name in PALETTE}


def assign_material(obj: bpy.types.Object, mat_name: str) -> None:
    """Assign a palette material to a mesh object."""
    mat = get_or_create_material(mat_name)
    if obj.data.materials:
        obj.data.materials[0] = mat
    else:
        obj.data.materials.append(mat)
