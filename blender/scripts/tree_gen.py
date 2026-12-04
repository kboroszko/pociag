"""Procedural stylized low-poly tree generators for Blender."""

import math
import random
import bpy
import bmesh
from mathutils import Vector, Matrix

from mesh_utils import ensure_collection, make_mesh_object, join_objects


def generate_pine_tree(seed: int = 101) -> bpy.types.Object:
    """Create a tiered stylized pine tree with origin at Z=0."""
    col = ensure_collection("Trees")
    rng = random.Random(seed)
    parts: list[bpy.types.Object] = []

    # Trunk
    bm_trunk = bmesh.new()
    bmesh.ops.create_cone(
        bm_trunk,
        cap_ends=True,
        cap_tris=False,
        segments=7,
        radius1=0.22,
        radius2=0.12,
        depth=1.25,
        matrix=Matrix.Translation((0.0, 0.0, 0.625)),
    )
    parts.append(make_mesh_object("Pine_Trunk", bm_trunk, col, "mat_wood"))

    # Three stylized foliage tiers
    tiers = [
        (1.35, 1.15, 1.30, "mat_grass_dark", 0.0),
        (2.15, 0.88, 1.15, "mat_grass", 0.35),
        (2.85, 0.58, 0.95, "mat_grass_light", 0.7),
    ]
    for idx, (z_center, rad, height, mat_name, rot_z) in enumerate(tiers):
        bm_cone = bmesh.new()
        bmesh.ops.create_cone(
            bm_cone,
            cap_ends=True,
            cap_tris=False,
            segments=8,
            radius1=rad,
            radius2=0.03,
            depth=height,
            matrix=Matrix.Translation((0.0, 0.0, z_center)) @ Matrix.Rotation(rot_z, 4, "Z"),
        )
        for v in bm_cone.verts:
            if v.co.z < z_center + height * 0.25:
                v.co.x += rng.uniform(-0.04, 0.04)
                v.co.y += rng.uniform(-0.04, 0.04)
        parts.append(make_mesh_object(f"Pine_Tier_{idx}", bm_cone, col, mat_name))

    return join_objects(parts, "TreePine", col)


def generate_round_tree(seed: int = 202) -> bpy.types.Object:
    """Create a cozy broadleaf low-poly cluster tree with origin at Z=0."""
    col = ensure_collection("Trees")
    rng = random.Random(seed)
    parts: list[bpy.types.Object] = []

    # Trunk
    bm_trunk = bmesh.new()
    bmesh.ops.create_cone(
        bm_trunk,
        cap_ends=True,
        cap_tris=False,
        segments=7,
        radius1=0.24,
        radius2=0.14,
        depth=1.45,
        matrix=Matrix.Translation((0.0, 0.0, 0.725)),
    )
    parts.append(make_mesh_object("Round_Trunk", bm_trunk, col, "mat_wood"))

    # Clustered foliage puffs
    puffs = [
        (Vector((0.0, 0.0, 2.05)), 0.88, "mat_grass"),
        (Vector((0.44, 0.24, 1.85)), 0.56, "mat_grass_dark"),
        (Vector((-0.42, -0.20, 1.92)), 0.60, "mat_grass_light"),
        (Vector((-0.12, 0.42, 2.38)), 0.54, "mat_grass_light"),
    ]
    for idx, (offset, rad, mat_name) in enumerate(puffs):
        bm_puff = bmesh.new()
        bmesh.ops.create_icosphere(bm_puff, subdivisions=1, radius=rad)
        for v in bm_puff.verts:
            v.co.x *= rng.uniform(0.92, 1.08)
            v.co.y *= rng.uniform(0.92, 1.08)
            v.co.z *= rng.uniform(0.86, 1.04)
            v.co += offset
        parts.append(make_mesh_object(f"Round_Canopy_{idx}", bm_puff, col, mat_name))

    return join_objects(parts, "TreeRound", col)
