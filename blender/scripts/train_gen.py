"""Procedural Orient Express & Baggage Car low-poly 3D asset generators."""

import math
import bpy
import bmesh
from mathutils import Matrix

from mesh_utils import ensure_collection, make_mesh_object, join_objects


def _box(
    name: str,
    size: tuple[float, float, float],
    center: tuple[float, float, float],
    col: bpy.types.Collection,
    mat_name: str,
) -> bpy.types.Object:
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1.0)
    sx, sy, sz = size
    cx, cy, cz = center
    for v in bm.verts:
        v.co.x = v.co.x * sx + cx
        v.co.y = v.co.y * sy + cy
        v.co.z = v.co.z * sz + cz
    return make_mesh_object(name, bm, col, mat_name)


def _cyl(
    name: str,
    radius1: float,
    radius2: float,
    depth: float,
    segments: int,
    center: tuple[float, float, float],
    col: bpy.types.Collection,
    mat_name: str,
    rot_euler: tuple[float, float, float] = (0.0, 0.0, 0.0),
) -> bpy.types.Object:
    bm = bmesh.new()
    mat = Matrix.Translation(center) @ Matrix.Rotation(rot_euler[0], 4, "X") @ Matrix.Rotation(rot_euler[1], 4, "Y") @ Matrix.Rotation(rot_euler[2], 4, "Z")
    bmesh.ops.create_cone(
        bm,
        cap_ends=True,
        cap_tris=False,
        segments=segments,
        radius1=radius1,
        radius2=radius2,
        depth=depth,
        matrix=mat,
    )
    return make_mesh_object(name, bm, col, mat_name)


def generate_velvet_sofa() -> bpy.types.Object:
    col = ensure_collection("TrainFurniture")
    parts = [
        # Mahogany base frame & feet
        _box("Sofa_Base", (1.76, 0.80, 0.14), (0.0, 0.0, 0.17), col, "mat_mahogany"),
        _box("Sofa_ArmL", (0.16, 0.82, 0.56), (-0.82, 0.0, 0.42), col, "mat_mahogany"),
        _box("Sofa_ArmR", (0.16, 0.82, 0.56), (0.82, 0.0, 0.42), col, "mat_mahogany"),
        _box("Sofa_BackFrame", (1.80, 0.12, 0.88), (0.0, 0.36, 0.54), col, "mat_mahogany_dark"),
        _box("Sofa_BackTrim", (1.84, 0.14, 0.08), (0.0, 0.36, 0.99), col, "mat_brass"),
        # Plush red velvet cushions
        _box("Sofa_SeatCushion", (1.50, 0.70, 0.20), (0.0, -0.02, 0.34), col, "mat_velvet_red"),
        _box("Sofa_BackCushion", (1.48, 0.18, 0.54), (0.0, 0.24, 0.68), col, "mat_velvet_red"),
        _box("Sofa_ArmPadL", (0.14, 0.72, 0.08), (-0.82, -0.01, 0.72), col, "mat_velvet_dark"),
        _box("Sofa_ArmPadR", (0.14, 0.72, 0.08), (0.82, -0.01, 0.72), col, "mat_velvet_dark"),
        # Brass feet
        _cyl("Sofa_FootFL", 0.05, 0.04, 0.10, 8, (-0.78, -0.32, 0.05), col, "mat_brass"),
        _cyl("Sofa_FootFR", 0.05, 0.04, 0.10, 8, (0.78, -0.32, 0.05), col, "mat_brass"),
        _cyl("Sofa_FootBL", 0.05, 0.04, 0.10, 8, (-0.78, 0.32, 0.05), col, "mat_brass"),
        _cyl("Sofa_FootBR", 0.05, 0.04, 0.10, 8, (0.78, 0.32, 0.05), col, "mat_brass"),
    ]
    return join_objects(parts, "VelvetSofa", col)


