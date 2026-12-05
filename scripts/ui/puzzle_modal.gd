class_name PuzzleModal
extends ColorRect
## Reusable vintage Orient Express interactive puzzle overlay supporting
## keypads, wire/switch boards, rotatable grid schematics, multi-dials, piano, and assembly boards.

signal action_triggered(action_id: String, payload: Dictionary)
signal modal_closed

var _card: PanelContainer
var _title_lbl: Label
var _subtitle_lbl: Label
var _body_box: VBoxContainer
var _status_lbl: Label
var _close_btn: Button
var _config: Dictionary = {}


func _ready() -> void:
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	anchors_preset = Control.PRESET_FULL_RECT
	anchor_right = 1.0
	anchor_bottom = 1.0
	color = UIThemeHelper.COLOR_OVERLAY_BG
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build_shell()


func _build_shell() -> void:
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	_card = PanelContainer.new()
	_card.custom_minimum_size = Vector2(560, 0)
	_card.add_theme_stylebox_override("panel", UIThemeHelper.make_panel_style())
	center.add_child(_card)

	var outer := VBoxContainer.new()
	outer.add_theme_constant_override("separation", 10)
	_card.add_child(outer)

	var hdr := HBoxContainer.new()
	outer.add_child(hdr)

	var title_col := VBoxContainer.new()
	title_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_col.add_theme_constant_override("separation", 2)
	hdr.add_child(title_col)

	_title_lbl = Label.new()
	_title_lbl.add_theme_color_override("font_color", UIThemeHelper.COLOR_GOLD_BRIGHT)
	_title_lbl.add_theme_font_size_override("font_size", 20)
	title_col.add_child(_title_lbl)

	_subtitle_lbl = Label.new()
	_subtitle_lbl.add_theme_color_override("font_color", UIThemeHelper.COLOR_TEXT_MUTED)
	_subtitle_lbl.add_theme_font_size_override("font_size", 13)
	_subtitle_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title_col.add_child(_subtitle_lbl)

	_close_btn = Button.new()
	_close_btn.text = "Close"
	_close_btn.custom_minimum_size = Vector2(88, 36)
	_close_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	UIThemeHelper.style_button(_close_btn, "neutral", 8)
	_close_btn.pressed.connect(func() -> void:
		AudioManager.play_ui_click()
		close_modal()
	)
	hdr.add_child(_close_btn)

	_body_box = VBoxContainer.new()
	_body_box.add_theme_constant_override("separation", 8)
	outer.add_child(_body_box)

	_status_lbl = Label.new()
	_status_lbl.add_theme_color_override("font_color", UIThemeHelper.COLOR_TEXT_CREAM)
	_status_lbl.add_theme_font_size_override("font_size", 13)
	_status_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	outer.add_child(_status_lbl)


func open_with_config(cfg: Dictionary) -> void:
	_config = cfg.duplicate(true)
	_rebuild_body()
	visible = true


func update_config(cfg: Dictionary) -> void:
	_config = cfg.duplicate(true)
	_rebuild_body()


func close_modal() -> void:
	if not visible:
		return
	visible = false
	modal_closed.emit()


func _clear_body() -> void:
	for ch: Node in _body_box.get_children():
		ch.queue_free()


func _rebuild_body() -> void:
	_clear_body()
	_title_lbl.text = str(_config.get("title", "Mechanism"))
	_subtitle_lbl.text = str(_config.get("subtitle", ""))
	_status_lbl.text = str(_config.get("status", ""))
	var status_col: Color = _config.get("status_color", UIThemeHelper.COLOR_TEXT_CREAM)
	_status_lbl.add_theme_color_override("font_color", status_col)

	var mode: String = str(_config.get("mode", "keypad"))
	match mode:
		"keypad":
			_build_keypad()
		"wiring":
			_build_wiring()
		"switches":
			_build_switches()
		"grid_route":
			_build_grid_route()
		"dials":
			_build_dials()
		"piano":
			_build_piano()
		"assembly":
			_build_assembly()


