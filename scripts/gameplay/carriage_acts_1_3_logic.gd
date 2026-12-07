class_name CarriageActs1To3Logic
extends RefCounted
## Handles interactive puzzle logic for Carriages 4 through 15 (Acts 1-3).
## Carriages 1-3 remain in CarriageLogic directly for backward compatibility.

const PIANO_TARGET: Array[String] = ["C", "E", "G", "A", "E"]
const DIR_NAMES: Array[String] = ["North (0°)", "East (90°)", "South (180°)", "West (270°)"]


static func get_context_icon(level_id: String, io: InteractableObject, state: PuzzleState) -> String:
	var id: String = io.object_id
	var sel: String = state.selected_item
	var obj_state: Dictionary = state.get_object(id)

	if id == "entrance_door":
		return "hand" if GameManager.can_enter_previous_level(level_id) else "inspect"

	if id == "exit_door":
		if bool(obj_state.get("unlocked", false)):
			return "hand"
		var req_key: String = get_required_exit_key(level_id)
		if not req_key.is_empty() and sel == req_key:
			return "hand"
		return "inspect"

	if bool(obj_state.get("is_container", false)) and not bool(obj_state.get("interacted", false)):
		return "hand"

	if io.is_pushable:
		return "push_pull"

	match level_id:
		"carriage_04":
			if id in ["generator", "control_panel"]:
				return "hand"
		"carriage_05":
			if id == "locked_cabinet":
				return "hand"
		"carriage_06":
			if id in ["water_pump", "gate_1", "gate_2", "gate_3", "fountain"]:
				return "hand"
		"carriage_07":
			if id == "workshop_machine":
				return "hand"
		"carriage_08":
			if id.begins_with("clock_"):
				return "hand"
		"carriage_10":
			if id == "railway_table":
				return "hand"
		"carriage_11":
			if id == "library_cabinet":
				return "hand"
		"carriage_12":
			if id == "heating_stove":
				return "hand"
		"carriage_13":
			if id in ["aquarium_panel", "tank_1", "tank_2", "tank_3", "tank_4"]:
				return "hand"
		"carriage_14":
			if id == "piano":
				return "hand"
		"carriage_15":
			if id == "orrery":
				return "hand"

	return io.default_action_kind


static func get_required_exit_key(level_id: String) -> String:
	match level_id:
		"carriage_05": return "dining_key"
		"carriage_06": return "greenhouse_key"
		"carriage_08": return "clock_key"
		"carriage_09": return "storage_key"
		"carriage_11": return "library_key"
		"carriage_13": return "aquarium_key"
		"carriage_14": return "music_key"
		"carriage_15": return "observatory_key"
		_: return ""


static func handle_interaction(
	level_id: String,
	io: InteractableObject,
	puzzle_ctrl: PuzzleController,
	hud: HUDController,
	_player: PlayerController,
	objects_by_id: Dictionary,
	extra: Dictionary,
	host: Node
) -> bool:
	var id: String = io.object_id
	var state: PuzzleState = puzzle_ctrl.state
	var sel: String = state.selected_item
	var obj_state: Dictionary = state.get_object(id)

	match level_id:
		"carriage_04":
			return _c4_interact(id, io, obj_state, sel, puzzle_ctrl, hud, extra, host)
		"carriage_05":
			return _c5_interact(id, io, obj_state, puzzle_ctrl, hud)
		"carriage_06":
			return _c6_interact(id, io, obj_state, sel, puzzle_ctrl, hud, extra, host)
		"carriage_07":
			return _c7_interact(id, io, obj_state, puzzle_ctrl, hud)
		"carriage_08":
			return _c8_interact(id, io, obj_state, sel, puzzle_ctrl, hud, extra, host)
		"carriage_09":
			return _c9_interact(id, io, hud)
		"carriage_10":
			return _c10_interact(id, io, puzzle_ctrl, hud)
		"carriage_11":
			return _c11_interact(id, io, obj_state, puzzle_ctrl, hud)
		"carriage_12":
			return _c12_interact(id, io, obj_state, puzzle_ctrl, hud)
		"carriage_13":
			return _c13_interact(id, io, obj_state, puzzle_ctrl, hud)
		"carriage_14":
			return _c14_interact(id, io, obj_state, puzzle_ctrl, hud)
		"carriage_15":
			return _c15_interact(id, io, obj_state, puzzle_ctrl, hud)
	return false


static func handle_modal_action(
	level_id: String,
	action_id: String,
	payload: Dictionary,
	puzzle_ctrl: PuzzleController,
	hud: HUDController,
	objects_by_id: Dictionary,
	extra: Dictionary,
	host: Node
) -> bool:
	match level_id:
		"carriage_04":
			_c4_modal(action_id, payload, puzzle_ctrl, hud, extra)
			return true
		"carriage_05":
			_c5_modal(action_id, payload, puzzle_ctrl, hud)
			return true
		"carriage_06":
			_c6_modal(action_id, payload, puzzle_ctrl, hud, extra, host)
			return true
		"carriage_07":
			_c7_modal(action_id, payload, puzzle_ctrl, hud, objects_by_id, extra, host)
			return true
		"carriage_08":
			_c8_modal(action_id, payload, puzzle_ctrl, hud, objects_by_id, host)
			return true
		"carriage_10":
			_c10_modal(action_id, payload, puzzle_ctrl, hud, extra, host)
			return true
		"carriage_11":
			_c11_modal(action_id, payload, puzzle_ctrl, hud)
			return true
		"carriage_12":
			_c12_modal(action_id, payload, puzzle_ctrl, hud, extra)
			return true
		"carriage_13":
			_c13_modal(action_id, payload, puzzle_ctrl, hud, extra)
			return true
		"carriage_14":
			_c14_modal(action_id, payload, puzzle_ctrl, hud)
			return true
		"carriage_15":
			_c15_modal(action_id, payload, puzzle_ctrl, hud, objects_by_id)
			return true
	return false


# --- CARRIAGE 4: THE MAINTENANCE CAR ---
static func _c4_interact(id: String, io: InteractableObject, _obj_state: Dictionary, sel: String, puzzle_ctrl: PuzzleController, hud: HUDController, _extra: Dictionary, _host: Node) -> bool:
	var st: PuzzleState = puzzle_ctrl.state
	if id == "generator":
		if bool(st.get_flag("circuit_complete", false)):
			hud.show_inspect("Powered Generator", "The copper coils hum warmly and power flows directly to the exit door.", "fuse_box")
			return true
		if not bool(st.get_flag("wires_attached", false)):
			if sel == "wires":
				puzzle_ctrl.apply_action(PuzzleAction.use_item("wires", "generator", true))
				puzzle_ctrl.apply_action(PuzzleAction.set_flag("wires_attached", true))
				AudioManager.play_interact()
				hud.show_toast("Attached wiring harness! Now configure the Control Panel.", 2.6)
				hud.set_objective("Wire the three terminals at the Control Panel.")
			else:
				var msg: String = io.description
				if st.has_item("wires"):
					msg += "\n\nSelect the Wire Bundle in your inventory to connect the generator."
				hud.show_inspect(io.display_name, msg, io.art_id)
		else:
			hud.show_inspect("Generator Harness Ready", "The generator leads run straight to the Control Panel. Connect the terminals there.", "fuse_box")
		return true

	if id == "control_panel":
		if bool(st.get_flag("circuit_complete", false)):
			hud.show_inspect("Maintenance Control Panel", "All three generator circuits read green and steady.", "fuse_box")
			return true
		if not bool(st.get_flag("wires_attached", false)):
			hud.show_inspect("Disconnected Control Panel", "Three empty terminal posts sit unhooked. Attach the Wire Bundle to the generator first.", "fuse_box")
			return true
		hud.show_puzzle_modal(_c4_modal_cfg(st))
		return true
	return false


