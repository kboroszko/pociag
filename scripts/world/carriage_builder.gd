class_name CarriageBuilder
extends RefCounted
## Builds stylized low-poly Orient Express 3D carriage environments, distinct per-act themes,
## Blender .glb machinery/furniture, and interactive props across all 30 carriages.

const SCENE_VELVET_SOFA: PackedScene = preload("res://assets/models/train_velvet_sofa.glb")
const SCENE_TABLE: PackedScene = preload("res://assets/models/train_table.glb")
const SCENE_LAMP: PackedScene = preload("res://assets/models/train_lamp.glb")
const SCENE_CABINET: PackedScene = preload("res://assets/models/train_cabinet.glb")
const SCENE_SUITCASE: PackedScene = preload("res://assets/models/train_suitcase.glb")
const SCENE_DOOR: PackedScene = preload("res://assets/models/train_door.glb")
const SCENE_WALL_PANEL: PackedScene = preload("res://assets/models/train_wall_panel.glb")
const SCENE_FUSE_BOX: PackedScene = preload("res://assets/models/train_fuse_box.glb")
const SCENE_CRATE_WOOD: PackedScene = preload("res://assets/models/train_crate_wood.glb")
const SCENE_CRATE_HEAVY: PackedScene = preload("res://assets/models/train_crate_heavy.glb")
const SCENE_TROLLEY: PackedScene = preload("res://assets/models/train_trolley.glb")
const SCENE_TRUNK: PackedScene = preload("res://assets/models/train_trunk.glb")
const SCENE_LEVER: PackedScene = preload("res://assets/models/train_lever.glb")

const SCENE_GENERATOR: PackedScene = preload("res://assets/models/train_generator.glb")
const SCENE_CONTROL_PANEL: PackedScene = preload("res://assets/models/train_control_panel.glb")
const SCENE_DINING_TABLE: PackedScene = preload("res://assets/models/train_dining_table.glb")
const SCENE_PLANTER: PackedScene = preload("res://assets/models/train_planter.glb")
const SCENE_FOUNTAIN: PackedScene = preload("res://assets/models/train_fountain.glb")
const SCENE_VALVE: PackedScene = preload("res://assets/models/train_valve.glb")
const SCENE_MACHINE: PackedScene = preload("res://assets/models/train_machine.glb")
const SCENE_CLOCK: PackedScene = preload("res://assets/models/train_clock.glb")
const SCENE_BOOKSHELF: PackedScene = preload("res://assets/models/train_bookshelf.glb")
const SCENE_PIANO: PackedScene = preload("res://assets/models/train_piano.glb")
const SCENE_ORRERY: PackedScene = preload("res://assets/models/train_orrery.glb")
const SCENE_AQUARIUM: PackedScene = preload("res://assets/models/train_aquarium.glb")
const SCENE_WASHER: PackedScene = preload("res://assets/models/train_washer.glb")
const SCENE_BOILER: PackedScene = preload("res://assets/models/train_boiler.glb")
const SCENE_PRINTING_PRESS: PackedScene = preload("res://assets/models/train_printing_press.glb")
const SCENE_EASEL: PackedScene = preload("res://assets/models/train_easel.glb")
const SCENE_LAB_BENCH: PackedScene = preload("res://assets/models/train_lab_bench.glb")
const SCENE_MIRROR_STAND: PackedScene = preload("res://assets/models/train_mirror_stand.glb")
const SCENE_FROZEN_LOCK: PackedScene = preload("res://assets/models/train_frozen_lock.glb")
const SCENE_MASTER_CORE: PackedScene = preload("res://assets/models/train_master_core.glb")

const PROP_SCENES: Dictionary = {
	"coffee_cups": preload("res://assets/models/prop_coffee_cups.glb"),
	"newspaper": preload("res://assets/models/prop_newspaper.glb"),
	"wristwatch": preload("res://assets/models/prop_wristwatch.glb"),
	"photo_frame": preload("res://assets/models/prop_photo_frame.glb"),
	"heavy_weight": preload("res://assets/models/prop_heavy_weight.glb"),
	"weight_10": preload("res://assets/models/prop_heavy_weight.glb"),
	"weight_20": preload("res://assets/models/prop_heavy_weight.glb"),
	"weight_30": preload("res://assets/models/prop_heavy_weight.glb"),
	"small_key": preload("res://assets/models/prop_key.glb"),
	"carriage2_key": preload("res://assets/models/prop_key.glb"),
	"dining_key": preload("res://assets/models/prop_key.glb"),
	"greenhouse_key": preload("res://assets/models/prop_key.glb"),
	"clock_key": preload("res://assets/models/prop_key.glb"),
	"storage_key": preload("res://assets/models/prop_key.glb"),
	"library_key": preload("res://assets/models/prop_key.glb"),
	"aquarium_key": preload("res://assets/models/prop_key.glb"),
	"music_key": preload("res://assets/models/prop_key.glb"),
	"observatory_key": preload("res://assets/models/prop_key.glb"),
	"laundry_key": preload("res://assets/models/prop_key.glb"),
	"elevator_key": preload("res://assets/models/prop_key.glb"),
	"gallery_key": preload("res://assets/models/prop_key.glb"),
	"lab_key": preload("res://assets/models/prop_key.glb"),
	"exit_key": preload("res://assets/models/prop_key.glb"),
	"screwdriver": preload("res://assets/models/prop_screwdriver.glb"),
	"pump_handle": preload("res://assets/models/prop_screwdriver.glb"),
	"fuse": preload("res://assets/models/prop_fuse.glb"),
	"spare_fuse": preload("res://assets/models/prop_fuse.glb"),
	"ticket": preload("res://assets/models/prop_ticket.glb"),
	"ticket_stamped": preload("res://assets/models/prop_ticket.glb"),
	"conductor_uniform": preload("res://assets/models/prop_conductor_uniform.glb"),
	"wires": preload("res://assets/models/prop_wires.glb"),
	"gear_small": preload("res://assets/models/prop_gear.glb"),
	"gear_medium": preload("res://assets/models/prop_gear.glb"),
	"gear_large": preload("res://assets/models/prop_gear.glb"),
	"drive_gear": preload("res://assets/models/prop_gear.glb"),
	"clock_hand": preload("res://assets/models/prop_clock_hand.glb"),
	"clock_hand_2": preload("res://assets/models/prop_clock_hand.glb"),
	"track_piece": preload("res://assets/models/prop_track_piece.glb"),
	"track_piece_2": preload("res://assets/models/prop_track_piece.glb"),
	"mini_loco": preload("res://assets/models/prop_mini_loco.glb"),
	"pipe_connector": preload("res://assets/models/prop_pipe.glb"),
	"pipe_1": preload("res://assets/models/prop_pipe.glb"),
	"pipe_2": preload("res://assets/models/prop_pipe.glb"),
	"pipe_3": preload("res://assets/models/prop_pipe.glb"),
	"coolant_pipe": preload("res://assets/models/prop_pipe.glb"),
	"keycard": preload("res://assets/models/prop_keycard.glb"),
	"flask_a": preload("res://assets/models/prop_flask.glb"),
	"flask_b": preload("res://assets/models/prop_flask_blue.glb"),
	"flask_c": preload("res://assets/models/prop_flask_amber.glb"),
	"blueprint": preload("res://assets/models/prop_blueprint.glb"),
	"ingredient_kit": preload("res://assets/models/prop_flask.glb"),
	"laundry_delicate": preload("res://assets/models/prop_conductor_uniform.glb"),
	"laundry_linen": preload("res://assets/models/prop_newspaper.glb"),
	"laundry_wool": preload("res://assets/models/prop_conductor_uniform.glb"),
	"splitting_lens": preload("res://assets/models/prop_lens.glb"),
	"lens": preload("res://assets/models/prop_lens.glb"),
}

const CARRIAGE_LENGTH: float = 16.2
const GANGWAY_LENGTH: float = 1.4
const CARRIAGE_PITCH: float = CARRIAGE_LENGTH + GANGWAY_LENGTH
const CARRIAGE_WIDTH: float = 6.4
const WALL_HEIGHT: float = 2.85