func _build_keypad() -> void:
	var slots: int = int(_config.get("slots", 4))
	var options: Array = _config.get("options", ["0", "1", "2", "3", "4", "5", "6", "7", "8", "9"])
	var current: Array = _config.get("current", [])
	while current.size() < slots:
		current.append(str(options[0]) if not options.is_empty() else "0")

	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 10)
	_body_box.add_child(row)

	for i: int in range(slots):
		var col := VBoxContainer.new()
		col.add_theme_constant_override("separation", 4)
		row.add_child(col)

		var up_btn := Button.new()
		up_btn.text = "+"
		up_btn.custom_minimum_size = Vector2(64, 34)
		UIThemeHelper.style_button(up_btn, "neutral", 6)
		up_btn.pressed.connect(func() -> void:
			AudioManager.play_ui_click()
			action_triggered.emit("keypad_step", {"index": i, "delta": 1})
		)
		col.add_child(up_btn)

		var val_panel := PanelContainer.new()
		val_panel.custom_minimum_size = Vector2(64, 52)
		val_panel.add_theme_stylebox_override("panel", UIThemeHelper.make_panel_style(Color(0.14, 0.10, 0.08, 1.0), UIThemeHelper.COLOR_GOLD_BRIGHT, 8, 2))
		col.add_child(val_panel)

		var lbl := Label.new()
		lbl.text = str(current[i])
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		lbl.add_theme_font_size_override("font_size", 22)
		lbl.add_theme_color_override("font_color", UIThemeHelper.COLOR_GOLD_BRIGHT)
		val_panel.add_child(lbl)

		var dn_btn := Button.new()
		dn_btn.text = "-"
		dn_btn.custom_minimum_size = Vector2(64, 34)
		UIThemeHelper.style_button(dn_btn, "neutral", 6)
		dn_btn.pressed.connect(func() -> void:
			AudioManager.play_ui_click()
			action_triggered.emit("keypad_step", {"index": i, "delta": -1})
		)
		col.add_child(dn_btn)

	var submit_btn := Button.new()
	submit_btn.text = str(_config.get("submit_label", "Confirm Code"))
	submit_btn.custom_minimum_size = Vector2(200, 44)
	submit_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	UIThemeHelper.style_button(submit_btn, "primary", 8)
	submit_btn.pressed.connect(func() -> void:
		AudioManager.play_ui_click()
		action_triggered.emit("keypad_submit", {})
	)
	_body_box.add_child(submit_btn)