def generate_train_table() -> bpy.types.Object:
    col = ensure_collection("TrainFurniture")
    parts = [
        _box("Table_Top", (0.98, 0.66, 0.07), (0.0, 0.0, 0.56), col, "mat_mahogany"),
        _box("Table_BrassRim", (1.01, 0.69, 0.03), (0.0, 0.0, 0.545), col, "mat_brass"),
        _cyl("Table_Pedestal", 0.08, 0.11, 0.44, 8, (0.0, 0.0, 0.31), col, "mat_mahogany_dark"),
        _box("Table_FootX", (0.64, 0.12, 0.08), (0.0, 0.0, 0.05), col, "mat_mahogany_dark"),
        _box("Table_FootY", (0.12, 0.48, 0.08), (0.0, 0.0, 0.05), col, "mat_mahogany_dark"),
        _cyl("Table_Ring", 0.13, 0.13, 0.05, 8, (0.0, 0.0, 0.10), col, "mat_brass"),
    ]
    return join_objects(parts, "TrainTable", col)


def generate_train_lamp() -> bpy.types.Object:
    col = ensure_collection("TrainFurniture")
    parts = [
        _cyl("Lamp_Base", 0.14, 0.11, 0.06, 10, (0.0, 0.0, 0.03), col, "mat_brass"),
        _cyl("Lamp_Stem", 0.035, 0.025, 0.34, 8, (0.0, 0.0, 0.22), col, "mat_brass"),
        _cyl("Lamp_Shade", 0.20, 0.10, 0.22, 10, (0.0, 0.0, 0.45), col, "mat_lamp_glow"),
        _cyl("Lamp_Finial", 0.03, 0.01, 0.06, 8, (0.0, 0.0, 0.58), col, "mat_brass"),
    ]
    return join_objects(parts, "TrainLamp", col)


def generate_train_cabinet() -> list[bpy.types.Object]:
    col = ensure_collection("TrainFurniture")
    frame_parts = [
        _box("Cab_Base", (1.28, 0.64, 0.48), (0.0, 0.0, 0.24), col, "mat_mahogany"),
        _box("Cab_TrimBase", (1.32, 0.68, 0.05), (0.0, 0.0, 0.49), col, "mat_brass"),
        _box("Cab_Back", (1.24, 0.08, 1.30), (0.0, 0.26, 1.15), col, "mat_mahogany_dark"),
        _box("Cab_PostFL", (0.09, 0.09, 1.30), (-0.57, -0.25, 1.15), col, "mat_mahogany"),
        _box("Cab_PostFR", (0.09, 0.09, 1.30), (0.57, -0.25, 1.15), col, "mat_mahogany"),
        _box("Cab_PostBL", (0.09, 0.09, 1.30), (-0.57, 0.25, 1.15), col, "mat_mahogany"),
        _box("Cab_PostBR", (0.09, 0.09, 1.30), (0.57, 0.25, 1.15), col, "mat_mahogany"),
        _box("Cab_Shelf", (1.12, 0.48, 0.05), (0.0, 0.0, 1.05), col, "mat_mahogany_dark"),
        _box("Cab_Crown", (1.34, 0.70, 0.12), (0.0, 0.0, 1.84), col, "mat_mahogany"),
        _box("Cab_CrownBrass", (1.36, 0.72, 0.04), (0.0, 0.0, 1.91), col, "mat_brass"),
    ]
    frame = join_objects(frame_parts, "CabinetFrame", col)

    glass_parts = [
        _box("Cab_GlassFront", (1.06, 0.03, 1.24), (0.0, -0.25, 1.14), col, "mat_glass"),
        _box("Cab_GlassL", (0.03, 0.44, 1.24), (-0.57, 0.0, 1.14), col, "mat_glass"),
        _box("Cab_GlassR", (0.03, 0.44, 1.24), (0.57, 0.0, 1.14), col, "mat_glass"),
    ]
    glass = join_objects(glass_parts, "CabinetGlass", col)

    # Ornate miniature golden trophy / relic inside cabinet
    contents_parts = [
        _box("Cab_RelicBase", (0.26, 0.20, 0.06), (0.0, 0.0, 1.11), col, "mat_velvet_red"),
        _cyl("Cab_RelicBody", 0.08, 0.11, 0.20, 8, (0.0, 0.0, 1.24), col, "mat_brass"),
        _cyl("Cab_RelicTop", 0.06, 0.02, 0.10, 8, (0.0, 0.0, 1.38), col, "mat_lamp_glow"),
    ]
    contents = join_objects(contents_parts, "CabinetContents", col)
    return [frame, glass, contents]


