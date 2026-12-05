"""Procedural stylized low-poly countryside & railway assets for Blender."""

import math
import random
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


def generate_rail_track_segment(length: float = 6.0) -> bpy.types.Object:
    """Create a seamless 6m railway ballast, sleeper, and steel rail segment (rail top at Z=0.14)."""
    col = ensure_collection("Countryside")
    parts: list[bpy.types.Object] = []
    hx = length * 0.5

    # 1. Trapezoidal gravel ballast bed
    bm_bal = bmesh.new()
    segs_x = 6
    profile = [
        (-2.60, -0.24),
        (-1.85, 0.00),
        (1.85, 0.00),
        (2.60, -0.24),
    ]
    rows: list[list[bmesh.types.BMVert]] = []
    for ix in range(segs_x + 1):
        px = -hx + length * (ix / segs_x)
        row = []
        for py, pz in profile:
            jitter_z = 0.0
            if 0 < ix < segs_x and abs(py) > 1.9:
                jitter_z = 0.02 * math.sin(ix * 2.1 + py)
            row.append(bm_bal.verts.new((px, py, pz + jitter_z)))
        rows.append(row)

    for ix in range(segs_x):
        r0 = rows[ix]
        r1 = rows[ix + 1]
        for j in range(len(profile) - 1):
            bm_bal.faces.new((r0[j], r1[j], r1[j + 1], r0[j + 1]))

    parts.append(make_mesh_object("Track_Ballast", bm_bal, col, "mat_ballast"))

    # Subtle grass shoulder strips outside ballast
    for side_tag, y_mid in (("Front", -3.4), ("Back", 3.4)):
        parts.append(_box_mesh(f"Track_Verge_{side_tag}", (length, 1.8, 0.14), (0.0, y_mid, -0.22), col, "mat_grass"))

    # 2. Wooden railway sleepers
    sleeper_count = 8
    for i in range(sleeper_count):
        sx = -hx + (i + 0.5) * (length / sleeper_count)
        parts.append(_box_mesh(f"Sleeper_{i}", (0.24, 3.30, 0.09), (sx, 0.0, 0.03), col, "mat_wood"))

    # 3. Dual steel rails (at Y = +-1.35 in Blender -> Z = +-1.35 in Godot)
    for r_tag, ry in (("L", 1.35), ("R", -1.35)):
        parts.append(_box_mesh(f"RailBase_{r_tag}", (length, 0.14, 0.03), (0.0, ry, 0.085), col, "mat_iron_dark"))
        parts.append(_box_mesh(f"RailHead_{r_tag}", (length, 0.08, 0.06), (0.0, ry, 0.125), col, "mat_rail_steel"))

    return join_objects(parts, "RailTrackSegment", col)


def generate_terrain_fg_chunk(length: float = 10.0, seed: int = 501) -> bpy.types.Object:
    """Create a seamless 10m foreground countryside terrain strip flanking the railway."""
    col = ensure_collection("Countryside")
    parts: list[bpy.types.Object] = []
    hx = length * 0.5
    segs_x = 8
    rng = random.Random(seed)

    # Periodic along X via sin/cos of 2*pi*x/length so adjacent tiles match identically.
    # Triangulated with organic interior vertex jitter for a clean faceted low-poly meadow (no checkerboard).
    def build_strip(name: str, y_vals: list[float], base_heights: list[float], amp: float, mat_name: str) -> None:
        bm = bmesh.new()
        verts_grid: list[list[bmesh.types.BMVert]] = []
        for ix in range(segs_x + 1):
            t = ix / segs_x
            px = -hx + length * t
            phase = 2.0 * math.pi * t
            is_seam = (ix == 0 or ix == segs_x)
            row: list[bmesh.types.BMVert] = []
            for iy, (py, bz) in enumerate(zip(y_vals, base_heights)):
                wave = amp * math.sin(phase + iy * 0.8 + seed * 0.1) * (0.0 if iy == 0 else 1.0)
                if iy == len(y_vals) - 1:
                    wave *= 0.25
                jx = 0.0 if is_seam else rng.uniform(-0.22, 0.22)
                jy = 0.0 if (iy == 0 or iy == len(y_vals) - 1) else rng.uniform(-0.18, 0.18)
                jz = 0.0 if (is_seam or iy == 0) else rng.uniform(-0.04, 0.04)
                row.append(bm.verts.new((px + jx, py + jy, bz + wave + jz)))
            verts_grid.append(row)

        for ix in range(segs_x):
            for iy in range(len(y_vals) - 1):
                v00 = verts_grid[ix][iy]
                v10 = verts_grid[ix + 1][iy]
                v11 = verts_grid[ix + 1][iy + 1]
                v01 = verts_grid[ix][iy + 1]
                if (ix + iy) % 2 == 0:
                    bm.faces.new((v00, v10, v11))
                    bm.faces.new((v00, v11, v01))
                else:
                    bm.faces.new((v00, v10, v01))
                    bm.faces.new((v10, v11, v01))

        parts.append(make_mesh_object(name, bm, col, mat_name))

    # Back meadow strip (visible through windows & behind carriage): Y = 2.2 .. 7.1
    build_strip(
        "FG_BackMeadow",
        [2.2, 3.6, 5.1, 6.4, 7.2],
        [-0.22, -0.06, 0.14, 0.02, -1.85],
        0.13,
        "mat_grass",
    )

    # Front embankment strip (fills lower screen corners in front of train): Y = -2.2 .. -12.8
    build_strip(
        "FG_FrontMeadow",
        [-12.8, -9.2, -5.8, -3.5, -2.2],
        [-1.35, -0.52, -0.34, -0.25, -0.22],
        0.10,
        "mat_grass",
    )

    return join_objects(parts, "TerrainFGChunk", col)