func _build_wiring() -> void:
	var sources: Array = _config.get("sources", [])
	var targets: Array = _config.get("targets", [])
	var connections: Dictionary = _config.get("connections", {})
	var selected_src: String = str(_config.get("selected_src", ""))
	var fuse_ok: bool = bool(_config.get("fuse_ok", true))

	var top_info := HBoxContainer.new()
	top_info.alignment = BoxContainer.ALIGNMENT_CENTER
	top_info.add_theme_constant_override("separation", 12)
	_body_box.add_child(top_info)

	var fuse_lbl := Label.new()
	fuse_lbl.text = "Fuse: INTACT" if fuse_ok else "Fuse: BLOWN (Select Replacement Fuse & Repair)"
	fuse_lbl.add_theme_color_override("font_color", Color(0.42, 0.92, 0.48) if fuse_ok else Color(0.96, 0.36, 0.30))
	fuse_lbl.add_theme_font_size_override("font_size", 14)
	top_info.add_child(fuse_lbl)

	if not fuse_ok and bool(_config.get("has_spare_fuse", false)):
		var rep_btn := Button.new()
		rep_btn.text = "Replace Fuse"
		rep_btn.custom_minimum_size = Vector2(130, 34)
		UIThemeHelper.style_button(rep_btn, "secondary", 6)
		rep_btn.pressed.connect(func() -> void:
			AudioManager.play_interact()
			action_triggered.emit("replace_fuse", {})
		)
		top_info.add_child(rep_btn)

	var cols := HBoxContainer.new()
	cols.alignment = BoxContainer.ALIGNMENT_CENTER
	cols.add_theme_constant_override("separation", 28)
	_body_box.add_child(cols)

	var src_col := VBoxContainer.new()
	src_col.add_theme_constant_override("separation", 6)
	cols.add_child(src_col)
	for s_var: Variant in sources:
		var s: Dictionary = s_var as Dictionary
		var sid: String = str(s.get("id", ""))
		var linked_to: String = str(connections.get(sid, ""))
		var btn := Button.new()
		btn.text = str(s.get("label", sid)) + (" -> " + linked_to if not linked_to.is_empty() else "")
		btn.custom_minimum_size = Vector2(190, 38)
		UIThemeHelper.style_button(btn, "primary" if sid == selected_src else "neutral", 8)
		btn.pressed.connect(func() -> void:
			AudioManager.play_ui_click()
			action_triggered.emit("wire_select_src", {"id": sid})
		)
		src_col.add_child(btn)

	var dst_col := VBoxContainer.new()
	dst_col.add_theme_constant_override("separation", 6)
	cols.add_child(dst_col)
	for t_var: Variant in targets:
		var t: Dictionary = t_var as Dictionary
		var tid: String = str(t.get("id", ""))
		var btn := Button.new()
		btn.text = str(t.get("label", tid))
		btn.custom_minimum_size = Vector2(170, 38)
		UIThemeHelper.style_button(btn, "secondary" if not selected_src.is_empty() else "neutral", 8)
		btn.pressed.connect(func() -> void:
			AudioManager.play_ui_click()
			action_triggered.emit("wire_connect_dst", {"id": tid})
		)
		dst_col.add_child(btn)

	var act_row := HBoxContainer.new()
	act_row.alignment = BoxContainer.ALIGNMENT_CENTER
	act_row.add_theme_constant_override("separation", 12)
	_body_box.add_child(act_row)

	var clear_btn := Button.new()
	clear_btn.text = "Clear Wires"
	clear_btn.custom_minimum_size = Vector2(130, 38)
	UIThemeHelper.style_button(clear_btn, "neutral", 8)
	clear_btn.pressed.connect(func() -> void:
		AudioManager.play_ui_click()
		action_triggered.emit("wire_clear", {})
	)
	act_row.add_child(clear_btn)

	var test_btn := Button.new()
	test_btn.text = str(_config.get("submit_label", "Test Circuit"))
	test_btn.custom_minimum_size = Vector2(150, 38)
	UIThemeHelper.style_button(test_btn, "primary", 8)
	test_btn.pressed.connect(func() -> void:
		action_triggered.emit("wire_submit", {})
	)
	act_row.add_child(test_btn)


func _build_switches() -> void:
	var lamps: Array = _config.get("lamps", [])
	var targets: Array = _config.get("target_lamps", [])
	var switches: Array = _config.get("switches", [])

	var lamp_row := HBoxContainer.new()
	lamp_row.alignment = BoxContainer.ALIGNMENT_CENTER
	lamp_row.add_theme_constant_override("separation", 14)
	_body_box.add_child(lamp_row)

	for i: int in range(lamps.size()):
		var on: bool = bool(lamps[i])
		var want: bool = bool(targets[i]) if i < targets.size() else true
		var box := PanelContainer.new()
		box.custom_minimum_size = Vector2(96, 54)
		var bg: Color = Color(0.18, 0.48, 0.22, 0.95) if on else Color(0.22, 0.12, 0.12, 0.95)
		var border: Color = Color(0.45, 0.98, 0.55) if on == want else Color(0.85, 0.35, 0.28)
		box.add_theme_stylebox_override("panel", UIThemeHelper.make_panel_style(bg, border, 8, 2))
		var lbl := Label.new()
		lbl.text = "Lamp %d\n%s (Want %s)" % [i + 1, "ON" if on else "OFF", "ON" if want else "OFF"]
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.add_theme_font_size_override("font_size", 11)
		lbl.add_theme_color_override("font_color", UIThemeHelper.COLOR_TEXT_CREAM)
		box.add_child(lbl)
		lamp_row.add_child(box)

	var sw_row := HBoxContainer.new()
	sw_row.alignment = BoxContainer.ALIGNMENT_CENTER
	sw_row.add_theme_constant_override("separation", 10)
	_body_box.add_child(sw_row)

	for i: int in range(switches.size()):
		var sw_on: bool = bool(switches[i])
		var btn := Button.new()
		btn.text = "Switch %d\n[%s]" % [i + 1, "UP" if sw_on else "DN"]
		btn.custom_minimum_size = Vector2(96, 52)
		UIThemeHelper.style_button(btn, "primary" if sw_on else "neutral", 8)
		btn.pressed.connect(func() -> void:
			AudioManager.play_interact()
			action_triggered.emit("toggle_switch", {"index": i})
		)
		sw_row.add_child(btn)