def generate_train_suitcase() -> list[bpy.types.Object]:
    col = ensure_collection("TrainProps")
    base_parts = [
        _box("Suit_Bottom", (0.76, 0.48, 0.22), (0.0, 0.0, 0.11), col, "mat_leather"),
        _box("Suit_StrapL", (0.07, 0.50, 0.23), (-0.20, 0.0, 0.115), col, "mat_leather_tan"),
        _box("Suit_StrapR", (0.07, 0.50, 0.23), (0.20, 0.0, 0.115), col, "mat_leather_tan"),
        _box("Suit_Corner1", (0.09, 0.09, 0.09), (-0.35, -0.21, 0.045), col, "mat_brass"),
        _box("Suit_Corner2", (0.09, 0.09, 0.09), (0.35, -0.21, 0.045), col, "mat_brass"),
        _box("Suit_Handle", (0.22, 0.06, 0.06), (0.0, -0.26, 0.14), col, "mat_brass"),
    ]
    base = join_objects(base_parts, "SuitcaseBase", col)

    # Lid pivoted along back edge Y=+0.24, Z=0.22
    lid_parts = [
        _box("Suit_Lid", (0.76, 0.48, 0.10), (0.0, -0.24, 0.05), col, "mat_leather"),
        _box("Suit_LidStrapL", (0.07, 0.50, 0.11), (-0.20, -0.24, 0.055), col, "mat_leather_tan"),
        _box("Suit_LidStrapR", (0.07, 0.50, 0.11), (0.20, -0.24, 0.055), col, "mat_leather_tan"),
        _box("Suit_ClaspL", (0.08, 0.04, 0.07), (-0.20, -0.49, 0.02), col, "mat_brass"),
        _box("Suit_ClaspR", (0.08, 0.04, 0.07), (0.20, -0.49, 0.02), col, "mat_brass"),
    ]
    lid = join_objects(lid_parts, "SuitcaseLid", col)
    lid.location = (0.0, 0.24, 0.22)
    return [base, lid]


def generate_train_door() -> list[bpy.types.Object]:
    col = ensure_collection("TrainArchitecture")
    frame_parts = [
        _box("Door_JambL", (0.14, 0.24, 2.30), (-0.64, 0.0, 1.15), col, "mat_mahogany_dark"),
        _box("Door_JambR", (0.14, 0.24, 2.30), (0.64, 0.0, 1.15), col, "mat_mahogany_dark"),
        _box("Door_Header", (1.42, 0.26, 0.18), (0.0, 0.0, 2.34), col, "mat_mahogany_dark"),
        _box("Door_BrassArch", (1.16, 0.28, 0.05), (0.0, 0.0, 2.25), col, "mat_brass"),
    ]
    frame = join_objects(frame_parts, "DoorFrame", col)

    # Door leaf pivoted at left hinge X=-0.56
    leaf_parts = [
        _box("Door_Panel", (1.12, 0.12, 2.22), (0.56, 0.0, 1.11), col, "mat_mahogany"),
        _box("Door_TrimLower", (0.86, 0.15, 0.72), (0.56, 0.0, 0.52), col, "mat_mahogany_dark"),
        _box("Door_WindowFrame", (0.66, 0.16, 0.74), (0.56, 0.0, 1.56), col, "mat_brass"),
        _box("Door_Glass", (0.56, 0.06, 0.64), (0.56, 0.0, 1.56), col, "mat_glass"),
        _cyl("Door_KnobF", 0.05, 0.05, 0.08, 8, (0.98, -0.09, 1.05), col, "mat_brass", (math.pi / 2.0, 0.0, 0.0)),
        _cyl("Door_KnobB", 0.05, 0.05, 0.08, 8, (0.98, 0.09, 1.05), col, "mat_brass", (math.pi / 2.0, 0.0, 0.0)),
    ]
    leaf = join_objects(leaf_parts, "DoorLeaf", col)
    leaf.location = (-0.56, 0.0, 0.0)
    return [frame, leaf]


