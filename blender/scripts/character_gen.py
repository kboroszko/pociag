"""Procedural stylized human character generator with jointed limb parts."""

import bpy
import bmesh
from mathutils import Vector, Matrix, Euler

from mesh_utils import ensure_collection, make_mesh_object, join_objects


def _make_part_box(
    name: str,
    size: tuple[float, float, float],
    local_center: tuple[float, float, float],
    col: bpy.types.Collection,
    mat_name: str,
) -> bpy.types.Object:
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1.0)
    sx, sy, sz = size
    cx, cy, cz = local_center
    for v in bm.verts:
        v.co.x = v.co.x * sx + cx
        v.co.y = v.co.y * sy + cy
        v.co.z = v.co.z * sz + cz
    return make_mesh_object(name, bm, col, mat_name)


def generate_character() -> list[bpy.types.Object]:
    """
    Generate a stylized low-poly character (~1.48m tall) facing -Y (Godot +Z).

    Returns 6 jointed objects: Body, Head, ArmLeft, ArmRight, LegLeft, LegRight.
    Each object's origin sits at its anatomical pivot for clean Godot animation.
    """
    col = ensure_collection("Character")

    # 1. Body (origin at hip/waist height Z=0.46)
    torso = _make_part_box("Body_Tunic", (0.42, 0.26, 0.52), (0.0, 0.0, 0.26), col, "mat_char_tunic")
    belt = _make_part_box("Body_Belt", (0.44, 0.28, 0.08), (0.0, 0.0, 0.06), col, "mat_char_boots")
    pack = _make_part_box("Body_Backpack", (0.30, 0.16, 0.34), (0.0, 0.18, 0.28), col, "mat_roof_terracotta")
    scarf = _make_part_box("Body_Scarf", (0.36, 0.28, 0.09), (0.0, -0.02, 0.51), col, "mat_flower_gold")
    body = join_objects([torso, belt, pack, scarf], "Body", col)
    body.location = (0.0, 0.0, 0.46)

    # 2. Head (origin at neck Z=1.02)
    bm_head = bmesh.new()
    bmesh.ops.create_icosphere(bm_head, subdivisions=1, radius=0.22)
    for v in bm_head.verts:
        v.co.x *= 0.96
        v.co.y *= 0.96
        v.co.z = v.co.z * 1.02 + 0.20
    head_base = make_mesh_object("Head_Skull", bm_head, col, "mat_char_skin")

    # Cute explorer cap / brimmed hat
    bm_hat = bmesh.new()
    bmesh.ops.create_cone(
        bm_hat,
        cap_ends=True,
        cap_tris=False,
        segments=10,
        radius1=0.31,
        radius2=0.28,
        depth=0.05,
        matrix=Matrix.Translation((0.0, 0.0, 0.34)),
    )
    hat_brim = make_mesh_object("Head_HatBrim", bm_hat, col, "mat_char_hat")

    bm_crown = bmesh.new()
    bmesh.ops.create_cone(
        bm_crown,
        cap_ends=True,
        cap_tris=False,
        segments=8,
        radius1=0.21,
        radius2=0.14,
        depth=0.18,
        matrix=Matrix.Translation((0.0, 0.0, 0.44)),
    )
    hat_crown = make_mesh_object("Head_HatCrown", bm_crown, col, "mat_char_hat")

    # Eyes on -Y face
    eye_l = _make_part_box("Head_EyeL", (0.045, 0.04, 0.055), (-0.075, -0.19, 0.21), col, "mat_char_pants")
    eye_r = _make_part_box("Head_EyeR", (0.045, 0.04, 0.055), (0.075, -0.19, 0.21), col, "mat_char_pants")

    head = join_objects([head_base, hat_brim, hat_crown, eye_l, eye_r], "Head", col)
    head.location = (0.0, 0.0, 1.02)

    # 3. Arms (origin at shoulders Z=0.94, extending downward)
    arms: list[bpy.types.Object] = []
    for side_name, x_pos in (("ArmLeft", -0.28), ("ArmRight", 0.28)):
        sleeve = _make_part_box(f"{side_name}_Sleeve", (0.13, 0.13, 0.30), (0.0, 0.0, -0.15), col, "mat_char_tunic")
        hand = _make_part_box(f"{side_name}_Hand", (0.11, 0.11, 0.11), (0.0, 0.0, -0.34), col, "mat_char_skin")
        arm = join_objects([sleeve, hand], side_name, col)
        arm.location = (x_pos, 0.0, 0.94)
        arms.append(arm)

    # 4. Legs (origin at hips Z=0.46, extending down to Z=0.0)
    legs: list[bpy.types.Object] = []
    for side_name, x_pos in (("LegLeft", -0.11), ("LegRight", 0.11)):
        pant = _make_part_box(f"{side_name}_Pant", (0.15, 0.16, 0.32), (0.0, 0.0, -0.16), col, "mat_char_pants")
        boot = _make_part_box(f"{side_name}_Boot", (0.16, 0.22, 0.14), (0.0, -0.03, -0.39), col, "mat_char_boots")
        leg = join_objects([pant, boot], side_name, col)
        leg.location = (x_pos, 0.0, 0.46)
        legs.append(leg)

    return [body, head, *arms, *legs]