func _build_grid_route() -> void:
	var cols: int = int(_config.get("cols", 4))
	var rows: int = int(_config.get("rows", 3))
	var grid: Array = _config.get("grid", [])

	var board := GridContainer.new()
	board.columns = cols
	board.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	board.add_theme_constant_override("h_separation", 6)
	board.add_theme_constant_override("v_separation", 6)
	_body_box.add_child(board)

	for y: int in range(rows):
		for x: int in range(cols):
			var cell: Dictionary = grid[y][x] as Dictionary
			var tile_btn := Button.new()
			tile_btn.custom_minimum_size = Vector2(74, 56)
			tile_btn.text = _format_grid_cell(cell)
			var kind: String = str(cell.get("kind", cell.get("type", "empty")))
			var lit: bool = bool(cell.get("lit", false))
			var locked: bool = bool(cell.get("locked", false))
			var is_gap: bool = not bool(cell.get("present", true))
			var variant: String = "secondary" if is_gap else ("primary" if lit or kind in ["source", "emitter", "sink", "sensor"] else "neutral")
			UIThemeHelper.style_button(tile_btn, variant, 6)
			if kind == "wall" or (locked and not is_gap):
				tile_btn.mouse_filter = Control.MOUSE_FILTER_IGNORE
				if kind == "wall":
					tile_btn.modulate = Color(0.55, 0.50, 0.46)
			tile_btn.pressed.connect(func() -> void:
				AudioManager.play_ui_click()
				action_triggered.emit("grid_tap", {"x": x, "y": y})
			)
			board.add_child(tile_btn)

	var action_label: String = str(_config.get("action_label", ""))
	if not action_label.is_empty():
		var act_btn := Button.new()
		act_btn.text = action_label
		act_btn.custom_minimum_size = Vector2(180, 40)
		act_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		UIThemeHelper.style_button(act_btn, "primary", 8)
		act_btn.pressed.connect(func() -> void:
			action_triggered.emit("grid_action", {})
		)
		_body_box.add_child(act_btn)


func _format_grid_cell(cell: Dictionary) -> String:
	var kind: String = str(cell.get("kind", cell.get("type", "empty")))
	var rot: int = posmod(int(cell.get("rot", 0)), 4)
	if not bool(cell.get("present", true)):
		return "[Gap]\nTap"
	match kind:
		"source", "emitter":
			return "SRC ->"
		"sink", "sensor":
			return "GOAL"
		"wall":
			return "###"
		"straight":
			return "==" if (rot % 2 == 0) else "||"
		"corner":
			return ["L (NE)", "r (ES)", "7 (SW)", "J (WN)"][rot]
		"tee":
			return ["_|_", "|-", "T", "-|"][rot]
		"cross":
			return "-+-"
		"mirror":
			return "Mir /" if (rot % 2 == 0) else "Mir \\"
		"splitter":
			return "Lens /" if (rot % 2 == 0) else "Lens \\"
		_:
			return "."


