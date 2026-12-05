"""Procedural stylized low-poly night railway & minimal exterior assets for Blender."""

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
    rot_z: float = 0.0,
) -> bpy.types.Object:
    """Create a box mesh object with the given dimensions, center, and optional Z rotation."""
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1.0)
    sx, sy, sz = size
    cx, cy, cz = center
    rot = Matrix.Rotation(rot_z, 4, "Z") if rot_z != 0.0 else None
    for v in bm.verts:
        v.co.x *= sx
        v.co.y *= sy
        v.co.z *= sz
        if rot is not None:
            v.co = rot @ v.co
        v.co.x += cx
        v.co.y += cy
        v.co.z += cz
    return make_mesh_object(name, bm, col, mat_name)


def generate_rail_track_segment(length: float = 6.0) -> bpy.types.Object:
    """Create a seamless 6m railway ballast, sleeper, and steel rail segment (rail top at Z=0.155)."""
    col = ensure_collection("Countryside")
    parts: list[bpy.types.Object] = []
    hx = length * 0.5

    # 1. Trapezoidal gravel ballast bed
    bm_bal = bmesh.new()
    segs_x = 6
    profile = [
        (-2.55, -0.24),
        (-1.85, 0.00),
        (1.85, 0.00),
        (2.55, -0.24),
    ]
    rows: list[list[bmesh.types.BMVert]] = []
    for ix in range(segs_x + 1):
        px = -hx + length * (ix / segs_x)
        row = []
        for py, pz in profile:
            jitter_z = 0.0
            if 0 < ix < segs_x and abs(py) > 1.9:
                jitter_z = 0.018 * math.sin(ix * 2.1 + py)
            row.append(bm_bal.verts.new((px, py, pz + jitter_z)))
        rows.append(row)

    for ix in range(segs_x):
        r0 = rows[ix]
        r1 = rows[ix + 1]
        for j in range(len(profile) - 1):
            bm_bal.faces.new((r0[j], r1[j], r1[j + 1], r0[j + 1]))

    parts.append(make_mesh_object("Track_Ballast", bm_bal, col, "mat_ballast"))

    # Subtle dark grassy shoulder strips flanking ballast
    for side_tag, y_mid in (("Front", -3.35), ("Back", 3.35)):
        parts.append(_box_mesh(f"Track_Verge_{side_tag}", (length, 1.7, 0.14), (0.0, y_mid, -0.23), col, "mat_night_grass"))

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
    """Create a seamless 10m dark night ground strip flanking the railway embankment."""
    col = ensure_collection("Countryside")
    parts: list[bpy.types.Object] = []
    hx = length * 0.5
    segs_x = 6
    rng = random.Random(seed)

    def build_flat_strip(name: str, y_vals: list[float], base_heights: list[float], mat_name: str) -> None:
        bm = bmesh.new()
        verts_grid: list[list[bmesh.types.BMVert]] = []
        for ix in range(segs_x + 1):
            t = ix / segs_x
            px = -hx + length * t
            is_seam = (ix == 0 or ix == segs_x)
            row: list[bmesh.types.BMVert] = []
            for iy, (py, bz) in enumerate(zip(y_vals, base_heights)):
                jx = 0.0 if is_seam else rng.uniform(-0.18, 0.18)
                jz = 0.0 if (is_seam or iy == 0) else rng.uniform(-0.02, 0.02)
                row.append(bm.verts.new((px + jx, py, bz + jz)))
            verts_grid.append(row)

        for ix in range(segs_x):
            for iy in range(len(y_vals) - 1):
                v00 = verts_grid[ix][iy]
                v10 = verts_grid[ix + 1][iy]
                v11 = verts_grid[ix + 1][iy + 1]
                v01 = verts_grid[ix][iy + 1]
                bm.faces.new((v00, v10, v11))
                bm.faces.new((v00, v11, v01))

        parts.append(make_mesh_object(name, bm, col, mat_name))

    # Subtle dark ground on back & front sides so tracks don't float in an empty void
    build_flat_strip("NightGround_Back", [2.2, 5.2, 10.5, 18.0], [-0.24, -0.22, -0.26, -0.35], "mat_night_ground")
    build_flat_strip("NightGround_Front", [-14.0, -8.5, -4.6, -2.2], [-0.36, -0.28, -0.24, -0.24], "mat_night_ground")

    return join_objects(parts, "TerrainFGChunk", col)


def generate_bush_cluster(seed: int = 502) -> bpy.types.Object:
    """Create a low-poly dark-foliage night shrub cluster."""
    col = ensure_collection("Countryside")
    rng = random.Random(seed)
    parts: list[bpy.types.Object] = []

    puffs = [
        (Vector((0.0, 0.0, 0.34)), 0.45, "mat_grass_dark"),
        (Vector((0.32, 0.12, 0.26)), 0.32, "mat_night_grass"),
        (Vector((-0.30, -0.10, 0.28)), 0.34, "mat_grass_dark"),
        (Vector((0.05, -0.22, 0.24)), 0.28, "mat_grass"),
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


def generate_railway_crossing() -> bpy.types.Object:
    """Create a low-poly rural railway crossing with gravel road, timber deck, crossbuck posts, and signal lamps."""
    col = ensure_collection("Countryside")
    parts: list[bpy.types.Object] = []

    # 1. Country gravel road crossing perpendicular to the tracks (along Y in Blender -> Z in Godot)
    parts.append(_box_mesh("Cross_RoadBed", (2.8, 12.5, 0.10), (0.0, 0.0, -0.16), col, "mat_ballast_dark"))

    # 2. Timber planks flush across the track gauge & approaches
    for p_idx, px in enumerate((-0.90, -0.45, 0.0, 0.45, 0.90)):
        parts.append(_box_mesh(f"Cross_Plank_{p_idx}", (0.36, 3.60, 0.08), (px, 0.0, 0.08), col, "mat_wood_light"))

    # 3. Crossbuck warning posts on both sides of the tracks (outside carriage clearance)
    for side_tag, sx, sy in (("Back", -1.75, 4.65), ("Front", 1.75, -4.15)):
        # Timber post
        parts.append(_box_mesh(f"Cross_Post_{side_tag}", (0.14, 0.14, 2.35), (sx, sy, 1.05), col, "mat_wood"))
        # Crossbuck X-blades (facing camera / road)
        for b_idx, ang in enumerate((math.radians(38.0), math.radians(-38.0))):
            bm_b = bmesh.new()
            bmesh.ops.create_cube(bm_b, size=1.0)
            rot = Matrix.Rotation(ang, 4, "Y")
            for v in bm_b.verts:
                v.co.x *= 0.92
                v.co.y *= 0.06
                v.co.z *= 0.16
                v.co = rot @ v.co + Vector((sx, sy - (0.10 if sy < 0 else -0.10), 1.92))
            parts.append(make_mesh_object(f"Cross_Blade_{side_tag}_{b_idx}", bm_b, col, "mat_wall_cream"))

        # Red-and-white striped barrier housing box & dim warning lantern
        parts.append(_box_mesh(f"Cross_Box_{side_tag}", (0.28, 0.28, 0.42), (sx, sy, 0.22), col, "mat_iron_dark"))
        parts.append(_box_mesh(f"Cross_LampMount_{side_tag}", (0.14, 0.14, 0.14), (sx, sy, 2.28), col, "mat_iron_dark"))
        parts.append(_box_mesh(f"Cross_LampGlow_{side_tag}", (0.16, 0.16, 0.16), (sx, sy, 2.36), col, "mat_emergency_glow"))

    return join_objects(parts, "RailwayCrossing", col)
