class_name CarriageBuilder
extends RefCounted
## Builds wide low-poly Orient Express and Baggage Car 3D environments and interactive props.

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

const PROP_SCENES: Dictionary = {
	"coffee_cups": preload("res://assets/models/prop_coffee_cups.glb"),
	"newspaper": preload("res://assets/models/prop_newspaper.glb"),
	"wristwatch": preload("res://assets/models/prop_wristwatch.glb"),
	"photo_frame": preload("res://assets/models/prop_photo_frame.glb"),
	"heavy_weight": preload("res://assets/models/prop_heavy_weight.glb"),
	"small_key": preload("res://assets/models/prop_key.glb"),
	"carriage2_key": preload("res://assets/models/prop_key.glb"),
	"screwdriver": preload("res://assets/models/prop_screwdriver.glb"),
	"fuse": preload("res://assets/models/prop_fuse.glb"),
	"ticket": preload("res://assets/models/prop_ticket.glb"),
	"conductor_uniform": preload("res://assets/models/prop_conductor_uniform.glb"),
}

const CARRIAGE_LENGTH: float = 16.2
const CARRIAGE_WIDTH: float = 6.4
const WALL_HEIGHT: float = 2.85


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
	var is_baggage: bool = (theme == "baggage")
	var is_dark: bool = (theme == "dark_luxury")

	var shell := Node3D.new()
	shell.name = "CarriageShell"
	world_root.add_child(shell)

	var mat_floor: StandardMaterial3D = _make_mat(
		Color(0.24, 0.14, 0.09) if is_baggage else Color(0.20, 0.08, 0.05),
		0.76
	)
	var mat_wall: StandardMaterial3D = _make_mat(
		Color(0.30, 0.19, 0.12) if is_baggage else Color(0.23, 0.09, 0.06),
		0.72
	)
	var mat_wall_dark: StandardMaterial3D = _make_mat(
		Color(0.16, 0.17, 0.20) if is_baggage else Color(0.14, 0.05, 0.04),
		0.65,
		0.45 if is_baggage else 0.0
	)
	var mat_brass: StandardMaterial3D = _make_mat(
		Color(0.56, 0.44, 0.22) if is_baggage else Color(0.84, 0.64, 0.24),
		0.34,
		0.78
	)
	var mat_carpet: StandardMaterial3D = _make_mat(Color(0.52, 0.07, 0.10), 0.92)
	var mat_carpet_gold: StandardMaterial3D = _make_mat(Color(0.76, 0.57, 0.20), 0.88)
	var mat_curtain: StandardMaterial3D = _make_mat(Color(0.11, 0.22, 0.44), 0.88)
	var mat_win_glass: StandardMaterial3D = _make_mat(Color(0.12, 0.20, 0.36, 0.45), 0.1, 0.0, Color(0.08, 0.14, 0.28), 0.35, 0.48)
	var mat_iron: StandardMaterial3D = _make_mat(Color(0.14, 0.15, 0.18), 0.55, 0.7)

	# 1. Floor + Floor Collider
	_add_box_mesh(shell, "Floor", Vector3(CARRIAGE_LENGTH, 0.24, CARRIAGE_WIDTH), Vector3(0.0, -0.12, 0.0), mat_floor, true)

	# Ornamental carpet in luxury cars; steel runner plates in baggage car
	if not is_baggage:
		_add_box_mesh(shell, "CarpetMain", Vector3(13.8, 0.02, 2.55), Vector3(0.0, 0.012, 0.0), mat_carpet)
		_add_box_mesh(shell, "CarpetBorderN", Vector3(14.0, 0.018, 2.75), Vector3(0.0, 0.008, 0.0), mat_carpet_gold)
		# Center diamond motifs on carpet
		for idx: int in range(-5, 6, 2):
			var motif := _add_box_mesh(shell, "CarpetMotif_%d" % idx, Vector3(0.42, 0.022, 0.42), Vector3(float(idx) * 1.1, 0.015, 0.0), mat_carpet_gold)
			motif.rotation.y = PI * 0.25
	else:
		_add_box_mesh(shell, "BaggageDeckStrip", Vector3(14.6, 0.016, 1.8), Vector3(0.0, 0.009, 0.0), mat_iron)
		for rx: float in [-5.5, -2.0, 1.5, 5.0]:
			_add_box_mesh(shell, "DeckRib_%d" % int(rx * 10), Vector3(0.14, 0.02, CARRIAGE_WIDTH - 0.5), Vector3(rx, 0.01, 0.0), mat_wall_dark)

	# 2. Underframe & Exterior Track Ties
	_add_box_mesh(shell, "ChassisBeam", Vector3(CARRIAGE_LENGTH + 0.6, 0.34, CARRIAGE_WIDTH + 0.3), Vector3(0.0, -0.42, 0.0), mat_iron)
	for wx: float in [-6.2, -5.0, 5.0, 6.2]:
		_add_box_mesh(shell, "WheelBogie_%d" % int(wx * 10), Vector3(0.55, 0.35, CARRIAGE_WIDTH + 0.36), Vector3(wx, -0.68, 0.0), mat_iron)

	# 3. Back Wall (z = -3.28) with 4 panoramic window bays
	var back_z: float = -3.28
	_add_box_mesh(shell, "BackWallLower", Vector3(CARRIAGE_LENGTH, 1.02, 0.18), Vector3(0.0, 0.51, back_z), mat_wall, true)
	_add_box_mesh(shell, "BackWallDado", Vector3(CARRIAGE_LENGTH, 0.08, 0.22), Vector3(0.0, 1.04, back_z), mat_brass if not is_baggage else mat_wall_dark)
	_add_box_mesh(shell, "BackWallHeader", Vector3(CARRIAGE_LENGTH, 0.48, 0.20), Vector3(0.0, 2.61, back_z), mat_wall_dark)

	# Wall pillars between windows: window centers at -5.4, -1.8, 1.8, 5.4 (width 2.2)
	var pillar_xs: Array[float] = [-7.65, -3.6, 0.0, 3.6, 7.65]
	var pillar_ws: Array[float] = [0.95, 1.4, 1.4, 1.4, 0.95]
	for i: int in range(pillar_xs.size()):
		_add_box_mesh(shell, "BackPillar_%d" % i, Vector3(pillar_ws[i], 1.35, 0.20), Vector3(pillar_xs[i], 1.72, back_z), mat_wall)
		_add_box_mesh(shell, "BackPillarTrim_%d" % i, Vector3(pillar_ws[i] * 0.8, 1.15, 0.23), Vector3(pillar_xs[i], 1.72, back_z + 0.01), mat_wall_dark)

	var window_centers: Array[float] = [-5.4, -1.8, 1.8, 5.4]
	var window_nodes: Array[Node3D] = []
	for w_idx: int in range(window_centers.size()):
		var wx: float = window_centers[w_idx]
		var win_group := Node3D.new()
		win_group.name = "WindowBay_%d" % w_idx
		win_group.position = Vector3(wx, 1.72, back_z)
		shell.add_child(win_group)
		window_nodes.append(win_group)

		_add_box_mesh(win_group, "WindowGlass", Vector3(2.18, 1.24, 0.05), Vector3.ZERO, mat_win_glass)
		_add_box_mesh(win_group, "WindowSill", Vector3(2.30, 0.08, 0.26), Vector3(0.0, -0.65, 0.04), mat_brass if not is_baggage else mat_wall_dark)
		if not is_baggage:
			# Blue velvet curtains framing each large window
			_add_box_mesh(win_group, "CurtainL", Vector3(0.36, 1.34, 0.14), Vector3(-0.95, -0.02, 0.10), mat_curtain)
			_add_box_mesh(win_group, "CurtainR", Vector3(0.36, 1.34, 0.14), Vector3(0.95, -0.02, 0.10), mat_curtain)
			_add_box_mesh(win_group, "CurtainPelmet", Vector3(2.32, 0.14, 0.16), Vector3(0.0, 0.64, 0.10), mat_curtain)
		else:
			# Industrial vertical iron window bars
			for bx: float in [-0.65, 0.0, 0.65]:
				_add_box_mesh(win_group, "Bar_%d" % int(bx * 10), Vector3(0.06, 1.24, 0.06), Vector3(bx, 0.0, 0.06), mat_iron)

	# 4. End Walls (Left x=-8.1, Right x=+8.1) with door cutaways
	for side: int in [-1, 1]:
		var ex: float = float(side) * 8.08
		var tag: String = "West" if side < 0 else "East"
		_add_box_mesh(shell, tag + "WallN", Vector3(0.22, WALL_HEIGHT, 2.45), Vector3(ex, WALL_HEIGHT * 0.5, -2.02), mat_wall, true)
		_add_box_mesh(shell, tag + "WallS", Vector3(0.22, WALL_HEIGHT, 2.45), Vector3(ex, WALL_HEIGHT * 0.5, 2.02), mat_wall, true)
		_add_box_mesh(shell, tag + "WallTop", Vector3(0.22, 0.56, 1.60), Vector3(ex, 2.57, 0.0), mat_wall_dark)

	# 5. Front Cutaway Rail (z = +3.24) — low waist rail so camera always sees interior cleanly
	_add_box_mesh(shell, "FrontCutawayWall", Vector3(CARRIAGE_LENGTH, 0.36, 0.18), Vector3(0.0, 0.18, 3.24), mat_wall_dark, true)
	_add_box_mesh(shell, "FrontCutawayBrass", Vector3(CARRIAGE_LENGTH, 0.06, 0.22), Vector3(0.0, 0.37, 3.24), mat_brass if not is_baggage else mat_iron)

	# 6. Wall Sconce Lamps & Lights (controllable array for Carriage 2!)
	var carriage_lights: Array[Light3D] = []
	var lamp_bulbs: Array[MeshInstance3D] = []
	var sconce_xs: Array[float] = [-3.6, 0.0, 3.6]
	for idx: int in range(sconce_xs.size()):
		var sx: float = sconce_xs[idx]
		if idx == 1 and level_def.level_id == "carriage_01":
			# Carriage 1 has loose wall panel at x=0, place sconces on -3.6 and +3.6 + extra at -7.4/+7.4
			continue
		var sconce_pos := Vector3(sx, 1.98, -3.12)
		_add_box_mesh(shell, "SconceMount_%d" % idx, Vector3(0.14, 0.24, 0.10), sconce_pos, mat_brass if not is_baggage else mat_iron)
		var bulb_mat := _make_mat(Color(1.0, 0.86, 0.48), 0.3, 0.0, Color(1.0, 0.82, 0.40), 0.0 if is_dark else 1.5)
		var bulb := _add_box_mesh(shell, "SconceBulb_%d" % idx, Vector3(0.18, 0.20, 0.16), sconce_pos + Vector3(0.0, 0.12, 0.08), bulb_mat)
		lamp_bulbs.append(bulb)

		var omni := OmniLight3D.new()
		omni.name = "SconceLight_%d" % idx
		omni.position = sconce_pos + Vector3(0.0, 0.05, 1.35)
		omni.light_color = Color(1.0, 0.84, 0.52) if not is_baggage else Color(1.0, 0.80, 0.46)
		omni.light_energy = 0.0 if is_dark else 1.35
		omni.omni_range = 7.2
		omni.omni_attenuation = 1.25
		omni.shadow_enabled = false
		shell.add_child(omni)
		carriage_lights.append(omni)

	# Emergency dim lights for Carriage 2 (stay dimly glowing in darkness!)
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

	# 7. Exterior night atmosphere backdrop (moonlit sky plane + passing rail sleepers)
	var night_plane := _add_box_mesh(
		shell,
		"NightSkyBackdrop",
		Vector3(28.0, 12.0, 0.2),
		Vector3(0.0, 2.2, -9.5),
		_make_mat(Color(0.04, 0.06, 0.14), 1.0, 0.0, Color(0.05, 0.08, 0.18), 0.45)
	)
	night_plane.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	# 8. Entrance Door (West, decorative/inspectable) & Exit Door (East, goal)
	var entrance_door: Node3D = SCENE_DOOR.instantiate() as Node3D
	entrance_door.name = "EntranceDoor"
	entrance_door.position = Vector3(-7.96, 0.0, 0.0)
	entrance_door.rotation.y = PI * 0.5
	shell.add_child(entrance_door)
	var ent_inter := InteractableObject.new()
	ent_inter.object_id = "entrance_door"
	ent_inter.display_name = "Entrance Door"
	ent_inter.description = "The heavy mahogany door behind you is bolted shut. The only way is forward."
	ent_inter.art_id = "door"
	ent_inter.interaction_radius = 1.8
	ent_inter.badge_height = 1.6
	ent_inter.default_action_kind = "inspect"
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
		"exit_door_node": exit_door,
	}

	# 9. Populate Carriage-Specific Layout & Objects
	for obj_def: Dictionary in level_def.placed_objects:
		var built_node: Node3D = _spawn_placed_object(obj_def, shell, is_dark, carriage_lights, lamp_bulbs, extra_refs)
		if built_node != null:
			for child: Node in built_node.get_children():
				if child is InteractableObject:
					var io: InteractableObject = child as InteractableObject
					interactables.append(io)
					objects_by_id[io.object_id] = io
			if built_node is InteractableObject:
				var io2: InteractableObject = built_node as InteractableObject
				interactables.append(io2)
				objects_by_id[io2.object_id] = io2

	return {
		"shell": shell,
		"goal_node": exit_door,
		"interactables": interactables,
		"objects_by_id": objects_by_id,
		"extra": extra_refs,
	}