func _build_dials() -> void:
	var dials: Array = _config.get("dials", [])
	var gauges: Array = _config.get("gauges", [])

	if not gauges.is_empty():
		var g_row := HBoxContainer.new()
		g_row.alignment = BoxContainer.ALIGNMENT_CENTER
		g_row.add_theme_constant_override("separation", 10)
		_body_box.add_child(g_row)
		for g_var: Variant in gauges:
			var g: Dictionary = g_var as Dictionary
			var ok: bool = bool(g.get("ok", false))
			var panel := PanelContainer.new()
			panel.custom_minimum_size = Vector2(118, 56)
			var bg: Color = Color(0.14, 0.38, 0.22, 0.92) if ok else Color(0.14, 0.10, 0.08, 0.92)
			var brd: Color = Color(0.42, 0.95, 0.52) if ok else UIThemeHelper.COLOR_CARD_BORDER
			panel.add_theme_stylebox_override("panel", UIThemeHelper.make_panel_style(bg, brd, 8, 2))
			var lbl := Label.new()
			lbl.text = "%s\n%s / %s" % [str(g.get("label", "")), str(g.get("value", "")), str(g.get("target", ""))]
			lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			lbl.add_theme_font_size_override("font_size", 12)
			lbl.add_theme_color_override("font_color", UIThemeHelper.COLOR_TEXT_CREAM)
			panel.add_child(lbl)
			g_row.add_child(panel)

	var d_row := VBoxContainer.new()
	d_row.add_theme_constant_override("separation", 6)
	_body_box.add_child(d_row)

	for i: int in range(dials.size()):
		var d: Dictionary = dials[i] as Dictionary
		var hbox := HBoxContainer.new()
		hbox.alignment = BoxContainer.ALIGNMENT_CENTER
		hbox.add_theme_constant_override("separation", 10)
		d_row.add_child(hbox)

		var name_lbl := Label.new()
		name_lbl.text = str(d.get("label", "Dial %d" % (i + 1)))
		name_lbl.custom_minimum_size = Vector2(150, 0)
		name_lbl.add_theme_font_size_override("font_size", 14)
		name_lbl.add_theme_color_override("font_color", UIThemeHelper.COLOR_TEXT_CREAM)
		hbox.add_child(name_lbl)

		var minus_btn := Button.new()
		minus_btn.text = "-"
		minus_btn.custom_minimum_size = Vector2(44, 34)
		UIThemeHelper.style_button(minus_btn, "neutral", 6)
		minus_btn.pressed.connect(func() -> void:
			AudioManager.play_ui_click()
			action_triggered.emit("dial_step", {"index": i, "delta": -1})
		)
		hbox.add_child(minus_btn)

		var val_lbl := Label.new()
		val_lbl.text = str(d.get("display", d.get("value", 0)))
		val_lbl.custom_minimum_size = Vector2(130, 0)
		val_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		val_lbl.add_theme_font_size_override("font_size", 15)
		val_lbl.add_theme_color_override("font_color", UIThemeHelper.COLOR_GOLD_BRIGHT)
		hbox.add_child(val_lbl)

		var plus_btn := Button.new()
		plus_btn.text = "+"
		plus_btn.custom_minimum_size = Vector2(44, 34)
		UIThemeHelper.style_button(plus_btn, "neutral", 6)
		plus_btn.pressed.connect(func() -> void:
			AudioManager.play_ui_click()
			action_triggered.emit("dial_step", {"index": i, "delta": 1})
		)
		hbox.add_child(plus_btn)

	var submit_label: String = str(_config.get("submit_label", ""))
	if not submit_label.is_empty():
		var sub := Button.new()
		sub.text = submit_label
		sub.custom_minimum_size = Vector2(190, 40)
		sub.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		UIThemeHelper.style_button(sub, "primary", 8)
		sub.pressed.connect(func() -> void:
			action_triggered.emit("dial_submit", {})
		)
		_body_box.add_child(sub)