static func _c4_modal_cfg(st: PuzzleState, status_msg: String = "", status_col: Color = Color(0.96, 0.91, 0.81)) -> Dictionary:
	var conns: Dictionary = st.get_flag("c4_conns", {})
	var fuse_ok: bool = bool(st.get_flag("c4_fuse_ok", true))
	var sel_src: String = str(st.get_flag("c4_sel_src", ""))
	return {
		"mode": "wiring",
		"title": "Maintenance Control Panel",
		"subtitle": "Connect the generator leads per the Generator Wiring Diagram on the side table.",
		"sources": [
			{"id": "Red", "label": "Red Lead"},
			{"id": "Blue", "label": "Blue Lead"},
			{"id": "Amber", "label": "Amber Lead"},
		],
		"targets": [
			{"id": "12V", "label": "+12V Bus"},
			{"id": "GND", "label": "GND Ground"},
			{"id": "AUX", "label": "AUX Relay"},
		],
		"connections": conns,
		"selected_src": sel_src,
		"fuse_ok": fuse_ok,
		"has_spare_fuse": st.has_item("spare_fuse"),
		"status": status_msg,
		"status_color": status_col,
		"submit_label": "Energize Circuit",
	}


static func _c4_modal(action_id: String, payload: Dictionary, puzzle_ctrl: PuzzleController, hud: HUDController, extra: Dictionary) -> void:
	var st: PuzzleState = puzzle_ctrl.state
	var conns: Dictionary = (st.get_flag("c4_conns", {}) as Dictionary).duplicate()
	match action_id:
		"wire_select_src":
			puzzle_ctrl.apply_action(PuzzleAction.set_flag("c4_sel_src", str(payload.get("id", ""))))
			hud.update_puzzle_modal(_c4_modal_cfg(puzzle_ctrl.state))
		"wire_connect_dst":
			var src: String = str(st.get_flag("c4_sel_src", ""))
			if not src.is_empty():
				conns[src] = str(payload.get("id", ""))
				puzzle_ctrl.apply_action(PuzzleAction.set_flag("c4_conns", conns))
				puzzle_ctrl.apply_action(PuzzleAction.set_flag("c4_sel_src", ""))
				hud.update_puzzle_modal(_c4_modal_cfg(puzzle_ctrl.state))
		"wire_clear":
			puzzle_ctrl.apply_action(PuzzleAction.set_flag("c4_conns", {}))
			puzzle_ctrl.apply_action(PuzzleAction.set_flag("c4_sel_src", ""))
			hud.update_puzzle_modal(_c4_modal_cfg(puzzle_ctrl.state))
		"replace_fuse":
			if st.has_item("spare_fuse"):
				puzzle_ctrl.apply_action(PuzzleAction.set_flag("c4_fuse_ok", true))
				puzzle_ctrl.apply_action(PuzzleAction.set_flag("c4_conns", {}))
				AudioManager.play_unlock()
				hud.update_puzzle_modal(_c4_modal_cfg(puzzle_ctrl.state, "Replacement fuse installed! Re-wire carefully.", Color(0.45, 0.92, 0.55)))
		"wire_submit":
			if not bool(st.get_flag("c4_fuse_ok", true)):
				AudioManager.play_error()
				hud.update_puzzle_modal(_c4_modal_cfg(puzzle_ctrl.state, "Circuit dead! Replace the blown fuse first.", Color(0.96, 0.36, 0.30)))
				return
			var expected: Dictionary = {"Red": "12V", "Blue": "GND", "Amber": "AUX"}
			var res: Dictionary = CarriagePuzzleEvaluators.evaluate_wiring(conns, expected)
			if bool(res["complete"]):
				puzzle_ctrl.apply_action(PuzzleAction.set_flag("circuit_complete", true))
				puzzle_ctrl.apply_action(PuzzleAction.unlock("exit_door"))
				AudioManager.play_unlock()
				_set_beacon_green(extra.get("generator_beacon"))
				hud.hide_puzzle_modal()
				hud.show_toast("Circuit complete! Power surges to the exit door.", 3.0)
				hud.set_objective("Step through the powered exit door.")
			else:
				puzzle_ctrl.apply_action(PuzzleAction.set_flag("c4_fuse_ok", false))
				AudioManager.play_error()
				var msg: String = "Short circuit! Incorrect terminal blew the fuse!"
				if not st.has_item("spare_fuse"):
					msg += " Search the luggage locker for spare fuses."
				hud.update_puzzle_modal(_c4_modal_cfg(puzzle_ctrl.state, msg, Color(0.96, 0.36, 0.30)))


static func _set_beacon_green(node: Variant) -> void:
	if node is MeshInstance3D and is_instance_valid(node):
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.32, 0.95, 0.45)
		mat.emission_enabled = true
		mat.emission = Color(0.32, 0.95, 0.45)
		mat.emission_energy_multiplier = 2.0
		(node as MeshInstance3D).material_override = mat


# --- CARRIAGE 5: THE DINING CAR ---
static func _c5_interact(id: String, _io: InteractableObject, obj_state: Dictionary, puzzle_ctrl: PuzzleController, hud: HUDController) -> bool:
	if id == "locked_cabinet":
		if bool(obj_state.get("unlocked", false)):
			hud.show_inspect("Unlocked Dining Cabinet", "The velvet-lined cabinet stands open. You already took the Dining Exit Key.", "cabinet")
			return true
		hud.show_puzzle_modal(_c5_modal_cfg(puzzle_ctrl.state))
		return true
	return false


static func _c5_modal_cfg(st: PuzzleState, status_msg: String = "", status_col: Color = Color(0.96, 0.91, 0.81)) -> Dictionary:
	var cur: Array = st.get_flag("c5_code", ["0", "0", "0", "0"])
	return {
		"mode": "keypad",
		"title": "Brass Dining Cabinet Lock",
		"subtitle": "Enter the 4-digit course sequence from the Dinner Menu & tables.",
		"slots": 4,
		"options": ["0", "1", "2", "3", "4", "5", "6", "7", "8", "9"],
		"current": cur,
		"status": status_msg,
		"status_color": status_col,
		"submit_label": "Unlock Cabinet",
	}


