"""Procedural floating island generator for Blender."""

import math
import random
import bpy
import bmesh
from mathutils import Vector

from materials import get_or_create_material
from mesh_utils import ensure_collection, make_mesh_object, join_objects


def _radial_offset(angle: float, seed: int, amplitude: float) -> float:
    """Deterministic smooth organic radial variation around the island perimeter."""
    p1 = (seed % 17) * 0.37
    p2 = (seed % 31) * 0.21
    return amplitude * (
        0.55 * math.sin(3.0 * angle + p1)
        + 0.30 * math.cos(5.0 * angle + p2)
        + 0.15 * math.sin(7.0 * angle + p1 * 1.7)
    )


def generate_floating_island(radius: float = 10.0, seed: int = 42) -> list[bpy.types.Object]:
    """Generate a stylized multi-layered floating island with overhanging grass and rocky base."""
    col = ensure_collection("Island")
    rng = random.Random(seed)
    segments = 24

    # 1. Grassy top cap + overhanging rim
    bm_grass = bmesh.new()
    top_inner_verts = []
    top_outer_verts = []
    rim_bottom_verts = []

    for i in range(segments):
        angle = (2.0 * math.pi * i) / segments
        r_mod = radius + _radial_offset(angle, seed, radius * 0.08)
        r_inner = r_mod * 0.91
        r_rim = r_mod * 1.02
        r_under = r_mod * 0.94

        cx, cy = math.cos(angle), math.sin(angle)
        top_inner_verts.append(bm_grass.verts.new((cx * r_inner, cy * r_inner, 0.0)))
        top_outer_verts.append(bm_grass.verts.new((cx * r_rim, cy * r_rim, -0.06)))
        rim_bottom_verts.append(
            bm_grass.verts.new((cx * r_under, cy * r_under, -0.52 + rng.uniform(-0.08, 0.06)))
        )

    center_top = bm_grass.verts.new((0.0, 0.0, 0.0))
    for i in range(segments):
        j = (i + 1) % segments
        bm_grass.faces.new((center_top, top_inner_verts[i], top_inner_verts[j]))
        bm_grass.faces.new((top_inner_verts[i], top_outer_verts[i], top_outer_verts[j], top_inner_verts[j]))
        bm_grass.faces.new((top_outer_verts[i], rim_bottom_verts[i], rim_bottom_verts[j], top_outer_verts[j]))

    # Assign grass top vs darker grass rim
    grass_obj = make_mesh_object("Island_GrassCap", bm_grass, col)
    grass_obj.data.materials.append(get_or_create_material("mat_grass"))
    grass_obj.data.materials.append(get_or_create_material("mat_grass_dark"))
    for poly in grass_obj.data.polygons:
        # Outer rim faces drop below Z = -0.08
        if poly.center.z < -0.08:
            poly.material_index = 1
        else:
            poly.material_index = 0

    # 2. Earth & rocky underside spire
    bm_earth = bmesh.new()
    rings = [
        (0.95, -0.45, 0.04),
        (0.89, -1.75, 0.08),
        (0.68, -3.25, 0.11),
        (0.40, -4.85, 0.12),
        (0.16, -6.00, 0.08),
    ]
    ring_verts: list[list[bmesh.types.BMVert]] = []
    for r_scale, z_base, jitter in rings:
        verts_row = []
        for i in range(segments):
            angle = (2.0 * math.pi * i) / segments
            r_mod = (radius + _radial_offset(angle, seed, radius * 0.08)) * r_scale
            r_mod *= 1.0 + rng.uniform(-jitter, jitter)
            z_val = z_base + rng.uniform(-0.14, 0.14)
            verts_row.append(bm_earth.verts.new((math.cos(angle) * r_mod, math.sin(angle) * r_mod, z_val)))
        ring_verts.append(verts_row)

    # Cap top (hidden inside grass cap) & bottom tip
    top_cap_center = bm_earth.verts.new((0.0, 0.0, -0.45))
    bottom_tip = bm_earth.verts.new((rng.uniform(-0.2, 0.2), rng.uniform(-0.2, 0.2), -6.15))

    for i in range(segments):
        j = (i + 1) % segments
        bm_earth.faces.new((top_cap_center, ring_verts[0][j], ring_verts[0][i]))
        for r_idx in range(len(ring_verts) - 1):
            bm_earth.faces.new((
                ring_verts[r_idx][i],
                ring_verts[r_idx + 1][i],
                ring_verts[r_idx + 1][j],
                ring_verts[r_idx][j],
            ))
        bm_earth.faces.new((ring_verts[-1][i], bottom_tip, ring_verts[-1][j]))

    earth_obj = make_mesh_object("Island_EarthBase", bm_earth, col)
    earth_obj.data.materials.append(get_or_create_material("mat_earth"))
    earth_obj.data.materials.append(get_or_create_material("mat_earth_dark"))
    earth_obj.data.materials.append(get_or_create_material("mat_stone_dark"))
    for poly in earth_obj.data.polygons:
        z_c = poly.center.z
        if z_c > -1.7:
            poly.material_index = 0
        elif z_c > -3.4:
            poly.material_index = 1
        else:
            poly.material_index = 2

    parts = [grass_obj, earth_obj]

    # 3. Small floating pebbles beneath the island rim for diorama charm
    pebble_specs = [
        (Vector((radius * 0.56, radius * 0.42, -3.5)), 0.52),
        (Vector((-radius * 0.62, radius * 0.28, -3.9)), 0.42),
        (Vector((radius * 0.12, -radius * 0.64, -4.3)), 0.38),
        (Vector((-radius * 0.34, -radius * 0.48, -5.0)), 0.30),
    ]
    for idx, (pos, scale) in enumerate(pebble_specs):
        bm_p = bmesh.new()
        bmesh.ops.create_icosphere(bm_p, subdivisions=1, radius=scale)
        for v in bm_p.verts:
            v.co.x *= rng.uniform(0.8, 1.25)
            v.co.y *= rng.uniform(0.8, 1.25)
            v.co.z *= rng.uniform(0.65, 1.1)
            v.co += pos
        mat_name = "mat_stone_dark" if idx % 2 == 0 else "mat_earth_dark"
        parts.append(make_mesh_object(f"Island_Pebble_{idx}", bm_p, col, mat_name))

    island = join_objects(parts, "FloatingIsland", col)
    return [island]