def generate_train_wall_panel() -> list[bpy.types.Object]:
    col = ensure_collection("TrainProps")
    backing_parts = [
        _box("Panel_Recess", (0.96, 0.06, 1.24), (0.0, 0.03, 0.68), col, "mat_iron_dark"),
        _box("Panel_BackingTrim", (1.06, 0.08, 1.34), (0.0, 0.01, 0.68), col, "mat_mahogany_dark"),
        _cyl("Panel_KeyHook", 0.025, 0.025, 0.08, 8, (0.0, -0.02, 0.64), col, "mat_brass", (math.pi / 2.0, 0.0, 0.0)),
    ]
    backing = join_objects(backing_parts, "PanelBacking", col)

    front_parts = [
        _box("Panel_Cover", (0.98, 0.06, 1.26), (0.0, -0.04, 0.68), col, "mat_mahogany"),
        _box("Panel_InnerMold", (0.78, 0.08, 1.04), (0.0, -0.05, 0.68), col, "mat_brass_aged"),
        _cyl("Panel_ScrewTL", 0.03, 0.03, 0.03, 8, (-0.42, -0.08, 1.22), col, "mat_brass", (math.pi / 2.0, 0.0, 0.0)),
        _cyl("Panel_ScrewTR", 0.03, 0.03, 0.03, 8, (0.42, -0.08, 1.22), col, "mat_brass", (math.pi / 2.0, 0.0, 0.0)),
        _cyl("Panel_ScrewBL", 0.03, 0.03, 0.03, 8, (-0.42, -0.08, 0.14), col, "mat_brass", (math.pi / 2.0, 0.0, 0.0)),
        _cyl("Panel_ScrewBR", 0.03, 0.03, 0.03, 8, (0.42, -0.08, 0.14), col, "mat_brass", (math.pi / 2.0, 0.0, 0.0)),
    ]
    front = join_objects(front_parts, "PanelFront", col)
    return [backing, front]


def generate_train_fuse_box() -> list[bpy.types.Object]:
    col = ensure_collection("TrainProps")
    body_parts = [
        _box("Fuse_Box", (0.58, 0.18, 0.72), (0.0, 0.0, 0.36), col, "mat_iron_dark"),
        _box("Fuse_Inside", (0.46, 0.06, 0.58), (0.0, -0.07, 0.36), col, "mat_steel"),
        _cyl("Fuse_SlotA", 0.045, 0.045, 0.16, 8, (-0.10, -0.10, 0.38), col, "mat_brass"),
        _cyl("Fuse_SlotB", 0.045, 0.045, 0.16, 8, (0.10, -0.10, 0.38), col, "mat_mahogany_dark"),
    ]
    body = join_objects(body_parts, "FuseBoxBody", col)

    door_parts = [
        _box("Fuse_DoorLeaf", (0.56, 0.05, 0.70), (0.28, -0.02, 0.36), col, "mat_steel"),
        _box("Fuse_DoorWarn", (0.20, 0.06, 0.14), (0.28, -0.03, 0.42), col, "mat_emergency_glow"),
    ]
    door = join_objects(door_parts, "FuseBoxDoor", col)
    door.location = (-0.28, -0.10, 0.0)

    bulb = _cyl("Fuse_Indicator", 0.05, 0.05, 0.08, 8, (0.0, -0.09, 0.76), col, "mat_emergency_glow")
    bulb.name = "FuseStatusBulb"
    return [body, door, bulb]


def generate_crate_wood() -> bpy.types.Object:
    col = ensure_collection("TrainBaggage")
    parts = [
        _box("Crate_Core", (0.88, 0.88, 0.86), (0.0, 0.0, 0.43), col, "mat_wood_crate"),
        _box("Crate_FrameTop", (0.94, 0.94, 0.10), (0.0, 0.0, 0.82), col, "mat_wood_plank"),
        _box("Crate_FrameBot", (0.94, 0.94, 0.10), (0.0, 0.0, 0.05), col, "mat_wood_plank"),
        _box("Crate_Corner1", (0.12, 0.12, 0.88), (-0.42, -0.42, 0.44), col, "mat_brass_aged"),
        _box("Crate_Corner2", (0.12, 0.12, 0.88), (0.42, -0.42, 0.44), col, "mat_brass_aged"),
        _box("Crate_Corner3", (0.12, 0.12, 0.88), (-0.42, 0.42, 0.44), col, "mat_brass_aged"),
        _box("Crate_Corner4", (0.12, 0.12, 0.88), (0.42, 0.42, 0.44), col, "mat_brass_aged"),
    ]
    return join_objects(parts, "CrateWood", col)