static func _c5_modal(action_id: String, payload: Dictionary, puzzle_ctrl: PuzzleController, hud: HUDController) -> void:
	var cur: Array = (puzzle_ctrl.state.get_flag("c5_code", ["0", "0", "0", "0"]) as Array).duplicate()
	if action_id == "keypad_step":
		var idx: int = int(payload.get("index", 0))
		var delta: int = int(payload.get("delta", 1))
		cur[idx] = str(posmod(int(cur[idx]) + delta, 10))
		puzzle_ctrl.apply_action(PuzzleAction.set_flag("c5_code", cur))
		hud.update_puzzle_modal(_c5_modal_cfg(puzzle_ctrl.state))
	elif action_id == "keypad_submit":
		if CarriagePuzzleEvaluators.matches_sequence(cur, ["3", "7", "9", "1"]):
			puzzle_ctrl.apply_action(PuzzleAction.unlock("locked_cabinet"))
			puzzle_ctrl.apply_action(PuzzleAction.pickup_item("dining_key", "locked_cabinet"))
			puzzle_ctrl.apply_action(PuzzleAction.select_item("dining_key"))
			AudioManager.play_unlock()
			hud.hide_puzzle_modal()
			hud.show_toast("Cabinet unlocked! Retrieved the Dining Car Key.", 3.0)
			hud.set_objective("Unlock the exit door with the Dining Car Key.")
		else:
			AudioManager.play_error()
			hud.update_puzzle_modal(_c5_modal_cfg(puzzle_ctrl.state, "Incorrect combination. Check the menu order: Soup, Wine, Bread, Tart.", Color(0.96, 0.36, 0.30)))


# --- CARRIAGE 6: THE GREENHOUSE ---
static func _c6_interact(id: String, io: InteractableObject, _obj_state: Dictionary, sel: String, puzzle_ctrl: PuzzleController, hud: HUDController, extra: Dictionary, host: Node) -> bool:
	var st: PuzzleState = puzzle_ctrl.state
	if id == "water_pump":
		if not bool(st.get_flag("pump_repaired", false)):
			if sel == "pump_handle":
				puzzle_ctrl.apply_action(PuzzleAction.use_item("pump_handle", "water_pump", true))
				puzzle_ctrl.apply_action(PuzzleAction.set_flag("pump_repaired", true))
				AudioManager.play_interact()
				hud.show_toast("Pump repaired! Rotate the 3 water gates to fill the fountain.", 2.8)
				hud.set_objective("Align the 3 water gates to channel water into the fountain.")
				_c6_check_flow(puzzle_ctrl, hud, extra, host)
			else:
				var msg: String = io.description
				if st.has_item("pump_handle"):
					msg += "\n\nSelect the Pump Handle in your inventory to repair the pump."
				hud.show_inspect(io.display_name, msg, io.art_id)
			return true
		hud.show_puzzle_modal(_c6_modal_cfg(st))
		return true

	if id in ["gate_1", "gate_2", "gate_3"]:
		var gate_idx: int = int(id.substr(5, 1)) - 1
		var rots: Array = (st.get_flag("c6_gates", [0, 1, 2]) as Array).duplicate()
		rots[gate_idx] = posmod(int(rots[gate_idx]) + 1, 4)
		puzzle_ctrl.apply_action(PuzzleAction.set_flag("c6_gates", rots))
		AudioManager.play_water()
		var wheel: Node3D = io.get_parent().find_child("ValveWheel", true, false) as Node3D
		if wheel != null and host != null:
			var tw: Tween = host.create_tween()
			tw.tween_property(wheel, "rotation:y", float(rots[gate_idx]) * PI * 0.5, 0.25)
		_c6_check_flow(puzzle_ctrl, hud, extra, host)
		return true

	if id == "fountain":
		if bool(st.get_flag("fountain_risen", false)):
			if not st.has_item("greenhouse_key") and not bool(st.get_object("exit_door").get("unlocked", false)):
				puzzle_ctrl.apply_action(PuzzleAction.pickup_item("greenhouse_key", "fountain"))
				puzzle_ctrl.apply_action(PuzzleAction.select_item("greenhouse_key"))
				AudioManager.play_unlock()
				hud.show_toast("Retrieved the Greenhouse Key from the raised fountain!", 2.8)
				hud.set_objective("Unlock the exit door with the Greenhouse Key.")
			else:
				hud.show_inspect("Flowing Fountain", "Clear water cascades over the raised stone platform.", "fountain")
		else:
			hud.show_puzzle_modal(_c6_modal_cfg(st))
		return true
	return false


static func _c6_grid_from_state(st: PuzzleState) -> Array:
	var rots: Array = st.get_flag("c6_gates", [0, 1, 2])
	# Row 0: Pump(source) -> Gate1(straight) -> Gate2(corner) -> Empty
	# Row 1: Empty        -> Empty           -> Gate3(corner) -> Fountain(sink)
	return [
		[
			{"type": "source", "rot": 0, "locked": true},
			{"type": "straight", "rot": int(rots[0]), "locked": false, "gate": 0},
			{"type": "corner", "rot": int(rots[1]), "locked": false, "gate": 1},
			{"type": "empty", "rot": 0, "locked": true},
		],
		[
			{"type": "empty", "rot": 0, "locked": true},
			{"type": "empty", "rot": 0, "locked": true},
			{"type": "corner", "rot": int(rots[2]), "locked": false, "gate": 2},
			{"type": "sink", "rot": 0, "locked": true},
		],
	]


static func _c6_modal_cfg(st: PuzzleState, status_msg: String = "", status_col: Color = Color(0.96, 0.91, 0.81)) -> Dictionary:
	var grid: Array = _c6_grid_from_state(st)
	var trace: Dictionary = CarriagePuzzleEvaluators.trace_grid_route(grid, 4, 2, Vector2i(0, 0), Vector2i(3, 1))
	var visited: Array = trace["visited"]
	for c: Vector2i in visited:
		(grid[c.y][c.x] as Dictionary)["lit"] = true
	var pump_ok: bool = bool(st.get_flag("pump_repaired", false))
	var info: String = status_msg
	if info.is_empty():
		info = "Pump repaired — tap the 3 gates to connect Pump (SRC) to Fountain (GOAL)." if pump_ok else "Repair the Water Pump with the Pump Handle first."
	return {
		"mode": "grid_route",
		"title": "Greenhouse Water Gates",
		"subtitle": "Align the 3 rotating water channels from SRC to GOAL.",
		"cols": 4,
		"rows": 2,
		"grid": grid,
		"action_label": "Engage Water Pump",
		"status": info,
		"status_color": status_col,
	}


static func _c6_modal(action_id: String, payload: Dictionary, puzzle_ctrl: PuzzleController, hud: HUDController, extra: Dictionary, host: Node) -> void:
	var st: PuzzleState = puzzle_ctrl.state
	if action_id == "grid_tap":
		var grid: Array = _c6_grid_from_state(st)
		var x: int = int(payload.get("x", 0))
		var y: int = int(payload.get("y", 0))
		var cell: Dictionary = grid[y][x] as Dictionary
		if cell.has("gate"):
			var gi: int = int(cell["gate"])
			var rots: Array = (st.get_flag("c6_gates", [0, 1, 2]) as Array).duplicate()
			rots[gi] = posmod(int(rots[gi]) + 1, 4)
			puzzle_ctrl.apply_action(PuzzleAction.set_flag("c6_gates", rots))
			AudioManager.play_water()
			var wheel: Node3D = extra.get("valve_wheel_gate_%d" % (gi + 1)) as Node3D
			if wheel != null and is_instance_valid(wheel):
				wheel.create_tween().tween_property(wheel, "rotation:y", float(rots[gi]) * PI * 0.5, 0.22)
			hud.update_puzzle_modal(_c6_modal_cfg(puzzle_ctrl.state))
	elif action_id == "grid_action":
		_c6_check_flow(puzzle_ctrl, hud, extra, host, true)