const THEME_PALETTES: Dictionary = {
	"luxury": {
		"floor": Color(0.20, 0.08, 0.05), "wall": Color(0.23, 0.09, 0.06), "wall_dark": Color(0.14, 0.05, 0.04),
		"trim": Color(0.84, 0.64, 0.24), "carpet": Color(0.52, 0.07, 0.10), "accent": Color(0.76, 0.57, 0.20),
		"curtain": Color(0.11, 0.22, 0.44), "win": "curtains", "metal": 0.0, "dark": false, "lamp_col": Color(1.0, 0.84, 0.52),
	},
	"dark_luxury": {
		"floor": Color(0.20, 0.08, 0.05), "wall": Color(0.23, 0.09, 0.06), "wall_dark": Color(0.14, 0.05, 0.04),
		"trim": Color(0.84, 0.64, 0.24), "carpet": Color(0.52, 0.07, 0.10), "accent": Color(0.76, 0.57, 0.20),
		"curtain": Color(0.11, 0.22, 0.44), "win": "curtains", "metal": 0.0, "dark": true, "lamp_col": Color(1.0, 0.84, 0.52),
	},
	"baggage": {
		"floor": Color(0.24, 0.14, 0.09), "wall": Color(0.30, 0.19, 0.12), "wall_dark": Color(0.16, 0.17, 0.20),
		"trim": Color(0.56, 0.44, 0.22), "carpet": Color(0.14, 0.15, 0.18), "accent": Color(0.16, 0.17, 0.20),
		"curtain": Color(0.14, 0.15, 0.18), "win": "bars", "metal": 0.45, "dark": false, "lamp_col": Color(1.0, 0.80, 0.46),
	},
	"maintenance": {
		"floor": Color(0.16, 0.17, 0.20), "wall": Color(0.22, 0.24, 0.28), "wall_dark": Color(0.12, 0.13, 0.16),
		"trim": Color(0.78, 0.56, 0.22), "carpet": Color(0.26, 0.22, 0.12), "accent": Color(0.78, 0.58, 0.18),
		"curtain": Color(0.18, 0.20, 0.24), "win": "bars", "metal": 0.55, "dark": false, "lamp_col": Color(1.0, 0.86, 0.58),
	},
	"dining": {
		"floor": Color(0.22, 0.10, 0.06), "wall": Color(0.28, 0.11, 0.08), "wall_dark": Color(0.16, 0.06, 0.05),
		"trim": Color(0.88, 0.68, 0.26), "carpet": Color(0.44, 0.08, 0.12), "accent": Color(0.84, 0.66, 0.24),
		"curtain": Color(0.56, 0.12, 0.16), "win": "curtains", "metal": 0.0, "dark": false, "lamp_col": Color(1.0, 0.88, 0.60),
	},
	"greenhouse": {
		"floor": Color(0.22, 0.26, 0.20), "wall": Color(0.16, 0.28, 0.22), "wall_dark": Color(0.12, 0.20, 0.16),
		"trim": Color(0.72, 0.56, 0.26), "carpet": Color(0.24, 0.34, 0.22), "accent": Color(0.42, 0.58, 0.34),
		"curtain": Color(0.18, 0.36, 0.24), "win": "botanical", "metal": 0.15, "dark": false, "lamp_col": Color(0.86, 1.0, 0.78),
	},
	"workshop": {
		"floor": Color(0.20, 0.14, 0.10), "wall": Color(0.28, 0.18, 0.12), "wall_dark": Color(0.15, 0.14, 0.16),
		"trim": Color(0.82, 0.58, 0.22), "carpet": Color(0.18, 0.19, 0.22), "accent": Color(0.68, 0.44, 0.20),
		"curtain": Color(0.16, 0.18, 0.22), "win": "bars", "metal": 0.35, "dark": false, "lamp_col": Color(1.0, 0.82, 0.50),
	},
	"aquarium": {
		"floor": Color(0.12, 0.18, 0.24), "wall": Color(0.10, 0.20, 0.28), "wall_dark": Color(0.06, 0.12, 0.18),
		"trim": Color(0.76, 0.62, 0.28), "carpet": Color(0.12, 0.32, 0.42), "accent": Color(0.24, 0.68, 0.82),
		"curtain": Color(0.10, 0.26, 0.42), "win": "curtains", "metal": 0.25, "dark": false, "lamp_col": Color(0.64, 0.92, 1.0),
	},
	"observatory": {
		"floor": Color(0.10, 0.10, 0.18), "wall": Color(0.12, 0.12, 0.24), "wall_dark": Color(0.07, 0.07, 0.15),
		"trim": Color(0.86, 0.68, 0.28), "carpet": Color(0.14, 0.14, 0.34), "accent": Color(0.92, 0.78, 0.36),
		"curtain": Color(0.10, 0.12, 0.30), "win": "starry", "metal": 0.10, "dark": false, "lamp_col": Color(0.86, 0.88, 1.0),
	},
	"cold_storage": {
		"floor": Color(0.28, 0.36, 0.44), "wall": Color(0.24, 0.34, 0.42), "wall_dark": Color(0.16, 0.22, 0.30),
		"trim": Color(0.66, 0.82, 0.92), "carpet": Color(0.36, 0.50, 0.62), "accent": Color(0.72, 0.90, 1.0),
		"curtain": Color(0.22, 0.34, 0.46), "win": "frosted", "metal": 0.45, "dark": false, "lamp_col": Color(0.80, 0.94, 1.0),
	},
	"laboratory": {
		"floor": Color(0.16, 0.18, 0.20), "wall": Color(0.18, 0.22, 0.24), "wall_dark": Color(0.11, 0.14, 0.16),
		"trim": Color(0.78, 0.58, 0.24), "carpet": Color(0.14, 0.26, 0.24), "accent": Color(0.32, 0.78, 0.56),
		"curtain": Color(0.14, 0.24, 0.28), "win": "bars", "metal": 0.35, "dark": false, "lamp_col": Color(0.84, 1.0, 0.88),
	},
	"finale": {
		"floor": Color(0.20, 0.08, 0.07), "wall": Color(0.24, 0.08, 0.08), "wall_dark": Color(0.14, 0.05, 0.06),
		"trim": Color(0.94, 0.74, 0.28), "carpet": Color(0.56, 0.08, 0.14), "accent": Color(0.96, 0.80, 0.34),
		"curtain": Color(0.16, 0.20, 0.48), "win": "curtains", "metal": 0.15, "dark": false, "lamp_col": Color(1.0, 0.88, 0.58),
	},
	"library": {
		"floor": Color(0.18, 0.11, 0.07), "wall": Color(0.20, 0.13, 0.08), "wall_dark": Color(0.12, 0.08, 0.05),
		"trim": Color(0.80, 0.62, 0.26), "carpet": Color(0.12, 0.30, 0.20), "accent": Color(0.78, 0.62, 0.24),
		"curtain": Color(0.10, 0.26, 0.18), "win": "curtains", "metal": 0.0, "dark": false, "lamp_col": Color(1.0, 0.86, 0.56),
	},
	"music": {
		"floor": Color(0.22, 0.09, 0.08), "wall": Color(0.26, 0.10, 0.12), "wall_dark": Color(0.15, 0.06, 0.08),
		"trim": Color(0.88, 0.70, 0.28), "carpet": Color(0.42, 0.08, 0.22), "accent": Color(0.88, 0.72, 0.30),
		"curtain": Color(0.36, 0.08, 0.20), "win": "curtains", "metal": 0.0, "dark": false, "lamp_col": Color(1.0, 0.86, 0.62),
	},
	"laundry": {
		"floor": Color(0.26, 0.28, 0.32), "wall": Color(0.24, 0.30, 0.36), "wall_dark": Color(0.15, 0.19, 0.24),
		"trim": Color(0.72, 0.68, 0.58), "carpet": Color(0.20, 0.32, 0.42), "accent": Color(0.58, 0.72, 0.82),
		"curtain": Color(0.20, 0.30, 0.40), "win": "bars", "metal": 0.35, "dark": false, "lamp_col": Color(0.92, 0.95, 1.0),
	},
	"security": {
		"floor": Color(0.14, 0.15, 0.18), "wall": Color(0.18, 0.20, 0.24), "wall_dark": Color(0.10, 0.11, 0.14),
		"trim": Color(0.70, 0.56, 0.24), "carpet": Color(0.18, 0.14, 0.16), "accent": Color(0.68, 0.22, 0.20),
		"curtain": Color(0.14, 0.16, 0.20), "win": "bars", "metal": 0.60, "dark": false, "lamp_col": Color(0.88, 0.92, 1.0),
	},
	"boiler": {
		"floor": Color(0.18, 0.13, 0.10), "wall": Color(0.24, 0.16, 0.12), "wall_dark": Color(0.14, 0.11, 0.10),
		"trim": Color(0.78, 0.48, 0.24), "carpet": Color(0.22, 0.17, 0.14), "accent": Color(0.66, 0.36, 0.18),
		"curtain": Color(0.18, 0.14, 0.12), "win": "bars", "metal": 0.55, "dark": false, "lamp_col": Color(1.0, 0.78, 0.44),
	},
	"gallery": {
		"floor": Color(0.26, 0.18, 0.12), "wall": Color(0.32, 0.26, 0.20), "wall_dark": Color(0.20, 0.15, 0.11),
		"trim": Color(0.90, 0.72, 0.28), "carpet": Color(0.46, 0.10, 0.14), "accent": Color(0.88, 0.70, 0.26),
		"curtain": Color(0.42, 0.10, 0.14), "win": "curtains", "metal": 0.0, "dark": false, "lamp_col": Color(1.0, 0.94, 0.80),
	},
	"kitchen": {
		"floor": Color(0.28, 0.24, 0.20), "wall": Color(0.32, 0.22, 0.16), "wall_dark": Color(0.18, 0.12, 0.09),
		"trim": Color(0.82, 0.52, 0.26), "carpet": Color(0.34, 0.26, 0.20), "accent": Color(0.74, 0.44, 0.22),
		"curtain": Color(0.26, 0.16, 0.12), "win": "curtains", "metal": 0.25, "dark": false, "lamp_col": Color(1.0, 0.88, 0.62),
	},
	"mirror_hall": {
		"floor": Color(0.14, 0.14, 0.20), "wall": Color(0.16, 0.16, 0.26), "wall_dark": Color(0.09, 0.09, 0.16),
		"trim": Color(0.82, 0.84, 0.90), "carpet": Color(0.20, 0.18, 0.36), "accent": Color(0.74, 0.78, 0.92),
		"curtain": Color(0.14, 0.14, 0.32), "win": "starry", "metal": 0.35, "dark": false, "lamp_col": Color(0.88, 0.92, 1.0),
	},
}


