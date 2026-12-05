"""Procedural Blender 3D asset generators for Orient Express Carriages 4-30."""

import math
import bpy
import bmesh

from mesh_utils import ensure_collection, join_objects, make_mesh_object
from train_gen import _box, _cyl


def _ring(
    name: str,
    outer_r: float,
    inner_r: float,
    height: float,
    segments: int,
    center: tuple[float, float, float],
    col: bpy.types.Collection,
    mat_name: str,
    tilt_euler: tuple[float, float, float] = (0.0, 0.0, 0.0),
) -> bpy.types.Object:
    bm = bmesh.new()
    hz = height * 0.5
    top_out, top_in, bot_out, bot_in = [], [], [], []
    for i in range(segments):
        a = (i / segments) * math.tau
        ca, sa = math.cos(a), math.sin(a)
        top_out.append(bm.verts.new((ca * outer_r, sa * outer_r, hz)))
        top_in.append(bm.verts.new((ca * inner_r, sa * inner_r, hz)))
        bot_out.append(bm.verts.new((ca * outer_r, sa * outer_r, -hz)))
        bot_in.append(bm.verts.new((ca * inner_r, sa * inner_r, -hz)))
    for i in range(segments):
        n = (i + 1) % segments
        bm.faces.new((top_out[i], top_out[n], top_in[n], top_in[i]))
        bm.faces.new((bot_in[i], bot_in[n], bot_out[n], bot_out[i]))
        bm.faces.new((bot_out[i], bot_out[n], top_out[n], top_out[i]))
        bm.faces.new((top_in[i], top_in[n], bot_in[n], bot_in[i]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    obj = make_mesh_object(name, bm, col, mat_name)
    obj.rotation_euler = tilt_euler
    obj.location = center
    bpy.context.view_layer.update()
    return obj


def generate_generator() -> list[bpy.types.Object]:
    col = ensure_collection("TrainMachinery")
    body = join_objects([
        _box("Gen_Plinth", (1.36, 0.86, 0.14), (0.0, 0.0, 0.07), col, "mat_iron_dark"),
        _cyl("Gen_Tank", 0.34, 0.34, 0.96, 12, (-0.12, 0.0, 0.56), col, "mat_copper", (0.0, math.pi / 2.0, 0.0)),
        _box("Gen_Box", (0.44, 0.64, 0.72), (0.38, 0.0, 0.50), col, "mat_iron_dark"),
        _cyl("Gen_Coil1", 0.14, 0.14, 0.42, 10, (-0.36, -0.22, 0.86), col, "mat_brass"),
        _cyl("Gen_Coil2", 0.14, 0.14, 0.42, 10, (-0.12, -0.22, 0.86), col, "mat_brass"),
        _box("Gen_Gauge", (0.20, 0.08, 0.20), (0.38, -0.34, 0.72), col, "mat_paper_cream"),
        _cyl("Gen_GaugeRim", 0.12, 0.12, 0.05, 12, (0.38, -0.35, 0.72), col, "mat_brass", (math.pi / 2.0, 0.0, 0.0)),
    ], "GeneratorBody", col)
    beacon = _cyl("Gen_Beacon", 0.08, 0.08, 0.14, 10, (0.38, 0.0, 0.94), col, "mat_emergency_glow")
    beacon.name = "GeneratorBeacon"
    return [body, beacon]


def generate_control_panel() -> list[bpy.types.Object]:
    col = ensure_collection("TrainMachinery")
    desk = join_objects([
        _box("CP_Base", (1.28, 0.68, 0.76), (0.0, 0.0, 0.38), col, "mat_iron_dark"),
        _box("CP_Top", (1.34, 0.74, 0.12), (0.0, -0.02, 0.80), col, "mat_mahogany_dark"),
        _box("CP_Face", (1.22, 0.54, 0.18), (0.0, -0.02, 0.88), col, "mat_steel"),
        _box("CP_Rim", (1.36, 0.76, 0.04), (0.0, -0.02, 0.74), col, "mat_brass"),
        _cyl("CP_Dial1", 0.08, 0.08, 0.06, 10, (-0.36, -0.10, 0.99), col, "mat_paper_cream"),
        _cyl("CP_Dial2", 0.08, 0.08, 0.06, 10, (0.0, -0.10, 0.99), col, "mat_paper_cream"),
        _cyl("CP_Dial3", 0.08, 0.08, 0.06, 10, (0.36, -0.10, 0.99), col, "mat_paper_cream"),
        _box("CP_BackScreen", (1.16, 0.10, 0.44), (0.0, 0.24, 1.12), col, "mat_mahogany"),
    ], "ControlPanelBody", col)
    led = _box("CP_StatusBar", (0.96, 0.06, 0.22), (0.0, 0.18, 1.14), col, "mat_emergency_glow")
    led.name = "ControlStatusScreen"
    return [desk, led]


def generate_dining_table() -> bpy.types.Object:
    col = ensure_collection("TrainDining")
    parts = [
        _cyl("DT_Pedestal", 0.10, 0.12, 0.56, 10, (0.0, 0.0, 0.30), col, "mat_mahogany_dark"),
        _cyl("DT_Foot", 0.38, 0.32, 0.07, 10, (0.0, 0.0, 0.035), col, "mat_brass_aged"),
        _cyl("DT_Top", 0.68, 0.68, 0.06, 14, (0.0, 0.0, 0.60), col, "mat_mahogany"),
        _cyl("DT_Cloth", 0.65, 0.70, 0.12, 14, (0.0, 0.0, 0.60), col, "mat_tablecloth"),
        _cyl("DT_Plate1", 0.16, 0.14, 0.03, 12, (-0.32, 0.0, 0.67), col, "mat_porcelain"),
        _cyl("DT_Plate2", 0.16, 0.14, 0.03, 12, (0.32, 0.0, 0.67), col, "mat_porcelain"),
        _cyl("DT_LampBase", 0.08, 0.06, 0.26, 8, (0.0, 0.0, 0.78), col, "mat_brass"),
        _cyl("DT_LampShade", 0.14, 0.07, 0.16, 10, (0.0, 0.0, 0.96), col, "mat_lamp_glow"),
    ]
    return join_objects(parts, "DiningTable", col)


def generate_planter() -> bpy.types.Object:
    col = ensure_collection("TrainGreenhouse")
    parts = [
        _box("Pl_Box", (1.24, 0.66, 0.44), (0.0, 0.0, 0.22), col, "mat_terracotta"),
        _box("Pl_Rim", (1.30, 0.72, 0.06), (0.0, 0.0, 0.45), col, "mat_brass_aged"),
        _box("Pl_Soil", (1.14, 0.56, 0.06), (0.0, 0.0, 0.43), col, "mat_earth_dark"),
    ]
    specs = [(-0.38, 0.24, 0.36, 0.22, "mat_leaf_green"), (0.0, 0.30, 0.48, 0.26, "mat_grass_light"), (0.38, 0.22, 0.34, 0.18, "mat_leaf_green")]
    for i, (lx, rad, h, bloom_z, mat_n) in enumerate(specs):
        parts.append(_cyl(f"Pl_Stem_{i}", rad, rad * 0.35, h, 7, (lx, 0.0, 0.44 + h * 0.5), col, mat_n))
        parts.append(_cyl(f"Pl_LeafL_{i}", rad * 0.75, 0.04, h * 0.75, 6, (lx - 0.10, -0.06, 0.52 + bloom_z * 0.5), col, "mat_grass_light", (0.25, -0.35, 0.0)))
        parts.append(_cyl(f"Pl_Bloom_{i}", 0.08, 0.04, 0.10, 6, (lx, 0.02, 0.56 + h), col, "mat_flower_petal" if i == 1 else "mat_flower_gold"))
    return join_objects(parts, "GreenhousePlanter", col)


def generate_fountain() -> list[bpy.types.Object]:
    col = ensure_collection("TrainGreenhouse")
    basin_floor = _cyl("Fnt_Floor", 0.88, 0.82, 0.14, 14, (0.0, 0.0, 0.07), col, "mat_stone_dark")
    basin_wall = _ring("Fnt_Wall", 0.92, 0.76, 0.32, 14, (0.0, 0.0, 0.24), col, "mat_stone")
    rim = _ring("Fnt_Rim", 0.96, 0.74, 0.08, 14, (0.0, 0.0, 0.41), col, "mat_brass_aged")
    pillar = _cyl("Fnt_Pillar", 0.16, 0.12, 0.64, 10, (0.0, 0.0, 0.52), col, "mat_stone_dark")
    top_bowl = _ring("Fnt_TopBowl", 0.42, 0.18, 0.12, 12, (0.0, 0.0, 0.88), col, "mat_brass")
    top_cap = _cyl("Fnt_Cap", 0.14, 0.06, 0.14, 10, (0.0, 0.0, 0.98), col, "mat_brass")
    base = join_objects([basin_floor, basin_wall, rim, pillar, top_bowl, top_cap], "FountainBase", col)
    water = _cyl("Fnt_Water", 0.74, 0.74, 0.16, 14, (0.0, 0.0, 0.26), col, "mat_water_glow")
    water.name = "FountainWater"
    return [base, water]


def generate_valve() -> list[bpy.types.Object]:
    col = ensure_collection("TrainMachinery")
    stand = join_objects([
        _cyl("Vlv_Base", 0.22, 0.18, 0.14, 10, (0.0, 0.0, 0.07), col, "mat_iron_dark"),
        _cyl("Vlv_Pipe", 0.10, 0.10, 0.62, 10, (0.0, 0.0, 0.42), col, "mat_copper"),
        _cyl("Vlv_Flange", 0.16, 0.16, 0.08, 10, (0.0, 0.0, 0.72), col, "mat_brass"),
    ], "ValveStand", col)
    wheel_ring = _ring("Vlv_Ring", 0.28, 0.20, 0.06, 14, (0.0, 0.0, 0.0), col, "mat_velvet_red")
    wheel_parts = [
        wheel_ring,
        _box("Vlv_Spoke1", (0.46, 0.05, 0.045), (0.0, 0.0, 0.0), col, "mat_brass"),
        _box("Vlv_Spoke2", (0.05, 0.46, 0.045), (0.0, 0.0, 0.0), col, "mat_brass"),
        _cyl("Vlv_Hub", 0.08, 0.08, 0.08, 10, (0.0, 0.0, 0.0), col, "mat_brass"),
    ]
    wheel = join_objects(wheel_parts, "ValveWheel", col)
    wheel.location = (0.0, 0.0, 0.80)
    return [stand, wheel]


def generate_machine() -> list[bpy.types.Object]:
    col = ensure_collection("TrainMachinery")
    frame = join_objects([
        _box("Mch_Plinth", (1.50, 0.88, 0.20), (0.0, 0.0, 0.10), col, "mat_iron_dark"),
        _box("Mch_Body", (1.36, 0.72, 1.05), (0.0, 0.08, 0.70), col, "mat_steel"),
        _box("Mch_Trim", (1.42, 0.76, 0.08), (0.0, 0.08, 1.24), col, "mat_brass"),
        _cyl("Mch_Shaft1", 0.06, 0.06, 0.16, 8, (-0.38, -0.32, 0.78), col, "mat_brass", (math.pi / 2.0, 0.0, 0.0)),
        _cyl("Mch_Shaft2", 0.06, 0.06, 0.16, 8, (0.0, -0.32, 0.78), col, "mat_brass", (math.pi / 2.0, 0.0, 0.0)),
        _cyl("Mch_Shaft3", 0.06, 0.06, 0.16, 8, (0.38, -0.32, 0.78), col, "mat_brass", (math.pi / 2.0, 0.0, 0.0)),
    ], "MachineFrame", col)
    g1 = _cyl("GearWheel1", 0.18, 0.18, 0.08, 10, (-0.38, -0.38, 0.78), col, "mat_brass", (math.pi / 2.0, 0.0, 0.0))
    g2 = _cyl("GearWheel2", 0.24, 0.24, 0.08, 12, (0.0, -0.38, 0.78), col, "mat_copper", (math.pi / 2.0, 0.0, 0.0))
    g3 = _cyl("GearWheel3", 0.30, 0.30, 0.08, 12, (0.38, -0.38, 0.78), col, "mat_brass", (math.pi / 2.0, 0.0, 0.0))
    return [frame, g1, g2, g3]


def generate_clock() -> list[bpy.types.Object]:
    col = ensure_collection("TrainClocks")
    case = join_objects([
        _box("Clk_Base", (0.64, 0.44, 0.22), (0.0, 0.0, 0.11), col, "mat_mahogany_dark"),
        _box("Clk_Trunk", (0.48, 0.34, 1.10), (0.0, 0.0, 0.76), col, "mat_mahogany"),
        _box("Clk_Head", (0.58, 0.40, 0.56), (0.0, 0.0, 1.56), col, "mat_mahogany_dark"),
        _cyl("Clk_Rim", 0.24, 0.24, 0.06, 14, (0.0, -0.20, 1.56), col, "mat_brass", (math.pi / 2.0, 0.0, 0.0)),
        _cyl("Clk_Face", 0.20, 0.20, 0.04, 14, (0.0, -0.22, 1.56), col, "mat_paper_cream", (math.pi / 2.0, 0.0, 0.0)),
        _box("Clk_Crown", (0.64, 0.44, 0.10), (0.0, 0.0, 1.88), col, "mat_brass"),
    ], "ClockCase", col)
    # Pivot centered at face center (0, -0.25, 1.56) so Z rotation in Godot sweeps around face!
    hand_h = _box("ClockHourHand", (0.03, 0.03, 0.14), (0.0, 0.0, 0.06), col, "mat_iron_dark")
    hand_h.location = (0.0, -0.25, 1.56)
    hand_m = _box("ClockMinuteHand", (0.025, 0.03, 0.18), (0.0, 0.0, 0.08), col, "mat_velvet_red")
    hand_m.location = (0.0, -0.26, 1.56)
    return [case, hand_h, hand_m]


def generate_bookshelf() -> bpy.types.Object:
    col = ensure_collection("TrainLibrary")
    parts = [
        _box("Bk_Back", (1.58, 0.06, 1.94), (0.0, 0.22, 0.97), col, "mat_mahogany_dark"),
        _box("Bk_SideL", (0.08, 0.46, 1.94), (-0.76, 0.02, 0.97), col, "mat_mahogany_dark"),
        _box("Bk_SideR", (0.08, 0.46, 1.94), (0.76, 0.02, 0.97), col, "mat_mahogany_dark"),
        _box("Bk_Base", (1.60, 0.48, 0.12), (0.0, 0.02, 0.06), col, "mat_mahogany_dark"),
        _box("Bk_Crown", (1.68, 0.54, 0.12), (0.0, 0.02, 1.98), col, "mat_brass_aged"),
    ]
    book_mats = ["mat_velvet_red", "mat_book_blue", "mat_book_green", "mat_leather", "mat_brass_aged"]
    for row_i, sz in enumerate([0.46, 0.98, 1.48]):
        parts.append(_box(f"Bk_Shelf_{row_i}", (1.46, 0.42, 0.05), (0.0, 0.01, sz), col, "mat_mahogany"))
        for b_i in range(7):
            bx = -0.58 + b_i * 0.19
            bh = 0.34 + ((row_i + b_i) % 3) * 0.04
            parts.append(_box(f"Bk_Book_{row_i}_{b_i}", (0.14, 0.30, bh), (bx, -0.02, sz + 0.025 + bh * 0.5), col, book_mats[(row_i * 3 + b_i) % len(book_mats)]))
    return join_objects(parts, "TrainBookshelf", col)


def generate_piano() -> bpy.types.Object:
    col = ensure_collection("TrainMusic")
    parts = [
        _box("Pno_Body", (1.62, 0.68, 1.18), (0.0, 0.08, 0.59), col, "mat_mahogany_dark"),
        _box("Pno_KeyBed", (1.58, 0.46, 0.14), (0.0, -0.26, 0.72), col, "mat_mahogany"),
        _box("Pno_KeysWhite", (1.42, 0.24, 0.05), (0.0, -0.34, 0.80), col, "mat_ivory"),
        _box("Pno_Trim", (1.66, 0.72, 0.06), (0.0, 0.08, 1.20), col, "mat_brass"),
        _box("Pno_Desk", (0.76, 0.06, 0.30), (0.0, -0.14, 1.02), col, "mat_paper_cream"),
        _box("Pno_Bench", (0.94, 0.42, 0.44), (0.0, -0.78, 0.22), col, "mat_velvet_red"),
    ]
    for bi in [-0.52, -0.34, -0.04, 0.14, 0.32, 0.50]:
        parts.append(_box(f"Pno_Sharp_{int(bi * 100)}", (0.06, 0.14, 0.04), (bi, -0.30, 0.83), col, "mat_ebony"))
    return join_objects(parts, "TrainPiano", col)


def generate_orrery() -> list[bpy.types.Object]:
    col = ensure_collection("TrainObservatory")
    base = join_objects([
        _cyl("Orr_Pedestal", 0.38, 0.26, 0.76, 12, (0.0, 0.0, 0.38), col, "mat_mahogany_dark"),
        _cyl("Orr_Plate", 0.52, 0.52, 0.08, 14, (0.0, 0.0, 0.78), col, "mat_brass"),
        _cyl("Orr_Pillar", 0.04, 0.04, 0.42, 8, (0.0, 0.0, 1.00), col, "mat_brass"),
        _cyl("Orr_Sun", 0.14, 0.14, 0.22, 12, (0.0, 0.0, 1.24), col, "mat_gold_glow"),
    ], "OrreryBase", col)
    r1 = _ring("OrreryRing1", 0.52, 0.45, 0.04, 18, (0.0, 0.0, 1.22), col, "mat_brass", (0.28, 0.0, 0.0))
    r2 = _ring("OrreryRing2", 0.39, 0.33, 0.04, 18, (0.0, 0.0, 1.24), col, "mat_copper", (-0.36, 0.22, 0.0))
    r3 = _ring("OrreryRing3", 0.27, 0.22, 0.035, 16, (0.0, 0.0, 1.26), col, "mat_brass", (0.18, -0.34, 0.0))
    return [base, r1, r2, r3]


def generate_aquarium() -> list[bpy.types.Object]:
    col = ensure_collection("TrainAquarium")
    frame = join_objects([
        _box("Aq_Stand", (1.28, 0.72, 0.64), (0.0, 0.0, 0.32), col, "mat_mahogany_dark"),
        _box("Aq_TrimBot", (1.32, 0.76, 0.06), (0.0, 0.0, 0.65), col, "mat_brass"),
        _box("Aq_Post1", (0.07, 0.07, 0.92), (-0.58, -0.30, 1.12), col, "mat_brass"),
        _box("Aq_Post2", (0.07, 0.07, 0.92), (0.58, -0.30, 1.12), col, "mat_brass"),
        _box("Aq_Post3", (0.07, 0.07, 0.92), (-0.58, 0.30, 1.12), col, "mat_brass"),
        _box("Aq_Post4", (0.07, 0.07, 0.92), (0.58, 0.30, 1.12), col, "mat_brass"),
        _box("Aq_Glass", (1.16, 0.60, 0.88), (0.0, 0.0, 1.10), col, "mat_glass"),
        _box("Aq_TrimTop", (1.32, 0.76, 0.08), (0.0, 0.0, 1.58), col, "mat_brass"),
    ], "AquariumFrame", col)
    # Pivot placed at tank shelf Z=0.68 so Y-scaling in Godot keeps water bottom grounded!
    water = _box("TankWater", (1.08, 0.52, 0.78), (0.0, 0.0, 0.39), col, "mat_water_glow")
    water.location = (0.0, 0.0, 0.68)
    return [frame, water]


def generate_washer() -> bpy.types.Object:
    col = ensure_collection("TrainLaundry")
    parts = [
        _box("Wsh_Body", (0.94, 0.86, 1.08), (0.0, 0.0, 0.54), col, "mat_steel"),
        _box("Wsh_Top", (0.98, 0.90, 0.10), (0.0, 0.0, 1.10), col, "mat_brass"),
        _cyl("Wsh_DoorRim", 0.32, 0.32, 0.08, 14, (0.0, -0.44, 0.56), col, "mat_brass", (math.pi / 2.0, 0.0, 0.0)),
        _cyl("Wsh_DoorGlass", 0.25, 0.25, 0.05, 14, (0.0, -0.46, 0.56), col, "mat_water_glow", (math.pi / 2.0, 0.0, 0.0)),
        _cyl("Wsh_DialL", 0.06, 0.06, 0.06, 10, (-0.28, -0.44, 0.98), col, "mat_velvet_red", (math.pi / 2.0, 0.0, 0.0)),
        _cyl("Wsh_DialR", 0.06, 0.06, 0.06, 10, (0.28, -0.44, 0.98), col, "mat_brass", (math.pi / 2.0, 0.0, 0.0)),
    ]
    return join_objects(parts, "TrainWasher", col)


def generate_boiler() -> list[bpy.types.Object]:
    col = ensure_collection("TrainBoiler")
    body = join_objects([
        _box("Blr_Plinth", (1.42, 0.98, 0.20), (0.0, 0.0, 0.10), col, "mat_iron_dark"),
        _cyl("Blr_Drum", 0.52, 0.52, 1.28, 14, (0.0, 0.0, 0.84), col, "mat_iron_dark"),
        _cyl("Blr_Band1", 0.55, 0.55, 0.08, 14, (0.0, 0.0, 0.45), col, "mat_brass_aged"),
        _cyl("Blr_Band2", 0.55, 0.55, 0.08, 14, (0.0, 0.0, 1.15), col, "mat_brass_aged"),
        _cyl("Blr_Stack", 0.18, 0.15, 0.64, 10, (0.0, 0.12, 1.76), col, "mat_copper"),
        _box("Blr_Door", (0.48, 0.10, 0.42), (0.0, -0.52, 0.52), col, "mat_steel"),
    ], "BoilerBody", col)
    fire = _box("BoilerGlow", (0.36, 0.06, 0.28), (0.0, -0.55, 0.52), col, "mat_emergency_glow")
    return [body, fire]


def generate_printing_press() -> bpy.types.Object:
    col = ensure_collection("TrainPrinting")
    parts = [
        _box("Prt_Base", (1.48, 0.92, 0.68), (0.0, 0.0, 0.34), col, "mat_iron_dark"),
        _box("Prt_Bed", (1.32, 0.78, 0.08), (0.0, 0.0, 0.72), col, "mat_steel"),
        _cyl("Prt_Roller", 0.18, 0.18, 1.16, 12, (0.0, -0.05, 0.96), col, "mat_brass", (0.0, math.pi / 2.0, 0.0)),
        _box("Prt_ArmL", (0.12, 0.46, 0.64), (-0.64, 0.0, 1.00), col, "mat_iron_dark"),
        _box("Prt_ArmR", (0.12, 0.46, 0.64), (0.64, 0.0, 1.00), col, "mat_iron_dark"),
        _box("Prt_Paper", (0.62, 0.42, 0.03), (0.0, -0.18, 0.77), col, "mat_paper_cream"),
    ]
    return join_objects(parts, "PrintingPress", col)


def generate_easel() -> list[bpy.types.Object]:
    col = ensure_collection("TrainGallery")
    stand = join_objects([
        _box("Esl_LegL", (0.08, 0.10, 1.56), (-0.34, 0.12, 0.78), col, "mat_mahogany"),
        _box("Esl_LegR", (0.08, 0.10, 1.56), (0.34, 0.12, 0.78), col, "mat_mahogany"),
        _box("Esl_LegB", (0.08, 0.10, 1.48), (0.0, 0.46, 0.74), col, "mat_mahogany_dark"),
        _box("Esl_Frame", (0.98, 0.08, 0.84), (0.0, -0.02, 1.16), col, "mat_brass"),
    ], "GalleryEasel", col)
    canvas = _box("EaselCanvas", (0.82, 0.04, 0.68), (0.0, -0.05, 1.16), col, "mat_paper_cream")
    return [stand, canvas]


def generate_lab_bench() -> list[bpy.types.Object]:
    col = ensure_collection("TrainLab")
    bench = join_objects([
        _box("Lab_Body", (1.56, 0.76, 0.72), (0.0, 0.0, 0.36), col, "mat_mahogany_dark"),
        _box("Lab_Top", (1.64, 0.84, 0.08), (0.0, 0.0, 0.76), col, "mat_stone_dark"),
        _box("Lab_Rack", (1.36, 0.14, 0.56), (0.0, 0.28, 1.08), col, "mat_brass_aged"),
    ], "LabBench", col)
    f1 = _cyl("FlaskGreen", 0.12, 0.04, 0.32, 10, (-0.38, -0.10, 0.96), col, "mat_chem_green")
    f2 = _cyl("FlaskPurple", 0.12, 0.04, 0.32, 10, (0.0, -0.10, 0.96), col, "mat_chem_purple")
    f3 = _cyl("FlaskAmber", 0.12, 0.04, 0.32, 10, (0.38, -0.10, 0.96), col, "mat_chem_amber")
    return [bench, f1, f2, f3]


def generate_mirror_stand() -> list[bpy.types.Object]:
    col = ensure_collection("TrainMirrors")
    pedestal = join_objects([
        _cyl("Mir_Base", 0.30, 0.24, 0.14, 12, (0.0, 0.0, 0.07), col, "mat_iron_dark"),
        _cyl("Mir_Pole", 0.06, 0.06, 0.78, 10, (0.0, 0.0, 0.50), col, "mat_brass"),
    ], "MirrorStandBase", col)
    head = join_objects([
        _box("Mir_Frame", (0.64, 0.08, 0.76), (0.0, 0.0, 0.0), col, "mat_brass"),
        _box("Mir_Face", (0.52, 0.10, 0.64), (0.0, -0.01, 0.0), col, "mat_mirror"),
    ], "MirrorHead", col)
    head.location = (0.0, 0.0, 1.15)
    return [pedestal, head]


def generate_frozen_lock() -> list[bpy.types.Object]:
    col = ensure_collection("TrainCold")
    lock_body = join_objects([
        _cyl("FL_Post", 0.14, 0.18, 0.85, 10, (0.0, 0.0, 0.425), col, "mat_iron_dark"),
        _box("FL_Padlock", (0.34, 0.18, 0.38), (0.0, 0.0, 0.92), col, "mat_brass_aged"),
        _ring("FL_Shackle", 0.14, 0.08, 0.08, 12, (0.0, 0.0, 1.16), col, "mat_steel", (math.pi / 2.0, 0.0, 0.0)),
    ], "FrozenLockCore", col)
    ice = join_objects([
        _cyl("FL_IceMain", 0.34, 0.14, 0.78, 6, (0.0, 0.0, 0.96), col, "mat_frost_blue"),
        _cyl("FL_IceShard1", 0.18, 0.02, 0.54, 5, (-0.18, -0.06, 0.86), col, "mat_frost_blue", (0.2, 0.35, 0.0)),
        _cyl("FL_IceShard2", 0.16, 0.02, 0.48, 5, (0.18, 0.05, 0.90), col, "mat_frost_blue", (-0.2, -0.3, 0.0)),
    ], "IceLockBlock", col)
    return [lock_body, ice]


def generate_master_core() -> list[bpy.types.Object]:
    col = ensure_collection("TrainFinale")
    plinth = join_objects([
        _cyl("MC_Base", 1.25, 1.10, 0.32, 8, (0.0, 0.0, 0.16), col, "mat_iron_dark"),
        _cyl("MC_Ring", 1.05, 0.95, 0.22, 8, (0.0, 0.0, 0.42), col, "mat_brass"),
        _cyl("MC_Hub", 0.42, 0.36, 0.92, 8, (0.0, 0.0, 0.96), col, "mat_mahogany_dark"),
    ], "MasterCoreBase", col)
    objs: list[bpy.types.Object] = [plinth]
    for i in range(6):
        ang = float(i) * (math.tau / 6.0)
        ox = math.cos(ang) * 0.62
        oy = math.sin(ang) * 0.62
        seg = _cyl(f"CoreSegment_{i}", 0.14, 0.10, 0.36, 8, (ox, oy, 0.92), col, "mat_emergency_glow")
        objs.append(seg)
    crown = _cyl("CoreCrystal", 0.24, 0.04, 0.42, 6, (0.0, 0.0, 1.62), col, "mat_water_glow")
    objs.append(crown)
    return objs


def generate_act_small_props() -> dict[str, list[bpy.types.Object]]:
    col = ensure_collection("TrainActSmallProps")
    out: dict[str, list[bpy.types.Object]] = {}

    out["prop_wires"] = [join_objects([
        _cyl("Wire_R", 0.03, 0.03, 0.34, 8, (-0.06, 0.0, 0.03), col, "mat_velvet_red", (0.0, math.pi / 2.0, 0.0)),
        _cyl("Wire_B", 0.03, 0.03, 0.34, 8, (0.0, 0.04, 0.04), col, "mat_book_blue", (0.0, math.pi / 2.0, 0.2)),
        _cyl("Wire_G", 0.03, 0.03, 0.34, 8, (0.05, -0.04, 0.03), col, "mat_brass", (0.0, math.pi / 2.0, -0.2)),
    ], "PropWires", col)]

    out["prop_gear"] = [join_objects([
        _cyl("Gear_Hub", 0.16, 0.16, 0.06, 10, (0.0, 0.0, 0.03), col, "mat_brass"),
        _box("Gear_T1", (0.38, 0.07, 0.05), (0.0, 0.0, 0.03), col, "mat_brass"),
        _box("Gear_T2", (0.07, 0.38, 0.05), (0.0, 0.0, 0.03), col, "mat_brass"),
    ], "PropGear", col)]

    out["prop_clock_hand"] = [join_objects([
        _box("CH_Blade", (0.05, 0.32, 0.02), (0.0, 0.10, 0.02), col, "mat_brass"),
        _cyl("CH_Ring", 0.05, 0.05, 0.03, 10, (0.0, -0.06, 0.02), col, "mat_brass"),
    ], "PropClockHand", col)]

    out["prop_track_piece"] = [join_objects([
        _box("Trk_Tie1", (0.36, 0.06, 0.03), (0.0, -0.10, 0.015), col, "mat_mahogany"),
        _box("Trk_Tie2", (0.36, 0.06, 0.03), (0.0, 0.10, 0.015), col, "mat_mahogany"),
        _box("Trk_RailL", (0.04, 0.36, 0.04), (-0.11, 0.0, 0.04), col, "mat_steel"),
        _box("Trk_RailR", (0.04, 0.36, 0.04), (0.11, 0.0, 0.04), col, "mat_steel"),
    ], "PropTrackPiece", col)]

    out["prop_mini_loco"] = [join_objects([
        _box("Loco_Chassis", (0.24, 0.48, 0.08), (0.0, 0.0, 0.06), col, "mat_iron_dark"),
        _cyl("Loco_Boiler", 0.09, 0.09, 0.28, 10, (0.0, -0.06, 0.17), col, "mat_velvet_red", (math.pi / 2.0, 0.0, 0.0)),
        _box("Loco_Cab", (0.22, 0.16, 0.22), (0.0, 0.14, 0.20), col, "mat_brass"),
        _cyl("Loco_Stack", 0.04, 0.05, 0.12, 8, (0.0, -0.16, 0.28), col, "mat_brass"),
    ], "PropMiniLoco", col)]

    out["prop_pipe"] = [join_objects([
        _cyl("Pipe_Body", 0.06, 0.06, 0.38, 10, (0.0, 0.0, 0.06), col, "mat_copper", (0.0, math.pi / 2.0, 0.0)),
        _cyl("Pipe_FlgL", 0.09, 0.09, 0.05, 10, (-0.18, 0.0, 0.06), col, "mat_brass", (0.0, math.pi / 2.0, 0.0)),
        _cyl("Pipe_FlgR", 0.09, 0.09, 0.05, 10, (0.18, 0.0, 0.06), col, "mat_brass", (0.0, math.pi / 2.0, 0.0)),
    ], "PropPipe", col)]

    out["prop_keycard"] = [join_objects([
        _box("KC_Card", (0.26, 0.17, 0.02), (0.0, 0.0, 0.015), col, "mat_paper_cream"),
        _box("KC_Stripe", (0.26, 0.04, 0.024), (0.0, -0.04, 0.016), col, "mat_iron_dark"),
        _box("KC_Chip", (0.06, 0.05, 0.024), (-0.07, 0.03, 0.016), col, "mat_brass"),
    ], "PropKeycard", col)]

    out["prop_flask"] = [join_objects([
        _cyl("Flk_Bulb", 0.11, 0.04, 0.18, 10, (0.0, 0.0, 0.09), col, "mat_chem_green"),
        _cyl("Flk_Neck", 0.04, 0.04, 0.10, 8, (0.0, 0.0, 0.22), col, "mat_glass"),
    ], "PropFlask", col)]

    out["prop_flask_blue"] = [join_objects([
        _cyl("FlkB_Bulb", 0.11, 0.04, 0.18, 10, (0.0, 0.0, 0.09), col, "mat_chem_blue"),
        _cyl("FlkB_Neck", 0.04, 0.04, 0.10, 8, (0.0, 0.0, 0.22), col, "mat_glass"),
    ], "PropFlaskBlue", col)]

    out["prop_flask_amber"] = [join_objects([
        _cyl("FlkA_Bulb", 0.11, 0.04, 0.18, 10, (0.0, 0.0, 0.09), col, "mat_chem_amber"),
        _cyl("FlkA_Neck", 0.04, 0.04, 0.10, 8, (0.0, 0.0, 0.22), col, "mat_glass"),
    ], "PropFlaskAmber", col)]

    out["prop_blueprint"] = [join_objects([
        _box("BP_Sheet", (0.38, 0.28, 0.02), (0.0, 0.0, 0.01), col, "mat_blueprint"),
        _box("BP_Grid", (0.30, 0.20, 0.01), (0.0, 0.0, 0.022), col, "mat_paper_cream"),
    ], "PropBlueprint", col)]

    out["prop_lens"] = [join_objects([
        _cyl("Lens_Prism", 0.16, 0.02, 0.24, 3, (0.0, 0.0, 0.12), col, "mat_water_glow"),
        _cyl("Lens_Rim", 0.17, 0.17, 0.04, 8, (0.0, 0.0, 0.02), col, "mat_brass"),
    ], "PropLens", col)]

    return out