def generate_crate_heavy() -> bpy.types.Object:
    col = ensure_collection("TrainBaggage")
    parts = [
        _box("HCrate_Core", (1.02, 1.02, 1.00), (0.0, 0.0, 0.50), col, "mat_mahogany_dark"),
        _box("HCrate_BandTop", (1.08, 1.08, 0.12), (0.0, 0.0, 0.94), col, "mat_iron_dark"),
        _box("HCrate_BandMid", (1.08, 1.08, 0.10), (0.0, 0.0, 0.50), col, "mat_iron_dark"),
        _box("HCrate_BandBot", (1.08, 1.08, 0.12), (0.0, 0.0, 0.06), col, "mat_iron_dark"),
        _box("HCrate_StrapL", (0.12, 1.08, 1.04), (-0.36, 0.0, 0.52), col, "mat_steel"),
        _box("HCrate_StrapR", (0.12, 1.08, 1.04), (0.36, 0.0, 0.52), col, "mat_steel"),
    ]
    return join_objects(parts, "CrateHeavy", col)


def generate_train_trolley() -> bpy.types.Object:
    col = ensure_collection("TrainBaggage")
    parts = [
        _box("Trolley_Deck", (1.28, 0.84, 0.10), (0.0, 0.0, 0.24), col, "mat_mahogany"),
        _box("Trolley_Trim", (1.32, 0.88, 0.06), (0.0, 0.0, 0.24), col, "mat_brass"),
        # Brass push-rail uprights & handle bar at X = -0.58
        _cyl("Trolley_PostL", 0.04, 0.04, 0.92, 8, (-0.58, -0.34, 0.72), col, "mat_brass"),
        _cyl("Trolley_PostR", 0.04, 0.04, 0.92, 8, (-0.58, 0.34, 0.72), col, "mat_brass"),
        _cyl("Trolley_Handle", 0.045, 0.045, 0.76, 8, (-0.58, 0.0, 1.15), col, "mat_brass", (math.pi / 2.0, 0.0, 0.0)),
        # Side guard rail at X = +0.58
        _cyl("Trolley_FrontL", 0.035, 0.035, 0.55, 8, (0.58, -0.34, 0.52), col, "mat_brass"),
        _cyl("Trolley_FrontR", 0.035, 0.035, 0.55, 8, (0.58, 0.34, 0.52), col, "mat_brass"),
        _cyl("Trolley_FrontBar", 0.035, 0.035, 0.76, 8, (0.58, 0.0, 0.78), col, "mat_brass", (math.pi / 2.0, 0.0, 0.0)),
        # 4 chunky wheels
        _cyl("Trolley_WheelFL", 0.12, 0.12, 0.08, 12, (0.46, -0.38, 0.12), col, "mat_iron_dark", (math.pi / 2.0, 0.0, 0.0)),
        _cyl("Trolley_WheelFR", 0.12, 0.12, 0.08, 12, (0.46, 0.38, 0.12), col, "mat_iron_dark", (math.pi / 2.0, 0.0, 0.0)),
        _cyl("Trolley_WheelBL", 0.12, 0.12, 0.08, 12, (-0.46, -0.38, 0.12), col, "mat_iron_dark", (math.pi / 2.0, 0.0, 0.0)),
        _cyl("Trolley_WheelBR", 0.12, 0.12, 0.08, 12, (-0.46, 0.38, 0.12), col, "mat_iron_dark", (math.pi / 2.0, 0.0, 0.0)),
    ]
    return join_objects(parts, "TrainTrolley", col)


