class_name CarriageVariations
extends RefCounted
## Generates per-carriage architectural, floor, window, lighting, cabinet, and small-prop
## variations across all 30 Nocturne Express carriages so each car feels distinct.


static func parse_carriage_number(level_id: String) -> int:
	if level_id.begins_with("carriage_"):
		var num_str: String = level_id.substr(9)
		if num_str.is_valid_int():
			return int(num_str)
	return 1


static func get_profile(c_num: int, theme: String) -> Dictionary:
	var floor_styles: Array[String] = ["parquet", "checkered", "star_mosaic", "parquet", "stone_slab"]
	var carpet_styles: Array[String] = ["classic_runner", "twin_rugs", "medallion", "offset_mat"]
	var window_layouts: Array[String] = ["panoramic_4", "grand_arch_3", "twin_compartment_4", "asymmetric_gallery"]
	var sconce_styles: Array[String] = ["brass_shade", "lantern_bracket", "crystal_bar", "caged_bulkhead"]
	var ceiling_styles: Array[String] = ["ribs", "luggage_racks", "valances", "pipes"]

	var p: Dictionary = {
		"floor_style": floor_styles[c_num % floor_styles.size()],
		"carpet_style": carpet_styles[c_num % carpet_styles.size()],
		"window_layout": window_layouts[(c_num + 1) % window_layouts.size()],
		"sconce_style": sconce_styles[c_num % 3],
		"wainscot_style": "paneled" if c_num % 2 == 1 else "slatted",
		"ceiling_style": ceiling_styles[c_num % 3],
		"art_theme": "landscape",
	}

	match theme:
		"luxury", "dark_luxury":
			p["floor_style"] = "parquet" if c_num % 2 == 1 else "star_mosaic"
			p["carpet_style"] = ["classic_runner", "twin_compartment_rugs", "medallion", "twin_rugs"][c_num % 4]
			if str(p["carpet_style"]) == "twin_compartment_rugs":
				p["carpet_style"] = "twin_rugs"
			p["window_layout"] = ["panoramic_4", "twin_compartment_4", "grand_arch_3"][c_num % 3]
			p["sconce_style"] = "brass_shade" if c_num % 2 == 1 else "lantern_bracket"
			p["ceiling_style"] = "luggage_racks" if c_num in [1, 2, 19, 26] else "ribs"
			p["art_theme"] = "landscape" if c_num % 2 == 1 else "portrait"
		"dining", "kitchen":
			p["floor_style"] = "checkered"
			p["carpet_style"] = "twin_rugs" if theme == "dining" else "offset_mat"
			p["window_layout"] = "grand_arch_3" if theme == "dining" else "asymmetric_gallery"
			p["sconce_style"] = "lantern_bracket" if theme == "dining" else "caged_bulkhead"
			p["wainscot_style"] = "paneled" if theme == "dining" else "tiled"
			p["ceiling_style"] = "valances" if theme == "dining" else "pipes"
			p["art_theme"] = "portrait" if theme == "dining" else "gauges"
		"baggage", "maintenance", "workshop", "boiler", "security", "laundry":
			p["floor_style"] = "checkered" if theme == "laundry" else "diamond_plate"
			if theme in ["baggage"]:
				p["carpet_style"] = "cargo_rails"
			elif theme == "laundry":
				p["carpet_style"] = "tiled_strip"
			else:
				p["carpet_style"] = "grate_walkway"
			p["window_layout"] = ["porthole_5", "asymmetric_gallery", "panoramic_4"][c_num % 3]
			p["sconce_style"] = "caged_bulkhead"
			p["wainscot_style"] = "tiled" if theme == "laundry" else "riveted"
			p["ceiling_style"] = "luggage_racks" if theme == "baggage" else ("pipes" if theme in ["maintenance", "boiler", "laundry"] else "ribs")
			p["art_theme"] = "blueprint" if theme in ["workshop", "security"] else "gauges"
		"greenhouse":
			p["floor_style"] = "stone_slab"
			p["carpet_style"] = "botanical_runner"
			p["window_layout"] = "grand_arch_3"
			p["sconce_style"] = "lantern_bracket"
			p["wainscot_style"] = "slatted"
			p["ceiling_style"] = "ribs"
			p["art_theme"] = "botanical"
		"aquarium":
			p["floor_style"] = "stone_slab"
			p["carpet_style"] = "botanical_runner"
			p["window_layout"] = "porthole_5"
			p["sconce_style"] = "crystal_bar"
			p["wainscot_style"] = "tiled"
			p["ceiling_style"] = "pipes"
			p["art_theme"] = "gauges"
		"observatory", "mirror_hall":
			p["floor_style"] = "star_mosaic"
			p["carpet_style"] = "medallion"
			p["window_layout"] = "grand_arch_3" if theme == "observatory" else "asymmetric_gallery"
			p["sconce_style"] = "crystal_bar"
			p["wainscot_style"] = "paneled"
			p["ceiling_style"] = "ribs"
			p["art_theme"] = "starry"
		"cold_storage":
			p["floor_style"] = "frost_tiles"
			p["carpet_style"] = "frost_drift"
			p["window_layout"] = "porthole_5"
			p["sconce_style"] = "crystal_bar"
			p["wainscot_style"] = "riveted"
			p["ceiling_style"] = "pipes"
			p["art_theme"] = "gauges"
		"laboratory":
			p["floor_style"] = "checkered"
			p["carpet_style"] = "offset_mat"
			p["window_layout"] = "asymmetric_gallery"
			p["sconce_style"] = "crystal_bar"
			p["wainscot_style"] = "tiled"
			p["ceiling_style"] = "pipes"
			p["art_theme"] = "blueprint"
		"library", "gallery", "music", "finale":
			p["floor_style"] = "checkered" if theme == "gallery" else ("star_mosaic" if theme == "finale" else "parquet")
			p["carpet_style"] = "medallion" if theme in ["music", "finale"] else "twin_rugs"
			p["window_layout"] = "grand_arch_3" if theme in ["library", "music", "finale"] else "asymmetric_gallery"
			p["sconce_style"] = "brass_shade" if theme in ["library", "gallery"] else "lantern_bracket"
			p["wainscot_style"] = "paneled"
			p["ceiling_style"] = "valances" if theme in ["gallery", "music", "finale"] else "ribs"
			p["art_theme"] = "portrait" if theme == "gallery" else "landscape"

	return p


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


