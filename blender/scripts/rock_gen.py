"""Procedural low-poly rock generators for Blender."""

import random
import bpy
import bmesh
from mathutils import Vector

from mesh_utils import ensure_collection, make_mesh_object, join_objects


def _create_boulder_bm(radius: float, seed: int, squash_z: float = 0.72) -> bmesh.types.BMesh:
    """Create a sculpted low-poly boulder BMesh sitting flat on Z=0."""
    rng = random.Random(seed)
    bm = bmesh.new()
    bmesh.ops.create_icosphere(bm, subdivisions=1, radius=radius)

    for v in bm.verts:
        v.co.x *= rng.uniform(0.82, 1.18)
        v.co.y *= rng.uniform(0.82, 1.18)
        v.co.z *= squash_z * rng.uniform(0.85, 1.12)
        if v.co.z < -radius * 0.25:
            v.co.z = 0.0
        else:
            v.co.z += radius * 0.25
    return bm


def generate_rock_small(seed: int = 301) -> bpy.types.Object:
    """Create a single low-poly decorative rock with origin at Z=0."""
    col = ensure_collection("Rocks")
    bm = _create_boulder_bm(0.55, seed)
    return make_mesh_object("RockSmall", bm, col, "mat_stone")


def generate_rock_cluster(seed: int = 302) -> bpy.types.Object:
    """Create a cluster of three complementary low-poly rocks."""
    col = ensure_collection("Rocks")
    specs = [
        (Vector((0.0, 0.0, 0.0)), 0.65, "mat_stone", seed),
        (Vector((0.52, 0.26, 0.0)), 0.42, "mat_stone_dark", seed + 1),
        (Vector((-0.44, 0.34, 0.0)), 0.36, "mat_stone", seed + 2),
    ]
    parts: list[bpy.types.Object] = []
    for idx, (offset, rad, mat_name, sub_seed) in enumerate(specs):
        bm = _create_boulder_bm(rad, sub_seed)
        for v in bm.verts:
            v.co += offset
        parts.append(make_mesh_object(f"RockCluster_Part_{idx}", bm, col, mat_name))

    return join_objects(parts, "RockCluster", col)
