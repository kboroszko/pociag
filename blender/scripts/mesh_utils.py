"""Utility helpers for Blender mesh creation, collections, and GLB export."""

import os
import math
import bpy
import bmesh
from mathutils import Vector, Euler


def reset_scene() -> None:
    """Clear all objects, meshes, materials, and non-master collections."""
    bpy.ops.wm.read_factory_settings(use_empty=True)


def ensure_collection(name: str, parent: bpy.types.Collection | None = None) -> bpy.types.Collection:
    """Get or create a collection and link it under parent or scene root."""
    if name in bpy.data.collections:
        col = bpy.data.collections[name]
    else:
        col = bpy.data.collections.new(name)
        target_parent = parent if parent is not None else bpy.context.scene.collection
        target_parent.children.link(col)
    return col


def link_to_collection(obj: bpy.types.Object, col: bpy.types.Collection) -> None:
    """Link an object exclusively to the specified collection."""
    for existing in list(obj.users_collection):
        existing.objects.unlink(obj)
    col.objects.link(obj)


def set_flat_shading(obj: bpy.types.Object) -> None:
    """Ensure crisp faceted low-poly shading on all faces."""
    if obj.type != "MESH":
        return
    for poly in obj.data.polygons:
        poly.use_smooth = False


def make_mesh_object(name: str, bm: bmesh.types.BMesh, col: bpy.types.Collection, mat_name: str | None = None) -> bpy.types.Object:
    """Create a Blender mesh object from a BMesh, link it, and optionally assign material."""
    mesh = bpy.data.meshes.new(name)
    bm.normal_update()
    bm.to_mesh(mesh)
    bm.free()

    obj = bpy.data.objects.new(name, mesh)
    link_to_collection(obj, col)
    set_flat_shading(obj)

    if mat_name is not None:
        from materials import assign_material
        assign_material(obj, mat_name)
    return obj


def join_objects(objects: list[bpy.types.Object], name: str, col: bpy.types.Collection) -> bpy.types.Object:
    """Join multiple mesh objects into a single named mesh object preserving materials."""
    if len(objects) == 1:
        obj = objects[0]
        obj.name = name
        link_to_collection(obj, col)
        return obj

    bpy.ops.object.select_all(action="DESELECT")
    for obj in objects:
        obj.select_set(True)
    bpy.context.view_layer.objects.active = objects[0]
    bpy.ops.object.join()
    joined = bpy.context.view_layer.objects.active
    joined.name = name
    link_to_collection(joined, col)
    set_flat_shading(joined)
    return joined


def export_objects_glb(objects: list[bpy.types.Object], filepath: str) -> None:
    """Export the given objects to a GLB file with Y-up for Godot."""
    os.makedirs(os.path.dirname(filepath), exist_ok=True)
    bpy.ops.object.select_all(action="DESELECT")
    for obj in objects:
        obj.select_set(True)
    bpy.context.view_layer.objects.active = objects[0]

    bpy.ops.export_scene.gltf(
        filepath=filepath,
        export_format="GLB",
        use_selection=True,
        export_apply=True,
        export_yup=True,
        export_materials="EXPORT",
        export_normals=True,
    )
