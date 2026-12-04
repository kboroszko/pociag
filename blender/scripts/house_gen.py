"""Procedural stylized low-poly cottage generator for Blender."""

import bpy
import bmesh
from mathutils import Vector, Matrix

from mesh_utils import ensure_collection, make_mesh_object, join_objects


def _box_mesh(
    name: str,
    size: tuple[float, float, float],
    center: tuple[float, float, float],
    col: bpy.types.Collection,
    mat_name: str,
) -> bpy.types.Object:
    """Create a box mesh object with the given dimensions and center."""
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1.0)
    sx, sy, sz = size
    cx, cy, cz = center
    for v in bm.verts:
        v.co.x = v.co.x * sx + cx
        v.co.y = v.co.y * sy + cy
        v.co.z = v.co.z * sz + cz
    return make_mesh_object(name, bm, col, mat_name)


def generate_house() -> bpy.types.Object:
    """Generate a cozy miniature cottage facing -Y (Godot +Z) with origin at Z=0."""
    col = ensure_collection("Architecture")
    parts: list[bpy.types.Object] = []

    # 1. Stone foundation plinth (Z: 0.0 -> 0.26)
    parts.append(_box_mesh("House_Plinth", (2.90, 2.50, 0.26), (0.0, 0.0, 0.13), col, "mat_stone_dark"))

    # 2. Cream plaster main body (Z: 0.26 -> 1.96)
    parts.append(_box_mesh("House_Walls", (2.60, 2.20, 1.70), (0.0, 0.0, 1.11), col, "mat_wall_cream"))

    # 3. Corner timber beams
    for sx in (-1.28, 1.28):
        for sy in (-1.08, 1.08):
            parts.append(
                _box_mesh(
                    f"House_Beam_{sx}_{sy}",
                    (0.16, 0.16, 1.74),
                    (sx, sy, 1.13),
                    col,
                    "mat_wood",
                )
            )

    # 4. Pitched terracotta gable roof (gable ridge along X axis)
    bm_roof = bmesh.new()
    hx, hy = 1.56, 1.38
    z_eave = 1.90
    z_peak = 3.10
    thickness = 0.16

    # Outer & inner roof slopes
    v_fl_bot = bm_roof.verts.new((-hx, -hy, z_eave))
    v_fr_bot = bm_roof.verts.new((hx, -hy, z_eave))
    v_bl_bot = bm_roof.verts.new((-hx, hy, z_eave))
    v_br_bot = bm_roof.verts.new((hx, hy, z_eave))
    v_l_top = bm_roof.verts.new((-hx, 0.0, z_peak))
    v_r_top = bm_roof.verts.new((hx, 0.0, z_peak))

    v_fl_in = bm_roof.verts.new((-hx, -hy + 0.08, z_eave - thickness))
    v_fr_in = bm_roof.verts.new((hx, -hy + 0.08, z_eave - thickness))
    v_bl_in = bm_roof.verts.new((-hx, hy - 0.08, z_eave - thickness))
    v_br_in = bm_roof.verts.new((hx, hy - 0.08, z_eave - thickness))
    v_l_in = bm_roof.verts.new((-hx, 0.0, z_peak - thickness))
    v_r_in = bm_roof.verts.new((hx, 0.0, z_peak - thickness))

    # Top faces
    bm_roof.faces.new((v_fl_bot, v_fr_bot, v_r_top, v_l_top))
    bm_roof.faces.new((v_r_top, v_br_bot, v_bl_bot, v_l_top))
    # Underside faces
    bm_roof.faces.new((v_l_in, v_r_in, v_fr_in, v_fl_in))
    bm_roof.faces.new((v_l_in, v_bl_in, v_br_in, v_r_in))
    # Eave caps
    bm_roof.faces.new((v_fl_in, v_fr_in, v_fr_bot, v_fl_bot))
    bm_roof.faces.new((v_br_in, v_bl_in, v_bl_bot, v_br_bot))
    # Gable edge thickness caps
    bm_roof.faces.new((v_fl_bot, v_l_top, v_l_in, v_fl_in))
    bm_roof.faces.new((v_l_top, v_bl_bot, v_bl_in, v_l_in))
    bm_roof.faces.new((v_r_top, v_fr_bot, v_fr_in, v_r_in))
    bm_roof.faces.new((v_br_bot, v_r_top, v_r_in, v_br_in))

    parts.append(make_mesh_object("House_Roof", bm_roof, col, "mat_roof_terracotta"))

    # Cream gable wall triangles filling the roof ends
    bm_gable = bmesh.new()
    gx = 1.29
    gy = 1.09
    gz0 = 1.94
    gz1 = 2.94
    for sign_x in (-1.0, 1.0):
        va = bm_gable.verts.new((sign_x * gx, -gy, gz0))
        vb = bm_gable.verts.new((sign_x * gx, gy, gz0))
        vc = bm_gable.verts.new((sign_x * gx, 0.0, gz1))
        if sign_x > 0:
            bm_gable.faces.new((va, vb, vc))
        else:
            bm_gable.faces.new((vb, va, vc))
    parts.append(make_mesh_object("House_Gables", bm_gable, col, "mat_wall_cream"))

    # Roof ridge beam
    parts.append(_box_mesh("House_Ridge", (3.22, 0.16, 0.14), (0.0, 0.0, 3.10), col, "mat_wood_light"))

    # 5. Chimney
    parts.append(_box_mesh("House_Chimney", (0.44, 0.44, 1.15), (0.85, 0.45, 2.75), col, "mat_stone"))
    parts.append(_box_mesh("House_ChimneyCap", (0.54, 0.54, 0.12), (0.85, 0.45, 3.35), col, "mat_roof_terracotta"))

    # 6. Front Door (-Y face) + stone doorstep + porch awning
    parts.append(_box_mesh("House_DoorFrame", (0.76, 0.14, 1.16), (0.0, -1.12, 0.84), col, "mat_wood_light"))
    parts.append(_box_mesh("House_Door", (0.60, 0.16, 1.04), (0.0, -1.13, 0.78), col, "mat_wood"))
    parts.append(_box_mesh("House_Doorstep", (0.96, 0.45, 0.16), (0.0, -1.36, 0.08), col, "mat_stone"))
    parts.append(_box_mesh("House_Awning", (1.06, 0.52, 0.10), (0.0, -1.34, 1.52), col, "mat_roof_terracotta"))

    # 7. Glowing cozy windows (front flanks + sides)
    window_specs = [
        ("FrontLeft", (0.48, 0.12, 0.48), (-0.78, -1.11, 1.14)),
        ("FrontRight", (0.48, 0.12, 0.48), (0.78, -1.11, 1.14)),
        ("LeftSide", (0.12, 0.52, 0.52), (-1.31, 0.0, 1.14)),
        ("RightSide", (0.12, 0.52, 0.52), (1.31, 0.0, 1.14)),
    ]
    for wname, (wx, wy, wz), (cx, cy, cz) in window_specs:
        frame_size = (wx + (0.08 if wx > 0.2 else 0.0), wy + (0.08 if wy > 0.2 else 0.0), wz + 0.08)
        parts.append(_box_mesh(f"WinFrame_{wname}", frame_size, (cx, cy, cz), col, "mat_wood_light"))
        glow_pos = (
            cx + (-0.02 if cx < -1.0 else (0.02 if cx > 1.0 else 0.0)),
            cy + (-0.02 if cy < -1.0 else 0.0),
            cz,
        )
        parts.append(_box_mesh(f"WinGlow_{wname}", (wx, wy, wz), glow_pos, col, "mat_window_glow"))

    return join_objects(parts, "House", col)
