"""Procedural stylized human character generator with jointed limb parts."""

import bpy
import bmesh
from mathutils import Vector, Matrix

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