def _make_part_box_rot(
    name: str,
    size: tuple[float, float, float],
    local_center: tuple[float, float, float],
    rot_euler: tuple[float, float, float],
    col: bpy.types.Collection,
    mat_name: str,
) -> bpy.types.Object:
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1.0)
    sx, sy, sz = size
    rot_m = Euler(rot_euler, "XYZ").to_matrix().to_4x4()
    for v in bm.verts:
        p = Vector((v.co.x * sx, v.co.y * sy, v.co.z * sz))
        p = rot_m @ p
        v.co = p + Vector(local_center)
    return make_mesh_object(name, bm, col, mat_name)


def generate_mitch() -> list[bpy.types.Object]:
    """
    Generate Mitch (~1.48m tall) facing -Y (Godot +Z):
    no hat, brown fuzzy hair, distressed face, and torn white coat.
    Returns 6 jointed objects: Body, Head, ArmLeft, ArmRight, LegLeft, LegRight.
    """
    col = ensure_collection("Mitch")

    # 1. Body (origin at hip/waist height Z=0.46) — torn white coat over dark shirt
    shirt = _make_part_box("Mitch_Shirt", (0.38, 0.24, 0.50), (0.0, -0.01, 0.26), col, "mat_mitch_shirt")
    coat_back = _make_part_box("Mitch_CoatBack", (0.43, 0.16, 0.50), (0.0, 0.06, 0.26), col, "mat_mitch_coat")
    coat_l = _make_part_box("Mitch_CoatLeft", (0.16, 0.27, 0.48), (-0.14, 0.0, 0.26), col, "mat_mitch_coat")
    coat_r = _make_part_box("Mitch_CoatRight", (0.16, 0.27, 0.48), (0.14, 0.0, 0.26), col, "mat_mitch_coat")
    lapel_l = _make_part_box_rot("Mitch_LapelL", (0.09, 0.05, 0.20), (-0.11, -0.14, 0.41), (0.10, 0.24, 0.0), col, "mat_mitch_coat")
    lapel_r = _make_part_box_rot("Mitch_LapelR", (0.09, 0.05, 0.20), (0.11, -0.14, 0.41), (0.10, -0.24, 0.0), col, "mat_mitch_coat")
    # Torn jagged coat tails & scuff/tear patches
    tail_l = _make_part_box_rot("Mitch_TailL", (0.14, 0.14, 0.16), (-0.14, 0.04, 0.01), (0.12, -0.14, 0.0), col, "mat_mitch_coat")
    tail_c = _make_part_box_rot("Mitch_TailC", (0.11, 0.10, 0.12), (0.02, 0.10, 0.02), (-0.08, 0.16, 0.0), col, "mat_mitch_tear")
    tail_r = _make_part_box_rot("Mitch_TailR", (0.13, 0.14, 0.15), (0.15, 0.02, 0.00), (0.05, 0.18, 0.0), col, "mat_mitch_coat")
    tear_patch = _make_part_box_rot("Mitch_TearPatch", (0.11, 0.04, 0.09), (0.12, -0.13, 0.19), (0.0, 0.28, 0.0), col, "mat_mitch_tear")
    belt = _make_part_box("Mitch_Belt", (0.42, 0.26, 0.06), (0.0, 0.0, 0.08), col, "mat_char_boots")
    body = join_objects(
        [shirt, coat_back, coat_l, coat_r, lapel_l, lapel_r, tail_l, tail_c, tail_r, tear_patch, belt],
        "Mitch_Body",
        col,
    )
    body.location = (0.0, 0.0, 0.46)

    # 2. Head (origin at neck Z=1.02) — no hat, brown fuzzy hair, distressed face
    bm_head = bmesh.new()
    bmesh.ops.create_icosphere(bm_head, subdivisions=2, radius=0.215)
    for v in bm_head.verts:
        v.co.x *= 0.94
        v.co.y *= 0.96
        v.co.z = v.co.z * 1.03 + 0.20
    head_base = make_mesh_object("Mitch_Skull", bm_head, col, "mat_char_skin")

    head_parts: list[bpy.types.Object] = [head_base]

    # Fuzzy brown hair tufts (layered icospheres for a messy, ruffled silhouette)
    tuft_specs = [
        ((0.0, 0.02, 0.35), (0.21, 0.21, 0.13)),
        ((-0.11, -0.02, 0.38), (0.11, 0.11, 0.09)),
        ((0.10, -0.01, 0.39), (0.11, 0.10, 0.09)),
        ((0.0, 0.05, 0.42), (0.12, 0.11, 0.09)),
        ((-0.04, -0.12, 0.36), (0.10, 0.09, 0.07)),
        ((0.07, -0.13, 0.35), (0.09, 0.08, 0.06)),
        ((-0.17, 0.03, 0.29), (0.08, 0.11, 0.11)),
        ((0.17, 0.03, 0.29), (0.08, 0.11, 0.11)),
        ((0.0, 0.16, 0.27), (0.18, 0.09, 0.14)),
        ((-0.11, 0.14, 0.24), (0.10, 0.09, 0.12)),
        ((0.11, 0.14, 0.24), (0.10, 0.09, 0.12)),
    ]
    for idx, (pos, scale) in enumerate(tuft_specs):
        bm_t = bmesh.new()
        bmesh.ops.create_icosphere(bm_t, subdivisions=1, radius=1.0)
        for v in bm_t.verts:
            v.co.x = v.co.x * scale[0] + pos[0]
            v.co.y = v.co.y * scale[1] + pos[1]
            v.co.z = v.co.z * scale[2] + pos[2]
        head_parts.append(make_mesh_object(f"Mitch_Hair_{idx}", bm_t, col, "mat_mitch_hair"))

    # Distressed face: wide eyes with sclera, pupils, dark under-eye bags, furrowed brows, tense mouth
    head_parts.extend([
        _make_part_box("Mitch_ScleraL", (0.065, 0.03, 0.055), (-0.075, -0.192, 0.215), col, "mat_ivory"),
        _make_part_box("Mitch_ScleraR", (0.065, 0.03, 0.055), (0.075, -0.192, 0.215), col, "mat_ivory"),
        _make_part_box("Mitch_PupilL", (0.030, 0.025, 0.034), (-0.072, -0.205, 0.212), col, "mat_ebony"),
        _make_part_box("Mitch_PupilR", (0.030, 0.025, 0.034), (0.072, -0.205, 0.212), col, "mat_ebony"),
        _make_part_box("Mitch_BagL", (0.068, 0.025, 0.020), (-0.075, -0.195, 0.178), col, "mat_mitch_shadow"),
        _make_part_box("Mitch_BagR", (0.068, 0.025, 0.020), (0.075, -0.195, 0.178), col, "mat_mitch_shadow"),
        _make_part_box_rot("Mitch_BrowL", (0.078, 0.03, 0.020), (-0.078, -0.200, 0.262), (0.0, -0.28, 0.0), col, "mat_mitch_hair"),
        _make_part_box_rot("Mitch_BrowR", (0.078, 0.03, 0.020), (0.078, -0.200, 0.262), (0.0, 0.28, 0.0), col, "mat_mitch_hair"),
        _make_part_box("Mitch_Nose", (0.034, 0.045, 0.045), (0.0, -0.212, 0.175), col, "mat_char_skin"),
        _make_part_box("Mitch_Mouth", (0.076, 0.03, 0.032), (0.0, -0.195, 0.112), col, "mat_ebony"),
    ])

    head = join_objects(head_parts, "Mitch_Head", col)
    head.location = (0.0, 0.0, 1.02)

    # 3. Arms (origin at shoulders Z=0.94) — torn white coat sleeves
    arms: list[bpy.types.Object] = []
    for side_name, x_pos in (("Mitch_ArmLeft", -0.28), ("Mitch_ArmRight", 0.28)):
        sleeve = _make_part_box(f"{side_name}_Sleeve", (0.135, 0.135, 0.29), (0.0, 0.0, -0.145), col, "mat_mitch_coat")
        cuff_tear = _make_part_box(f"{side_name}_Tear", (0.14, 0.14, 0.045), (0.0, 0.0, -0.27), col, "mat_mitch_tear")
        hand = _make_part_box(f"{side_name}_Hand", (0.105, 0.105, 0.11), (0.0, 0.0, -0.34), col, "mat_char_skin")
        arm = join_objects([sleeve, cuff_tear, hand], side_name, col)
        arm.location = (x_pos, 0.0, 0.94)
        arms.append(arm)

    # 4. Legs (origin at hips Z=0.46)
    legs: list[bpy.types.Object] = []
    for side_name, x_pos in (("Mitch_LegLeft", -0.11), ("Mitch_LegRight", 0.11)):
        pant = _make_part_box(f"{side_name}_Pant", (0.145, 0.155, 0.32), (0.0, 0.0, -0.16), col, "mat_char_pants")
        boot = _make_part_box(f"{side_name}_Boot", (0.155, 0.215, 0.14), (0.0, -0.03, -0.39), col, "mat_char_boots")
        leg = join_objects([pant, boot], side_name, col)
        leg.location = (x_pos, 0.0, 0.46)
        legs.append(leg)

    return [body, head, *arms, *legs]