static func get_prop_scene(prop_id: String) -> PackedScene:
	return PROP_SCENES.get(prop_id, null) as PackedScene


static func _make_mat(color: Color, roughness: float = 0.8, metallic: float = 0.0, emission: Color = Color.BLACK, emission_energy: float = 0.0, alpha: float = 1.0) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = roughness
	mat.metallic = metallic
	if emission_energy > 0.0:
		mat.emission_enabled = true
		mat.emission = emission
		mat.emission_energy_multiplier = emission_energy
	if alpha < 0.99:
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.albedo_color.a = alpha
	return mat


static func _add_box_mesh(parent: Node3D, node_name: String, size: Vector3, pos: Vector3, mat: Material, with_collider: bool = false) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = node_name
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = mat
	mi.position = pos
	parent.add_child(mi)

	if with_collider:
		var body := StaticBody3D.new()
		body.name = node_name + "_Body"
		body.position = pos
		var col := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = size
		col.shape = shape
		body.add_child(col)
		parent.add_child(body)
	return mi


static func _add_static_box_collider(parent: Node3D, size: Vector3, pos: Vector3, layer: int = 1) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.position = pos
	body.collision_layer = layer
	body.collision_mask = 0
	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	col.shape = shape
	body.add_child(col)
	parent.add_child(body)
	return body


static func build_carriage(level_def: LevelDefinition, world_root: Node3D) -> Dictionary:
	var theme: String = level_def.carriage_theme
	var c_num: int = CarriageVariations.parse_carriage_number(level_def.level_id)
	var profile: Dictionary = CarriageVariations.get_profile(c_num, theme)
	var pal: Dictionary = THEME_PALETTES.get(theme, THEME_PALETTES["luxury"]) as Dictionary
	var is_dark: bool = bool(pal.get("dark", false))
	var win_style: String = str(pal.get("win", "curtains"))

	var shell := Node3D.new()
	shell.name = "CarriageShell"
	world_root.add_child(shell)

	var mat_floor: StandardMaterial3D = _make_mat(pal["floor"], 0.76)
	var mat_wall: StandardMaterial3D = _make_mat(pal["wall"], 0.72)
	var mat_wall_dark: StandardMaterial3D = _make_mat(pal["wall_dark"], 0.65, float(pal.get("metal", 0.0)))
	var mat_trim: StandardMaterial3D = _make_mat(pal["trim"], 0.50, 0.65)
	var mat_accent: StandardMaterial3D = _make_mat(pal["accent"], 0.84)
	var mat_curtain: StandardMaterial3D = _make_mat(pal["curtain"], 0.88)
	var win_tint: Color = Color(0.54, 0.78, 0.94, 0.58) if win_style == "frosted" else Color(0.12, 0.20, 0.36, 0.45)
	var mat_win_glass: StandardMaterial3D = _make_mat(win_tint, 0.12, 0.0, Color(0.08, 0.14, 0.28), 0.35, 0.48)
	var mat_iron: StandardMaterial3D = _make_mat(Color(0.14, 0.15, 0.18), 0.55, 0.7)

	# 1. Floor + Floor Collider + Per-Carriage Floor/Carpet Pattern
	_add_box_mesh(shell, "Floor", Vector3(CARRIAGE_LENGTH, 0.24, CARRIAGE_WIDTH), Vector3(0.0, -0.12, 0.0), mat_floor, true)
	CarriageVariations.build_floor_pattern(shell, profile, pal)

	# 2. Underframe, Exterior Rail Sleepers & Track Rails
	_add_box_mesh(shell, "ChassisBeam", Vector3(CARRIAGE_LENGTH + 0.6, 0.34, CARRIAGE_WIDTH + 0.3), Vector3(0.0, -0.42, 0.0), mat_iron)
	for wx: float in [-6.2, -5.0, 5.0, 6.2]:
		_add_box_mesh(shell, "WheelBogie_%d" % int(wx * 10), Vector3(0.55, 0.35, CARRIAGE_WIDTH + 0.36), Vector3(wx, -0.68, 0.0), mat_iron)
	for rz: float in [-1.9, 1.9]:
		_add_box_mesh(shell, "TrackRail_%d" % int(rz * 10), Vector3(24.0, 0.08, 0.14), Vector3(0.0, -0.90, rz), mat_iron)

	# 3. Back Wall, Wainscoting, Windows & Overhead Structure (varied per carriage)
	var wall_res: Dictionary = CarriageVariations.build_back_wall_and_windows(
		shell, profile, pal, win_style, mat_wall, mat_wall_dark, mat_trim, mat_curtain, mat_win_glass, mat_iron
	)
	var window_nodes: Array[Node3D] = wall_res["window_nodes"] as Array[Node3D]
	var sconce_xs: Array = wall_res["sconce_xs"] as Array
	var pillars: Array = wall_res["pillars"] as Array

	# 4. End Walls (Left x=-8.1, Right x=+8.1) with door cutaways (shadow-free so SunLight illuminates Exit Door)
	for side: int in [-1, 1]:
		var ex: float = float(side) * 8.08
		var tag: String = "West" if side < 0 else "East"
		var wn := _add_box_mesh(shell, tag + "WallN", Vector3(0.22, WALL_HEIGHT, 2.45), Vector3(ex, WALL_HEIGHT * 0.5, -2.02), mat_wall, true)
		var ws := _add_box_mesh(shell, tag + "WallS", Vector3(0.22, WALL_HEIGHT, 2.45), Vector3(ex, WALL_HEIGHT * 0.5, 2.02), mat_wall, true)
		var wt := _add_box_mesh(shell, tag + "WallTop", Vector3(0.22, 0.56, 1.60), Vector3(ex, 2.57, 0.0), mat_wall_dark)
		wn.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		ws.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		wt.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	# 5. Front Cutaway Rail (z = +3.24)
	_add_box_mesh(shell, "FrontCutawayWall", Vector3(CARRIAGE_LENGTH, 0.36, 0.18), Vector3(0.0, 0.18, 3.24), mat_wall_dark, true)
	_add_box_mesh(shell, "FrontCutawayBrass", Vector3(CARRIAGE_LENGTH, 0.06, 0.22), Vector3(0.0, 0.37, 3.24), mat_trim)

	# 6. Wall Sconce Lamps & Lights + Small Architectural Features
	var carriage_lights: Array[Light3D] = []
	var lamp_bulbs: Array[MeshInstance3D] = []
	CarriageVariations.build_sconces(shell, level_def, profile, pal, is_dark, mat_trim, mat_iron, sconce_xs, carriage_lights, lamp_bulbs)
	CarriageVariations.build_small_features(shell, level_def, profile, pal, pillars, sconce_xs, mat_wall_dark, mat_trim, mat_iron, mat_accent)

	if is_dark:
		for ex: float in [-7.2, 7.2]:
			var em_mat := _make_mat(Color(0.95, 0.24, 0.14), 0.4, 0.0, Color(0.95, 0.24, 0.14), 1.4)
			_add_box_mesh(shell, "EmergencyBulb_%d" % int(ex), Vector3(0.14, 0.14, 0.10), Vector3(ex, 2.38, -3.14), em_mat)
			var em_light := OmniLight3D.new()
			em_light.position = Vector3(ex, 2.15, -2.5)
			em_light.light_color = Color(0.95, 0.30, 0.18)
			em_light.light_energy = 0.42
			em_light.omni_range = 4.2
			shell.add_child(em_light)

	# 7. Exterior environment is managed by CountrysideScroller outside the windows

	# 8. Entrance Door & Exit Door
	var entrance_door: Node3D = SCENE_DOOR.instantiate() as Node3D
	entrance_door.name = "EntranceDoor"
	entrance_door.position = Vector3(-7.96, 0.0, 0.0)
	entrance_door.rotation.y = PI * 0.5
	shell.add_child(entrance_door)
	var ent_inter := InteractableObject.new()
	ent_inter.object_id = "entrance_door"
	var prev_id: String = GameManager.get_previous_level_id(level_def.level_id)
	var has_rear_balcony: bool = level_def.level_id == GameConstants.INITIAL_LEVEL_ID
	if GameManager.can_enter_previous_level(level_def.level_id) and not prev_id.is_empty():
		var prev_title: String = str(GameConstants.CARRIAGE_TITLES.get(prev_id, prev_id))
		ent_inter.display_name = "Previous Carriage"
		ent_inter.description = "Step back into %s." % prev_title
		ent_inter.default_action_kind = "hand"
	elif has_rear_balcony:
		ent_inter.display_name = "Rear Balcony"
		ent_inter.description = "Step out onto the caboose observation balcony."
		ent_inter.default_action_kind = "hand"
	else:
		ent_inter.display_name = "Entrance Door"
		ent_inter.description = "The heavy mahogany door behind you is bolted shut. The only way is forward."
		ent_inter.default_action_kind = "inspect"
	ent_inter.art_id = "door"
	ent_inter.interaction_radius = 1.8
	ent_inter.badge_height = 1.6
	entrance_door.add_child(ent_inter)
	_add_static_box_collider(entrance_door, Vector3(1.3, 2.3, 0.45), Vector3(0.0, 1.15, 0.0))

	var exit_door: Node3D = SCENE_DOOR.instantiate() as Node3D
	exit_door.name = "ExitDoor"
	exit_door.position = Vector3(7.96, 0.0, 0.0)
	exit_door.rotation.y = -PI * 0.5
	shell.add_child(exit_door)
	var exit_inter := InteractableObject.new()
	exit_inter.object_id = "exit_door"
	exit_inter.display_name = "Exit Door"
	exit_inter.description = "A locked carriage door leading forward."
	exit_inter.art_id = "door"
	exit_inter.interaction_radius = 1.95
	exit_inter.badge_height = 1.65
	exit_inter.default_action_kind = "hand"
	exit_door.add_child(exit_inter)
	_add_static_box_collider(exit_door, Vector3(1.3, 2.3, 0.45), Vector3(0.0, 1.15, 0.0))

	var interactables: Array[InteractableObject] = [ent_inter, exit_inter]
	var objects_by_id: Dictionary = {
		"entrance_door": ent_inter,
		"exit_door": exit_inter,
	}
	var extra_refs: Dictionary = {
		"carriage_lights": carriage_lights,
		"lamp_bulbs": lamp_bulbs,
		"window_nodes": window_nodes,
		"entrance_door_node": entrance_door,
		"exit_door_node": exit_door,
	}
	if has_rear_balcony:
		extra_refs["rear_balcony_node"] = build_rear_balcony(shell, mat_floor, mat_wall_dark, mat_trim)

	# 9. Spawn Carriage-Specific Objects
	var static_obstacles: Array[Dictionary] = []
	for obj_def: Dictionary in level_def.placed_objects:
		var built_node: Node3D = _spawn_placed_object(obj_def, shell, is_dark, carriage_lights, lamp_bulbs, extra_refs, c_num, theme, pal)
		if built_node != null:
			for child: Node in built_node.get_children():
				if child is InteractableObject:
					var io: InteractableObject = child as InteractableObject
					interactables.append(io)
					objects_by_id[io.object_id] = io
				elif child is StaticBody3D and (child as StaticBody3D).collision_layer & 1 != 0:
					var sb: StaticBody3D = child as StaticBody3D
					for sc_child: Node in sb.get_children():
						if sc_child is CollisionShape3D and (sc_child as CollisionShape3D).shape is BoxShape3D:
							var sz: Vector3 = ((sc_child as CollisionShape3D).shape as BoxShape3D).size
							static_obstacles.append({"node": built_node, "body": sb, "half": Vector2(sz.x * 0.5, sz.z * 0.5), "offset": Vector2(sb.position.x, sb.position.z)})
			if built_node is InteractableObject:
				var io2: InteractableObject = built_node as InteractableObject
				interactables.append(io2)
				objects_by_id[io2.object_id] = io2
	extra_refs["static_obstacles"] = static_obstacles

	return {
		"shell": shell,
		"goal_node": exit_door,
		"interactables": interactables,
		"objects_by_id": objects_by_id,
		"extra": extra_refs,
	}


