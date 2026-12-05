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

    # Subtle dark ground on back & front sides; back drops cleanly at Y=6.8 so distant night hills & moon show above
    build_flat_strip("NightGround_Back", [2.2, 3.8, 5.6, 6.8], [-0.24, -0.10, -0.04, -2.20], "mat_night_ground")
    build_flat_strip("NightGround_Front", [-14.0, -8.5, -4.6, -2.2], [-0.55, -0.34, -0.24, -0.24], "mat_night_ground")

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


def generate_railway_signal() -> bpy.types.Object:
    """Create a vintage European semaphore railway signal post with glowing green lantern."""
    col = ensure_collection("Countryside")
    parts: list[bpy.types.Object] = []

    # Concrete plinth & dark iron post
    parts.append(_box_mesh("Sig_Base", (0.34, 0.34, 0.28), (0.0, 0.0, 0.14), col, "mat_stone_dark"))
    parts.append(_box_mesh("Sig_Post", (0.13, 0.13, 3.15), (0.0, 0.0, 1.72), col, "mat_iron_dark"))
    parts.append(_box_mesh("Sig_Ladder", (0.18, 0.06, 2.65), (0.0, 0.12, 1.50), col, "mat_steel"))

    # Semaphore blade angled up slightly (proceed)
    parts.append(_box_mesh("Sig_Arm", (0.86, 0.05, 0.18), (0.38, -0.09, 2.98), col, "mat_wall_cream", rot_z=0.0))
    parts.append(_box_mesh("Sig_ArmTip", (0.22, 0.06, 0.19), (0.74, -0.09, 2.98), col, "mat_crossing_red"))

    # Signal lamp housing & green glow
    parts.append(_box_mesh("Sig_LampBox", (0.24, 0.22, 0.26), (-0.08, -0.10, 2.86), col, "mat_iron_dark"))
    parts.append(_box_mesh("Sig_LampGlow", (0.16, 0.16, 0.16), (-0.08, -0.18, 2.86), col, "mat_signal_green"))

    return join_objects(parts, "RailwaySignal", col)


def generate_night_hills(length: float = 16.0, seed: int = 601) -> bpy.types.Object:
    """Create a seamless 16m low-poly dark moonlit rolling hill ridge for subtle midground parallax."""
    col = ensure_collection("Countryside")
    parts: list[bpy.types.Object] = []
    hx = length * 0.5
    segs_x = 10
    y_vals = [-6.0, -3.8, -1.2, 1.6, 4.2, 6.2]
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
                pz = -3.2
            else:
                ridge_y = math.sin((iy / (len(y_vals) - 1)) * math.pi)
                wave = 0.75 * math.sin(phase + seed * 0.2) + 0.42 * math.cos(2.0 * phase + iy * 0.6)
                lift = 0.95 if py > 1.0 else 0.35
                pz = max(0.0, ridge_y * (0.70 + wave * 0.50) + lift)
            jx = 0.0 if is_seam else rng.uniform(-0.20, 0.20)
            jy = 0.0 if (iy == 0 or iy == len(y_vals) - 1) else rng.uniform(-0.16, 0.16)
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

    parts.append(make_mesh_object("NightHills", bm, col, "mat_night_hill"))
    return join_objects(parts, "NightHills", col)


def generate_night_ridge_far(length: float = 24.0, seed: int = 602) -> bpy.types.Object:
    """Create a seamless 24m distant dark night ridge silhouette for subtle background depth."""
    col = ensure_collection("Countryside")
    parts: list[bpy.types.Object] = []
    hx = length * 0.5
    segs_x = 12
    y_vals = [-3.6, -1.0, 1.4, 3.8]

    bm = bmesh.new()
    grid: list[list[bmesh.types.BMVert]] = []
    for ix in range(segs_x + 1):
        t = ix / segs_x
        px = -hx + length * t
        phase = 2.0 * math.pi * t
        row: list[bmesh.types.BMVert] = []
        for iy, py in enumerate(y_vals):
            if iy == 0 or iy == len(y_vals) - 1:
                pz = -3.6
            else:
                pz = 1.6 + 1.15 * math.sin(phase + 0.5) + 0.65 * math.cos(2.0 * phase - 0.3) + (0.4 if iy == 2 else 0.0)
            row.append(bm.verts.new((px, py, pz)))
        grid.append(row)

    for ix in range(segs_x):
        for iy in range(len(y_vals) - 1):
            v00 = grid[ix][iy]
            v10 = grid[ix + 1][iy]
            v11 = grid[ix + 1][iy + 1]
            v01 = grid[ix][iy + 1]
            bm.faces.new((v00, v10, v11))
            bm.faces.new((v00, v11, v01))

    parts.append(make_mesh_object("NightRidgeFar", bm, col, "mat_night_ridge"))
    return join_objects(parts, "NightRidgeFar", col)