static func _spawn_placed_object(
	obj_def: Dictionary,
	parent: Node3D,
	is_dark: bool,
	carriage_lights: Array[Light3D],
	lamp_bulbs: Array[MeshInstance3D],
	extra_refs: Dictionary
) -> Node3D:
	var kind: String = str(obj_def.get("type", ""))
	var obj_id: String = str(obj_def.get("id", ""))
	var pos: Vector3 = obj_def.get("position", Vector3.ZERO)
	var rot_deg: float = float(obj_def.get("rotation_y_deg", 0.0))

	var root := Node3D.new()
	root.name = obj_id if not obj_id.is_empty() else kind.capitalize()
	root.position = pos
	root.rotation.y = deg_to_rad(rot_deg)
	parent.add_child(root)

	match kind:
		"velvet_sofa":
			var sofa := SCENE_VELVET_SOFA.instantiate() as Node3D
			root.add_child(sofa)
			_add_static_box_collider(root, Vector3(1.75, 1.0, 0.82), Vector3(0.0, 0.5, 0.0))
			if not obj_id.is_empty():
				_attach_interactable(root, obj_def, 1.9, 1.15, "inspect")

		"table":
			var tbl := SCENE_TABLE.instantiate() as Node3D
			root.add_child(tbl)
			_add_static_box_collider(root, Vector3(0.96, 0.8, 0.66), Vector3(0.0, 0.4, 0.0))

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
			var cab := SCENE_CABINET.instantiate() as Node3D
			cab.name = "CabinetModel"
			root.add_child(cab)
			_add_static_box_collider(root, Vector3(1.26, 1.9, 0.64), Vector3(0.0, 0.95, 0.0))
			_attach_interactable(root, obj_def, 2.0, 1.95, "inspect")

		"suitcase":
			var suit := SCENE_SUITCASE.instantiate() as Node3D
			suit.name = "SuitcaseModel"
			root.add_child(suit)
			_add_static_box_collider(root, Vector3(0.75, 0.45, 0.48), Vector3(0.0, 0.22, 0.0))
			_attach_interactable(root, obj_def, 1.75, 0.9, "hand")

		"wall_panel":
			var wp := SCENE_WALL_PANEL.instantiate() as Node3D
			wp.name = "WallPanelModel"
			root.add_child(wp)
			# Add gleam key inside recess (hidden behind PanelFront until opened)
			var key_scene: PackedScene = PROP_SCENES["small_key"]
			var key_vis := key_scene.instantiate() as Node3D
			key_vis.name = "HiddenKeyMesh"
			key_vis.position = Vector3(0.0, 0.62, 0.04)
			key_vis.rotation_degrees = Vector3(90.0, 0.0, 0.0)
			root.add_child(key_vis)
			_attach_interactable(root, obj_def, 2.05, 1.45, "inspect")

		"fuse_box":
			var fb := SCENE_FUSE_BOX.instantiate() as Node3D
			fb.name = "FuseBoxModel"
			root.add_child(fb)
			_attach_interactable(root, obj_def, 2.0, 1.45, "inspect")

		"crate_wood":
			var cw := SCENE_CRATE_WOOD.instantiate() as Node3D
			cw.name = "CrateModel"
			var sc: float = float(obj_def.get("scale", 1.0))
			cw.scale = Vector3(sc, sc, sc)
			root.add_child(cw)
			var half: float = 0.48 * sc
			var io := _attach_interactable(root, obj_def, 1.8, 1.15 * sc, "push_pull" if bool(obj_def.get("movable", false)) else "inspect")
			io.is_pushable = bool(obj_def.get("movable", false))
			io.collision_half_extents = Vector2(half, half)
			var crate_body := _add_static_box_collider(root, Vector3(0.90 * sc, 0.9 * sc, 0.90 * sc), Vector3(0.0, 0.45 * sc, 0.0))
			crate_body.name = "SolidBody"

		"crate_heavy":
			var ch := SCENE_CRATE_HEAVY.instantiate() as Node3D
			ch.name = "HeavyCrateModel"
			root.add_child(ch)
			_add_static_box_collider(root, Vector3(1.06, 1.05, 1.06), Vector3(0.0, 0.52, 0.0))
			var io_h := _attach_interactable(root, obj_def, 1.85, 1.25, "inspect")
			io_h.collision_half_extents = Vector2(0.56, 0.56)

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
			_attach_interactable(root, obj_def, 1.8, 1.25, "hand")

		"pressure_plate":
			var plate_base := _add_box_mesh(root, "PlateBase", Vector3(1.32, 0.04, 1.32), Vector3(0.0, 0.02, 0.0), _make_mat(Color(0.20, 0.22, 0.25), 0.5, 0.7))
			plate_base.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			var plate_pad := _add_box_mesh(root, "PlatePad", Vector3(1.06, 0.06, 1.06), Vector3(0.0, 0.05, 0.0), _make_mat(Color(0.62, 0.46, 0.18), 0.35, 0.75))
			plate_pad.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			var ind := _add_box_mesh(root, "PlateIndicator", Vector3(0.22, 0.08, 0.22), Vector3(0.0, 0.06, 0.72), _make_mat(Color(0.75, 0.18, 0.14), 0.35, 0.0, Color(0.85, 0.18, 0.14), 1.1))
			extra_refs["plate_pad"] = plate_pad
			extra_refs["plate_indicator"] = ind
			_attach_interactable(root, obj_def, 1.75, 0.9, "inspect")

		"mirror":
			# Tall ornate mahogany & brass wall mirror (Carriage 2 reflection effect!)
			var mirror_brass := _make_mat(Color(0.84, 0.64, 0.24), 0.34, 0.78)
			_add_box_mesh(root, "MirrorFrame", Vector3(1.16, 1.85, 0.10), Vector3(0.0, 1.15, 0.0), mirror_brass)
			_add_box_mesh(root, "MirrorGlass", Vector3(0.96, 1.64, 0.06), Vector3(0.0, 1.15, 0.03), _make_mat(Color(0.55, 0.68, 0.78), 0.08, 0.88, Color(0.18, 0.26, 0.34), 0.25))
			# Ghostly reflection silhouette inside mirror (toggled dynamically!)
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
			# Dark passenger silhouette outside back window in Carriage 2
			var sil := Node3D.new()
			sil.name = "WindowSilhouette"
			sil.position = Vector3(0.0, 0.0, 0.0)
			root.add_child(sil)
			var s_mat := _make_mat(Color(0.03, 0.04, 0.07, 0.88), 0.95, 0.0, Color.BLACK, 0.0, 0.88)
			_add_box_mesh(sil, "SilTorso", Vector3(0.46, 0.65, 0.12), Vector3(0.0, 1.35, -0.35), s_mat)
			_add_box_mesh(sil, "SilHead", Vector3(0.28, 0.30, 0.12), Vector3(0.0, 1.84, -0.35), s_mat)
			extra_refs["window_silhouette"] = sil
			_attach_interactable(root, obj_def, 2.2, 1.75, "inspect")

		"luggage_rack":
			# Decorative overhead or floor-mounted brass luggage rack (with collider if floor-standing)
			var rack_brass := _make_mat(Color(0.76, 0.58, 0.24), 0.36, 0.75)
			var rack_wood := _make_mat(Color(0.25, 0.12, 0.08), 0.75)
			_add_box_mesh(root, "RackPostL", Vector3(0.08, 1.45, 0.56), Vector3(-0.72, 0.725, 0.0), rack_brass)
			_add_box_mesh(root, "RackPostR", Vector3(0.08, 1.45, 0.56), Vector3(0.72, 0.725, 0.0), rack_brass)
			_add_box_mesh(root, "RackShelf1", Vector3(1.52, 0.06, 0.56), Vector3(0.0, 0.52, 0.0), rack_wood)
			_add_box_mesh(root, "RackShelf2", Vector3(1.52, 0.06, 0.56), Vector3(0.0, 1.25, 0.0), rack_wood)
			_add_static_box_collider(root, Vector3(1.54, 1.45, 0.60), Vector3(0.0, 0.725, 0.0))

		"inspect_zone":
			# Invisible inspectable marker attached to an existing seat/furniture piece (e.g. engraved seat)
			_attach_interactable(root, obj_def, 1.85, 1.15, "inspect")

		_:
			return null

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
	# Add a tap-only raycast collider on layer 2 if root has no StaticBody3D yet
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