static func _c6_check_flow(puzzle_ctrl: PuzzleController, hud: HUDController, extra: Dictionary, host: Node, from_modal: bool = false) -> void:
	var st: PuzzleState = puzzle_ctrl.state
	if not bool(st.get_flag("pump_repaired", false)):
		if from_modal:
			AudioManager.play_error()
			hud.update_puzzle_modal(_c6_modal_cfg(st, "The pump is missing its handle!", Color(0.96, 0.36, 0.30)))
		return
	var grid: Array = _c6_grid_from_state(st)
	var trace: Dictionary = CarriagePuzzleEvaluators.trace_grid_route(grid, 4, 2, Vector2i(0, 0), Vector2i(3, 1))
	if bool(trace["connected"]):
		if not bool(st.get_flag("fountain_risen", false)):
			puzzle_ctrl.apply_action(PuzzleAction.set_flag("fountain_risen", true))
			puzzle_ctrl.apply_action(PuzzleAction.pickup_item("greenhouse_key", "fountain"))
			puzzle_ctrl.apply_action(PuzzleAction.select_item("greenhouse_key"))
			var f_water := extra.get("fountain_water") as Node3D
			if f_water != null and is_instance_valid(f_water):
				f_water.visible = true
				f_water.create_tween().tween_property(f_water, "position:y", 0.56, 0.55)
			AudioManager.play_unlock()
			hud.hide_puzzle_modal()
			hud.show_toast("The fountain surges and lifts the Greenhouse Key!", 3.0)
			hud.set_objective("Unlock the exit door with the Greenhouse Key.")
	elif from_modal:
		AudioManager.play_error()
		hud.update_puzzle_modal(_c6_modal_cfg(st, "Water channel isn't continuous yet.", Color(0.96, 0.65, 0.30)))


# --- CARRIAGE 7: THE WORKSHOP ---
static func _c7_interact(id: String, _io: InteractableObject, _obj_state: Dictionary, puzzle_ctrl: PuzzleController, hud: HUDController) -> bool:
	if id == "workshop_machine":
		if bool(puzzle_ctrl.state.get_flag("machine_repaired", false)):
			hud.show_inspect("Running Hoist Machine", "All three brass gears mesh smoothly; the heavy obstacle has been lifted clear of the exit.", "gear")
			return true
		hud.show_puzzle_modal(_c7_modal_cfg(puzzle_ctrl.state))
		return true
	return false


static func _c7_modal_cfg(st: PuzzleState, status_msg: String = "", status_col: Color = Color(0.96, 0.91, 0.81)) -> Dictionary:
	var placed: Array = st.get_flag("c7_shafts", ["", "", ""])
	var labels: Array[String] = ["Small Shaft (Left)", "Medium Shaft (Center)", "Large Shaft (Right)"]
	var slots: Array[Dictionary] = []
	for i: int in range(3):
		var cur: String = str(placed[i])
		var lbl: String = "%s\n[%s]" % [labels[i], cur.replace("gear_", "").capitalize() if not cur.is_empty() else "Empty — Tap to Fit"]
		slots.append({"id": "shaft_%d" % i, "label": lbl, "variant": "primary" if not cur.is_empty() else "neutral", "action": "slot_tap", "w": 165, "h": 64})
	return {
		"mode": "assembly",
		"title": "Mechanical Hoist Gearbox",
		"subtitle": "Select each gear (Small, Medium, Large) in your inventory and fit it onto the matching shaft.",
		"columns": 3,
		"slots": slots,
		"actions": [{"label": "Activate Machine", "action": "assembly_submit", "variant": "primary"}],
		"status": status_msg,
		"status_color": status_col,
	}


static func _c7_modal(action_id: String, payload: Dictionary, puzzle_ctrl: PuzzleController, hud: HUDController, objects_by_id: Dictionary, _extra: Dictionary, host: Node) -> void:
	var st: PuzzleState = puzzle_ctrl.state
	var placed: Array = (st.get_flag("c7_shafts", ["", "", ""]) as Array).duplicate()
	var expected: Array[String] = ["gear_small", "gear_medium", "gear_large"]

	if action_id == "slot_tap":
		var idx: int = int(payload.get("index", 0))
		var sel: String = st.selected_item
		if not str(placed[idx]).is_empty():
			hud.update_puzzle_modal(_c7_modal_cfg(st, "That gear is already seated cleanly on its shaft.", Color(0.45, 0.92, 0.55)))
			return
		if sel.is_empty():
			AudioManager.play_error()
			hud.update_puzzle_modal(_c7_modal_cfg(st, "Select a gear from your inventory bar first!", Color(0.96, 0.65, 0.30)))
			return
		if sel == expected[idx]:
			placed[idx] = sel
			puzzle_ctrl.apply_action(PuzzleAction.use_item(sel, "workshop_machine", true))
			puzzle_ctrl.apply_action(PuzzleAction.set_flag("c7_shafts", placed))
			AudioManager.play_interact()
			hud.update_puzzle_modal(_c7_modal_cfg(puzzle_ctrl.state, "Gear fitted cleanly!", Color(0.45, 0.92, 0.55)))
		else:
			AudioManager.play_error()
			hud.update_puzzle_modal(_c7_modal_cfg(st, "Wrong shaft diameter! Match Small, Medium, and Large gears to their shafts.", Color(0.96, 0.36, 0.30)))
	elif action_id == "assembly_submit":
		if placed[0] == "gear_small" and placed[1] == "gear_medium" and placed[2] == "gear_large":
			puzzle_ctrl.apply_action(PuzzleAction.set_flag("machine_repaired", true))
			puzzle_ctrl.apply_action(PuzzleAction.unlock("exit_door"))
			AudioManager.play_machine()
			var blocker_io: InteractableObject = objects_by_id.get("blocking_cargo") as InteractableObject
			if blocker_io != null:
				var bnode: Node3D = blocker_io.get_parent() as Node3D
				if bnode != null:
					bnode.create_tween().tween_property(bnode, "position:z", -1.95, 0.65).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			hud.hide_puzzle_modal()
			hud.show_toast("The machine roars to life and hauls the heavy cargo clear of the exit!", 3.2)
			hud.set_objective("Step through the cleared workshop exit.")
		else:
			AudioManager.play_error()
			hud.update_puzzle_modal(_c7_modal_cfg(st, "Install all 3 matching gears before activating the machine.", Color(0.96, 0.36, 0.30)))


# --- CARRIAGE 8: THE CLOCKMAKER ---
static func _c8_interact(id: String, io: InteractableObject, obj_state: Dictionary, sel: String, puzzle_ctrl: PuzzleController, hud: HUDController, _extra: Dictionary, _host: Node) -> bool:
	var st: PuzzleState = puzzle_ctrl.state
	if id in ["clock_1", "clock_2", "clock_3", "clock_4"]:
		if bool(st.get_flag("clocks_synced", false)):
			hud.show_inspect(io.display_name, "All four chronometers chime in harmony.", "clock")
			return true
		if bool(obj_state.get("needs_hand", false)) and not bool(obj_state.get("repaired", false)):
			if sel in ["clock_hand", "clock_hand_2"]:
				puzzle_ctrl.apply_action(PuzzleAction.use_item(sel, id, true))
				puzzle_ctrl.apply_action(PuzzleAction.set_object_prop(id, "repaired", true))
				AudioManager.play_interact()
				hud.show_toast("Attached missing clock hand to %s!" % io.display_name, 2.5)
			else:
				var msg: String = io.description
				if st.has_item("clock_hand") or st.has_item("clock_hand_2"):
					msg += "\n\nSelect a Clock Hand in your inventory to repair this clock."
				hud.show_inspect(io.display_name, msg, "clock")
			return true
		# Check if both broken clocks are repaired before opening synchronization board
		if not bool(st.get_object("clock_2").get("repaired", false)) or not bool(st.get_object("clock_4").get("repaired", false)):
			hud.show_inspect(io.display_name, "Repair all broken clocks with their missing hands first before synchronizing the four chronometers.", "clock")
			return true
		hud.show_puzzle_modal(_c8_modal_cfg(st))
		return true
	return false