def generate_train_trunk() -> list[bpy.types.Object]:
    col = ensure_collection("TrainBaggage")
    base_parts = [
        _box("Trunk_Body", (1.12, 0.70, 0.52), (0.0, 0.0, 0.26), col, "mat_leather"),
        _box("Trunk_StrapL", (0.10, 0.74, 0.54), (-0.32, 0.0, 0.27), col, "mat_brass_aged"),
        _box("Trunk_StrapR", (0.10, 0.74, 0.54), (0.32, 0.0, 0.27), col, "mat_brass_aged"),
        _box("Trunk_Lock", (0.14, 0.06, 0.14), (0.0, -0.36, 0.46), col, "mat_brass"),
    ]
    base = join_objects(base_parts, "TrunkBase", col)

    lid_parts = [
        _box("Trunk_LidBody", (1.14, 0.72, 0.18), (0.0, -0.36, 0.09), col, "mat_leather_tan"),
        _box("Trunk_LidCrown", (1.04, 0.56, 0.08), (0.0, -0.36, 0.20), col, "mat_leather"),
        _box("Trunk_LidStrapL", (0.10, 0.74, 0.20), (-0.32, -0.36, 0.10), col, "mat_brass_aged"),
        _box("Trunk_LidStrapR", (0.10, 0.74, 0.20), (0.32, -0.36, 0.10), col, "mat_brass_aged"),
    ]
    lid = join_objects(lid_parts, "TrunkLid", col)
    lid.location = (0.0, 0.36, 0.52)
    return [base, lid]


def generate_train_lever() -> list[bpy.types.Object]:
    col = ensure_collection("TrainBaggage")
    base_parts = [
        _box("Lever_Plinth", (0.48, 0.48, 0.14), (0.0, 0.0, 0.07), col, "mat_iron_dark"),
        _box("Lever_Slot", (0.32, 0.18, 0.12), (0.0, 0.0, 0.18), col, "mat_steel"),
    ]
    base = join_objects(base_parts, "LeverBase", col)

    handle_parts = [
        _cyl("Lever_Rod", 0.035, 0.035, 0.74, 8, (0.0, 0.0, 0.37), col, "mat_brass"),
        _cyl("Lever_Grip", 0.065, 0.055, 0.20, 10, (0.0, 0.0, 0.76), col, "mat_velvet_red"),
    ]
    handle = join_objects(handle_parts, "LeverHandle", col)
    handle.location = (0.0, 0.0, 0.18)
    return [base, handle]


