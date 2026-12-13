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
    "mat_mitch_coat": ((0.90, 0.89, 0.85, 1.0), 0.86, 0.0),
    "mat_mitch_shirt": ((0.20, 0.22, 0.27, 1.0), 0.84, 0.0),
    "mat_mitch_hair": ((0.29, 0.16, 0.08, 1.0), 0.92, 0.0),
    "mat_mitch_tear": ((0.56, 0.53, 0.49, 1.0), 0.94, 0.0),
    "mat_mitch_shadow": ((0.64, 0.44, 0.36, 1.0), 0.82, 0.0),
    # Orient Express & Baggage Car palette
    "mat_mahogany": ((0.24, 0.09, 0.06, 1.0), 0.68, 0.0),
    "mat_mahogany_dark": ((0.14, 0.05, 0.04, 1.0), 0.72, 0.0),
    "mat_wood_plank": ((0.36, 0.22, 0.13, 1.0), 0.85, 0.0),
    "mat_wood_crate": ((0.58, 0.40, 0.22, 1.0), 0.84, 0.0),
    "mat_velvet_red": ((0.58, 0.08, 0.11, 1.0), 0.90, 0.0),
    "mat_velvet_dark": ((0.40, 0.05, 0.08, 1.0), 0.92, 0.0),
    "mat_brass": ((0.86, 0.65, 0.24, 1.0), 0.44, 0.0),
    "mat_brass_aged": ((0.62, 0.46, 0.18, 1.0), 0.52, 0.0),
    "mat_curtain_blue": ((0.11, 0.22, 0.45, 1.0), 0.85, 0.0),
    "mat_carpet_gold": ((0.78, 0.58, 0.21, 1.0), 0.86, 0.0),
    "mat_leather": ((0.34, 0.16, 0.09, 1.0), 0.72, 0.0),
    "mat_leather_tan": ((0.56, 0.34, 0.18, 1.0), 0.75, 0.0),
    "mat_iron_dark": ((0.18, 0.20, 0.23, 1.0), 0.55, 0.0),
    "mat_steel": ((0.52, 0.56, 0.60, 1.0), 0.42, 0.0),
    "mat_lamp_glow": ((1.00, 0.84, 0.45, 1.0), 0.40, 1.4),
    "mat_emergency_glow": ((0.95, 0.28, 0.14, 1.0), 0.45, 0.9),
    "mat_glass": ((0.70, 0.86, 0.95, 0.38), 0.12, 0.0),
    "mat_mirror": ((0.68, 0.78, 0.86, 1.0), 0.08, 0.08),
    "mat_paper_cream": ((0.91, 0.86, 0.74, 1.0), 0.90, 0.0),
    "mat_porcelain": ((0.94, 0.92, 0.88, 1.0), 0.35, 0.0),
    "mat_coffee": ((0.14, 0.07, 0.04, 1.0), 0.20, 0.0),
    "mat_conductor_navy": ((0.10, 0.15, 0.28, 1.0), 0.85, 0.0),
    "mat_label_red": ((0.76, 0.16, 0.16, 1.0), 0.82, 0.0),
    "mat_label_yellow": ((0.88, 0.70, 0.20, 1.0), 0.82, 0.0),
    "mat_label_cream": ((0.92, 0.88, 0.76, 1.0), 0.82, 0.0),
    "mat_copper": ((0.78, 0.42, 0.24, 1.0), 0.34, 0.0),
    "mat_water_glow": ((0.20, 0.76, 0.88, 0.78), 0.14, 0.45),
    "mat_frost_blue": ((0.30, 0.72, 0.96, 0.72), 0.14, 0.18),
    "mat_leaf_green": ((0.20, 0.52, 0.24, 1.0), 0.80, 0.0),
    "mat_terracotta": ((0.70, 0.34, 0.20, 1.0), 0.84, 0.0),
    "mat_tablecloth": ((0.94, 0.91, 0.85, 1.0), 0.88, 0.0),
    "mat_gold_glow": ((1.00, 0.84, 0.34, 1.0), 0.32, 0.65),
    "mat_chem_green": ((0.20, 0.82, 0.46, 0.86), 0.16, 0.45),
    "mat_chem_purple": ((0.56, 0.28, 0.84, 0.86), 0.16, 0.45),
    "mat_chem_blue": ((0.22, 0.56, 0.94, 0.86), 0.16, 0.45),
    "mat_chem_amber": ((0.94, 0.64, 0.20, 0.86), 0.16, 0.45),
    "mat_blueprint": ((0.14, 0.30, 0.58, 1.0), 0.82, 0.0),
    "mat_ivory": ((0.95, 0.93, 0.86, 1.0), 0.40, 0.0),
    "mat_ebony": ((0.08, 0.08, 0.10, 1.0), 0.45, 0.0),
    "mat_book_blue": ((0.16, 0.28, 0.52, 1.0), 0.82, 0.0),
    "mat_book_green": ((0.16, 0.40, 0.24, 1.0), 0.82, 0.0),
    # Countryside & railway exterior palette (gloomy midnight)
    "mat_ballast": ((0.22, 0.21, 0.22, 1.0), 0.95, 0.0),
    "mat_ballast_dark": ((0.14, 0.14, 0.16, 1.0), 0.96, 0.0),
    "mat_rail_steel": ((0.42, 0.45, 0.50, 1.0), 0.38, 0.0),
    "mat_night_ground": ((0.05, 0.08, 0.10, 1.0), 0.97, 0.0),
    "mat_night_grass": ((0.07, 0.13, 0.11, 1.0), 0.95, 0.0),
    "mat_night_hill": ((0.05, 0.08, 0.12, 1.0), 0.96, 0.0),
    "mat_night_hill_alt": ((0.06, 0.10, 0.15, 1.0), 0.96, 0.0),
    "mat_night_ridge": ((0.04, 0.06, 0.11, 1.0), 0.97, 0.0),
    "mat_crossing_red": ((0.60, 0.15, 0.14, 1.0), 0.82, 0.0),
    "mat_signal_green": ((0.22, 0.82, 0.42, 1.0), 0.38, 1.0),
    "mat_moon_glow": ((0.78, 0.84, 0.96, 1.0), 0.65, 0.45),
    "mat_carriage_roof": ((0.10, 0.11, 0.13, 1.0), 0.72, 0.0),
    "mat_dark_glass": ((0.03, 0.04, 0.07, 1.0), 0.18, 0.0),
}

METALLIC_MAP = {
    "mat_brass": 0.82,
    "mat_brass_aged": 0.70,
    "mat_copper": 0.80,
    "mat_iron_dark": 0.72,
    "mat_steel": 0.78,
    "mat_rail_steel": 0.80,
    "mat_mirror": 0.92,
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
        if "Metallic" in bsdf.inputs and name in METALLIC_MAP:
            bsdf.inputs["Metallic"].default_value = METALLIC_MAP[name]
        if "Alpha" in bsdf.inputs and color[3] < 0.99:
            bsdf.inputs["Alpha"].default_value = color[3]
            mat.blend_method = "BLEND" if hasattr(mat, "blend_method") else "OPAQUE"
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