static func _c8_modal_cfg(st: PuzzleState, status_msg: String = "", status_col: Color = Color(0.96, 0.91, 0.81)) -> Dictionary:
	var times: Array = st.get_flag("c8_times", [12, 12, 12, 12])
	var dials: Array[Dictionary] = []
	for i: int in range(4):
		var hr: int = int(times[i])
		dials.append({"label": "Clock %d" % (i + 1), "value": hr, "display": "%02d:00" % hr})
	return {
		"mode": "dials",
		"title": "Chronometer Synchronization",
		"subtitle": "Set all 4 clocks according to the Clockmaker's Note.",
		"dials": dials,
		"submit_label": "Chime Clocks",
		"status": status_msg,
		"status_color": status_col,
	}


static func _c8_modal(action_id: String, payload: Dictionary, puzzle_ctrl: PuzzleController, hud: HUDController, objects_by_id: Dictionary, _host: Node) -> void:
	var st: PuzzleState = puzzle_ctrl.state
	var times: Array = (st.get_flag("c8_times", [12, 12, 12, 12]) as Array).duplicate()
	if action_id == "dial_step":
		var idx: int = int(payload.get("index", 0))
		var delta: int = int(payload.get("delta", 1))
		var nxt: int = posmod(int(times[idx]) - 1 + delta, 12) + 1
		times[idx] = nxt
		puzzle_ctrl.apply_action(PuzzleAction.set_flag("c8_times", times))
		var clk_io: InteractableObject = objects_by_id.get("clock_%d" % (idx + 1)) as InteractableObject
		if clk_io != null:
			var h_node: Node3D = clk_io.get_parent().find_child("ClockHourHand", true, false) as Node3D
			if h_node != null:
				h_node.rotation.z = deg_to_rad(-float(nxt) * 30.0)
		hud.update_puzzle_modal(_c8_modal_cfg(puzzle_ctrl.state))
	elif action_id == "dial_submit":
		if CarriagePuzzleEvaluators.matches_sequence(times, [3, 6, 9, 12]):
			puzzle_ctrl.apply_action(PuzzleAction.set_flag("clocks_synced", true))
			puzzle_ctrl.apply_action(PuzzleAction.pickup_item("clock_key", "clock_4"))
			puzzle_ctrl.apply_action(PuzzleAction.select_item("clock_key"))
			AudioManager.play_note(523.25)
			hud.hide_puzzle_modal()
			hud.show_toast("All 4 clocks chime in unison! Found the Clockmaker Key.", 3.0)
			hud.set_objective("Unlock the exit door with the Clockmaker Key.")
		else:
			AudioManager.play_error()
			hud.update_puzzle_modal(_c8_modal_cfg(st, "The chime is discordant. Re-read the Clockmaker's Note.", Color(0.96, 0.36, 0.30)))


# --- CARRIAGE 9: THE STORAGE ROOM ---
static func _c9_interact(id: String, io: InteractableObject, hud: HUDController) -> bool:
	if id in ["plat_a", "plat_b", "plat_c", "plat_d"]:
		hud.show_inspect(io.display_name, io.description, "pressure_plate")
		return true
	return false


static func evaluate_storage_platforms(
	puzzle_ctrl: PuzzleController,
	objects_by_id: Dictionary,
	extra: Dictionary,
	hud: HUDController
) -> void:
	var st: PuzzleState = puzzle_ctrl.state
	if st == null or bool(st.get_flag("cargo_sorted", false)):
		return
	var pairs: Dictionary = {
		"plat_a": "crate_star",
		"plat_b": "crate_moon",
		"plat_c": "crate_sun",
		"plat_d": "crate_anchor",
	}
	var all_crates: Array[String] = ["crate_star", "crate_moon", "crate_sun", "crate_anchor"]
	var matched_count: int = 0

	for plat_id: String in pairs.keys():
		var p_io: InteractableObject = objects_by_id.get(plat_id) as InteractableObject
		if p_io == null:
			continue
		var p_xz := Vector2(p_io.global_position.x, p_io.global_position.z)
		var expected_crate: String = str(pairs[plat_id])
		var found_crate: String = ""
		for cid: String in all_crates:
			var c_io: InteractableObject = objects_by_id.get(cid) as InteractableObject
			if c_io == null:
				continue
			var c_xz := Vector2(c_io.global_position.x, c_io.global_position.z)
			if c_xz.distance_to(p_xz) <= 0.72:
				found_crate = cid
				break

		var is_match: bool = (found_crate == expected_crate)
		var is_wrong: bool = (not found_crate.is_empty() and found_crate != expected_crate)
		if is_match:
			matched_count += 1
		var ind := extra.get("plate_ind_" + plat_id) as MeshInstance3D
		if ind != null and ind.material_override is StandardMaterial3D:
			var sm: StandardMaterial3D = ind.material_override as StandardMaterial3D
			var col: Color = Color(0.28, 0.90, 0.38) if is_match else (Color(0.95, 0.25, 0.16) if is_wrong else Color(0.75, 0.48, 0.16))
			sm.albedo_color = col
			sm.emission = col
		if is_wrong and str(st.get_flag("c9_last_warn", "")) != plat_id + found_crate:
			puzzle_ctrl.apply_action(PuzzleAction.set_flag("c9_last_warn", plat_id + found_crate))
			AudioManager.play_error()
			hud.show_toast("Warning buzzer! That crate does not match %s on the manifest." % p_io.display_name, 2.5)

	if matched_count == 4:
		puzzle_ctrl.apply_action(PuzzleAction.set_flag("cargo_sorted", true))
		puzzle_ctrl.apply_action(PuzzleAction.pickup_item("storage_key", "plat_d"))
		puzzle_ctrl.apply_action(PuzzleAction.select_item("storage_key"))
		AudioManager.play_unlock()
		hud.show_toast("All 4 crates sorted! Floor compartment reveals the Storage Key!", 3.2)
		hud.set_objective("Unlock the exit door with the Storage Key.")


# --- CARRIAGE 10: THE RAILWAY WORKSHOP ---
static func _c10_interact(id: String, _io: InteractableObject, puzzle_ctrl: PuzzleController, hud: HUDController) -> bool:
	if id == "railway_table":
		if bool(puzzle_ctrl.state.get_flag("loco_activated", false)):
			hud.show_inspect("Active Miniature Railway", "The brass locomotive sits beside the tripped switch at the end of the line.", "trolley")
			return true
		hud.show_puzzle_modal(_c10_modal_cfg(puzzle_ctrl.state))
		return true
	return false