static func build_gangway(parent: Node3D, x_center: float) -> Node3D:
	var gangway := Node3D.new()
	gangway.name = "ConnectingGangway"
	gangway.position = Vector3(x_center, 0.0, 0.0)
	parent.add_child(gangway)

	var mat_iron: StandardMaterial3D = _make_mat(Color(0.12, 0.13, 0.16), 0.58, 0.65)
	var mat_bellows: StandardMaterial3D = _make_mat(Color(0.10, 0.09, 0.11), 0.88, 0.05)
	var mat_floor: StandardMaterial3D = _make_mat(Color(0.18, 0.12, 0.09), 0.78)
	var mat_brass: StandardMaterial3D = _make_mat(Color(0.84, 0.64, 0.24), 0.45, 0.70)

	var span_len: float = GANGWAY_LENGTH + 0.36
	# Floor plate & brass thresholds
	_add_box_mesh(gangway, "GangwayFloor", Vector3(span_len, 0.20, 2.0), Vector3(0.0, -0.11, 0.0), mat_floor)
	_add_box_mesh(gangway, "GangwaySubframe", Vector3(span_len, 0.26, 2.15), Vector3(0.0, -0.36, 0.0), mat_iron)
	for side: int in [-1, 1]:
		_add_box_mesh(gangway, "Threshold_%d" % side, Vector3(0.14, 0.04, 1.55), Vector3(float(side) * (GANGWAY_LENGTH * 0.5), 0.01, 0.0), mat_brass)

	# Back bellows wall, ceiling arch, and front cutaway rail
	_add_box_mesh(gangway, "BellowsBackWall", Vector3(span_len, 2.55, 0.16), Vector3(0.0, 1.275, -1.04), mat_bellows)
	_add_box_mesh(gangway, "BellowsRoof", Vector3(span_len, 0.16, 2.18), Vector3(0.0, 2.56, 0.0), mat_bellows)
	_add_box_mesh(gangway, "BellowsFrontRail", Vector3(span_len, 0.36, 0.14), Vector3(0.0, 0.18, 1.04), mat_iron)
	_add_box_mesh(gangway, "BellowsFrontBrass", Vector3(span_len, 0.05, 0.18), Vector3(0.0, 0.37, 1.04), mat_brass)

	# Accordion ribs along the gangway
	for ri: int in range(-2, 3):
		var rx: float = float(ri) * 0.30
		_add_box_mesh(gangway, "BellowsRibBack_%d" % (ri + 2), Vector3(0.09, 2.50, 0.24), Vector3(rx, 1.25, -1.00), mat_iron)

	# Warm vestibule lamp
	var vest_light := OmniLight3D.new()
	vest_light.name = "GangwayLight"
	vest_light.position = Vector3(0.0, 2.25, 0.0)
	vest_light.light_color = Color(1.0, 0.84, 0.52)
	vest_light.light_energy = 0.85
	vest_light.omni_range = 3.8
	vest_light.shadow_enabled = false
	gangway.add_child(vest_light)

	return gangway