def generate_telegraph_pole(wire_span: float = 10.0) -> bpy.types.Object:
    """Create a wooden railway telegraph pole with insulators and seamless 10m catenary wires."""
    col = ensure_collection("Countryside")
    parts: list[bpy.types.Object] = []

    # Main vertical pole
    bm_pole = bmesh.new()
    bmesh.ops.create_cone(
        bm_pole,
        cap_ends=True,
        cap_tris=False,
        segments=7,
        radius1=0.11,
        radius2=0.07,
        depth=3.70,
        matrix=Matrix.Translation((0.0, 0.0, 1.85)),
    )
    parts.append(make_mesh_object("Pole_Shaft", bm_pole, col, "mat_wood"))

    # Angled diagonal brace
    bm_brace = bmesh.new()
    bmesh.ops.create_cube(bm_brace, size=1.0)
    rot_b = Matrix.Rotation(math.radians(22.0), 4, "X")
    for v in bm_brace.verts:
        v.co.x *= 0.08
        v.co.y *= 0.08
        v.co.z *= 1.35
        v.co = rot_b @ v.co + Vector((0.0, -0.24, 0.62))
    parts.append(make_mesh_object("Pole_Brace", bm_brace, col, "mat_wood_light"))

    # Horizontal crossarm + ceramic insulators
    parts.append(_box_mesh("Pole_Crossarm", (0.10, 1.12, 0.10), (0.0, 0.0, 3.32), col, "mat_wood_light"))
    wire_ys = (-0.42, 0.42)
    for idx, wy in enumerate(wire_ys):
        parts.append(_box_mesh(f"Pole_Insulator_{idx}", (0.07, 0.07, 0.11), (0.0, wy, 3.41), col, "mat_ceramic"))

    # Seamless catenary wires spanning [-wire_span/2, +wire_span/2]
    hx = wire_span * 0.5
    wire_segs = 8
    sag = 0.28
    wire_r = 0.018
    for idx, wy in enumerate(wire_ys):
        bm_w = bmesh.new()
        rings: list[list[bmesh.types.BMVert]] = []
        for s in range(wire_segs + 1):
            t = s / wire_segs
            px = -hx + wire_span * t
            pz = 3.44 - sag * 4.0 * t * (1.0 - t)
            ring = [
                bm_w.verts.new((px, wy - wire_r, pz - wire_r)),
                bm_w.verts.new((px, wy + wire_r, pz - wire_r)),
                bm_w.verts.new((px, wy + wire_r, pz + wire_r)),
                bm_w.verts.new((px, wy - wire_r, pz + wire_r)),
            ]
            rings.append(ring)
        for s in range(wire_segs):
            r0 = rings[s]
            r1 = rings[s + 1]
            for k in range(4):
                nk = (k + 1) % 4
                bm_w.faces.new((r0[k], r1[k], r1[nk], r0[nk]))
        parts.append(make_mesh_object(f"Pole_Wire_{idx}", bm_w, col, "mat_wire"))

    return join_objects(parts, "TelegraphPole", col)