static func _c10_grid_from_state(st: PuzzleState) -> Array:
	var rots: Array = st.get_flag("c10_rots", [1, 2, 1, 0])
	var gap1: bool = bool(st.get_flag("c10_gap1_filled", false))
	var gap2: bool = bool(st.get_flag("c10_gap2_filled", false))
	return [
		[
			{"type": "empty", "rot": 0, "locked": true},
			{"type": "corner", "rot": int(rots[0]), "locked": false, "tile": 0},
			{"type": "straight", "rot": 0, "locked": false, "present": gap1, "gap": 1},
			{"type": "corner", "rot": int(rots[1]), "locked": false, "tile": 1},
		],
		[
			{"type": "source", "rot": 0, "locked": true},
			{"type": "corner", "rot": int(rots[2]), "locked": false, "tile": 2},
			{"type": "empty", "rot": 0, "locked": true},
			{"type": "straight", "rot": int(rots[3]), "locked": false, "tile": 3, "present": gap2, "gap": 2},
		],
		[
			{"type": "empty", "rot": 0, "locked": true},
			{"type": "empty", "rot": 0, "locked": true},
			{"type": "empty", "rot": 0, "locked": true},
			{"type": "sink", "rot": 1, "locked": true}, # accepts from North (top) -> rotated sink!
		],
	]


static func _c10_modal_cfg(st: PuzzleState, status_msg: String = "", status_col: Color = Color(0.96, 0.91, 0.81)) -> Dictionary:
	var grid: Array = _c10_grid_from_state(st)
	var trace: Dictionary = CarriagePuzzleEvaluators.trace_grid_route(grid, 4, 3, Vector2i(0, 1), Vector2i(3, 2))
	for c: Vector2i in trace["visited"]:
		(grid[c.y][c.x] as Dictionary)["lit"] = true
	return {
		"mode": "grid_route",
		"title": "Miniature Railway Model",
		"subtitle": "Fit missing tracks, connect SRC to GOAL, then run the Miniature Locomotive.",
		"cols": 4,
		"rows": 3,
		"grid": grid,
		"action_label": "Run Locomotive",
		"status": status_msg,
		"status_color": status_col,
	}


static func _c10_modal(action_id: String, payload: Dictionary, puzzle_ctrl: PuzzleController, hud: HUDController, extra: Dictionary, host: Node) -> void:
	var st: PuzzleState = puzzle_ctrl.state
	var grid: Array = _c10_grid_from_state(st)
	if action_id == "grid_tap":
		var x: int = int(payload.get("x", 0))
		var y: int = int(payload.get("y", 0))
		var cell: Dictionary = grid[y][x] as Dictionary
		if not bool(cell.get("present", true)):
			var g_idx: int = int(cell.get("gap", 0))
			if st.has_item("track_piece"):
				puzzle_ctrl.apply_action(PuzzleAction.use_item("track_piece", "railway_table", true))
				puzzle_ctrl.apply_action(PuzzleAction.set_flag("c10_gap%d_filled" % g_idx, true))
				AudioManager.play_interact()
				hud.update_puzzle_modal(_c10_modal_cfg(puzzle_ctrl.state, "Placed missing track piece!", Color(0.45, 0.92, 0.55)))
			elif st.has_item("track_piece_2"):
				puzzle_ctrl.apply_action(PuzzleAction.use_item("track_piece_2", "railway_table", true))
				puzzle_ctrl.apply_action(PuzzleAction.set_flag("c10_gap%d_filled" % g_idx, true))
				AudioManager.play_interact()
				hud.update_puzzle_modal(_c10_modal_cfg(puzzle_ctrl.state, "Placed missing track piece!", Color(0.45, 0.92, 0.55)))
			else:
				AudioManager.play_error()
				hud.update_puzzle_modal(_c10_modal_cfg(st, "Search the drawers for missing track pieces first!", Color(0.96, 0.65, 0.30)))
			return
		if cell.has("tile"):
			var ti: int = int(cell["tile"])
			var rots: Array = (st.get_flag("c10_rots", [1, 2, 1, 0]) as Array).duplicate()
			rots[ti] = posmod(int(rots[ti]) + 1, 4)
			puzzle_ctrl.apply_action(PuzzleAction.set_flag("c10_rots", rots))
			hud.update_puzzle_modal(_c10_modal_cfg(puzzle_ctrl.state))
	elif action_id == "grid_action":
		if not st.has_item("mini_loco") and not bool(st.get_flag("loco_placed", false)):
			AudioManager.play_error()
			hud.update_puzzle_modal(_c10_modal_cfg(st, "Find the Miniature Locomotive on the display stand first!", Color(0.96, 0.65, 0.30)))
			return
		var trace: Dictionary = CarriagePuzzleEvaluators.trace_grid_route(grid, 4, 3, Vector2i(0, 1), Vector2i(3, 2))
		if bool(trace["connected"]):
			if st.has_item("mini_loco"):
				puzzle_ctrl.apply_action(PuzzleAction.use_item("mini_loco", "railway_table", true))
			puzzle_ctrl.apply_action(PuzzleAction.set_flag("loco_placed", true))
			puzzle_ctrl.apply_action(PuzzleAction.set_flag("loco_activated", true))
			puzzle_ctrl.apply_action(PuzzleAction.unlock("exit_door"))
			var loco_node := extra.get("mini_loco_node") as Node3D
			if loco_node != null and is_instance_valid(loco_node):
				loco_node.visible = true
				loco_node.create_tween().tween_property(loco_node, "position", Vector3(0.75, 0.72, 0.25), 0.75)
			AudioManager.play_unlock()
			hud.hide_puzzle_modal()
			hud.show_toast("The miniature locomotive flips the track switch — exit unlocked!", 3.2)
			hud.set_objective("Step through the unlocked railway workshop exit.")
		else:
			AudioManager.play_error()
			hud.update_puzzle_modal(_c10_modal_cfg(st, "The track route isn't connected from SRC to GOAL yet.", Color(0.96, 0.36, 0.30)))


# --- CARRIAGE 11: THE LIBRARY ---
static func _c11_interact(id: String, _io: InteractableObject, obj_state: Dictionary, puzzle_ctrl: PuzzleController, hud: HUDController) -> bool:
	if id == "library_cabinet":
		if bool(obj_state.get("unlocked", false)):
			hud.show_inspect("Unlocked Rare Book Cabinet", "The brass clasps lie open. You already retrieved the Library Key.", "cabinet")
			return true
		hud.show_puzzle_modal(_c11_modal_cfg(puzzle_ctrl.state))
		return true
	return false


static func _c11_modal_cfg(st: PuzzleState, status_msg: String = "", status_col: Color = Color(0.96, 0.91, 0.81)) -> Dictionary:
	var cur: Array = st.get_flag("c11_syms", ["CRWN", "CRWN", "CRWN", "CRWN", "CRWN"])
	return {
		"mode": "keypad",
		"title": "Five-Symbol Rare Book Lock",
		"subtitle": "Order the 5 spine symbols by publication year (1883 -> 1891 -> 1899 -> 1904 -> 1912).",
		"slots": 5,
		"options": ["CRWN", "COMP", "OWL", "LANT", "ROSE", "KEY"],
		"current": cur,
		"status": status_msg,
		"status_color": status_col,
		"submit_label": "Unlock Cabinet",
	}