## Builds the exterior rear caboose observation balcony extending left (-X) from x = -8.1.
static func build_rear_balcony(
	parent: Node3D,
	carriage_floor_mat: Material = null,
	carriage_dark_mat: Material = null,
	carriage_trim_mat: Material = null
) -> Node3D:
	var balcony := Node3D.new()
	balcony.name = "RearBalcony"
	parent.add_child(balcony)

	var mat_iron: StandardMaterial3D = _make_mat(Color(0.12, 0.13, 0.16), 0.55, 0.70)
	var mat_deck: Material = carriage_floor_mat if carriage_floor_mat != null else _make_mat(Color(0.20, 0.08, 0.05), 0.76)
	var mat_dark_wood: Material = carriage_dark_mat if carriage_dark_mat != null else _make_mat(Color(0.14, 0.05, 0.04), 0.65)
	var mat_brass: Material = carriage_trim_mat if carriage_trim_mat != null else _make_mat(Color(0.84, 0.64, 0.24), 0.45, 0.70)
	var mat_roof: StandardMaterial3D = _make_mat(Color(0.11, 0.11, 0.14), 0.68, 0.25)
	var mat_bulb: StandardMaterial3D = _make_mat(Color(1.0, 0.90, 0.65), 0.25, 0.0, Color(1.0, 0.84, 0.52), 1.8)
	var mat_marker_red: StandardMaterial3D = _make_mat(Color(0.95, 0.16, 0.10), 0.25, 0.0, Color(1.0, 0.18, 0.12), 2.2)

	# 1. Full-width mahogany deck, chassis extension, coupler & buffers (x = -8.1 to -10.5)
	_add_box_mesh(balcony, "BalconyDeck", Vector3(2.45, 0.24, CARRIAGE_WIDTH), Vector3(-9.32, -0.12, 0.0), mat_deck)
	_add_box_mesh(balcony, "BalconyChassis", Vector3(2.55, 0.34, CARRIAGE_WIDTH + 0.3), Vector3(-9.37, -0.42, 0.0), mat_iron)
	_add_box_mesh(balcony, "BalconyThreshold", Vector3(0.14, 0.04, 1.55), Vector3(-8.12, 0.01, 0.0), mat_brass)

	# Rear coupler & twin iron buffers
	_add_box_mesh(balcony, "RearCouplerBar", Vector3(0.42, 0.14, 0.22), Vector3(-10.80, -0.42, 0.0), mat_iron)
	_add_box_mesh(balcony, "RearCouplerHead", Vector3(0.18, 0.22, 0.32), Vector3(-11.02, -0.42, 0.0), mat_iron)
	for bz: float in [-1.15, 1.15]:
		_add_box_mesh(balcony, "RearBufferStem_%d" % int(bz * 10), Vector3(0.32, 0.12, 0.12), Vector3(-10.76, -0.42, bz), mat_iron)
		_add_box_mesh(balcony, "RearBufferPlate_%d" % int(bz * 10), Vector3(0.08, 0.26, 0.28), Vector3(-10.94, -0.42, bz), mat_iron)

	# Side boarding steps at front-west corner
	for s_i: int in range(2):
		var sy: float = -0.22 - float(s_i) * 0.26
		var sz: float = 3.30 + float(s_i) * 0.20
		_add_box_mesh(balcony, "BoardingStep_%d" % s_i, Vector3(0.95, 0.07, 0.26), Vector3(-9.30, sy, sz), mat_iron)
		_add_box_mesh(balcony, "BoardingStepTrim_%d" % s_i, Vector3(0.97, 0.03, 0.05), Vector3(-9.30, sy + 0.03, sz + 0.11), mat_brass)

	# 2. Ornate Wrought-Iron & Brass Railings
	# Back railing (z = -3.12, full length)
	_add_box_mesh(balcony, "BalconyBackBaseRail", Vector3(2.38, 0.08, 0.08), Vector3(-9.28, 0.08, -3.12), mat_dark_wood)
	_add_box_mesh(balcony, "BalconyBackMidRail", Vector3(2.38, 0.05, 0.06), Vector3(-9.28, 0.52, -3.12), mat_iron)
	_add_box_mesh(balcony, "BalconyBackBrassRail", Vector3(2.42, 0.06, 0.09), Vector3(-9.28, 0.98, -3.12), mat_brass)
	for bi: int in range(9):
		var bx: float = -8.24 - float(bi) * 0.27
		_add_box_mesh(balcony, "BackBaluster_%d" % bi, Vector3(0.04, 0.88, 0.04), Vector3(bx, 0.52, -3.12), mat_iron)

	# Outer west railing (x = -10.42, from z = -3.12 to +3.12)
	_add_box_mesh(balcony, "BalconyWestBaseRail", Vector3(0.08, 0.08, 6.24), Vector3(-10.42, 0.08, 0.0), mat_dark_wood)
	_add_box_mesh(balcony, "BalconyWestMidRail", Vector3(0.06, 0.05, 6.24), Vector3(-10.42, 0.52, 0.0), mat_iron)
	_add_box_mesh(balcony, "BalconyWestBrassRail", Vector3(0.09, 0.06, 6.28), Vector3(-10.42, 0.98, 0.0), mat_brass)
	for wi: int in range(21):
		var wz: float = -2.85 + float(wi) * 0.285
		var is_major: bool = (wi % 5 == 0)
		var b_thick: float = 0.07 if is_major else 0.04
		_add_box_mesh(balcony, "WestBaluster_%d" % wi, Vector3(b_thick, 0.90, b_thick), Vector3(-10.42, 0.52, wz), mat_iron)

	# Brass hand-brake column & wheel on west railing
	_add_box_mesh(balcony, "BrakeShaft", Vector3(0.06, 1.24, 0.06), Vector3(-10.34, 0.62, -1.35), mat_iron)
	_add_box_mesh(balcony, "BrakeWheelRim", Vector3(0.06, 0.42, 0.42), Vector3(-10.28, 1.24, -1.35), mat_brass)
	_add_box_mesh(balcony, "BrakeWheelHub", Vector3(0.10, 0.12, 0.12), Vector3(-10.30, 1.24, -1.35), mat_iron)

	# Front cutaway low railing (z = +3.12, matches FrontCutawayWall)
	_add_box_mesh(balcony, "BalconyFrontRail", Vector3(2.38, 0.36, 0.14), Vector3(-9.28, 0.18, 3.16), mat_dark_wood)
	_add_box_mesh(balcony, "BalconyFrontBrass", Vector3(2.42, 0.06, 0.18), Vector3(-9.28, 0.37, 3.16), mat_brass)

	# 3. Full-Width Over-Extending Caboose Roof & Support Stanchions
	for pz: float in [-3.12, 3.12]:
		var p_tag: int = 0 if pz < 0.0 else 1
		_add_box_mesh(balcony, "RoofStanchion_%d" % p_tag, Vector3(0.10, 2.86, 0.10), Vector3(-10.42, 1.43, pz), mat_iron)
		_add_box_mesh(balcony, "RoofStanchionBase_%d" % p_tag, Vector3(0.15, 0.14, 0.15), Vector3(-10.42, 0.98 if pz < 0.0 else 0.42, pz), mat_brass)
		_add_box_mesh(balcony, "RoofStanchionCap_%d" % p_tag, Vector3(0.15, 0.14, 0.15), Vector3(-10.42, 2.76, pz), mat_brass)

	# Full-width overhanging roof + brass fascia cornice (aligned with CeilingCornice at y = 2.86)
	_add_box_mesh(balcony, "BalconyRoofMain", Vector3(2.72, 0.16, CARRIAGE_WIDTH + 0.30), Vector3(-9.36, 2.94, 0.0), mat_roof)
	_add_box_mesh(balcony, "BalconyRoofCorniceW", Vector3(0.10, 0.14, CARRIAGE_WIDTH + 0.38), Vector3(-10.70, 2.86, 0.0), mat_brass)
	_add_box_mesh(balcony, "BalconyRoofCorniceB", Vector3(2.74, 0.14, 0.10), Vector3(-9.36, 2.86, -3.36), mat_brass)
	_add_box_mesh(balcony, "BalconyRoofCorniceF", Vector3(2.74, 0.14, 0.10), Vector3(-9.36, 2.86, 3.36), mat_brass)

	# Raised caboose clerestory monitor roof
	_add_box_mesh(balcony, "BalconyClerestory", Vector3(2.52, 0.22, 3.20), Vector3(-9.30, 3.12, 0.0), mat_dark_wood)
	_add_box_mesh(balcony, "BalconyClerestoryCap", Vector3(2.60, 0.06, 3.36), Vector3(-9.30, 3.24, 0.0), mat_roof)

	# 4. Caboose Tail Marker Lamps & Warm Overhead Lantern
	for mz: float in [-3.12, 3.12]:
		var m_tag: int = 0 if mz < 0.0 else 1
		_add_box_mesh(balcony, "TailMarkerBody_%d" % m_tag, Vector3(0.18, 0.26, 0.18), Vector3(-10.66, 2.94, mz), mat_brass)
		_add_box_mesh(balcony, "TailMarkerLens_%d" % m_tag, Vector3(0.06, 0.14, 0.14), Vector3(-10.75, 2.94, mz), mat_marker_red)

	_add_box_mesh(balcony, "BalconyLampStem", Vector3(0.08, 0.20, 0.08), Vector3(-9.25, 2.76, -0.35), mat_brass)
	_add_box_mesh(balcony, "BalconyLampBulb", Vector3(0.18, 0.18, 0.18), Vector3(-9.25, 2.60, -0.35), mat_bulb)
	var balcony_light := OmniLight3D.new()
	balcony_light.name = "BalconyLight"
	balcony_light.position = Vector3(-9.25, 2.35, -0.25)
	balcony_light.light_color = Color(1.0, 0.84, 0.52)
	balcony_light.light_energy = 1.05
	balcony_light.omni_range = 5.2
	balcony_light.shadow_enabled = false
	balcony.add_child(balcony_light)

	return balcony


