"""Procedural environmental prop generators (grass, path stone, flowers, fence)."""

import math
import random
import bpy
import bmesh
from mathutils import Vector, Matrix

from mesh_utils import ensure_collection, make_mesh_object, join_objects


def generate_grass_patch(seed: int = 401) -> bpy.types.Object:
    """Create a stylized tuft of low-poly grass blades with origin at Z=0."""
    col = ensure_collection("Props")
    rng = random.Random(seed)
    parts: list[bpy.types.Object] = []

    blade_count = 6
    for i in range(blade_count):
        angle = (2.0 * math.pi * i) / blade_count + rng.uniform(-0.25, 0.25)
        dist = rng.uniform(0.05, 0.22)
        height = rng.uniform(0.28, 0.46)
        lean = rng.uniform(0.12, 0.30)

        bm = bmesh.new()
        w = 0.06
        v0 = bm.verts.new((-w, 0.0, 0.0))
        v1 = bm.verts.new((w, 0.0, 0.0))
        v2 = bm.verts.new((w * 0.5, lean * 0.4, height * 0.55))
        v3 = bm.verts.new((-w * 0.5, lean * 0.4, height * 0.55))
        v4 = bm.verts.new((0.0, lean, height))
        bm.faces.new((v0, v1, v2, v3))
        bm.faces.new((v3, v2, v4))

        rot = Matrix.Rotation(angle, 4, "Z")
        offset = Vector((math.cos(angle) * dist, math.sin(angle) * dist, 0.0))
        for v in bm.verts:
            v.co = (rot @ v.co) + offset

        mat_name = "mat_grass_light" if i % 2 == 0 else "mat_grass"
        parts.append(make_mesh_object(f"GrassBlade_{i}", bm, col, mat_name))

    return join_objects(parts, "GrassPatch", col)


def generate_path_stone(seed: int = 402) -> bpy.types.Object:
    """Create a flat beveled stepping stone suitable for walkways (Z: 0 -> 0.05)."""
    col = ensure_collection("Props")
    rng = random.Random(seed)
    bm = bmesh.new()
    segments = 7
    rx, ry = 0.52, 0.42
    bot_verts = []
    top_verts = []

    for i in range(segments):
        angle = (2.0 * math.pi * i) / segments
        scale = rng.uniform(0.86, 1.12)
        px = math.cos(angle) * rx * scale
        py = math.sin(angle) * ry * scale
        bot_verts.append(bm.verts.new((px, py, 0.0)))
        top_verts.append(bm.verts.new((px * 0.88, py * 0.88, 0.05)))

    bm.faces.new(top_verts)
    for i in range(segments):
        j = (i + 1) % segments
        bm.faces.new((bot_verts[i], bot_verts[j], top_verts[j], top_verts[i]))

    return make_mesh_object("PathStone", bm, col, "mat_stone")


def generate_flower_tuft(seed: int = 403) -> bpy.types.Object:
    """Create a tiny decorative flower tuft with pastel blossoms."""
    col = ensure_collection("Props")
    rng = random.Random(seed)
    parts: list[bpy.types.Object] = []

    # Leafy base
    for i in range(4):
        angle = (math.pi * 0.5) * i + 0.3
        bm_leaf = bmesh.new()
        bmesh.ops.create_cone(
            bm_leaf,
            cap_ends=True,
            cap_tris=False,
            segments=5,
            radius1=0.14,
            radius2=0.02,
            depth=0.18,
            matrix=Matrix.Translation((math.cos(angle) * 0.12, math.sin(angle) * 0.12, 0.08))
            @ Matrix.Rotation(0.35, 4, "X"),
        )
        parts.append(make_mesh_object(f"FlowerLeaf_{i}", bm_leaf, col, "mat_grass_light"))

    # Blossoms
    blossom_offsets = [
        (Vector((0.0, 0.0, 0.24)), "mat_flower_petal"),
        (Vector((0.14, -0.09, 0.19)), "mat_flower_gold"),
        (Vector((-0.13, 0.11, 0.20)), "mat_flower_petal"),
    ]
    for idx, (pos, mat_name) in enumerate(blossom_offsets):
        bm_fl = bmesh.new()
        bmesh.ops.create_icosphere(bm_fl, subdivisions=1, radius=0.085)
        for v in bm_fl.verts:
            v.co.z *= 0.65
            v.co += pos + Vector((rng.uniform(-0.02, 0.02), rng.uniform(-0.02, 0.02), 0.0))
        parts.append(make_mesh_object(f"FlowerHead_{idx}", bm_fl, col, mat_name))

    return join_objects(parts, "FlowerTuft", col)


def generate_fence_post() -> bpy.types.Object:
    """Create a miniature wooden fence segment (1.2m wide) with origin at Z=0."""
    col = ensure_collection("Props")
    parts: list[bpy.types.Object] = []

    for idx, x_pos in enumerate((-0.48, 0.48)):
        bm_post = bmesh.new()
        bmesh.ops.create_cube(bm_post, size=1.0)
        for v in bm_post.verts:
            v.co.x = v.co.x * 0.11 + x_pos
            v.co.y = v.co.y * 0.11
            v.co.z = v.co.z * 0.56 + 0.28
        parts.append(make_mesh_object(f"FencePost_{idx}", bm_post, col, "mat_wood"))

    for idx, z_pos in enumerate((0.22, 0.42)):
        bm_rail = bmesh.new()
        bmesh.ops.create_cube(bm_rail, size=1.0)
        for v in bm_rail.verts:
            v.co.x = v.co.x * 1.15
            v.co.y = v.co.y * 0.06
            v.co.z = v.co.z * 0.08 + z_pos
        parts.append(make_mesh_object(f"FenceRail_{idx}", bm_rail, col, "mat_wood_light"))

    return join_objects(parts, "FencePost", col)