static func _c11_modal(action_id: String, payload: Dictionary, puzzle_ctrl: PuzzleController, hud: HUDController) -> void:
	var opts: Array[String] = ["CRWN", "COMP", "OWL", "LANT", "ROSE", "KEY"]
	var cur: Array = (puzzle_ctrl.state.get_flag("c11_syms", ["CRWN", "CRWN", "CRWN", "CRWN", "CRWN"]) as Array).duplicate()
	if action_id == "keypad_step":
		var idx: int = int(payload.get("index", 0))
		var delta: int = int(payload.get("delta", 1))
		var cur_i: int = maxi(0, opts.find(str(cur[idx])))
		cur[idx] = opts[posmod(cur_i + delta, opts.size())]
		puzzle_ctrl.apply_action(PuzzleAction.set_flag("c11_syms", cur))
		hud.update_puzzle_modal(_c11_modal_cfg(puzzle_ctrl.state))
	elif action_id == "keypad_submit":
		if CarriagePuzzleEvaluators.matches_sequence(cur, ["COMP", "OWL", "CRWN", "LANT", "ROSE"]):
			puzzle_ctrl.apply_action(PuzzleAction.unlock("library_cabinet"))
			puzzle_ctrl.apply_action(PuzzleAction.pickup_item("library_key", "library_cabinet"))
			puzzle_ctrl.apply_action(PuzzleAction.select_item("library_key"))
			AudioManager.play_unlock()
			hud.hide_puzzle_modal()
			hud.show_toast("Cabinet unlocked! Retrieved the Library Key.", 2.8)
			hud.set_objective("Unlock the exit door with the Library Key.")
		else:
			AudioManager.play_error()
			hud.update_puzzle_modal(_c11_modal_cfg(puzzle_ctrl.state, "Incorrect sequence. Check the bookshelves and Librarian's Ledger.", Color(0.96, 0.36, 0.30)))


# --- CARRIAGE 12: THE KITCHEN ---
static func _c12_interact(id: String, _io: InteractableObject, _obj_state: Dictionary, puzzle_ctrl: PuzzleController, hud: HUDController) -> bool:
	if id == "heating_stove":
		if bool(puzzle_ctrl.state.get_flag("steam_pressurized", false)):
			hud.show_inspect("Pressurized Steam Stove", "A fragrant cloud of steam keeps the exit latch pressurized open.", "boiler")
			return true
		hud.show_puzzle_modal(_c12_modal_cfg(puzzle_ctrl.state))
		return true
	return false


static func _c12_modal_cfg(st: PuzzleState, status_msg: String = "", status_col: Color = Color(0.96, 0.91, 0.81)) -> Dictionary:
	var vals: Array = st.get_flag("c12_mix", [0, 0, 0, 0])
	var names: Array[String] = ["Water (cups)", "Mint (leaves)", "Sugar (spoons)", "Cinnamon (pinches)"]
	var dials: Array[Dictionary] = []
	for i: int in range(4):
		dials.append({"label": names[i], "value": int(vals[i]), "display": str(int(vals[i]))})
	return {
		"mode": "dials",
		"title": "Steam Kettle Mixture",
		"subtitle": "Measure the exact proportions from the utensils, then heat on the stove.",
		"dials": dials,
		"submit_label": "Heat Mixture",
		"status": status_msg,
		"status_color": status_col,
	}


static func _c12_modal(action_id: String, payload: Dictionary, puzzle_ctrl: PuzzleController, hud: HUDController, _extra: Dictionary) -> void:
	var vals: Array = (puzzle_ctrl.state.get_flag("c12_mix", [0, 0, 0, 0]) as Array).duplicate()
	if action_id == "dial_step":
		var idx: int = int(payload.get("index", 0))
		var delta: int = int(payload.get("delta", 1))
		vals[idx] = clampi(int(vals[idx]) + delta, 0, 6)
		puzzle_ctrl.apply_action(PuzzleAction.set_flag("c12_mix", vals))
		hud.update_puzzle_modal(_c12_modal_cfg(puzzle_ctrl.state))
	elif action_id == "dial_submit":
		if CarriagePuzzleEvaluators.matches_sequence(vals, [3, 2, 1, 4]):
			puzzle_ctrl.apply_action(PuzzleAction.set_flag("steam_pressurized", true))
			puzzle_ctrl.apply_action(PuzzleAction.unlock("exit_door"))
			AudioManager.play_unlock()
			hud.hide_puzzle_modal()
			hud.show_toast("Steam surges through the pressure pipe — exit door unlatches!", 3.0)
			hud.set_objective("Step through the unlocked kitchen exit.")
		else:
			AudioManager.play_error()
			hud.update_puzzle_modal(_c12_modal_cfg(puzzle_ctrl.state, "Wrong proportions! Inspect the ladle, mortar, scoop, and spice tin.", Color(0.96, 0.36, 0.30)))


# --- CARRIAGE 13: THE AQUARIUM ---
static func _c13_interact(id: String, _io: InteractableObject, _obj_state: Dictionary, puzzle_ctrl: PuzzleController, hud: HUDController) -> bool:
	if id in ["aquarium_panel", "tank_1", "tank_2", "tank_3", "tank_4"]:
		if bool(puzzle_ctrl.state.get_flag("tanks_balanced", false)):
			hud.show_inspect("Balanced Aquarium Tanks", "All four tanks hold steady at level 4.", "aquarium")
			return true
		hud.show_puzzle_modal(_c13_modal_cfg(puzzle_ctrl.state))
		return true
	return false


static func _c13_levels(valves: Array) -> Array[float]:
	# Base: [7, 0, 7, 2], Target: [4, 4, 4, 4]
	# V_A moves T1 -> T2, V_B moves T3 -> T2, V_C moves T3 -> T4
	var weights: Array = [
		[-1, 0, 0],
		[1, 1, 0],
		[0, -1, -1],
		[0, 0, 1],
	]
	return CarriagePuzzleEvaluators.compute_weighted_gauges(valves, weights, [7, 0, 7, 2])


static func _c13_modal_cfg(st: PuzzleState, status_msg: String = "", status_col: Color = Color(0.96, 0.91, 0.81)) -> Dictionary:
	var valves: Array = st.get_flag("c13_valves", [0, 0, 0])
	var levels: Array[float] = _c13_levels(valves)
	var gauges: Array[Dictionary] = []
	for i: int in range(4):
		var v: int = int(round(levels[i]))
		gauges.append({"label": "Tank %d" % (i + 1), "value": "%d L" % v, "target": "4 L", "ok": v == 4})
	var v_names: Array[String] = ["Valve A (T1 -> T2)", "Valve B (T3 -> T2)", "Valve C (T3 -> T4)"]
	var dials: Array[Dictionary] = []
	for i: int in range(3):
		dials.append({"label": v_names[i], "value": int(valves[i]), "display": "%d L/s" % int(valves[i])})
	return {
		"mode": "dials",
		"title": "Aquarium Valve Manifold",
		"subtitle": "Balance all 4 connected tanks to 4 L each.",
		"gauges": gauges,
		"dials": dials,
		"submit_label": "Check Pressure Sensors",
		"status": status_msg,
		"status_color": status_col,
	}