static func _spawn_glb_fixture(
	root: Node3D,
	scene: PackedScene,
	model_name: String,
	col_size: Vector3,
	col_pos: Vector3,
	obj_def: Dictionary,
	def_rad: float = 1.95,
	def_badge: float = 1.45,
	def_act: String = "inspect"
) -> void:
	if scene != null:
		var inst := scene.instantiate() as Node3D
		inst.name = model_name
		var sc: float = float(obj_def.get("scale", 1.0))
		if not is_equal_approx(sc, 1.0):
			inst.scale = Vector3(sc, sc, sc)
		root.add_child(inst)
	if col_size != Vector3.ZERO:
		var b := _add_static_box_collider(root, col_size, col_pos)
		b.name = "SolidBody"
	if not str(obj_def.get("id", "")).is_empty():
		_attach_interactable(root, obj_def, def_rad, def_badge, def_act)


static func _spawn_placed_object(
	obj_def: Dictionary,
	parent: Node3D,
	is_dark: bool,
	carriage_lights: Array[Light3D],
	_lamp_bulbs: Array[MeshInstance3D],
	extra_refs: Dictionary,
	c_num: int = 1,
	theme: String = "luxury",
	pal: Dictionary = {}
) -> Node3D:
	var kind: String = str(obj_def.get("type", ""))
	var obj_id: String = str(obj_def.get("id", ""))
	var pos: Vector3 = obj_def.get("position", Vector3.ZERO)
	var rot_deg: float = float(obj_def.get("rotation_y_deg", 0.0))

	var root := Node3D.new()
	root.name = obj_id if not obj_id.is_empty() else kind.capitalize()
	root.position = pos
	root.rotation.y = deg_to_rad(rot_deg)

	match kind:
		"velvet_sofa":
			_spawn_glb_fixture(root, SCENE_VELVET_SOFA, "SofaModel", Vector3(1.75, 1.0, 0.82), Vector3(0.0, 0.5, 0.0), obj_def, 1.9, 1.15, "inspect")

		"table":
			_spawn_glb_fixture(root, SCENE_TABLE, "TableModel", Vector3(0.96, 0.8, 0.66), Vector3(0.0, 0.4, 0.0), obj_def, 1.85, 1.0, "inspect")

		"lamp":
			var lamp := SCENE_LAMP.instantiate() as Node3D
			root.add_child(lamp)
			var lamp_light := OmniLight3D.new()
			lamp_light.position = Vector3(0.0, 0.58, 0.0)
			lamp_light.light_color = Color(1.0, 0.85, 0.48)
			lamp_light.light_energy = 0.0 if is_dark else 0.95
			lamp_light.omni_range = 4.6
			root.add_child(lamp_light)
			carriage_lights.append(lamp_light)

		"cabinet":
			_spawn_glb_fixture(root, SCENE_CABINET, "CabinetModel", Vector3(1.26, 1.9, 0.64), Vector3(0.0, 0.95, 0.0), obj_def, 2.0, 1.95, "inspect")
			if not pal.is_empty():
				CarriageVariations.decorate_cabinet(root, c_num, theme, pal)

		"suitcase":
			_spawn_glb_fixture(root, SCENE_SUITCASE, "SuitcaseModel", Vector3(0.75, 0.45, 0.48), Vector3(0.0, 0.22, 0.0), obj_def, 1.75, 0.9, "hand")

		"wall_panel":
			var wp := SCENE_WALL_PANEL.instantiate() as Node3D
			wp.name = "WallPanelModel"
			root.add_child(wp)
			var key_scene: PackedScene = PROP_SCENES["small_key"]
			var key_vis := key_scene.instantiate() as Node3D
			key_vis.name = "HiddenKeyMesh"
			key_vis.position = Vector3(0.0, 0.62, 0.04)
			key_vis.rotation_degrees = Vector3(90.0, 0.0, 0.0)
			root.add_child(key_vis)
			_attach_interactable(root, obj_def, 2.05, 1.45, "inspect")

		"fuse_box":
			_spawn_glb_fixture(root, SCENE_FUSE_BOX, "FuseBoxModel", Vector3.ZERO, Vector3.ZERO, obj_def, 2.0, 1.45, "inspect")

		"crate_wood":
			var cw := SCENE_CRATE_WOOD.instantiate() as Node3D
			cw.name = "CrateModel"
			var sc: float = float(obj_def.get("scale", 1.0))
			cw.scale = Vector3(sc, sc, sc)
			root.add_child(cw)
			var half: float = 0.48 * sc
			var io := _attach_interactable(root, obj_def, 1.85, 1.15 * sc, "push_pull" if bool(obj_def.get("movable", false)) else "inspect")
			io.is_pushable = bool(obj_def.get("movable", false))
			io.collision_half_extents = Vector2(half, half)
			var crate_body := _add_static_box_collider(root, Vector3(0.90 * sc, 0.9 * sc, 0.90 * sc), Vector3(0.0, 0.45 * sc, 0.0))
			crate_body.name = "SolidBody"
			if obj_def.has("badge_color"):
				var bcol: Color = obj_def["badge_color"]
				_add_box_mesh(root, "CargoTagPlate", Vector3(0.42 * sc, 0.28 * sc, 0.04), Vector3(0.0, 0.56 * sc, 0.46 * sc), _make_mat(bcol, 0.45, 0.1, bcol, 0.4))

		"crate_heavy":
			_spawn_glb_fixture(root, SCENE_CRATE_HEAVY, "HeavyCrateModel", Vector3(1.06, 1.05, 1.06), Vector3(0.0, 0.52, 0.0), obj_def, 1.85, 1.25, "inspect")
			var io_ch := root.find_child("Interactable", false, false) as InteractableObject
			if io_ch != null:
				io_ch.collision_half_extents = Vector2(0.53, 0.53)

		"trolley":
			var tr := SCENE_TROLLEY.instantiate() as Node3D
			tr.name = "TrolleyModel"
			root.add_child(tr)
			var trolley_body := _add_static_box_collider(root, Vector3(1.24, 0.95, 0.80), Vector3(0.0, 0.48, 0.0))
			trolley_body.name = "SolidBody"
			var io_tr := _attach_interactable(root, obj_def, 1.95, 1.35, "push_pull")
			io_tr.is_pushable = true
			io_tr.collision_half_extents = Vector2(0.66, 0.46)

		"trunk":
			var tk := SCENE_TRUNK.instantiate() as Node3D
			tk.name = "TrunkModel"
			root.add_child(tk)
			var trunk_body := _add_static_box_collider(root, Vector3(1.10, 0.78, 0.70), Vector3(0.0, 0.39, 0.0))
			trunk_body.name = "SolidBody"
			var io_tk := _attach_interactable(root, obj_def, 2.0, 1.15, "inspect")
			io_tk.collision_half_extents = Vector2(0.58, 0.40)

		"lever":
			var lv := SCENE_LEVER.instantiate() as Node3D
			lv.name = "LeverModel"
			root.add_child(lv)
			var handle := lv.find_child("LeverHandle", true, false) as Node3D
			if handle != null:
				handle.rotation.x = deg_to_rad(-28.0)
			_attach_interactable(root, obj_def, 1.85, 1.25, "hand")

		"pressure_plate":
			var pad_col: Color = obj_def.get("pad_color", Color(0.62, 0.46, 0.18))
			var plate_base := _add_box_mesh(root, "PlateBase", Vector3(1.32, 0.04, 1.32), Vector3(0.0, 0.02, 0.0), _make_mat(Color(0.20, 0.22, 0.25), 0.5, 0.7))
			plate_base.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			var plate_pad := _add_box_mesh(root, "PlatePad", Vector3(1.06, 0.06, 1.06), Vector3(0.0, 0.05, 0.0), _make_mat(pad_col, 0.35, 0.75))
			plate_pad.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			var ind := _add_box_mesh(root, "PlateIndicator", Vector3(0.22, 0.08, 0.22), Vector3(0.0, 0.06, 0.72), _make_mat(Color(0.75, 0.18, 0.14), 0.35, 0.0, Color(0.85, 0.18, 0.14), 1.1))
			if obj_id == "pressure_plate":
				extra_refs["plate_pad"] = plate_pad
				extra_refs["plate_indicator"] = ind
			else:
				extra_refs["plate_pad_" + obj_id] = plate_pad
				extra_refs["plate_ind_" + obj_id] = ind
			_attach_interactable(root, obj_def, 1.75, 0.9, "inspect")

		"mirror":
			var mirror_brass := _make_mat(Color(0.84, 0.64, 0.24), 0.34, 0.78)
			_add_box_mesh(root, "MirrorFrame", Vector3(1.16, 1.85, 0.10), Vector3(0.0, 1.15, 0.0), mirror_brass)
			_add_box_mesh(root, "MirrorGlass", Vector3(0.96, 1.64, 0.06), Vector3(0.0, 1.15, 0.03), _make_mat(Color(0.55, 0.68, 0.78), 0.08, 0.88, Color(0.18, 0.26, 0.34), 0.25))
			var ghost := Node3D.new()
			ghost.name = "MirrorGhost"
			ghost.position = Vector3(0.0, 0.92, 0.09)
			ghost.visible = false
			root.add_child(ghost)
			var g_mat := _make_mat(Color(0.75, 0.88, 0.96, 0.42), 0.2, 0.0, Color(0.65, 0.82, 0.95), 0.7, 0.42)
			_add_box_mesh(ghost, "GhostBody", Vector3(0.36, 0.56, 0.04), Vector3(0.0, 0.0, 0.0), g_mat)
			_add_box_mesh(ghost, "GhostHead", Vector3(0.24, 0.24, 0.04), Vector3(0.0, 0.44, 0.0), g_mat)
			extra_refs["mirror_node"] = root
			extra_refs["mirror_ghost"] = ghost
			_attach_interactable(root, obj_def, 1.95, 1.55, "inspect")

		"story_prop":
			var prop_key: String = str(obj_def.get("prop_model", ""))
			var p_scene: PackedScene = PROP_SCENES.get(prop_key, null) as PackedScene
			if p_scene != null:
				var pm := p_scene.instantiate() as Node3D
				pm.name = "PropModel"
				var sc: float = float(obj_def.get("scale", 1.15))
				pm.scale = Vector3(sc, sc, sc)
				root.add_child(pm)
			var action_k: String = "hand" if not str(obj_def.get("pickup_item", "")).is_empty() else "inspect"
			_attach_interactable(root, obj_def, 1.85, 0.95, action_k)

		"window_silhouette":
			var sil := Node3D.new()
			sil.name = "WindowSilhouette"
			root.add_child(sil)
			var s_mat := _make_mat(Color(0.03, 0.04, 0.07, 0.88), 0.95, 0.0, Color.BLACK, 0.0, 0.88)
			_add_box_mesh(sil, "SilTorso", Vector3(0.46, 0.65, 0.12), Vector3(0.0, 1.35, -0.35), s_mat)
			_add_box_mesh(sil, "SilHead", Vector3(0.28, 0.30, 0.12), Vector3(0.0, 1.84, -0.35), s_mat)
			extra_refs["window_silhouette"] = sil
			_attach_interactable(root, obj_def, 2.2, 1.75, "inspect")

		"luggage_rack":
			var rack_brass := _make_mat(Color(0.76, 0.58, 0.24), 0.36, 0.75)
			var rack_wood := _make_mat(Color(0.25, 0.12, 0.08), 0.75)
			_add_box_mesh(root, "RackPostL", Vector3(0.08, 1.45, 0.56), Vector3(-0.72, 0.725, 0.0), rack_brass)
			_add_box_mesh(root, "RackPostR", Vector3(0.08, 1.45, 0.56), Vector3(0.72, 0.725, 0.0), rack_brass)
			_add_box_mesh(root, "RackShelf1", Vector3(1.52, 0.06, 0.56), Vector3(0.0, 0.52, 0.0), rack_wood)
			_add_box_mesh(root, "RackShelf2", Vector3(1.52, 0.06, 0.56), Vector3(0.0, 1.25, 0.0), rack_wood)
			_add_static_box_collider(root, Vector3(1.54, 1.45, 0.60), Vector3(0.0, 0.725, 0.0))

		"inspect_zone":
			_attach_interactable(root, obj_def, 1.85, 1.15, "inspect")

		# --- New Blender-backed & dynamic carriage fixtures for Carriages 4-30 ---
		"generator":
			_spawn_glb_fixture(root, SCENE_GENERATOR, "GeneratorModel", Vector3(1.36, 1.0, 0.86), Vector3(0.0, 0.5, 0.0), obj_def, 2.05, 1.3, "hand")
			var beacon := root.find_child("GeneratorBeacon", true, false) as MeshInstance3D
			if beacon != null:
				extra_refs["generator_beacon"] = beacon

		"control_panel":
			_spawn_glb_fixture(root, SCENE_CONTROL_PANEL, "ControlPanelModel", Vector3(1.30, 1.25, 0.74), Vector3(0.0, 0.62, 0.0), obj_def, 2.05, 1.45, "hand")

		"dining_table":
			_spawn_glb_fixture(root, SCENE_DINING_TABLE, "DiningTableModel", Vector3(1.35, 1.0, 1.35), Vector3(0.0, 0.5, 0.0), obj_def, 2.0, 1.2, "inspect")

		"planter":
			_spawn_glb_fixture(root, SCENE_PLANTER, "PlanterModel", Vector3(1.28, 0.9, 0.70), Vector3(0.0, 0.45, 0.0), obj_def, 1.85, 1.1, "hand")

		"fountain":
			_spawn_glb_fixture(root, SCENE_FOUNTAIN, "FountainModel", Vector3(1.80, 1.05, 1.80), Vector3(0.0, 0.52, 0.0), obj_def, 2.2, 1.35, "inspect")
			var f_water := root.find_child("FountainWater", true, false) as Node3D
			if f_water != null:
				f_water.visible = false
				extra_refs["fountain_water"] = f_water

		"valve":
			_spawn_glb_fixture(root, SCENE_VALVE, "ValveModel", Vector3(0.55, 0.95, 0.55), Vector3(0.0, 0.48, 0.0), obj_def, 1.85, 1.15, "hand")
			var vw := root.find_child("ValveWheel", true, false) as Node3D
			if vw != null and not obj_id.is_empty():
				extra_refs["valve_wheel_" + obj_id] = vw

		"machine":
			_spawn_glb_fixture(root, SCENE_MACHINE, "MachineModel", Vector3(1.48, 1.3, 0.86), Vector3(0.0, 0.65, 0.0), obj_def, 2.1, 1.5, "hand")
			var gw_arr: Array[Node3D] = []
			for gi: int in range(1, 4):
				var gw := root.find_child("GearWheel%d" % gi, true, false) as Node3D
				if gw != null:
					gw_arr.append(gw)
			if not gw_arr.is_empty():
				extra_refs["gear_wheels"] = gw_arr

		"clock":
			_spawn_glb_fixture(root, SCENE_CLOCK, "ClockModel", Vector3(0.64, 1.9, 0.46), Vector3(0.0, 0.95, 0.0), obj_def, 1.9, 1.85, "hand")

		"bookshelf":
			_spawn_glb_fixture(root, SCENE_BOOKSHELF, "BookshelfModel", Vector3(1.62, 2.0, 0.52), Vector3(0.0, 1.0, 0.0), obj_def, 2.0, 1.95, "inspect")

		"piano":
			_spawn_glb_fixture(root, SCENE_PIANO, "PianoModel", Vector3(1.64, 1.25, 1.10), Vector3(0.0, 0.62, -0.18), obj_def, 2.2, 1.45, "hand")

		"orrery":
			_spawn_glb_fixture(root, SCENE_ORRERY, "OrreryModel", Vector3(1.05, 1.45, 1.05), Vector3(0.0, 0.72, 0.0), obj_def, 2.1, 1.6, "hand")
			var orr_arr: Array[Node3D] = []
			for ri: int in range(1, 4):
				var rn := root.find_child("OrreryRing%d" % ri, true, false) as Node3D
				if rn != null:
					orr_arr.append(rn)
			if not orr_arr.is_empty():
				extra_refs["orrery_rings"] = orr_arr

		"aquarium":
			_spawn_glb_fixture(root, SCENE_AQUARIUM, "AquariumModel", Vector3(1.30, 1.6, 0.74), Vector3(0.0, 0.8, 0.0), obj_def, 2.0, 1.65, "hand")
			var tw_n := root.find_child("TankWater", true, false) as Node3D
			if tw_n != null and not obj_id.is_empty():
				extra_refs["tank_water_" + obj_id] = tw_n

		"washer":
			_spawn_glb_fixture(root, SCENE_WASHER, "WasherModel", Vector3(0.96, 1.15, 0.90), Vector3(0.0, 0.58, 0.0), obj_def, 1.95, 1.3, "hand")

		"boiler":
			_spawn_glb_fixture(root, SCENE_BOILER, "BoilerModel", Vector3(1.44, 1.75, 1.0), Vector3(0.0, 0.88, 0.0), obj_def, 2.15, 1.65, "hand")

		"printing_press":
			_spawn_glb_fixture(root, SCENE_PRINTING_PRESS, "PrintingPressModel", Vector3(1.50, 1.3, 0.94), Vector3(0.0, 0.65, 0.0), obj_def, 2.1, 1.4, "hand")

		"easel":
			_spawn_glb_fixture(root, SCENE_EASEL, "EaselModel", Vector3(0.98, 1.6, 0.70), Vector3(0.0, 0.8, 0.1), obj_def, 2.0, 1.65, "hand")

		"lab_bench":
			_spawn_glb_fixture(root, SCENE_LAB_BENCH, "LabBenchModel", Vector3(1.62, 1.35, 0.82), Vector3(0.0, 0.68, 0.0), obj_def, 2.1, 1.45, "hand")

		"mirror_stand":
			_spawn_glb_fixture(root, SCENE_MIRROR_STAND, "MirrorStandModel", Vector3(0.64, 1.55, 0.64), Vector3(0.0, 0.78, 0.0), obj_def, 1.9, 1.6, "inspect")

		"master_core":
			_spawn_glb_fixture(root, SCENE_MASTER_CORE, "MasterCoreModel", Vector3(2.4, 1.85, 2.4), Vector3(0.0, 0.92, 0.0), obj_def, 2.45, 1.9, "hand")
			for si: int in range(6):
				var seg := root.find_child("CoreSegment_%d" % si, true, false) as MeshInstance3D
				if seg != null:
					extra_refs["core_seg_%d" % si] = seg
			var crys := root.find_child("CoreCrystal", true, false) as Node3D
			if crys != null:
				extra_refs["master_crystal"] = crys

		"railway_table":
			var rw_mat_wood := _make_mat(Color(0.28, 0.14, 0.08), 0.72)
			var rw_mat_felt := _make_mat(Color(0.18, 0.36, 0.22), 0.90)
			var rw_mat_brass := _make_mat(Color(0.84, 0.64, 0.24), 0.32, 0.78)
			_add_box_mesh(root, "RailBase", Vector3(2.40, 0.66, 1.50), Vector3(0.0, 0.33, 0.0), rw_mat_wood, true)
			_add_box_mesh(root, "RailBoard", Vector3(2.24, 0.04, 1.34), Vector3(0.0, 0.68, 0.0), rw_mat_felt)
			_add_box_mesh(root, "RailRim", Vector3(2.44, 0.08, 1.54), Vector3(0.0, 0.66, 0.0), rw_mat_brass)
			var loco := (PROP_SCENES["mini_loco"] as PackedScene).instantiate() as Node3D
			loco.name = "MiniLocoOnTrack"
			loco.position = Vector3(-0.75, 0.72, 0.0)
			loco.rotation.y = PI * 0.5
			loco.visible = false
			root.add_child(loco)
			extra_refs["mini_loco_node"] = loco
			_attach_interactable(root, obj_def, 2.35, 1.25, "hand")

		"elevator_rig":
			var frame_mat := _make_mat(Color(0.20, 0.22, 0.26), 0.5, 0.7)
			var brass_mat := _make_mat(Color(0.82, 0.62, 0.22), 0.35, 0.75)
			var plat_mat := _make_mat(Color(0.44, 0.28, 0.16), 0.8)
			_add_box_mesh(root, "ElevPillarL", Vector3(0.16, 2.55, 0.16), Vector3(-1.35, 1.28, -0.65), frame_mat)
			_add_box_mesh(root, "ElevPillarR", Vector3(0.16, 2.55, 0.16), Vector3(1.35, 1.28, -0.65), frame_mat)
			_add_box_mesh(root, "ElevBeamTop", Vector3(2.90, 0.18, 0.26), Vector3(0.0, 2.56, -0.65), brass_mat)
			var plat_l := _add_box_mesh(root, "ElevPlatformL", Vector3(1.25, 0.12, 1.15), Vector3(-0.68, 0.08, 0.15), plat_mat)
			var plat_r := _add_box_mesh(root, "ElevPlatformR", Vector3(1.25, 0.12, 1.15), Vector3(0.68, 1.25, 0.15), brass_mat)
			extra_refs["elev_plat_l"] = plat_l
			extra_refs["elev_plat_r"] = plat_r
			_attach_interactable(root, obj_def, 2.25, 1.65, "hand")

		"signal_lamp_post":
			var post_mat := _make_mat(Color(0.16, 0.18, 0.22), 0.5, 0.7)
			_add_box_mesh(root, "SignalPost", Vector3(0.18, 1.8, 0.18), Vector3(0.0, 0.9, 0.0), post_mat, true)
			_add_box_mesh(root, "SignalHead", Vector3(1.75, 0.44, 0.26), Vector3(0.0, 1.72, 0.0), post_mat)
			for li: int in range(4):
				var lx: float = -0.60 + float(li) * 0.40
				var lmat := _make_mat(Color(0.85, 0.22, 0.18), 0.3, 0.0, Color(0.85, 0.22, 0.18), 1.4)
				var bulb := _add_box_mesh(root, "SignalBulb_%d" % li, Vector3(0.24, 0.24, 0.28), Vector3(lx, 1.72, 0.02), lmat)
				extra_refs["signal_bulb_%d" % li] = bulb
			_attach_interactable(root, obj_def, 2.0, 2.1, "inspect")

		"frozen_lock":
			_spawn_glb_fixture(root, SCENE_FROZEN_LOCK, "FrozenLockModel", Vector3(0.65, 1.35, 0.65), Vector3(0.0, 0.68, 0.0), obj_def, 1.9, 1.5, "inspect")
			var ice_block := root.find_child("IceLockBlock", true, false) as Node3D
			if ice_block != null:
				extra_refs["frozen_lock_ice"] = ice_block

		"security_camera":
			var cam_mat := _make_mat(Color(0.18, 0.20, 0.24), 0.45, 0.7)
			var lens_mat := _make_mat(Color(0.95, 0.22, 0.16), 0.2, 0.0, Color(0.95, 0.22, 0.16), 1.6)
			_add_box_mesh(root, "CamMount", Vector3(0.16, 0.16, 0.24), Vector3(0.0, 2.25, 0.0), cam_mat)
			var head := _add_box_mesh(root, "CamHead", Vector3(0.22, 0.18, 0.36), Vector3(0.0, 2.14, 0.14), cam_mat)
			_add_box_mesh(head, "CamEye", Vector3(0.10, 0.10, 0.06), Vector3(0.0, 0.0, 0.19), lens_mat)
			extra_refs[obj_id] = head
			_attach_interactable(root, obj_def, 2.1, 2.3, "inspect")

		"steam_pipe":
			var pipe_mat := _make_mat(Color(0.76, 0.42, 0.24), 0.36, 0.78)
			var steam_mat := _make_mat(Color(0.92, 0.95, 0.98, 0.52), 0.9, 0.0, Color(0.85, 0.92, 0.98), 0.35, 0.52)
			_add_box_mesh(root, "PipeRun", Vector3(0.95, 0.14, 0.14), Vector3(0.0, 1.15, 0.0), pipe_mat)
			var plume := _add_box_mesh(root, "SteamPlume", Vector3(0.28, 0.65, 0.28), Vector3(0.0, 1.52, 0.0), steam_mat)
			extra_refs["steam_" + obj_id] = plume
			_attach_interactable(root, obj_def, 1.95, 1.55, "hand")

		_:
			root.queue_free()
			return null

	parent.add_child(root)
	return root


static func _attach_interactable(root: Node3D, obj_def: Dictionary, default_rad: float, default_badge_h: float, default_action: String) -> InteractableObject:
	var io := InteractableObject.new()
	io.name = "Interactable"
	io.object_id = str(obj_def.get("id", root.name))
	io.display_name = str(obj_def.get("display_name", root.name))
	io.description = str(obj_def.get("description", ""))
	io.art_id = str(obj_def.get("art_id", "inspect"))
	io.interaction_radius = float(obj_def.get("radius", default_rad))
	io.badge_height = float(obj_def.get("badge_height", default_badge_h))
	io.default_action_kind = str(obj_def.get("action_kind", default_action))
	root.add_child(io)
	if root.find_child("SolidBody", false, false) == null:
		var has_body: bool = false
		for ch: Node in root.get_children():
			if ch is StaticBody3D:
				has_body = true
				break
		if not has_body:
			_add_static_box_collider(root, Vector3(0.75, 0.9, 0.75), Vector3(0.0, 0.45, 0.0), 2)
	io.refresh_meshes()
	return io