def generate_bush_cluster(seed: int = 502) -> bpy.types.Object:
    """Create a low-poly multi-puff countryside shrub with subtle blossoms."""
    col = ensure_collection("Countryside")
    rng = random.Random(seed)
    parts: list[bpy.types.Object] = []

    puffs = [
        (Vector((0.0, 0.0, 0.36)), 0.48, "mat_grass"),
        (Vector((0.34, 0.14, 0.28)), 0.34, "mat_grass_dark"),
        (Vector((-0.32, -0.10, 0.30)), 0.36, "mat_grass_light"),
        (Vector((0.06, -0.24, 0.26)), 0.30, "mat_grass"),
    ]
    for idx, (offset, rad, mat_name) in enumerate(puffs):
        bm = bmesh.new()
        bmesh.ops.create_icosphere(bm, subdivisions=1, radius=rad)
        for v in bm.verts:
            v.co.x *= rng.uniform(0.90, 1.12)
            v.co.y *= rng.uniform(0.90, 1.12)
            v.co.z *= 0.80
            v.co += offset
            if v.co.z < 0.0:
                v.co.z = 0.0
        parts.append(make_mesh_object(f"Bush_Puff_{idx}", bm, col, mat_name))

    return join_objects(parts, "BushCluster", col)


def generate_midground_hills(length: float = 14.0, seed: int = 503) -> bpy.types.Object:
    """Create a seamless 14m rolling green hillside chunk for the midground parallax layer."""
    col = ensure_collection("Countryside")
    parts: list[bpy.types.Object] = []
    hx = length * 0.5
    segs_x = 10
    y_vals = [-6.8, -5.0, -2.4, 0.0, 2.5, 4.8, 6.6]
    rng = random.Random(seed)

    bm = bmesh.new()
    grid: list[list[bmesh.types.BMVert]] = []

    for ix in range(segs_x + 1):
        t = ix / segs_x
        px = -hx + length * t
        phase = 2.0 * math.pi * t
        is_seam = (ix == 0 or ix == segs_x)
        row: list[bmesh.types.BMVert] = []
        for iy, py in enumerate(y_vals):
            if iy == 0 or iy == len(y_vals) - 1:
                pz = -3.4
            else:
                ridge_y = math.sin((iy / (len(y_vals) - 1)) * math.pi)
                hill_wave = 0.85 * math.sin(phase + seed * 0.3) + 0.45 * math.cos(2.0 * phase + iy * 0.7)
                back_lift = 1.10 if py > 1.5 else (0.45 if py > -1.5 else 0.0)
                pz = max(0.0, ridge_y * (0.80 + hill_wave * 0.55) + back_lift)
            jx = 0.0 if is_seam else rng.uniform(-0.22, 0.22)
            jy = 0.0 if (iy == 0 or iy == len(y_vals) - 1) else rng.uniform(-0.18, 0.18)
            row.append(bm.verts.new((px + jx, py + jy, pz)))
        grid.append(row)

    for ix in range(segs_x):
        for iy in range(len(y_vals) - 1):
            v00 = grid[ix][iy]
            v10 = grid[ix + 1][iy]
            v11 = grid[ix + 1][iy + 1]
            v01 = grid[ix][iy + 1]
            if (ix + iy) % 2 == 0:
                bm.faces.new((v00, v10, v11))
                bm.faces.new((v00, v11, v01))
            else:
                bm.faces.new((v00, v10, v01))
                bm.faces.new((v10, v11, v01))

    parts.append(make_mesh_object("MidHills", bm, col, "mat_hill_mid"))
    return join_objects(parts, "MidgroundHills", col)


def generate_farm_field_patch(seed: int = 504) -> bpy.types.Object:
    """Create a stylized plowed/golden wheat farm field with wooden stakes and hay bales."""
    col = ensure_collection("Countryside")
    parts: list[bpy.types.Object] = []

    # Base tilled earth bed
    parts.append(_box_mesh("Field_Soil", (5.4, 3.8, 0.16), (0.0, 0.0, 0.08), col, "mat_field_plowed"))

    # Alternating crop ridges (golden wheat)
    for row_idx in range(6):
        ry = -1.35 + row_idx * 0.54
        parts.append(_box_mesh(f"Field_Crop_{row_idx}", (4.9, 0.30, 0.18), (0.0, ry, 0.22), col, "mat_field_gold"))

    # Two low-poly hay bales at one corner
    for b_idx, (bx, by, bz) in enumerate(((1.85, -1.25, 0.34), (1.30, -1.35, 0.34))):
        bm_hay = bmesh.new()
        bmesh.ops.create_cone(
            bm_hay,
            cap_ends=True,
            cap_tris=False,
            segments=8,
            radius1=0.28,
            radius2=0.28,
            depth=0.46,
            matrix=Matrix.Translation((bx, by, bz)) @ Matrix.Rotation(math.pi * 0.5, 4, "Y"),
        )
        parts.append(make_mesh_object(f"Field_Hay_{b_idx}", bm_hay, col, "mat_hay"))

    return join_objects(parts, "FarmFieldPatch", col)