def generate_night_moon() -> bpy.types.Object:
    """Create a subtle faceted low-poly full moon & nearby tiny star specks for the night sky."""
    col = ensure_collection("Countryside")
    parts: list[bpy.types.Object] = []

    bm_moon = bmesh.new()
    bmesh.ops.create_icosphere(bm_moon, subdivisions=1, radius=0.92)
    for v in bm_moon.verts:
        v.co.y *= 0.35
    parts.append(make_mesh_object("Moon_Disc", bm_moon, col, "mat_moon_glow"))

    star_offsets = [
        (-4.2, 0.2, 0.9, 0.09),
        (-2.1, 0.4, -1.1, 0.07),
        (2.4, 0.1, 0.6, 0.08),
        (4.8, 0.3, -0.7, 0.07),
        (6.4, 0.2, 1.0, 0.08),
        (-6.2, 0.1, -0.5, 0.07),
    ]
    for idx, (sx, sy, sz, rad) in enumerate(star_offsets):
        bm_s = bmesh.new()
        bmesh.ops.create_icosphere(bm_s, subdivisions=0, radius=rad)
        for v in bm_s.verts:
            v.co += Vector((sx, sy, sz))
        parts.append(make_mesh_object(f"Star_{idx}", bm_s, col, "mat_moon_glow"))

    return join_objects(parts, "NightMoon", col)


def generate_next_carriage() -> bpy.types.Object:
    """Create the coupled dark next carriage ahead (+X) with gangway bellows and full arched roof.

    Origin sits at the coupling face (X=0 connects to the active carriage's East end at X=+8.15).
    Carriage body extends along +X from X=0.85 to X=17.05, matching CARRIAGE_WIDTH=6.4, WALL_HEIGHT=2.85.
    """
    col = ensure_collection("Countryside")
    parts: list[bpy.types.Object] = []

    # 1. Accordion gangway vestibule connector (X: 0.0 -> 0.90)
    for g_idx in range(4):
        gx = 0.12 + g_idx * 0.22
        parts.append(_box_mesh(f"NextCar_GangwayRib_{g_idx}", (0.14, 1.95, 2.38), (gx, 0.0, 1.22), col, "mat_iron_dark"))
    parts.append(_box_mesh("NextCar_CouplerBeam", (1.10, 0.48, 0.22), (0.45, 0.0, -0.44), col, "mat_iron_dark"))

    # 2. Main dark carriage body (X: 0.85 -> 17.05, Y/depth: +-3.25, Z/height: 0 -> 2.85)
    x0 = 0.85
    length = 16.20
    cx = x0 + length * 0.5
    width = 6.50
    parts.append(_box_mesh("NextCar_Chassis", (length + 0.4, width + 0.2, 0.36), (cx, 0.0, -0.42), col, "mat_iron_dark"))
    for bx in (x0 + 2.0, x0 + 3.2, x0 + length - 3.2, x0 + length - 2.0):
        parts.append(_box_mesh(f"NextCar_Bogie_{bx:.1f}", (0.58, width + 0.28, 0.36), (bx, 0.0, -0.68), col, "mat_iron_dark"))

    # Dark mahogany & iron lower/upper body walls
    parts.append(_box_mesh("NextCar_Body", (length, width, 2.85), (cx, 0.0, 1.425), col, "mat_mahogany_dark"))
    parts.append(_box_mesh("NextCar_WaistTrim", (length + 0.06, width + 0.08, 0.10), (cx, 0.0, 1.04), col, "mat_brass_aged"))
    parts.append(_box_mesh("NextCar_EaveTrim", (length + 0.12, width + 0.16, 0.16), (cx, 0.0, 2.82), col, "mat_iron_dark"))

    # Unlit dark window bays along both sides
    for w_idx, wx in enumerate((x0 + 2.7, x0 + 6.3, x0 + 9.9, x0 + 13.5)):
        for side_tag, wy in (("Front", -width * 0.5 - 0.02), ("Back", width * 0.5 + 0.02)):
            parts.append(_box_mesh(f"NextCar_WinFrame_{side_tag}_{w_idx}", (2.28, 0.08, 1.32), (wx, wy, 1.72), col, "mat_brass_aged"))
            parts.append(_box_mesh(f"NextCar_WinGlass_{side_tag}_{w_idx}", (2.08, 0.10, 1.14), (wx, wy, 1.72), col, "mat_dark_glass"))

    # 3. Closed arched low-poly carriage roof + clerestory spine & vents
    bm_roof = bmesh.new()
    rx0 = x0 - 0.16
    rx1 = x0 + length + 0.16
    ry_eave = width * 0.5 + 0.16
    ry_mid = width * 0.30
    rz_eave = 2.88
    rz_mid = 3.36
    rz_top = 3.52

    prof = [
        (-ry_eave, rz_eave),
        (-ry_mid, rz_mid),
        (0.0, rz_top),
        (ry_mid, rz_mid),
        (ry_eave, rz_eave),
    ]
    r0_verts = [bm_roof.verts.new((rx0, py, pz)) for py, pz in prof]
    r1_verts = [bm_roof.verts.new((rx1, py, pz)) for py, pz in prof]
    for j in range(len(prof) - 1):
        bm_roof.faces.new((r0_verts[j], r1_verts[j], r1_verts[j + 1], r0_verts[j + 1]))
    # End caps
    bm_roof.faces.new(list(reversed(r0_verts)))
    bm_roof.faces.new(r1_verts)
    parts.append(make_mesh_object("NextCar_MainRoof", bm_roof, col, "mat_carriage_roof"))

    # Raised clerestory roof deck & ventilators
    parts.append(_box_mesh("NextCar_Clerestory", (length - 0.8, 1.90, 0.24), (cx, 0.0, 3.56), col, "mat_iron_dark"))
    for v_idx, vx in enumerate((x0 + 3.2, x0 + 6.8, x0 + 10.4, x0 + 13.6)):
        parts.append(_box_mesh(f"NextCar_Vent_{v_idx}", (0.52, 0.52, 0.16), (vx, 0.0, 3.74), col, "mat_stone_dark"))

    return join_objects(parts, "NextCarriage", col)