static func _c13_modal(action_id: String, payload: Dictionary, puzzle_ctrl: PuzzleController, hud: HUDController, extra: Dictionary) -> void:
	var st: PuzzleState = puzzle_ctrl.state
	var valves: Array = (st.get_flag("c13_valves", [0, 0, 0]) as Array).duplicate()
	if action_id == "dial_step":
		var idx: int = int(payload.get("index", 0))
		var delta: int = int(payload.get("delta", 1))
		valves[idx] = clampi(int(valves[idx]) + delta, 0, 5)
		puzzle_ctrl.apply_action(PuzzleAction.set_flag("c13_valves", valves))
		AudioManager.play_water()
		var levels: Array[float] = _c13_levels(valves)
		for ti: int in range(4):
			var w_mesh: Node3D = extra.get("tank_water_tank_%d" % (ti + 1)) as Node3D
			if w_mesh != null and is_instance_valid(w_mesh):
				w_mesh.scale.y = clampf(levels[ti] / 6.0, 0.08, 1.15)
		hud.update_puzzle_modal(_c13_modal_cfg(puzzle_ctrl.state))
	elif action_id == "dial_submit":
		var levels: Array[float] = _c13_levels(valves)
		if CarriagePuzzleEvaluators.all_gauges_in_range(levels, [4.0, 4.0, 4.0, 4.0], 0.1):
			puzzle_ctrl.apply_action(PuzzleAction.set_flag("tanks_balanced", true))
			puzzle_ctrl.apply_action(PuzzleAction.pickup_item("aquarium_key", "aquarium_panel"))
			puzzle_ctrl.apply_action(PuzzleAction.select_item("aquarium_key"))
			AudioManager.play_unlock()
			hud.hide_puzzle_modal()
			hud.show_toast("All tanks balanced! Hidden compartment opens with the Aquarium Key.", 3.0)
			hud.set_objective("Unlock the exit door with the Aquarium Key.")
		else:
			AudioManager.play_error()
			hud.update_puzzle_modal(_c13_modal_cfg(st, "Water levels are still uneven. Every tank must read 4 L.", Color(0.96, 0.36, 0.30)))


# --- CARRIAGE 14: THE MUSIC ROOM ---
static func _c14_interact(id: String, _io: InteractableObject, _obj_state: Dictionary, puzzle_ctrl: PuzzleController, hud: HUDController) -> bool:
	if id == "piano":
		if bool(puzzle_ctrl.state.get_flag("melody_played", false)):
			hud.show_inspect("Grand Parlor Piano", "The secret compartment behind the music desk is open.", "piano")
			return true
		hud.show_puzzle_modal(_c14_modal_cfg(puzzle_ctrl.state))
		return true
	return false


static func _c14_modal_cfg(st: PuzzleState, status_msg: String = "", status_col: Color = Color(0.96, 0.91, 0.81)) -> Dictionary:
	return {
		"mode": "piano",
		"title": "Parlor Piano",
		"subtitle": "Play the 5-note melody decoded from the Music Sheet & instruments.",
		"played": st.get_flag("c14_played", []),
		"status": status_msg,
		"status_color": status_col,
	}


static func _c14_modal(action_id: String, payload: Dictionary, puzzle_ctrl: PuzzleController, hud: HUDController) -> void:
	var st: PuzzleState = puzzle_ctrl.state
	if action_id == "piano_clear":
		puzzle_ctrl.apply_action(PuzzleAction.set_flag("c14_played", []))
		hud.update_puzzle_modal(_c14_modal_cfg(puzzle_ctrl.state))
		return
	if action_id == "piano_key":
		var played: Array = (st.get_flag("c14_played", []) as Array).duplicate()
		played.append(str(payload.get("note", "")))
		if played.size() > PIANO_TARGET.size():
			played.pop_front()
		puzzle_ctrl.apply_action(PuzzleAction.set_flag("c14_played", played))
		if CarriagePuzzleEvaluators.matches_sequence(played, PIANO_TARGET):
			puzzle_ctrl.apply_action(PuzzleAction.set_flag("melody_played", true))
			puzzle_ctrl.apply_action(PuzzleAction.pickup_item("music_key", "piano"))
			puzzle_ctrl.apply_action(PuzzleAction.select_item("music_key"))
			AudioManager.play_unlock()
			hud.hide_puzzle_modal()
			hud.show_toast("The hidden panel behind the piano opens — found the Music Room Key!", 3.0)
			hud.set_objective("Unlock the exit door with the Music Room Key.")
		else:
			hud.update_puzzle_modal(_c14_modal_cfg(puzzle_ctrl.state))


# --- CARRIAGE 15: THE OBSERVATORY ---
static func _c15_interact(id: String, _io: InteractableObject, _obj_state: Dictionary, puzzle_ctrl: PuzzleController, hud: HUDController) -> bool:
	if id == "orrery":
		if bool(puzzle_ctrl.state.get_flag("stars_aligned", false)):
			hud.show_inspect("Aligned Brass Orrery", "A beam of starlight strikes the wall prism cleanly.", "orrery")
			return true
		hud.show_puzzle_modal(_c15_modal_cfg(puzzle_ctrl.state))
		return true
	return false


static func _c15_modal_cfg(st: PuzzleState, status_msg: String = "", status_col: Color = Color(0.96, 0.91, 0.81)) -> Dictionary:
	var dirs: Array = st.get_flag("c15_rings", [1, 2, 0, 1])
	var names: Array[String] = ["Outer Orbit Ring", "Middle Brass Ring", "Inner Copper Ring", "Prism Focuser"]
	var dials: Array[Dictionary] = []
	for i: int in range(4):
		var d: int = posmod(int(dirs[i]), 4)
		dials.append({"label": names[i], "value": d, "display": DIR_NAMES[d]})
	return {
		"mode": "dials",
		"title": "Celestial Planetarium",
		"subtitle": "Rotate all 4 rings to match the Star Chart constellation.",
		"dials": dials,
		"submit_label": "Focus Starbeam",
		"status": status_msg,
		"status_color": status_col,
	}


static func _c15_modal(action_id: String, payload: Dictionary, puzzle_ctrl: PuzzleController, hud: HUDController, objects_by_id: Dictionary) -> void:
	var st: PuzzleState = puzzle_ctrl.state
	var dirs: Array = (st.get_flag("c15_rings", [1, 2, 0, 1]) as Array).duplicate()
	if action_id == "dial_step":
		var idx: int = int(payload.get("index", 0))
		var delta: int = int(payload.get("delta", 1))
		dirs[idx] = posmod(int(dirs[idx]) + delta, 4)
		puzzle_ctrl.apply_action(PuzzleAction.set_flag("c15_rings", dirs))
		var orr_io: InteractableObject = objects_by_id.get("orrery") as InteractableObject
		if orr_io != null and idx < 3:
			var r_node: Node3D = orr_io.get_parent().find_child("OrreryRing%d" % (idx + 1), true, false) as Node3D
			if r_node != null:
				r_node.rotation.y = float(dirs[idx]) * PI * 0.5
		hud.update_puzzle_modal(_c15_modal_cfg(puzzle_ctrl.state))
	elif action_id == "dial_submit":
		if CarriagePuzzleEvaluators.matches_sequence(dirs, [0, 1, 2, 3]):
			puzzle_ctrl.apply_action(PuzzleAction.set_flag("stars_aligned", true))
			puzzle_ctrl.apply_action(PuzzleAction.pickup_item("observatory_key", "orrery"))
			puzzle_ctrl.apply_action(PuzzleAction.select_item("observatory_key"))
			AudioManager.play_unlock()
			hud.hide_puzzle_modal()
			hud.show_toast("A golden beam strikes the wall recess — retrieved the Observatory Key!", 3.0)
			hud.set_objective("Unlock the exit door with the Observatory Key.")
		else:
			AudioManager.play_error()
			hud.update_puzzle_modal(_c15_modal_cfg(st, "The beam scatters! Check the Star Chart directions (N, E, S, W).", Color(0.96, 0.36, 0.30)))