def generate_barn() -> bpy.types.Object:
    """Create a low-poly red wooden barn with cream trim and side grain silo."""
    col = ensure_collection("Countryside")
    parts: list[bpy.types.Object] = []

    # Foundation + red body
    parts.append(_box_mesh("Barn_Plinth", (2.80, 2.20, 0.22), (0.0, 0.0, 0.11), col, "mat_stone_dark"))
    parts.append(_box_mesh("Barn_Body", (2.60, 2.00, 1.55), (0.0, 0.0, 0.995), col, "mat_barn_red"))

    # Cream cross-braced barn doors facing -Y (Godot +Z)
    parts.append(_box_mesh("Barn_DoorFrame", (0.96, 0.10, 1.12), (0.0, -1.02, 0.78), col, "mat_wall_cream"))
    parts.append(_box_mesh("Barn_DoorInner", (0.80, 0.12, 0.98), (0.0, -1.03, 0.72), col, "mat_wood"))
    parts.append(_box_mesh("Barn_LoftDoor", (0.52, 0.10, 0.48), (0.0, -1.02, 1.55), col, "mat_wall_cream"))

    # Pitched roof
    bm_roof = bmesh.new()
    hx, hy = 1.48, 1.22
    ze, zp = 1.75, 2.82
    v0 = bm_roof.verts.new((-hx, -hy, ze))
    v1 = bm_roof.verts.new((hx, -hy, ze))
    v2 = bm_roof.verts.new((hx, hy, ze))
    v3 = bm_roof.verts.new((-hx, hy, ze))
    vt0 = bm_roof.verts.new((-hx, 0.0, zp))
    vt1 = bm_roof.verts.new((hx, 0.0, zp))
    bm_roof.faces.new((v0, v1, vt1, vt0))
    bm_roof.faces.new((vt0, vt1, v2, v3))
    bm_roof.faces.new((v0, vt0, v3))
    bm_roof.faces.new((v1, v2, vt1))
    bm_roof.faces.new((v0, v3, v2, v1))
    parts.append(make_mesh_object("Barn_Roof", bm_roof, col, "mat_wood_light"))

    # Attached cylindrical silo
    bm_silo = bmesh.new()
    bmesh.ops.create_cone(
        bm_silo,
        cap_ends=True,
        cap_tris=False,
        segments=8,
        radius1=0.52,
        radius2=0.50,
        depth=2.55,
        matrix=Matrix.Translation((1.65, 0.35, 1.275)),
    )
    parts.append(make_mesh_object("Barn_Silo", bm_silo, col, "mat_wall_cream"))

    bm_cap = bmesh.new()
    bmesh.ops.create_cone(
        bm_cap,
        cap_ends=True,
        cap_tris=False,
        segments=8,
        radius1=0.58,
        radius2=0.05,
        depth=0.68,
        matrix=Matrix.Translation((1.65, 0.35, 2.86)),
    )
    parts.append(make_mesh_object("Barn_SiloCap", bm_cap, col, "mat_roof_terracotta"))

    return join_objects(parts, "Barn", col)