func _build_piano() -> void:
	var played: Array = _config.get("played", [])
	var notes: Array = [
		{"name": "C", "freq": 261.63},
		{"name": "D", "freq": 293.66},
		{"name": "E", "freq": 329.63},
		{"name": "F", "freq": 349.23},
		{"name": "G", "freq": 392.00},
		{"name": "A", "freq": 440.00},
		{"name": "B", "freq": 493.88},
	]

	var seq_lbl := Label.new()
	var str_notes: PackedStringArray = PackedStringArray()
	for n: Variant in played:
		str_notes.append(str(n))
	seq_lbl.text = "Played Melody: " + (" - ".join(str_notes) if not str_notes.is_empty() else "(none)")
	seq_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	seq_lbl.add_theme_font_size_override("font_size", 15)
	seq_lbl.add_theme_color_override("font_color", UIThemeHelper.COLOR_GOLD_BRIGHT)
	_body_box.add_child(seq_lbl)

	var key_row := HBoxContainer.new()
	key_row.alignment = BoxContainer.ALIGNMENT_CENTER
	key_row.add_theme_constant_override("separation", 6)
	_body_box.add_child(key_row)

	for n: Dictionary in notes:
		var key_name: String = str(n["name"])
		var freq: float = float(n["freq"])
		var btn := Button.new()
		btn.text = key_name
		btn.custom_minimum_size = Vector2(56, 96)
		UIThemeHelper.style_button(btn, "neutral", 6)
		btn.add_theme_color_override("font_color", UIThemeHelper.COLOR_GOLD_BRIGHT)
		btn.pressed.connect(func() -> void:
			AudioManager.play_note(freq)
			action_triggered.emit("piano_key", {"note": key_name})
		)
		key_row.add_child(btn)

	var clear_btn := Button.new()
	clear_btn.text = "Clear Melody"
	clear_btn.custom_minimum_size = Vector2(150, 36)
	clear_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	UIThemeHelper.style_button(clear_btn, "secondary", 8)
	clear_btn.pressed.connect(func() -> void:
		AudioManager.play_ui_click()
		action_triggered.emit("piano_clear", {})
	)
	_body_box.add_child(clear_btn)


func _build_assembly() -> void:
	var slots: Array = _config.get("slots", [])
	var actions: Array = _config.get("actions", [])

	var grid := GridContainer.new()
	grid.columns = int(_config.get("columns", mini(3, maxi(1, slots.size()))))
	grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 8)
	_body_box.add_child(grid)

	for i: int in range(slots.size()):
		var s: Dictionary = slots[i] as Dictionary
		var btn := Button.new()
		btn.text = str(s.get("label", "Slot %d" % (i + 1)))
		btn.custom_minimum_size = Vector2(int(s.get("w", 156)), int(s.get("h", 54)))
		var variant: String = str(s.get("variant", "neutral"))
		UIThemeHelper.style_button(btn, variant, 8)
		btn.disabled = bool(s.get("disabled", false))
		var act_id: String = str(s.get("action", "slot_tap"))
		btn.pressed.connect(func() -> void:
			AudioManager.play_ui_click()
			action_triggered.emit(act_id, {"index": i, "id": str(s.get("id", ""))})
		)
		grid.add_child(btn)

	if not actions.is_empty():
		var act_row := HBoxContainer.new()
		act_row.alignment = BoxContainer.ALIGNMENT_CENTER
		act_row.add_theme_constant_override("separation", 10)
		_body_box.add_child(act_row)
		for a_var: Variant in actions:
			var a: Dictionary = a_var as Dictionary
			var abtn := Button.new()
			abtn.text = str(a.get("label", "Activate"))
			abtn.custom_minimum_size = Vector2(150, 40)
			UIThemeHelper.style_button(abtn, str(a.get("variant", "primary")), 8)
			var aid: String = str(a.get("action", "assembly_submit"))
			abtn.pressed.connect(func() -> void:
				action_triggered.emit(aid, {})
			)
			act_row.add_child(abtn)