static func _box(parent: Node3D, node_name: String, size: Vector3, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = node_name
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = mat
	mi.position = pos
	parent.add_child(mi)
	return mi


static func build_floor_pattern(shell: Node3D, profile: Dictionary, pal: Dictionary) -> void:
	var f_col: Color = pal["floor"]
	var wd_col: Color = pal["wall_dark"]
	var carpet_col: Color = pal["carpet"]
	var accent_col: Color = pal["accent"]
	var trim_col: Color = pal["trim"]

	var mat_floor_alt := _make_mat(f_col.lightened(0.10), 0.72)
	var mat_floor_dark := _make_mat(f_col.darkened(0.18), 0.80)
	var mat_carpet := _make_mat(carpet_col, 0.90)
	var mat_accent := _make_mat(accent_col, 0.84)
	var mat_trim := _make_mat(trim_col, 0.48, 0.65)
	var mat_metal := _make_mat(wd_col, 0.52, float(pal.get("metal", 0.35)))

	# 1. Sub-floor texture pattern
	match str(profile["floor_style"]):
		"parquet":
			for px_i: int in range(-7, 8, 2):
				var stripe := _box(shell, "ParquetStrip_%d" % px_i, Vector3(0.95, 0.006, 6.2), Vector3(float(px_i), 0.003, 0.0), mat_floor_alt)
				stripe.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		"checkered":
			for tx_i: int in range(-7, 8):
				for tz_i: int in range(-2, 3):
					if (tx_i + tz_i) % 2 == 0:
						var tile := _box(shell, "CheckTile_%d_%d" % [tx_i, tz_i], Vector3(1.02, 0.007, 1.24), Vector3(float(tx_i), 0.0035, float(tz_i) * 1.24), mat_floor_alt)
						tile.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		"stone_slab":
			for sx_i: int in range(-3, 4):
				for sz_i: int in [-1, 1]:
					var slab := _box(shell, "StoneSlab_%d_%d" % [sx_i, sz_i], Vector3(1.85, 0.008, 2.55), Vector3(float(sx_i) * 2.15, 0.004, float(sz_i) * 1.50), mat_floor_alt)
					slab.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		"diamond_plate":
			for rx: float in [-6.0, -3.6, -1.2, 1.2, 3.6, 6.0]:
				var rib := _box(shell, "DeckChannel_%d" % int(rx * 10), Vector3(0.14, 0.010, 5.9), Vector3(rx, 0.005, 0.0), mat_metal)
				rib.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		"frost_tiles":
			for fx_i: int in range(-3, 4):
				var ice_band := _box(shell, "FrostSlab_%d" % fx_i, Vector3(1.85, 0.008, 5.8), Vector3(float(fx_i) * 2.1, 0.004, 0.0), mat_floor_alt)
				ice_band.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		"star_mosaic":
			_box(shell, "MosaicBorderN", Vector3(14.8, 0.008, 0.14), Vector3(0.0, 0.004, -2.55), mat_trim).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			_box(shell, "MosaicBorderS", Vector3(14.8, 0.008, 0.14), Vector3(0.0, 0.004, 2.55), mat_trim).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	# 2. Carpet / Walkway layout
	match str(profile["carpet_style"]):
		"classic_runner":
			_box(shell, "CarpetMain", Vector3(13.8, 0.02, 2.55), Vector3(0.0, 0.012, 0.0), mat_carpet)
			_box(shell, "CarpetBorder", Vector3(14.0, 0.016, 2.75), Vector3(0.0, 0.008, 0.0), mat_accent)
			for idx: int in range(-5, 6, 2):
				var m := _box(shell, "CarpetMotif_%d" % idx, Vector3(0.42, 0.022, 0.42), Vector3(float(idx) * 1.1, 0.015, 0.0), mat_accent)
				m.rotation.y = PI * 0.25
		"twin_rugs":
			for side_x: float in [-3.7, 3.7]:
				var tag: String = "W" if side_x < 0.0 else "E"
				_box(shell, "RugBorder_" + tag, Vector3(5.6, 0.016, 3.6), Vector3(side_x, 0.008, 0.0), mat_accent)
				_box(shell, "RugMain_" + tag, Vector3(5.2, 0.020, 3.2), Vector3(side_x, 0.011, 0.0), mat_carpet)
				var dia := _box(shell, "RugDiamond_" + tag, Vector3(0.95, 0.022, 0.95), Vector3(side_x, 0.013, 0.0), mat_accent)
				dia.rotation.y = PI * 0.25
		"medallion":
			_box(shell, "MedallionRunner", Vector3(13.6, 0.016, 2.15), Vector3(0.0, 0.009, 0.0), mat_carpet)
			_box(shell, "MedallionEdge", Vector3(13.8, 0.014, 2.32), Vector3(0.0, 0.007, 0.0), mat_accent)
			_box(shell, "CenterRugOuter", Vector3(4.2, 0.018, 4.2), Vector3(0.0, 0.010, 0.0), mat_accent).rotation.y = PI * 0.25
			_box(shell, "CenterRugInner", Vector3(3.6, 0.022, 3.6), Vector3(0.0, 0.012, 0.0), mat_carpet).rotation.y = PI * 0.25
			_box(shell, "CenterRugCore", Vector3(1.1, 0.024, 1.1), Vector3(0.0, 0.014, 0.0), mat_trim).rotation.y = PI * 0.25
		"offset_mat":
			_box(shell, "OffsetRunner", Vector3(14.0, 0.016, 1.65), Vector3(0.0, 0.009, 0.35), mat_carpet)
			_box(shell, "OffsetBorder", Vector3(14.2, 0.013, 1.80), Vector3(0.0, 0.007, 0.35), mat_accent)
			for mx: float in [-3.8, 3.8]:
				_box(shell, "BoothMat_%d" % int(mx * 10), Vector3(2.8, 0.016, 1.55), Vector3(mx, 0.009, -1.75), mat_carpet)
		"grate_walkway":
			_box(shell, "IndustrialRunner", Vector3(14.6, 0.018, 1.95), Vector3(0.0, 0.010, 0.0), mat_carpet)
			_box(shell, "WalkEdgeN", Vector3(14.6, 0.020, 0.10), Vector3(0.0, 0.011, -0.96), mat_trim)
			_box(shell, "WalkEdgeS", Vector3(14.6, 0.020, 0.10), Vector3(0.0, 0.011, 0.96), mat_trim)
		"cargo_rails":
			_box(shell, "CargoCenterPath", Vector3(14.6, 0.014, 2.2), Vector3(0.0, 0.008, 0.0), mat_floor_dark)
			for rz: float in [-0.72, 0.72]:
				_box(shell, "DollyRail_%d" % int(rz * 10), Vector3(14.4, 0.020, 0.12), Vector3(0.0, 0.011, rz), mat_trim)
		"botanical_runner":
			_box(shell, "BotPathBorder", Vector3(13.6, 0.014, 2.35), Vector3(0.0, 0.008, 0.0), mat_accent)
			_box(shell, "BotPathCore", Vector3(13.2, 0.018, 2.05), Vector3(0.0, 0.010, 0.0), mat_carpet)
			for bx: float in [-4.5, -1.5, 1.5, 4.5]:
				_box(shell, "BotInlay_%d" % int(bx * 10), Vector3(1.1, 0.020, 1.1), Vector3(bx, 0.012, 0.0), mat_floor_alt)
		"frost_drift":
			_box(shell, "FrostPath", Vector3(14.2, 0.016, 2.25), Vector3(0.0, 0.009, 0.0), mat_carpet)
			_box(shell, "FrostTrimN", Vector3(14.2, 0.019, 0.12), Vector3(0.0, 0.011, -1.10), mat_accent)
			_box(shell, "FrostTrimS", Vector3(14.2, 0.019, 0.12), Vector3(0.0, 0.011, 1.10), mat_accent)
		_:
			_box(shell, "TileRunner", Vector3(14.2, 0.016, 2.0), Vector3(0.0, 0.009, 0.0), mat_carpet)
			_box(shell, "TileTrim", Vector3(14.4, 0.013, 2.18), Vector3(0.0, 0.007, 0.0), mat_accent)


static func build_back_wall_and_windows(
	shell: Node3D,
	profile: Dictionary,
	pal: Dictionary,
	win_style: String,
	mat_wall: Material,
	mat_wall_dark: Material,
	mat_trim: Material,
	mat_curtain: Material,
	mat_win_glass: Material,
	mat_iron: Material
) -> Dictionary:
	var back_z: float = -3.28
	var car_len: float = CarriageBuilder.CARRIAGE_LENGTH

	# Lower wall + dado + header + cornice
	CarriageBuilder._add_box_mesh(shell, "BackWallLower", Vector3(car_len, 1.02, 0.18), Vector3(0.0, 0.51, back_z), mat_wall, true)
	CarriageBuilder._add_box_mesh(shell, "BackWallDado", Vector3(car_len, 0.08, 0.22), Vector3(0.0, 1.04, back_z), mat_trim)
	CarriageBuilder._add_box_mesh(shell, "BackWallHeader", Vector3(car_len, 0.48, 0.20), Vector3(0.0, 2.61, back_z), mat_wall_dark)
	CarriageBuilder._add_box_mesh(shell, "CeilingCornice", Vector3(car_len, 0.14, 0.42), Vector3(0.0, 2.86, back_z + 0.14), mat_trim)

	# Wainscoting variations along BackWallLower
	var wainscot: String = str(profile["wainscot_style"])
	match wainscot:
		"paneled":
			for px_i: int in range(-3, 4):
				_box(shell, "WainscotPanel_%d" % px_i, Vector3(1.80, 0.68, 0.05), Vector3(float(px_i) * 2.15, 0.52, back_z + 0.10), mat_wall_dark)
		"slatted":
			for sx_i: int in range(-14, 15, 2):
				_box(shell, "WainscotSlat_%d" % sx_i, Vector3(0.10, 0.86, 0.05), Vector3(float(sx_i) * 0.52, 0.52, back_z + 0.10), mat_wall_dark)
		"riveted":
			for rx_i: int in range(-7, 8, 2):
				_box(shell, "WainscotRib_%d" % rx_i, Vector3(0.12, 0.96, 0.07), Vector3(float(rx_i), 0.50, back_z + 0.10), mat_iron)
		"tiled":
			var tile_mat := _make_mat((pal["wall"] as Color).lightened(0.22), 0.35)
			for tx_i: int in range(-7, 8):
				_box(shell, "WainscotTile_%d" % tx_i, Vector3(0.92, 0.72, 0.05), Vector3(float(tx_i) * 1.04, 0.52, back_z + 0.10), tile_mat)

	# Window bay geometry according to window_layout
	var layout: String = str(profile["window_layout"])
	var window_centers: Array[float] = []
	var win_w: float = 2.18
	var win_h: float = 1.24
	var pillars: Array[Array] = [] # each [x, width]
	var sconce_xs: Array[float] = []

	match layout:
		"grand_arch_3":
			window_centers = [-4.6, 0.0, 4.6]
			win_w = 2.70
			win_h = 1.28
			pillars = [[-7.02, 2.15], [-2.3, 1.9], [2.3, 1.9], [7.02, 2.15]]
			sconce_xs = [-2.3, 2.3]
		"porthole_5":
			window_centers = [-5.4, -2.7, 0.0, 2.7, 5.4]
			win_w = 1.15
			win_h = 1.06
			pillars = [[-7.04, 2.12], [-4.05, 1.55], [-1.35, 1.55], [1.35, 1.55], [4.05, 1.55], [7.04, 2.12]]
			sconce_xs = [-4.05, 0.0, 4.05]
			# Fill top & bottom around shorter portholes
			_box(shell, "PortholeBandBottom", Vector3(car_len, 0.18, 0.19), Vector3(0.0, 1.15, back_z), mat_wall)
			_box(shell, "PortholeBandTop", Vector3(car_len, 0.18, 0.19), Vector3(0.0, 2.30, back_z), mat_wall)
		"asymmetric_gallery":
			window_centers = [-5.3, -2.3, 5.1]
			win_w = 1.95
			win_h = 1.22
			pillars = [[-7.18, 1.85], [-3.8, 1.05], [1.4, 5.45], [7.08, 2.04]]
			sconce_xs = [-3.8, 0.3, 2.6]
		"twin_compartment_4":
			window_centers = [-5.6, -3.0, 3.0, 5.6]
			win_w = 1.85
			win_h = 1.24
			pillars = [[-7.30, 1.55], [-4.3, 0.75], [0.0, 4.15], [4.3, 0.75], [7.30, 1.55]]
			sconce_xs = [-4.3, 0.0, 4.3]
		_: # panoramic_4
			window_centers = [-5.4, -1.8, 1.8, 5.4]
			win_w = 2.18
			win_h = 1.24
			pillars = [[-7.29, 1.62], [-3.6, 1.42], [0.0, 1.42], [3.6, 1.42], [7.29, 1.62]]
			sconce_xs = [-3.6, 0.0, 3.6]

	for i: int in range(pillars.size()):
		var px: float = float(pillars[i][0])
		var pw: float = float(pillars[i][1])
		_box(shell, "BackPillar_%d" % i, Vector3(pw, 1.35, 0.20), Vector3(px, 1.72, back_z), mat_wall)
		_box(shell, "BackPillarTrim_%d" % i, Vector3(maxf(0.25, pw * 0.78), 1.15, 0.23), Vector3(px, 1.72, back_z + 0.01), mat_wall_dark)

	var window_nodes: Array[Node3D] = []
	for w_idx: int in range(window_centers.size()):
		var wx: float = window_centers[w_idx]
		var win_group := Node3D.new()
		win_group.name = "WindowBay_%d" % w_idx
		win_group.position = Vector3(wx, 1.72, back_z)
		shell.add_child(win_group)
		window_nodes.append(win_group)

		_box(win_group, "WindowGlass", Vector3(win_w, win_h, 0.05), Vector3.ZERO, mat_win_glass)
		_box(win_group, "WindowSill", Vector3(win_w + 0.14, 0.08, 0.26), Vector3(0.0, -win_h * 0.5 - 0.03, 0.04), mat_trim)

		if layout == "porthole_5":
			# Octagonal/brass rimmed porthole frame
			_box(win_group, "PortRimT", Vector3(win_w + 0.14, 0.10, 0.12), Vector3(0.0, win_h * 0.5 + 0.02, 0.05), mat_trim)
			_box(win_group, "PortRimL", Vector3(0.10, win_h + 0.10, 0.12), Vector3(-win_w * 0.5 - 0.02, 0.0, 0.05), mat_trim)
			_box(win_group, "PortRimR", Vector3(0.10, win_h + 0.10, 0.12), Vector3(win_w * 0.5 + 0.02, 0.0, 0.05), mat_trim)
			_box(win_group, "PortCrossH", Vector3(win_w, 0.05, 0.08), Vector3(0.0, 0.0, 0.04), mat_iron)
			_box(win_group, "PortCrossV", Vector3(0.05, win_h, 0.08), Vector3(0.0, 0.0, 0.04), mat_iron)
		else:
			match win_style:
				"bars":
					for bx: float in [-win_w * 0.30, 0.0, win_w * 0.30]:
						_box(win_group, "Bar_%d" % int(bx * 10), Vector3(0.06, win_h, 0.06), Vector3(bx, 0.0, 0.06), mat_iron)
				"frosted":
					_box(win_group, "FrostCrossH", Vector3(win_w, 0.06, 0.06), Vector3(0.0, 0.0, 0.04), mat_trim)
					_box(win_group, "FrostCrossV", Vector3(0.06, win_h, 0.06), Vector3(0.0, 0.0, 0.04), mat_trim)
				"botanical":
					_box(win_group, "BotLattice1", Vector3(win_w, 0.05, 0.05), Vector3(0.0, 0.25, 0.04), mat_trim)
					_box(win_group, "BotLattice2", Vector3(0.05, win_h, 0.05), Vector3(-win_w * 0.25, 0.0, 0.04), mat_trim)
					_box(win_group, "BotLattice3", Vector3(0.05, win_h, 0.05), Vector3(win_w * 0.25, 0.0, 0.04), mat_trim)
				_:
					var cw: float = 0.34 if layout != "grand_arch_3" else 0.40
					_box(win_group, "CurtainL", Vector3(cw, win_h + 0.10, 0.14), Vector3(-win_w * 0.44, -0.02, 0.10), mat_curtain)
					_box(win_group, "CurtainR", Vector3(cw, win_h + 0.10, 0.14), Vector3(win_w * 0.44, -0.02, 0.10), mat_curtain)
					_box(win_group, "CurtainPelmet", Vector3(win_w + 0.16, 0.14, 0.16), Vector3(0.0, win_h * 0.5 + 0.03, 0.10), mat_trim if layout == "grand_arch_3" or win_style == "starry" else mat_curtain)
					if layout == "grand_arch_3":
						_box(win_group, "ArchCrown", Vector3(win_w * 0.65, 0.14, 0.18), Vector3(0.0, win_h * 0.5 + 0.12, 0.10), mat_trim)

	# Ceiling / upper wall structure
	var c_style: String = str(profile["ceiling_style"])
	match c_style:
		"luggage_racks":
			for rx: float in [-4.5, 0.0, 4.5]:
				_box(shell, "OverheadRackBar_%d" % int(rx * 10), Vector3(2.8, 0.05, 0.36), Vector3(rx, 2.46, back_z + 0.28), mat_trim)
				_box(shell, "OverheadRackBrL_%d" % int(rx * 10), Vector3(0.06, 0.16, 0.38), Vector3(rx - 1.3, 2.40, back_z + 0.26), mat_trim)
				_box(shell, "OverheadRackBrR_%d" % int(rx * 10), Vector3(0.06, 0.16, 0.38), Vector3(rx + 1.3, 2.40, back_z + 0.26), mat_trim)
		"pipes":
			var copper_mat := _make_mat(Color(0.74, 0.42, 0.22), 0.36, 0.78)
			_box(shell, "OverheadPipeUpper", Vector3(15.2, 0.10, 0.10), Vector3(0.0, 2.54, back_z + 0.20), copper_mat)
			_box(shell, "OverheadPipeLower", Vector3(15.2, 0.08, 0.08), Vector3(0.0, 2.38, back_z + 0.18), mat_iron)
			for fx: float in [-5.2, -1.8, 1.8, 5.2]:
				_box(shell, "PipeFlange_%d" % int(fx * 10), Vector3(0.14, 0.26, 0.16), Vector3(fx, 2.46, back_z + 0.19), mat_trim)
		"valances":
			for vx: float in [-5.0, -1.7, 1.7, 5.0]:
				_box(shell, "ValanceDrape_%d" % int(vx * 10), Vector3(2.9, 0.16, 0.16), Vector3(vx, 2.66, back_z + 0.22), mat_curtain)
				_box(shell, "ValanceTassel_%d" % int(vx * 10), Vector3(0.14, 0.22, 0.14), Vector3(vx + 1.45, 2.58, back_z + 0.22), mat_trim)
		_: # ribs
			for rx_i: int in range(5):
				var rx_pos: float = [-7.4, -3.6, 0.0, 3.6, 7.4][rx_i]
				_box(shell, "RoofArchRib_%d" % rx_i, Vector3(0.20, 0.14, 0.48), Vector3(rx_pos, 2.80, back_z + 0.24), mat_trim)

	return {
		"window_nodes": window_nodes,
		"sconce_xs": sconce_xs,
		"pillars": pillars,
	}


static func build_sconces(
	shell: Node3D,
	level_def: LevelDefinition,
	profile: Dictionary,
	pal: Dictionary,
	is_dark: bool,
	mat_trim: Material,
	mat_iron: Material,
	sconce_xs: Array,
	carriage_lights: Array[Light3D],
	lamp_bulbs: Array[MeshInstance3D]
) -> void:
	var lamp_col: Color = pal.get("lamp_col", Color(1.0, 0.84, 0.52))
	var sconce_style: String = str(profile["sconce_style"])
	var back_z: float = -3.12

	for idx: int in range(sconce_xs.size()):
		var sx: float = float(sconce_xs[idx])
		if level_def.level_id == "carriage_01" and absf(sx) < 0.25:
			continue
		var sconce_pos := Vector3(sx, 1.98, back_z)
		var bulb_mat := _make_mat(lamp_col, 0.3, 0.0, lamp_col, 0.0 if is_dark else 1.5)
		var bulb: MeshInstance3D

		match sconce_style:
			"caged_bulkhead":
				_box(shell, "BulkheadBack_%d" % idx, Vector3(0.22, 0.28, 0.08), sconce_pos, mat_iron)
				bulb = _box(shell, "SconceBulb_%d" % idx, Vector3(0.14, 0.20, 0.12), sconce_pos + Vector3(0.0, 0.0, 0.06), bulb_mat)
				_box(shell, "BulkheadCage_%d" % idx, Vector3(0.20, 0.04, 0.14), sconce_pos + Vector3(0.0, 0.0, 0.08), mat_iron)
			"crystal_bar":
				_box(shell, "BarCapT_%d" % idx, Vector3(0.14, 0.06, 0.12), sconce_pos + Vector3(0.0, 0.24, 0.02), mat_trim)
				_box(shell, "BarCapB_%d" % idx, Vector3(0.14, 0.06, 0.12), sconce_pos + Vector3(0.0, -0.24, 0.02), mat_trim)
				bulb = _box(shell, "SconceBulb_%d" % idx, Vector3(0.10, 0.42, 0.10), sconce_pos + Vector3(0.0, 0.0, 0.04), bulb_mat)
			"lantern_bracket":
				_box(shell, "LanternArm_%d" % idx, Vector3(0.08, 0.08, 0.22), sconce_pos + Vector3(0.0, 0.18, 0.08), mat_trim)
				_box(shell, "LanternCap_%d" % idx, Vector3(0.24, 0.07, 0.24), sconce_pos + Vector3(0.0, 0.12, 0.14), mat_iron)
				bulb = _box(shell, "SconceBulb_%d" % idx, Vector3(0.16, 0.22, 0.16), sconce_pos + Vector3(0.0, -0.02, 0.14), bulb_mat)
			_: # brass_shade
				_box(shell, "SconceMount_%d" % idx, Vector3(0.14, 0.24, 0.10), sconce_pos, mat_trim)
				bulb = _box(shell, "SconceBulb_%d" % idx, Vector3(0.18, 0.20, 0.16), sconce_pos + Vector3(0.0, 0.12, 0.08), bulb_mat)
				_box(shell, "SconceShade_%d" % idx, Vector3(0.28, 0.08, 0.24), sconce_pos + Vector3(0.0, 0.22, 0.08), mat_trim)

		lamp_bulbs.append(bulb)

		var omni := OmniLight3D.new()
		omni.name = "SconceLight_%d" % idx
		omni.position = sconce_pos + Vector3(0.0, 0.05, 1.35)
		omni.light_color = lamp_col
		omni.light_energy = 0.0 if is_dark else 1.35
		omni.omni_range = 7.2
		omni.omni_attenuation = 1.25
		omni.shadow_enabled = false
		shell.add_child(omni)
		carriage_lights.append(omni)


static func build_small_features(
	shell: Node3D,
	level_def: LevelDefinition,
	profile: Dictionary,
	pal: Dictionary,
	pillars: Array,
	sconce_xs: Array,
	mat_wall_dark: Material,
	mat_trim: Material,
	mat_iron: Material,
	mat_accent: Material
) -> void:
	var c_num: int = parse_carriage_number(level_def.level_id)
	var theme: String = level_def.carriage_theme

	# 1. Wall art, plaques, gauges mounted on free back-wall piers (y ~ 1.48, z = -3.14)
	# Never placed on piers that hold a sconce unless the pier is wide enough to offset cleanly.
	var art_colors: Array[Color] = [
		Color(0.18, 0.34, 0.52), Color(0.54, 0.26, 0.20),
		Color(0.22, 0.42, 0.28), Color(0.32, 0.22, 0.46),
		Color(0.58, 0.46, 0.24), Color(0.14, 0.26, 0.42),
	]
	var art_xs: Array[float] = []
	var art_idx: int = 0
	for p_info: Array in pillars:
		var px: float = float(p_info[0])
		var pw: float = float(p_info[1])
		if pw < 1.25:
			continue

		var art_x: float = px
		var near_sconce: bool = _has_x_near(sconce_xs, art_x, 0.78)
		if near_sconce:
			# Wide gallery/compartment piers can place art cleanly to the side of the sconce
			if pw >= 3.2:
				var candidate_l: float = px - 1.15
				var candidate_r: float = px + 1.15
				if not _has_x_near(sconce_xs, candidate_l, 0.75):
					art_x = candidate_l
				elif not _has_x_near(sconce_xs, candidate_r, 0.75):
					art_x = candidate_r
				else:
					continue
			else:
				continue

		if _has_tall_object_near(level_def.placed_objects, art_x, -2.5):
			continue
		# Avoid overlapping carriage_01 loose_panel at x=0, carriage_02 mirror/fuse_box/silhouette, carriage_17 vent/sensor
		if level_def.level_id in ["carriage_01", "carriage_02", "carriage_17"] and art_x > -4.2 and art_x < 3.0:
			continue

		var art_theme: String = str(profile["art_theme"])
		if art_theme in ["gauges", "blueprint"] and (art_idx + c_num) % 2 == 0:
			var dial_mat := _make_mat(Color(0.92, 0.89, 0.80), 0.3)
			_box(shell, "WallGaugePlate_%d" % art_idx, Vector3(0.46, 0.46, 0.05), Vector3(art_x, 1.54, -3.14), mat_iron)
			_box(shell, "WallGaugeRim_%d" % art_idx, Vector3(0.34, 0.34, 0.07), Vector3(art_x, 1.54, -3.12), mat_trim)
			_box(shell, "WallGaugeFace_%d" % art_idx, Vector3(0.24, 0.24, 0.08), Vector3(art_x, 1.54, -3.11), dial_mat)
		else:
			var fw: float = minf(pw * 0.56, 1.10)
			var fh: float = 0.68 if fw > 0.85 else 0.56
			var canvas_col: Color = art_colors[(c_num + art_idx) % art_colors.size()]
			if art_theme == "blueprint":
				canvas_col = Color(0.12, 0.28, 0.56)
			elif art_theme == "starry":
				canvas_col = Color(0.10, 0.12, 0.30)
			elif art_theme == "botanical":
				canvas_col = Color(0.20, 0.46, 0.28)
			_box(shell, "WallFrame_%d" % art_idx, Vector3(fw, fh, 0.05), Vector3(art_x, 1.52, -3.14), mat_trim)
			_box(shell, "WallCanvas_%d" % art_idx, Vector3(fw - 0.12, fh - 0.12, 0.06), Vector3(art_x, 1.52, -3.12), _make_mat(canvas_col, 0.75))
			_box(shell, "WallCanvasStripe_%d" % art_idx, Vector3((fw - 0.22) * 0.65, 0.08, 0.07), Vector3(art_x, 1.48, -3.11), _make_mat(canvas_col.lightened(0.32), 0.70))
		art_xs.append(art_x)
		art_idx += 1

	# 2. Compartment alcove divider wings along back wall, placed strictly on solid piers clear of windows, sconces, and wall art
	if c_num in [1, 5, 8, 11, 14, 19, 26]:
		var placed_alcoves: int = 0
		for p_info: Array in pillars:
			if placed_alcoves >= 2:
				break
			var px: float = float(p_info[0])
			var pw: float = float(p_info[1])
			if absf(px) > 6.0 or pw < 0.70:
				continue
			# Pick an edge or center of the pier that avoids sconces and wall art
			var candidates: Array[float] = [px]
			if pw >= 2.2:
				candidates = [px - pw * 0.35, px + pw * 0.35]
			for dx: float in candidates:
				if _has_x_near(sconce_xs, dx, 0.55) or _has_x_near(art_xs, dx, 0.75):
					continue
				if _has_object_near_xz(level_def.placed_objects, Vector2(dx, -2.78), 1.15):
					continue
				_box(shell, "AlcovePost_%d" % int(dx * 10), Vector3(0.14, 2.10, 0.58), Vector3(dx, 1.05, -2.90), mat_wall_dark)
				_box(shell, "AlcoveCap_%d" % int(dx * 10), Vector3(0.18, 0.10, 0.64), Vector3(dx, 2.12, -2.90), mat_trim)
				placed_alcoves += 1
				break

	# 3. Cold storage icicles along window headers
	if theme == "cold_storage":
		var ice_mat := _make_mat(Color(0.54, 0.84, 0.98, 0.80), 0.14, 0.0, Color(0.32, 0.68, 0.92), 0.25, 0.80)
		for ix: float in [-5.4, -3.2, -1.0, 1.2, 3.4, 5.6]:
			var ih: float = 0.24 + 0.14 * float((int(absf(ix) * 10) + c_num) % 3)
			_box(shell, "Icicle_%d" % int(ix * 10), Vector3(0.14, ih, 0.10), Vector3(ix, 2.38 - ih * 0.5, -3.12), ice_mat)

	# 4. Small safe corner accents (only when clear of all placed objects & spawn)
	var corner_spots: Array[Vector3] = [
		Vector3(-7.25, 0.0, -2.75),
		Vector3(7.25, 0.0, -2.75),
		Vector3(-7.25, 0.0, 2.75),
		Vector3(7.25, 0.0, 2.75),
	]
	var plant_pot_mat := _make_mat(Color(0.62, 0.30, 0.18), 0.78)
	var leaf_mat := _make_mat(Color(0.18, 0.48, 0.22), 0.80)
	var book_cols: Array[Color] = [Color(0.55, 0.16, 0.14), Color(0.16, 0.32, 0.52), Color(0.22, 0.42, 0.24)]

	for ci: int in range(corner_spots.size()):
		var cp: Vector3 = corner_spots[ci]
		if _has_object_near_xz(level_def.placed_objects, Vector2(cp.x, cp.z), 1.85):
			continue
		if Vector2(cp.x, cp.z).distance_to(Vector2(level_def.player_spawn.x, level_def.player_spawn.z)) < 1.35:
			continue
		# Pick deterministic micro-prop per carriage & corner
		var pick: int = (c_num + ci) % 5
		if theme in ["greenhouse", "dining", "luxury", "gallery", "music", "library", "finale"] and pick in [0, 1]:
			# Small corner potted fern
			_box(shell, "CornerPot_%d" % ci, Vector3(0.32, 0.34, 0.32), cp + Vector3(0.0, 0.17, 0.0), plant_pot_mat)
			_box(shell, "CornerFernA_%d" % ci, Vector3(0.42, 0.36, 0.18), cp + Vector3(0.0, 0.46, 0.0), leaf_mat).rotation.y = 0.5
			_box(shell, "CornerFernB_%d" % ci, Vector3(0.18, 0.42, 0.42), cp + Vector3(0.0, 0.48, 0.0), leaf_mat).rotation.y = 0.2
		elif theme in ["library", "archive", "observatory", "laboratory"] and pick in [2, 3]:
			# Tidy stack of bound folios
			for bi: int in range(3):
				var bw: float = 0.34 - float(bi) * 0.03
				_box(shell, "CornerBook_%d_%d" % [ci, bi], Vector3(bw, 0.09, 0.26), cp + Vector3(0.0, 0.045 + float(bi) * 0.09, 0.0), _make_mat(book_cols[bi], 0.80)).rotation.y = float(bi) * 0.22
		elif theme in ["baggage", "maintenance", "workshop", "boiler", "security", "laundry"] and pick in [2, 3, 4]:
			# Industrial pipe stanchion / coiled hose drum
			_box(shell, "CornerDrum_%d" % ci, Vector3(0.36, 0.46, 0.36), cp + Vector3(0.0, 0.23, 0.0), mat_iron)
			_box(shell, "CornerDrumBand_%d" % ci, Vector3(0.38, 0.08, 0.38), cp + Vector3(0.0, 0.30, 0.0), mat_trim)
		elif pick == 4:
			# Brass umbrella / cane stand
			_box(shell, "CornerStand_%d" % ci, Vector3(0.28, 0.52, 0.28), cp + Vector3(0.0, 0.26, 0.0), mat_accent)
			_box(shell, "CornerStandRim_%d" % ci, Vector3(0.32, 0.06, 0.32), cp + Vector3(0.0, 0.52, 0.0), mat_trim)


static func decorate_cabinet(root: Node3D, c_num: int, theme: String, pal: Dictionary) -> void:
	var trim_mat := _make_mat(pal["trim"], 0.40, 0.70)
	var dark_mat := _make_mat(pal["wall_dark"], 0.62, float(pal.get("metal", 0.15)))
	var style: int = c_num % 4

	if theme in ["maintenance", "workshop", "security", "boiler", "laboratory"]:
		# Industrial riveted hood & top vents
		_box(root, "CabHood", Vector3(1.32, 0.14, 0.68), Vector3(0.0, 1.94, 0.0), dark_mat)
		_box(root, "CabRivets", Vector3(1.20, 0.06, 0.70), Vector3(0.0, 1.88, 0.0), trim_mat)
	elif theme == "cold_storage":
		var frost_mat := _make_mat(Color(0.55, 0.86, 0.98), 0.25, 0.1, Color(0.35, 0.72, 0.94), 0.35)
		_box(root, "CabFrostCap", Vector3(1.30, 0.10, 0.68), Vector3(0.0, 1.92, 0.0), frost_mat)
	elif style == 0 or theme in ["gallery", "finale", "music"]:
		# Ornate stepped gold crown + finials
		_box(root, "CabCrownBase", Vector3(1.32, 0.10, 0.68), Vector3(0.0, 1.92, 0.0), trim_mat)
		_box(root, "CabCrownPeak", Vector3(0.76, 0.12, 0.42), Vector3(0.0, 2.02, 0.0), trim_mat)
	elif style == 1:
		# Side brass pilasters & plaque
		_box(root, "CabPilasterL", Vector3(0.08, 1.80, 0.66), Vector3(-0.62, 0.92, 0.0), trim_mat)
		_box(root, "CabPilasterR", Vector3(0.08, 1.80, 0.66), Vector3(0.62, 0.92, 0.0), trim_mat)
	else:
		# Mahogany/dark cornice + top luggage/book prop
		_box(root, "CabTopTrim", Vector3(1.30, 0.09, 0.66), Vector3(0.0, 1.91, 0.0), dark_mat)
		_box(root, "CabTopProp", Vector3(0.46, 0.16, 0.34), Vector3(-0.22, 2.03, 0.0), trim_mat)


static func _has_x_near(xs: Array, target_x: float, min_dist: float) -> bool:
	for x_val: Variant in xs:
		if absf(float(x_val) - target_x) < min_dist:
			return true
	return false


static func _has_tall_object_near(placed_objects: Array, px: float, min_z: float) -> bool:
	for obj_def: Dictionary in placed_objects:
		var pos: Vector3 = obj_def.get("position", Vector3.ZERO)
		if pos.z <= min_z + 0.75 and absf(pos.x - px) < 1.65:
			var kind: String = str(obj_def.get("type", ""))
			if kind in ["cabinet", "clock", "bookshelf", "wall_panel", "fuse_box", "piano", "boiler", "security_camera", "steam_pipe", "easel", "signal_lamp_post", "elevator_rig"]:
				return true
	return false


static func _has_object_near_xz(placed_objects: Array, target_xz: Vector2, min_dist: float) -> bool:
	for obj_def: Dictionary in placed_objects:
		var pos: Vector3 = obj_def.get("position", Vector3.ZERO)
		if Vector2(pos.x, pos.z).distance_to(target_xz) < min_dist:
			return true
	return false