def generate_mountain_range(length: float = 22.0, seed: int = 505) -> bpy.types.Object:
    """Create a seamless 22m low-poly snow-capped alpine mountain range."""
    col = ensure_collection("Countryside")
    parts: list[bpy.types.Object] = []
    hx = length * 0.5

    # Continuous base ridge (seamless at X = +-hx)
    segs_x = 12
    y_vals = [-4.2, -1.6, 0.6, 3.2, 5.2]
    bm_rock = bmesh.new()
    bm_shadow = bmesh.new()
    grid: list[list[tuple[float, float, float]]] = []

    for ix in range(segs_x + 1):
        t = ix / segs_x
        px = -hx + length * t
        phase = 2.0 * math.pi * t
        row: list[tuple[float, float, float]] = []
        for iy, py in enumerate(y_vals):
            if iy == 0 or iy == len(y_vals) - 1:
                pz = -3.8
            elif iy == 2:
                pz = 2.6 + 1.25 * math.sin(phase) + 0.85 * math.cos(2.0 * phase + 0.6)
            else:
                pz = 1.25 + 0.65 * math.sin(phase + iy)
            row.append((px, py, pz))
        grid.append(row)

    for ix in range(segs_x):
        for iy in range(len(y_vals) - 1):
            p00 = grid[ix][iy]
            p10 = grid[ix + 1][iy]
            p11 = grid[ix + 1][iy + 1]
            p01 = grid[ix][iy + 1]
            target_bm = bm_rock if iy < 2 else bm_shadow
            v0 = target_bm.verts.new(p00)
            v1 = target_bm.verts.new(p10)
            v2 = target_bm.verts.new(p11)
            v3 = target_bm.verts.new(p01)
            target_bm.faces.new((v0, v1, v2, v3))

    parts.append(make_mesh_object("Mtn_RidgeSun", bm_rock, col, "mat_mountain"))
    parts.append(make_mesh_object("Mtn_RidgeShade", bm_shadow, col, "mat_mountain_shadow"))

    # Distinct angular alpine peaks with snow caps (kept strictly inside [-hx+2, hx-2] so seams stay flat)
    peaks = [
        (-6.2, 0.5, 4.4, 5.4),
        (0.4, 1.0, 5.2, 6.8),
        (6.8, 0.2, 4.1, 4.9),
    ]
    for p_idx, (cx, cy, rad, h) in enumerate(peaks):
        base_z = 1.6
        snow_split = 0.62
        # Lower mountain pyramid
        bm_low = bmesh.new()
        bmesh.ops.create_cone(
            bm_low,
            cap_ends=True,
            cap_tris=False,
            segments=6,
            radius1=rad,
            radius2=rad * (1.0 - snow_split),
            depth=h * snow_split,
            matrix=Matrix.Translation((cx, cy, base_z + h * snow_split * 0.5)) @ Matrix.Rotation(p_idx * 0.4, 4, "Z"),
        )
        parts.append(make_mesh_object(f"Mtn_PeakLow_{p_idx}", bm_low, col, "mat_mountain" if p_idx % 2 == 0 else "mat_mountain_shadow"))

        # Snow cap cone
        bm_snow = bmesh.new()
        bmesh.ops.create_cone(
            bm_snow,
            cap_ends=True,
            cap_tris=False,
            segments=6,
            radius1=rad * (1.0 - snow_split) * 1.04,
            radius2=0.05,
            depth=h * (1.0 - snow_split) + 0.15,
            matrix=Matrix.Translation((cx, cy, base_z + h * snow_split + h * (1.0 - snow_split) * 0.5)) @ Matrix.Rotation(p_idx * 0.4, 4, "Z"),
        )
        parts.append(make_mesh_object(f"Mtn_Snow_{p_idx}", bm_snow, col, "mat_snow"))

    return join_objects(parts, "MountainRange", col)


def generate_cloud_cluster(seed: int = 506) -> bpy.types.Object:
    """Create a puffy stylized low-poly cloud cluster."""
    col = ensure_collection("Countryside")
    rng = random.Random(seed)
    parts: list[bpy.types.Object] = []

    puffs = [
        (Vector((0.0, 0.0, 0.35)), 1.05),
        (Vector((-1.05, 0.10, 0.18)), 0.78),
        (Vector((1.02, -0.08, 0.22)), 0.82),
        (Vector((-0.45, -0.18, 0.62)), 0.72),
        (Vector((0.48, 0.15, 0.56)), 0.68),
    ]
    for idx, (offset, rad) in enumerate(puffs):
        bm = bmesh.new()
        bmesh.ops.create_icosphere(bm, subdivisions=1, radius=rad)
        for v in bm.verts:
            v.co.x *= rng.uniform(0.95, 1.12)
            v.co.y *= rng.uniform(0.85, 1.05)
            v.co.z *= 0.62
            v.co += offset
            if v.co.z < -0.15:
                v.co.z = -0.15
        parts.append(make_mesh_object(f"Cloud_Puff_{idx}", bm, col, "mat_cloud"))

    return join_objects(parts, "CloudCluster", col)