def generate_small_props() -> dict[str, list[bpy.types.Object]]:
    col = ensure_collection("TrainSmallProps")
    out: dict[str, list[bpy.types.Object]] = {}

    # 1. Coffee cups
    cups = [
        _cyl("Saucer_L", 0.12, 0.08, 0.03, 10, (-0.15, 0.0, 0.015), col, "mat_porcelain"),
        _cyl("Cup_L", 0.06, 0.075, 0.10, 10, (-0.15, 0.0, 0.07), col, "mat_porcelain"),
        _cyl("Coffee_L", 0.062, 0.062, 0.02, 10, (-0.15, 0.0, 0.115), col, "mat_coffee"),
        _cyl("Saucer_R", 0.12, 0.08, 0.03, 10, (0.15, 0.05, 0.015), col, "mat_porcelain"),
        _cyl("Cup_R", 0.06, 0.075, 0.10, 10, (0.15, 0.05, 0.07), col, "mat_porcelain"),
        _cyl("Coffee_R", 0.062, 0.062, 0.02, 10, (0.15, 0.05, 0.115), col, "mat_coffee"),
    ]
    out["prop_coffee_cups"] = [join_objects(cups, "PropCoffeeCups", col)]

    # 2. Newspaper
    paper = [
        _box("News_Sheet1", (0.36, 0.26, 0.02), (0.0, 0.0, 0.01), col, "mat_paper_cream"),
        _box("News_Sheet2", (0.32, 0.22, 0.02), (0.02, 0.01, 0.03), col, "mat_label_cream"),
        _box("News_Ink", (0.26, 0.05, 0.01), (0.0, -0.06, 0.042), col, "mat_iron_dark"),
    ]
    out["prop_newspaper"] = [join_objects(paper, "PropNewspaper", col)]

    # 3. Wristwatch
    watch = [
        _box("Watch_Strap", (0.08, 0.30, 0.02), (0.0, 0.0, 0.01), col, "mat_leather"),
        _cyl("Watch_Case", 0.075, 0.075, 0.04, 10, (0.0, 0.0, 0.03), col, "mat_brass"),
        _cyl("Watch_Face", 0.06, 0.06, 0.01, 10, (0.0, 0.0, 0.052), col, "mat_paper_cream"),
    ]
    out["prop_wristwatch"] = [join_objects(watch, "PropWristwatch", col)]

    # 4. Photo frame
    photo = [
        _box("Photo_Frame", (0.26, 0.05, 0.32), (0.0, 0.0, 0.16), col, "mat_brass"),
        _box("Photo_Card", (0.20, 0.06, 0.25), (0.0, -0.005, 0.16), col, "mat_paper_cream"),
        _box("Photo_Stand", (0.12, 0.14, 0.04), (0.0, 0.08, 0.04), col, "mat_mahogany_dark"),
    ]
    out["prop_photo_frame"] = [join_objects(photo, "PropPhotoFrame", col)]

    # 5. Heavy brass weight (for Carriage 2 glass smash)
    weight = [
        _cyl("Weight_Base", 0.16, 0.13, 0.16, 8, (0.0, 0.0, 0.08), col, "mat_iron_dark"),
        _cyl("Weight_Neck", 0.09, 0.11, 0.10, 8, (0.0, 0.0, 0.20), col, "mat_brass"),
        _cyl("Weight_Ring", 0.07, 0.07, 0.05, 8, (0.0, 0.0, 0.27), col, "mat_brass"),
    ]
    out["prop_heavy_weight"] = [join_objects(weight, "PropHeavyWeight", col)]

    # 6. Brass Key
    key = [
        _cyl("Key_Bow", 0.08, 0.08, 0.03, 8, (0.0, -0.10, 0.015), col, "mat_brass"),
        _box("Key_Shaft", (0.035, 0.22, 0.025), (0.0, 0.04, 0.015), col, "mat_brass"),
        _box("Key_Teeth", (0.06, 0.05, 0.025), (0.03, 0.12, 0.015), col, "mat_brass"),
    ]
    out["prop_key"] = [join_objects(key, "PropKey", col)]

    # 7. Screwdriver
    screw = [
        _cyl("Screw_Handle", 0.045, 0.04, 0.16, 8, (0.0, -0.08, 0.045), col, "mat_velvet_red", (math.pi / 2.0, 0.0, 0.0)),
        _cyl("Screw_Shaft", 0.018, 0.015, 0.20, 6, (0.0, 0.10, 0.045), col, "mat_steel", (math.pi / 2.0, 0.0, 0.0)),
    ]
    out["prop_screwdriver"] = [join_objects(screw, "PropScrewdriver", col)]

    # 8. Fuse
    fuse = [
        _cyl("Fuse_Body", 0.045, 0.045, 0.18, 8, (0.0, 0.0, 0.045), col, "mat_paper_cream", (math.pi / 2.0, 0.0, 0.0)),
        _cyl("Fuse_CapA", 0.05, 0.05, 0.04, 8, (0.0, -0.09, 0.045), col, "mat_brass", (math.pi / 2.0, 0.0, 0.0)),
        _cyl("Fuse_CapB", 0.05, 0.05, 0.04, 8, (0.0, 0.09, 0.045), col, "mat_brass", (math.pi / 2.0, 0.0, 0.0)),
    ]
    out["prop_fuse"] = [join_objects(fuse, "PropFuse", col)]

    # 9. Punched Ticket
    ticket = [
        _box("Ticket_Card", (0.24, 0.14, 0.015), (0.0, 0.0, 0.008), col, "mat_label_yellow"),
        _box("Ticket_Stripe", (0.20, 0.03, 0.018), (0.0, 0.0, 0.010), col, "mat_iron_dark"),
    ]
    out["prop_ticket"] = [join_objects(ticket, "PropTicket", col)]

    # 10. Conductor Uniform
    uniform = [
        _box("Uniform_Coat", (0.50, 0.36, 0.10), (0.0, 0.0, 0.05), col, "mat_conductor_navy"),
        _box("Uniform_Lapel", (0.22, 0.26, 0.12), (0.0, -0.02, 0.06), col, "mat_brass"),
        _cyl("Uniform_Cap", 0.14, 0.12, 0.10, 10, (0.0, 0.02, 0.14), col, "mat_conductor_navy"),
        _box("Uniform_Visor", (0.18, 0.10, 0.03), (0.0, -0.10, 0.11), col, "mat_iron_dark"),
    ]
    out["prop_conductor_uniform"] = [join_objects(uniform, "PropConductorUniform", col)]

    return out
