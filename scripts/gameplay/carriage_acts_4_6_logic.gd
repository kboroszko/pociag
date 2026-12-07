class_name CarriageActs4To6Logic
extends RefCounted
## Handles interactive puzzle logic for Carriages 16 through 30 (Acts 4-6).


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
		if level_id in ["carriage_21", "carriage_26"]:
			return "hand"
		return "inspect"

	if bool(obj_state.get("is_container", false)) and not bool(obj_state.get("interacted", false)):
		return "hand"

	if (id.begins_with("frag_") or id.begins_with("block_") or id.begins_with("pfrag_")) and not bool(obj_state.get("interacted", false)):
		return "hand"

	if id in [
		"washer_1", "washer_2", "washer_3",
		"camera_panel", "sensor_box", "vent_panel", "alarm_console",
		"elevator_rig", "evidence_table", "archive_terminal",
		"leak_pipe_1", "leak_pipe_2", "leak_pipe_3", "boiler_console",
		"printing_press", "signal_console", "cooling_unit",
		"easel_1", "easel_2", "easel_3", "gallery_vault",
		"lab_bench", "lock_1", "lock_2", "lock_3", "lock_4", "lock_5",
		"stage_1", "stage_2", "stage_3", "stage_4", "reset_lever",
		"mirror_console", "power_console", "brake_console", "nav_console", "throttle_console",
		"station_gears", "station_circuit", "station_valves", "station_clocks", "station_weights", "station_crest", "master_core"
	]:
		if id == "master_core":
			return "inspect"
		return "hand"

	return io.default_action_kind


static func get_required_exit_key(level_id: String) -> String:
	match level_id:
		"carriage_16": return "laundry_key"
		"carriage_18": return "elevator_key"
		"carriage_24": return "gallery_key"
		"carriage_25": return "lab_key"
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
	var st: PuzzleState = puzzle_ctrl.state
	var sel: String = st.selected_item
	var obj_state: Dictionary = st.get_object(id)

	match level_id:
		"carriage_16": return _c16_interact(id, io, obj_state, puzzle_ctrl, hud)
		"carriage_17": return _c17_interact(id, io, obj_state, sel, puzzle_ctrl, hud)
		"carriage_18": return _c18_interact(id, io, puzzle_ctrl, hud)
		"carriage_19": return _c19_interact(id, io, obj_state, puzzle_ctrl, hud)
		"carriage_20": return _c20_interact(id, io, obj_state, sel, puzzle_ctrl, hud, extra)
		"carriage_21": return _c21_interact(id, io, obj_state, puzzle_ctrl, hud)
		"carriage_22": return _c22_interact(id, io, puzzle_ctrl, hud)
		"carriage_23": return _c23_interact(id, io, sel, puzzle_ctrl, hud)
		"carriage_24": return _c24_interact(id, io, obj_state, puzzle_ctrl, hud)
		"carriage_25": return _c25_interact(id, io, obj_state, puzzle_ctrl, hud)
		"carriage_26": return _c26_interact(id, io, obj_state, puzzle_ctrl, hud)
		"carriage_27": return _c27_interact(id, io, sel, puzzle_ctrl, hud, objects_by_id, host)
		"carriage_28": return _c28_interact(id, io, puzzle_ctrl, hud)
		"carriage_29": return _c29_interact(id, io, puzzle_ctrl, hud)
		"carriage_30": return _c30_interact(id, io, puzzle_ctrl, hud)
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
		"carriage_16": _c16_modal(action_id, payload, puzzle_ctrl, hud); return true
		"carriage_17": _c17_modal(action_id, payload, puzzle_ctrl, hud, extra); return true
		"carriage_18": _c18_modal(action_id, payload, puzzle_ctrl, hud, extra, host); return true
		"carriage_19": _c19_modal(action_id, payload, puzzle_ctrl, hud); return true
		"carriage_20": _c20_modal(action_id, payload, puzzle_ctrl, hud); return true
		"carriage_21": _c21_modal(action_id, payload, puzzle_ctrl, hud); return true
		"carriage_22": _c22_modal(action_id, payload, puzzle_ctrl, hud, extra); return true
		"carriage_23": _c23_modal(action_id, payload, puzzle_ctrl, hud, extra); return true
		"carriage_24": _c24_modal(action_id, payload, puzzle_ctrl, hud); return true
		"carriage_25": _c25_modal(action_id, payload, puzzle_ctrl, hud); return true
		"carriage_26": _c26_modal(action_id, payload, puzzle_ctrl, hud); return true
		"carriage_28": _c28_modal(action_id, payload, puzzle_ctrl, hud, objects_by_id); return true
		"carriage_29": _c29_modal(action_id, payload, puzzle_ctrl, hud); return true
		"carriage_30": _c30_modal(action_id, payload, puzzle_ctrl, hud, extra); return true
	return false


# --- CARRIAGE 16: THE LAUNDRY CAR ---
static func _c16_interact(id: String, _io: InteractableObject, _obj_state: Dictionary, puzzle_ctrl: PuzzleController, hud: HUDController) -> bool:
	if id in ["washer_1", "washer_2", "washer_3"]:
		if bool(puzzle_ctrl.state.get_flag("c16_done", false)):
			hud.show_inspect("Washing Machines", "All three cycles completed cleanly. You already took the Laundry Key.", "washer")
			return true
		var idx: int = int(id.substr(7, 1)) - 1
		puzzle_ctrl.apply_action(PuzzleAction.set_flag("c16_active_washer", idx))
		hud.show_puzzle_modal(_c16_modal_cfg(puzzle_ctrl.state))
		return true
	return false


static func _c16_modal_cfg(st: PuzzleState, status_msg: String = "", status_col: Color = Color(0.96, 0.91, 0.81)) -> Dictionary:
	var w_idx: int = int(st.get_flag("c16_active_washer", 0))
	var names: Array[String] = ["Washer 1 (Delicates)", "Washer 2 (Heavy Linen)", "Washer 3 (Travel Wool)"]
	var temps: Array[String] = ["Cold", "Warm", "Hot"]
	var waters: Array[String] = ["Low", "Med", "High"]
	var cfg: Array = st.get_flag("c16_cfg", [[0, 0], [0, 0], [0, 0]])
	var cur: Array = cfg[w_idx] as Array
	var loaded: Array = st.get_flag("c16_loaded", [false, false, false])
	var done_list: Array = st.get_flag("c16_ran", [false, false, false])
	var info: String = status_msg
	if info.is_empty():
		if bool(done_list[w_idx]):
			info = "Cycle complete!"
		elif bool(loaded[w_idx]):
			info = "Clothing sorted & loaded. Set Temp & Water, then Start Cycle."
		else:
			info = "Select matching clothing bundle in inventory, or press Load if holding it."
	return {
		"mode": "dials",
		"title": names[w_idx],
		"subtitle": "Configure Temp & Water per the Instruction Cards, then start in order (1 -> 2 -> 3).",
		"dials": [
			{"label": "Temperature", "value": int(cur[0]), "display": temps[posmod(int(cur[0]), 3)]},
			{"label": "Water Level", "value": int(cur[1]), "display": waters[posmod(int(cur[1]), 3)]},
		],
		"submit_label": "Load & Start Cycle" if not bool(loaded[w_idx]) else "Start Wash Cycle",
		"status": info,
		"status_color": status_col,
	}


static func _c16_modal(action_id: String, payload: Dictionary, puzzle_ctrl: PuzzleController, hud: HUDController) -> void:
	var st: PuzzleState = puzzle_ctrl.state
	var w_idx: int = int(st.get_flag("c16_active_washer", 0))
	var cfg: Array = (st.get_flag("c16_cfg", [[0, 0], [0, 0], [0, 0]]) as Array).duplicate(true)
	if action_id == "dial_step":
		var d_idx: int = int(payload.get("index", 0))
		var delta: int = int(payload.get("delta", 1))
		var pair: Array = (cfg[w_idx] as Array).duplicate()
		pair[d_idx] = posmod(int(pair[d_idx]) + delta, 3)
		cfg[w_idx] = pair
		puzzle_ctrl.apply_action(PuzzleAction.set_flag("c16_cfg", cfg))
		hud.update_puzzle_modal(_c16_modal_cfg(puzzle_ctrl.state))
	elif action_id == "dial_submit":
		var req_items: Array[String] = ["laundry_delicate", "laundry_linen", "laundry_wool"]
		var loaded: Array = (st.get_flag("c16_loaded", [false, false, false]) as Array).duplicate()
		if not bool(loaded[w_idx]):
			if st.has_item(req_items[w_idx]):
				puzzle_ctrl.apply_action(PuzzleAction.use_item(req_items[w_idx], "washer_%d" % (w_idx + 1), true))
				loaded[w_idx] = true
				puzzle_ctrl.apply_action(PuzzleAction.set_flag("c16_loaded", loaded))
				AudioManager.play_interact()
			else:
				AudioManager.play_error()
				hud.update_puzzle_modal(_c16_modal_cfg(st, "Find the matching clothing bundle in the baskets first!", Color(0.96, 0.36, 0.30)))
				return

		var ran: Array = (puzzle_ctrl.state.get_flag("c16_ran", [false, false, false]) as Array).duplicate()
		if bool(ran[w_idx]):
			hud.update_puzzle_modal(_c16_modal_cfg(puzzle_ctrl.state, "This washer has already finished its cycle.", Color(0.45, 0.92, 0.55)))
			return
		# Check sequence order
		if w_idx > 0 and not bool(ran[w_idx - 1]):
			AudioManager.play_error()
			hud.update_puzzle_modal(_c16_modal_cfg(puzzle_ctrl.state, "Wrong sequence! Run Washer %d before Washer %d." % [w_idx, w_idx + 1], Color(0.96, 0.36, 0.30)))
			return
		# Check Temp/Water settings: W1=[0,0](Cold,Low), W2=[2,2](Hot,High), W3=[1,1](Warm,Med)
		var expected_pair: Array = [[0, 0], [2, 2], [1, 1]][w_idx]
		var cur_pair: Array = cfg[w_idx] as Array
		if int(cur_pair[0]) != int(expected_pair[0]) or int(cur_pair[1]) != int(expected_pair[1]):
			AudioManager.play_error()
			hud.update_puzzle_modal(_c16_modal_cfg(puzzle_ctrl.state, "Incorrect Temperature or Water Level! Check the Instruction Cards.", Color(0.96, 0.36, 0.30)))
			return

		ran[w_idx] = true
		puzzle_ctrl.apply_action(PuzzleAction.set_flag("c16_ran", ran))
		AudioManager.play_water()
		if w_idx == 2:
			puzzle_ctrl.apply_action(PuzzleAction.set_flag("c16_done", true))
			puzzle_ctrl.apply_action(PuzzleAction.pickup_item("laundry_key", "washer_3"))
			puzzle_ctrl.apply_action(PuzzleAction.select_item("laundry_key"))
			AudioManager.play_unlock()
			hud.hide_puzzle_modal()
			hud.show_toast("Washer 3 finishes and ejects the Laundry Key!", 3.0)
			hud.set_objective("Unlock the exit door with the Laundry Key.")
		else:
			hud.hide_puzzle_modal()
			hud.show_toast("Washer %d cycle complete! Move to Washer %d." % [w_idx + 1, w_idx + 2], 2.6)


# --- CARRIAGE 17: THE SECURITY CAR ---
static func _c17_interact(id: String, io: InteractableObject, obj_state: Dictionary, sel: String, puzzle_ctrl: PuzzleController, hud: HUDController) -> bool:
	var st: PuzzleState = puzzle_ctrl.state
	if id == "camera_panel":
		if bool(st.get_flag("c17_cams_ok", false)):
			hud.show_inspect("Camera Console", "Both corridor cameras are angled safely toward the ceiling.", "fuse_box")
			return true
		puzzle_ctrl.apply_action(PuzzleAction.set_flag("c17_modal", "cams"))
		hud.show_puzzle_modal(_c17_cam_cfg(st))
		return true

	if id == "sensor_box":
		if bool(st.get_flag("c17_wires_ok", false)):
			hud.show_inspect("Sensor Junction Box", "Motion and magnetic sensors are safely bypassed.", "fuse_box")
			return true
		puzzle_ctrl.apply_action(PuzzleAction.set_flag("c17_modal", "wires"))
		hud.show_puzzle_modal(_c17_wire_cfg(st))
		return true

	if id == "vent_panel":
		if bool(obj_state.get("unlocked", false)):
			hud.show_inspect("Open Ventilation Duct", "You already retrieved the Security Keycard from inside.", "wall_panel")
			return true
		if sel == "screwdriver":
			puzzle_ctrl.apply_action(PuzzleAction.use_item("screwdriver", id, true))
			puzzle_ctrl.apply_action(PuzzleAction.pickup_item("keycard", id))
			puzzle_ctrl.apply_action(PuzzleAction.select_item("keycard"))
			AudioManager.play_interact()
			hud.show_toast("Unscrewed the vent panel and found the Security Keycard!", 2.8)
		else:
			var msg: String = io.description
			if st.has_item("screwdriver"):
				msg += "\n\nSelect the Screwdriver in your inventory to open the vent."
			hud.show_inspect(io.display_name, msg, io.art_id)
		return true

	if id == "alarm_console":
		if bool(st.get_flag("c17_alarm_off", false)):
			hud.show_inspect("Control Room Console", "Master alarm disabled. Exit passage is open.", "fuse_box")
			return true
		var cams_ok: bool = bool(st.get_flag("c17_cams_ok", false))
		var wires_ok: bool = bool(st.get_flag("c17_wires_ok", false))
		if not cams_ok or not wires_ok:
			AudioManager.play_error()
			hud.show_inspect("Locked Control Room", "Security lockdown active!\nCameras Redirected: %s\nSensor Wires Bypassed: %s" % ["Yes" if cams_ok else "No", "Yes" if wires_ok else "No"], "fuse_box")
			return true
		if sel == "keycard":
			puzzle_ctrl.apply_action(PuzzleAction.use_item("keycard", id, true))
			puzzle_ctrl.apply_action(PuzzleAction.set_flag("c17_alarm_off", true))
			puzzle_ctrl.apply_action(PuzzleAction.unlock("exit_door"))
			AudioManager.play_unlock()
			hud.show_toast("Keycard accepted! Master alarm disabled — exit unlocked.", 3.0)
			hud.set_objective("Step through the unlocked security exit.")
		else:
			var d: String = "Swipe the Security Keycard from the ventilation duct to disable the master alarm."
			if st.has_item("keycard"):
				d = "Select the Security Keycard in your inventory bar to override the alarm."
			hud.show_inspect("Control Room Reader", d, "keycard")
		return true
	return false


static func _c17_cam_cfg(st: PuzzleState, status_msg: String = "", status_col: Color = Color(0.96, 0.91, 0.81)) -> Dictionary:
	var dirs: Array = st.get_flag("c17_cam_dirs", [0, 0])
	var names: Array[String] = ["Corridor", "Wall", "Door", "Ceiling"]
	return {
		"mode": "dials",
		"title": "Security Camera Gimbal",
		"subtitle": "Redirect both corridor cameras up toward the ceiling so they lose sight of the junction box.",
		"dials": [
			{"label": "Camera West", "value": int(dirs[0]), "display": names[posmod(int(dirs[0]), 4)]},
			{"label": "Camera East", "value": int(dirs[1]), "display": names[posmod(int(dirs[1]), 4)]},
		],
		"submit_label": "Lock Camera Angles",
		"status": status_msg,
		"status_color": status_col,
	}


static func _c17_wire_cfg(st: PuzzleState, status_msg: String = "", status_col: Color = Color(0.96, 0.91, 0.81)) -> Dictionary:
	return {
		"mode": "wiring",
		"title": "Sensor Junction Box",
		"subtitle": "Disconnect and bridge the sensor circuits per the Security Override Log.",
		"sources": [
			{"id": "CamFeed", "label": "CamFeed"},
			{"id": "Motion", "label": "Motion"},
			{"id": "DoorMag", "label": "DoorMag"},
		],
		"targets": [
			{"id": "BYPASS", "label": "BYPASS"},
			{"id": "OFF", "label": "OFF"},
			{"id": "OPEN", "label": "OPEN"},
		],
		"connections": st.get_flag("c17_conns", {}),
		"selected_src": str(st.get_flag("c17_sel_src", "")),
		"fuse_ok": true,
		"has_spare_fuse": false,
		"status": status_msg,
		"status_color": status_col,
		"submit_label": "Apply Override",
	}


static func _c17_modal(action_id: String, payload: Dictionary, puzzle_ctrl: PuzzleController, hud: HUDController, extra: Dictionary) -> void:
	var st: PuzzleState = puzzle_ctrl.state
	var which: String = str(st.get_flag("c17_modal", "cams"))
	if which == "cams":
		var dirs: Array = (st.get_flag("c17_cam_dirs", [0, 0]) as Array).duplicate()
		if action_id == "dial_step":
			var idx: int = int(payload.get("index", 0))
			dirs[idx] = posmod(int(dirs[idx]) + int(payload.get("delta", 1)), 4)
			puzzle_ctrl.apply_action(PuzzleAction.set_flag("c17_cam_dirs", dirs))
			var cam_node := extra.get("cam_%d" % (idx + 1)) as Node3D
			if cam_node != null:
				cam_node.rotation.x = deg_to_rad(35.0 if int(dirs[idx]) == 3 else 0.0)
			hud.update_puzzle_modal(_c17_cam_cfg(puzzle_ctrl.state))
		elif action_id == "dial_submit":
			if int(dirs[0]) == 3 and int(dirs[1]) == 3:
				puzzle_ctrl.apply_action(PuzzleAction.set_flag("c17_cams_ok", true))
				AudioManager.play_unlock()
				hud.hide_puzzle_modal()
				hud.show_toast("Cameras redirected! Now bypass the Sensor Junction Box.", 2.6)
			else:
				AudioManager.play_error()
				hud.update_puzzle_modal(_c17_cam_cfg(st, "Aim BOTH cameras to Ceiling.", Color(0.96, 0.36, 0.30)))
	else:
		var conns: Dictionary = (st.get_flag("c17_conns", {}) as Dictionary).duplicate()
		if action_id == "wire_select_src":
			puzzle_ctrl.apply_action(PuzzleAction.set_flag("c17_sel_src", str(payload.get("id", ""))))
			hud.update_puzzle_modal(_c17_wire_cfg(puzzle_ctrl.state))
		elif action_id == "wire_connect_dst":
			var src: String = str(st.get_flag("c17_sel_src", ""))
			if not src.is_empty():
				conns[src] = str(payload.get("id", ""))
				puzzle_ctrl.apply_action(PuzzleAction.set_flag("c17_conns", conns))
				puzzle_ctrl.apply_action(PuzzleAction.set_flag("c17_sel_src", ""))
				hud.update_puzzle_modal(_c17_wire_cfg(puzzle_ctrl.state))
		elif action_id == "wire_clear":
			puzzle_ctrl.apply_action(PuzzleAction.set_flag("c17_conns", {}))
			puzzle_ctrl.apply_action(PuzzleAction.set_flag("c17_sel_src", ""))
			hud.update_puzzle_modal(_c17_wire_cfg(puzzle_ctrl.state))
		elif action_id == "wire_submit":
			var res: Dictionary = CarriagePuzzleEvaluators.evaluate_wiring(conns, {"CamFeed": "BYPASS", "Motion": "OFF", "DoorMag": "OPEN"})
			if bool(res["complete"]):
				puzzle_ctrl.apply_action(PuzzleAction.set_flag("c17_wires_ok", true))
				AudioManager.play_unlock()
				hud.hide_puzzle_modal()
				hud.show_toast("Sensors bypassed! Swipe the keycard at the Control Room console.", 2.8)
			else:
				AudioManager.play_error()
				hud.update_puzzle_modal(_c17_wire_cfg(st, "Brief alarm chirp! Check sensor terminal pairs.", Color(0.96, 0.36, 0.30)))


# --- CARRIAGE 18: THE ELEVATOR CAR ---
static func _c18_interact(id: String, _io: InteractableObject, puzzle_ctrl: PuzzleController, hud: HUDController) -> bool:
	if id == "elevator_rig":
		if bool(puzzle_ctrl.state.get_flag("c18_done", false)):
			hud.show_inspect("Freight Elevator", "The pulley counterweight hangs balanced. You already grabbed the Elevator Key.", "trolley")
			return true
		hud.show_puzzle_modal(_c18_modal_cfg(puzzle_ctrl.state))
		return true
	return false


static func _c18_modal_cfg(st: PuzzleState, status_msg: String = "", status_col: Color = Color(0.96, 0.91, 0.81)) -> Dictionary:
	var left_kg: int = int(st.get_flag("c18_left_kg", 0))
	var right_kg: int = int(st.get_flag("c18_right_kg", 10))
	var slots: Array[Dictionary] = [
		{"id": "add_10", "label": "Add 10 kg\n(if held)", "variant": "primary" if st.has_item("weight_10") else "neutral", "action": "add_10", "w": 150, "h": 56},
		{"id": "add_20", "label": "Add 20 kg\n(if held)", "variant": "primary" if st.has_item("weight_20") else "neutral", "action": "add_20", "w": 150, "h": 56},
		{"id": "add_30", "label": "Add 30 kg\n(if held)", "variant": "primary" if st.has_item("weight_30") else "neutral", "action": "add_30", "w": 150, "h": 56},
		{"id": "cw_down", "label": "Counterweight -10\n(Right: %d kg)" % right_kg, "variant": "neutral", "action": "cw_down", "w": 225, "h": 52},
		{"id": "cw_up", "label": "Counterweight +10\n(Left: %d kg)" % left_kg, "variant": "neutral", "action": "cw_up", "w": 225, "h": 52},
	]
	var info: String = status_msg
	if info.is_empty():
		info = "Load at least 30 kg onto the Left Platform and match the Counterweight (Left == Right) to lift to the mezzanine!"
	return {
		"mode": "assembly",
		"title": "Pulley Counterweight Elevator",
		"subtitle": "Platform Load: %d kg  |  Counterweight: %d kg  (Need >= 30 kg and Balanced)" % [left_kg, right_kg],
		"columns": 3,
		"slots": slots,
		"actions": [{"label": "Ride Elevator Up", "action": "ride_up", "variant": "primary"}],
		"status": info,
		"status_color": status_col,
	}


static func _c18_modal(action_id: String, _payload: Dictionary, puzzle_ctrl: PuzzleController, hud: HUDController, extra: Dictionary, host: Node) -> void:
	var st: PuzzleState = puzzle_ctrl.state
	var left_kg: int = int(st.get_flag("c18_left_kg", 0))
	var right_kg: int = int(st.get_flag("c18_right_kg", 10))
	match action_id:
		"add_10", "add_20", "add_30":
			var w_item: String = "weight_" + action_id.substr(4, 2)
			var kg: int = int(action_id.substr(4, 2))
			if st.has_item(w_item):
				puzzle_ctrl.apply_action(PuzzleAction.use_item(w_item, "elevator_rig", true))
				left_kg += kg
				puzzle_ctrl.apply_action(PuzzleAction.set_flag("c18_left_kg", left_kg))
				AudioManager.play_interact()
				hud.update_puzzle_modal(_c18_modal_cfg(puzzle_ctrl.state, "Loaded %d kg onto the Elevator Platform." % kg, Color(0.45, 0.92, 0.55)))
			else:
				AudioManager.play_error()
				hud.update_puzzle_modal(_c18_modal_cfg(st, "Search the carriage crates to find the %d kg weight first." % kg, Color(0.96, 0.65, 0.30)))
		"cw_down":
			right_kg = maxi(0, right_kg - 10)
			puzzle_ctrl.apply_action(PuzzleAction.set_flag("c18_right_kg", right_kg))
			hud.update_puzzle_modal(_c18_modal_cfg(puzzle_ctrl.state))
		"cw_up":
			right_kg = mini(60, right_kg + 10)
			puzzle_ctrl.apply_action(PuzzleAction.set_flag("c18_right_kg", right_kg))
			hud.update_puzzle_modal(_c18_modal_cfg(puzzle_ctrl.state))
		"ride_up":
			if left_kg >= 30 and left_kg == right_kg:
				puzzle_ctrl.apply_action(PuzzleAction.set_flag("c18_done", true))
				puzzle_ctrl.apply_action(PuzzleAction.pickup_item("elevator_key", "elevator_rig"))
				puzzle_ctrl.apply_action(PuzzleAction.select_item("elevator_key"))
				var pl_l := extra.get("elev_plat_l") as Node3D
				var pl_r := extra.get("elev_plat_r") as Node3D
				if pl_l != null and is_instance_valid(pl_l):
					pl_l.create_tween().tween_property(pl_l, "position:y", 1.35, 0.6)
				if pl_r != null and is_instance_valid(pl_r):
					pl_r.create_tween().tween_property(pl_r, "position:y", 0.20, 0.6)
				AudioManager.play_unlock()
				hud.hide_puzzle_modal()
				hud.show_toast("The balanced pulley lifts you to the upper platform — retrieved Elevator Key!", 3.2)
				hud.set_objective("Unlock the exit door with the Elevator Key.")
			else:
				AudioManager.play_error()
				hud.update_puzzle_modal(_c18_modal_cfg(st, "Unbalanced! Load >= 30 kg on the platform and set Counterweight equal to it.", Color(0.96, 0.36, 0.30)))


# --- CARRIAGE 19: THE ARCHIVE ---
static func _c19_interact(id: String, io: InteractableObject, obj_state: Dictionary, puzzle_ctrl: PuzzleController, hud: HUDController) -> bool:
	var st: PuzzleState = puzzle_ctrl.state
	if id.begins_with("frag_"):
		if not bool(obj_state.get("interacted", false)):
			puzzle_ctrl.apply_action(PuzzleAction.interact(id))
			var count: int = int(st.get_flag("c19_frags", 0)) + 1
			puzzle_ctrl.apply_action(PuzzleAction.set_flag("c19_frags", count))
			AudioManager.play_interact()
			hud.show_toast("Collected Archive Fragment (%d/6): %s" % [count, str(obj_state.get("clue_bit", ""))], 2.6)
			if count >= 6:
				hud.set_objective("Reconstruct the shredded document at the Evidence Table.")
		else:
			hud.show_inspect(io.display_name, io.description, "menu_clue")
		return true

	if id == "evidence_table":
		var count: int = int(st.get_flag("c19_frags", 0))
		if count < 6:
			hud.show_inspect("Evidence Reconstruction Table", "Shredded margin guides await the missing pages. Collected %d / 6 fragments." % count, "menu_clue")
			return true
		if bool(st.get_flag("c19_doc_built", false)):
			hud.show_inspect("Reconstructed Archive Ledger", "Completed Page Code: 8 - 4 - 2 - 6.\nEnter 8426 into the Archive Terminal.", "menu_clue")
			return true
		puzzle_ctrl.apply_action(PuzzleAction.set_flag("c19_modal", "doc"))
		hud.show_puzzle_modal(_c19_doc_cfg(st))
		return true

	if id == "archive_terminal":
		if bool(st.get_flag("c19_done", false)):
			hud.show_inspect("Archive Terminal", "Override code accepted. Archive doors unlatched.", "fuse_box")
			return true
		puzzle_ctrl.apply_action(PuzzleAction.set_flag("c19_modal", "term"))
		hud.show_puzzle_modal(_c19_term_cfg(st))
		return true
	return false


static func _c19_doc_cfg(st: PuzzleState, status_msg: String = "", status_col: Color = Color(0.96, 0.91, 0.81)) -> Dictionary:
	var strips: Array = st.get_flag("c19_strips", [0, 0, 0])
	var p1_opts: Array[String] = ["Header [?]", "Top Tear: Digit 8", "Top Tear: Digit 3", "Top Tear: Digit 5"]
	var p2_opts: Array[String] = ["Ledger [?]", "Mid Strip: 1 - 9", "Mid Strip: 4 - 2", "Mid Strip: 7 - 0"]
	var p3_opts: Array[String] = ["Seal [?]", "Wax Edge: Digit 1", "Wax Edge: Digit 6", "Wax Edge: Digit 4"]
	return {
		"mode": "dials",
		"title": "Shredded Document Reconstruction",
		"subtitle": "Match the 3 torn strips from your collected fragments (Page 1, Page 2, Page 3) to reconstruct the code.",
		"dials": [
			{"label": "Page 1 (Top Tear)", "value": int(strips[0]), "display": p1_opts[posmod(int(strips[0]), 4)]},
			{"label": "Page 2 (Mid Strip)", "value": int(strips[1]), "display": p2_opts[posmod(int(strips[1]), 4)]},
			{"label": "Page 3 (Wax Seal)", "value": int(strips[2]), "display": p3_opts[posmod(int(strips[2]), 4)]},
		],
		"submit_label": "Bind Completed Pages",
		"status": status_msg,
		"status_color": status_col,
	}


static func _c19_term_cfg(st: PuzzleState, status_msg: String = "", status_col: Color = Color(0.96, 0.91, 0.81)) -> Dictionary:
	return {
		"mode": "keypad",
		"title": "Archive Security Terminal",
		"subtitle": "Enter the 4-digit code uncovered from the reconstructed document.",
		"slots": 4,
		"options": ["0", "1", "2", "3", "4", "5", "6", "7", "8", "9"],
		"current": st.get_flag("c19_code", ["0", "0", "0", "0"]),
		"status": status_msg,
		"status_color": status_col,
		"submit_label": "Authorize Exit",
	}


static func _c19_modal(action_id: String, payload: Dictionary, puzzle_ctrl: PuzzleController, hud: HUDController) -> void:
	var st: PuzzleState = puzzle_ctrl.state
	var which: String = str(st.get_flag("c19_modal", "doc"))
	if which == "doc":
		var strips: Array = (st.get_flag("c19_strips", [0, 0, 0]) as Array).duplicate()
		if action_id == "dial_step":
			var idx: int = int(payload.get("index", 0))
			strips[idx] = posmod(int(strips[idx]) + int(payload.get("delta", 1)), 4)
			puzzle_ctrl.apply_action(PuzzleAction.set_flag("c19_strips", strips))
			hud.update_puzzle_modal(_c19_doc_cfg(puzzle_ctrl.state))
		elif action_id == "dial_submit":
			if int(strips[0]) == 1 and int(strips[1]) == 2 and int(strips[2]) == 2:
				puzzle_ctrl.apply_action(PuzzleAction.set_flag("c19_doc_built", true))
				AudioManager.play_unlock()
				hud.hide_puzzle_modal()
				hud.show_toast("Document reconstructed! Code revealed: 8426.", 3.2)
				hud.set_objective("Enter code 8426 at the Archive Terminal.")
			else:
				AudioManager.play_error()
				hud.update_puzzle_modal(_c19_doc_cfg(st, "Edges don't align! Inspect the fragments you collected (8 / 4-2 / 6).", Color(0.96, 0.36, 0.30)))
	else:
		var cur: Array = (st.get_flag("c19_code", ["0", "0", "0", "0"]) as Array).duplicate()
		if action_id == "keypad_step":
			var idx: int = int(payload.get("index", 0))
			cur[idx] = str(posmod(int(cur[idx]) + int(payload.get("delta", 1)), 10))
			puzzle_ctrl.apply_action(PuzzleAction.set_flag("c19_code", cur))
			hud.update_puzzle_modal(_c19_term_cfg(puzzle_ctrl.state))
		elif action_id == "keypad_submit":
			if CarriagePuzzleEvaluators.matches_sequence(cur, ["8", "4", "2", "6"]):
				puzzle_ctrl.apply_action(PuzzleAction.set_flag("c19_done", true))
				puzzle_ctrl.apply_action(PuzzleAction.unlock("exit_door"))
				AudioManager.play_unlock()
				hud.hide_puzzle_modal()
				hud.show_toast("Archive Terminal unlocked the exit door!", 3.0)
				hud.set_objective("Step through the archive exit.")
			else:
				AudioManager.play_error()
				hud.update_puzzle_modal(_c19_term_cfg(st, "Invalid override code. Reconstruct all fragments at the Evidence Table.", Color(0.96, 0.36, 0.30)))


# --- CARRIAGE 20: THE BOILER ROOM ---
static func _c20_interact(id: String, _io: InteractableObject, _obj_state: Dictionary, sel: String, puzzle_ctrl: PuzzleController, hud: HUDController, extra: Dictionary) -> bool:
	var st: PuzzleState = puzzle_ctrl.state
	if id in ["leak_pipe_1", "leak_pipe_2", "leak_pipe_3"]:
		var patched: Array = (st.get_flag("c20_patched", [false, false, false]) as Array).duplicate()
		var p_idx: int = int(id.substr(10, 1)) - 1
		if bool(patched[p_idx]):
			hud.show_inspect("Patched Steam Pipe", "Copper connector sealed tightly — no steam escaping.", "boiler")
			return true
		if sel in ["pipe_1", "pipe_2", "pipe_3"]:
			puzzle_ctrl.apply_action(PuzzleAction.use_item(sel, id, true))
			patched[p_idx] = true
			puzzle_ctrl.apply_action(PuzzleAction.set_flag("c20_patched", patched))
			var plume := extra.get("steam_" + id) as Node3D
			if plume != null:
				plume.visible = false
			AudioManager.play_interact()
			hud.show_toast("Sealed steam leak %d/3!" % (patched.count(true)), 2.4)
			if patched.count(true) == 3:
				hud.set_objective("Balance the boiler pressure valves at the Boiler Console.")
		else:
			var msg: String = "Scalding steam hisses from a split joint. Fit a Replacement Pipe Connector."
			if st.has_item("pipe_1") or st.has_item("pipe_2") or st.has_item("pipe_3"):
				msg += "\n\nSelect a Pipe Connector in your inventory."
			hud.show_inspect("Leaking Steam Pipe", msg, "boiler")
		return true

	if id == "boiler_console":
		var patched: Array = st.get_flag("c20_patched", [false, false, false])
		if patched.count(true) < 3:
			hud.show_inspect("Boiler Pressure Console", "Pressure cannot stabilize while %d steam pipes are still leaking!" % (3 - patched.count(true)), "boiler")
			return true
		if bool(st.get_flag("c20_done", false)):
			hud.show_inspect("Pressurized Boiler", "All three gauges sit cleanly inside the green zone.", "boiler")
			return true
		hud.show_puzzle_modal(_c20_modal_cfg(st))
		return true
	return false


static func _c20_gauges(valves: Array) -> Array[float]:
	var weights: Array = [
		[2, 0, 0],
		[1, 1, 0],
		[0, 1, 2],
	]
	return CarriagePuzzleEvaluators.compute_weighted_gauges(valves, weights, [4, 2, 1])


static func _c20_modal_cfg(st: PuzzleState, status_msg: String = "", status_col: Color = Color(0.96, 0.91, 0.81)) -> Dictionary:
	var valves: Array = st.get_flag("c20_valves", [0, 0, 0])
	var g: Array[float] = _c20_gauges(valves)
	var targets: Array[float] = [10.0, 7.0, 9.0]
	var gauges: Array[Dictionary] = []
	for i: int in range(3):
		var cur_v: int = int(round(g[i]))
		var tgt_v: int = int(targets[i])
		gauges.append({"label": "Gauge %d" % (i + 1), "value": "%d bar" % cur_v, "target": "%d bar" % tgt_v, "ok": cur_v == tgt_v})
	return {
		"mode": "dials",
		"title": "Boiler Pressure Manifold",
		"subtitle": "Balance Valves 1-3 until Gauges read 10, 7, and 9 bar.",
		"gauges": gauges,
		"dials": [
			{"label": "Valve 1 (G1+2, G2+1)", "value": int(valves[0]), "display": str(int(valves[0]))},
			{"label": "Valve 2 (G2+1, G3+1)", "value": int(valves[1]), "display": str(int(valves[1]))},
			{"label": "Valve 3 (G3+2)", "value": int(valves[2]), "display": str(int(valves[2]))},
		],
		"submit_label": "Activate Main Boiler",
		"status": status_msg,
		"status_color": status_col,
	}


static func _c20_modal(action_id: String, payload: Dictionary, puzzle_ctrl: PuzzleController, hud: HUDController) -> void:
	var valves: Array = (puzzle_ctrl.state.get_flag("c20_valves", [0, 0, 0]) as Array).duplicate()
	if action_id == "dial_step":
		var idx: int = int(payload.get("index", 0))
		valves[idx] = clampi(int(valves[idx]) + int(payload.get("delta", 1)), 0, 5)
		puzzle_ctrl.apply_action(PuzzleAction.set_flag("c20_valves", valves))
		hud.update_puzzle_modal(_c20_modal_cfg(puzzle_ctrl.state))
	elif action_id == "dial_submit":
		var g: Array[float] = _c20_gauges(valves)
		if CarriagePuzzleEvaluators.all_gauges_in_range(g, [10.0, 7.0, 9.0], 0.1):
			puzzle_ctrl.apply_action(PuzzleAction.set_flag("c20_done", true))
			puzzle_ctrl.apply_action(PuzzleAction.unlock("exit_door"))
			AudioManager.play_unlock()
			hud.hide_puzzle_modal()
			hud.show_toast("Boiler at full operating pressure — exit unlocked!", 3.0)
			hud.set_objective("Step through the boiler room exit.")
		else:
			AudioManager.play_error()
			hud.update_puzzle_modal(_c20_modal_cfg(puzzle_ctrl.state, "Pressure out of range! Target: 10 / 7 / 9 bar.", Color(0.96, 0.36, 0.30)))


# --- CARRIAGE 21: THE PRINTING ROOM ---
static func _c21_interact(id: String, io: InteractableObject, obj_state: Dictionary, puzzle_ctrl: PuzzleController, hud: HUDController) -> bool:
	var st: PuzzleState = puzzle_ctrl.state
	if id.begins_with("block_"):
		if not bool(obj_state.get("interacted", false)):
			puzzle_ctrl.apply_action(PuzzleAction.interact(id))
			var count: int = int(st.get_flag("c21_blocks", 0)) + 1
			puzzle_ctrl.apply_action(PuzzleAction.set_flag("c21_blocks", count))
			AudioManager.play_interact()
			hud.show_toast("Found Letter Block '%s' (%d/5)." % [str(obj_state.get("letter", "")), count], 2.4)
			if count >= 5:
				hud.set_objective("Arrange the letter blocks on the Printing Press.")
		else:
			hud.show_inspect(io.display_name, io.description, "ticket")
		return true

	if id == "printing_press":
		if int(st.get_flag("c21_blocks", 0)) < 5:
			hud.show_inspect("Vintage Printing Press", "Five brass letter slots sit empty in the chase. Find all 5 letter blocks (%d/5 found)." % int(st.get_flag("c21_blocks", 0)), "ticket")
			return true
		if bool(st.get_flag("c21_printed", false)):
			hud.show_inspect("Printing Press", "Printed Express Ticket code: 5821. Enter it at the Exit Door.", "ticket")
			return true
		puzzle_ctrl.apply_action(PuzzleAction.set_flag("c21_modal", "press"))
		hud.show_puzzle_modal(_c21_press_cfg(st))
		return true

	if id == "exit_door":
		if bool(obj_state.get("unlocked", false)):
			return false
		if not bool(st.get_flag("c21_printed", false)):
			hud.show_inspect("Ticket-Locked Exit Door", "A brass ticket keypad guards the door. Print the Express Ticket at the Printing Press first.", "door")
			return true
		puzzle_ctrl.apply_action(PuzzleAction.set_flag("c21_modal", "door"))
		hud.show_puzzle_modal(_c21_door_cfg(st))
		return true
	return false


static func _c21_press_cfg(st: PuzzleState, status_msg: String = "", status_col: Color = Color(0.96, 0.91, 0.81)) -> Dictionary:
	return {
		"mode": "keypad",
		"title": "Printing Press Type Chase",
		"subtitle": "Arrange the 5 recovered letter blocks to complete the headline on the Proof Sheet.",
		"slots": 5,
		"options": ["A", "E", "M", "S", "T"],
		"current": st.get_flag("c21_letters", ["A", "A", "A", "A", "A"]),
		"status": status_msg,
		"status_color": status_col,
		"submit_label": "Print Express Ticket",
	}


static func _c21_door_cfg(st: PuzzleState, status_msg: String = "", status_col: Color = Color(0.96, 0.91, 0.81)) -> Dictionary:
	return {
		"mode": "keypad",
		"title": "Exit Door Ticket Keypad",
		"subtitle": "Enter the 4-digit code printed on the Express Ticket.",
		"slots": 4,
		"options": ["0", "1", "2", "3", "4", "5", "6", "7", "8", "9"],
		"current": st.get_flag("c21_code", ["0", "0", "0", "0"]),
		"status": status_msg,
		"status_color": status_col,
		"submit_label": "Unlock Door",
	}


static func _c21_modal(action_id: String, payload: Dictionary, puzzle_ctrl: PuzzleController, hud: HUDController) -> void:
	var st: PuzzleState = puzzle_ctrl.state
	var which: String = str(st.get_flag("c21_modal", "press"))
	if which == "press":
		var opts: Array[String] = ["A", "E", "M", "S", "T"]
		var cur: Array = (st.get_flag("c21_letters", ["A", "A", "A", "A", "A"]) as Array).duplicate()
		if action_id == "keypad_step":
			var idx: int = int(payload.get("index", 0))
			var ci: int = maxi(0, opts.find(str(cur[idx])))
			cur[idx] = opts[posmod(ci + int(payload.get("delta", 1)), opts.size())]
			puzzle_ctrl.apply_action(PuzzleAction.set_flag("c21_letters", cur))
			hud.update_puzzle_modal(_c21_press_cfg(puzzle_ctrl.state))
		elif action_id == "keypad_submit":
			if CarriagePuzzleEvaluators.matches_sequence(cur, ["S", "T", "E", "A", "M"]):
				puzzle_ctrl.apply_action(PuzzleAction.set_flag("c21_printed", true))
				puzzle_ctrl.apply_action(PuzzleAction.pickup_item("ticket_stamped", "printing_press"))
				AudioManager.play_machine()
				hud.hide_puzzle_modal()
				hud.show_toast("Printed Express Ticket! Stamped Exit Code: 5821.", 3.2)
				hud.set_objective("Enter 5821 on the Exit Door keypad.")
			else:
				AudioManager.play_error()
				hud.update_puzzle_modal(_c21_press_cfg(st, "Garbled proof! Check the Proof Sheet clue (STEAM).", Color(0.96, 0.36, 0.30)))
	else:
		var code: Array = (st.get_flag("c21_code", ["0", "0", "0", "0"]) as Array).duplicate()
		if action_id == "keypad_step":
			var idx: int = int(payload.get("index", 0))
			code[idx] = str(posmod(int(code[idx]) + int(payload.get("delta", 1)), 10))
			puzzle_ctrl.apply_action(PuzzleAction.set_flag("c21_code", code))
			hud.update_puzzle_modal(_c21_door_cfg(puzzle_ctrl.state))
		elif action_id == "keypad_submit":
			if CarriagePuzzleEvaluators.matches_sequence(code, ["5", "8", "2", "1"]):
				puzzle_ctrl.apply_action(PuzzleAction.unlock("exit_door"))
				AudioManager.play_unlock()
				hud.hide_puzzle_modal()
				hud.show_toast("Ticket code accepted — exit unlocked!", 2.8)
				hud.set_objective("Step through the unlocked exit.")
			else:
				AudioManager.play_error()
				hud.update_puzzle_modal(_c21_door_cfg(st, "Incorrect code. Print the ticket at the Printing Press.", Color(0.96, 0.36, 0.30)))


# --- CARRIAGE 22: THE SIGNAL ROOM ---
static func _c22_interact(id: String, _io: InteractableObject, puzzle_ctrl: PuzzleController, hud: HUDController) -> bool:
	if id == "signal_console":
		if bool(puzzle_ctrl.state.get_flag("c22_done", false)):
			hud.show_inspect("Signal Routing Board", "Signal sequence ON - OFF - OFF - ON active.", "fuse_box")
			return true
		hud.show_puzzle_modal(_c22_modal_cfg(puzzle_ctrl.state))
		return true
	return false


static func _c22_eval(switches: Array) -> Dictionary:
	var coupling: Array = [[0, 1], [1, 2], [2, 3], [0, 2]]
	return CarriagePuzzleEvaluators.evaluate_coupled_lamps(
		switches,
		coupling,
		[false, false, false, false],
		[true, false, false, true]
	)


static func _c22_modal_cfg(st: PuzzleState, status_msg: String = "", status_col: Color = Color(0.96, 0.91, 0.81)) -> Dictionary:
	var switches: Array = st.get_flag("c22_sw", [false, false, false, false])
	var res: Dictionary = _c22_eval(switches)
	return {
		"mode": "switches",
		"title": "Interconnected Signal Matrix",
		"subtitle": "Set Signal Lamps to match the Route Map: [ON, OFF, OFF, ON].",
		"lamps": res["lamps"],
		"target_lamps": [true, false, false, true],
		"switches": switches,
		"status": status_msg,
		"status_color": status_col,
	}


static func _c22_modal(action_id: String, payload: Dictionary, puzzle_ctrl: PuzzleController, hud: HUDController, extra: Dictionary) -> void:
	if action_id != "toggle_switch":
		return
	var switches: Array = (puzzle_ctrl.state.get_flag("c22_sw", [false, false, false, false]) as Array).duplicate()
	var idx: int = int(payload.get("index", 0))
	switches[idx] = not bool(switches[idx])
	puzzle_ctrl.apply_action(PuzzleAction.set_flag("c22_sw", switches))
	var res: Dictionary = _c22_eval(switches)
	var lamps: Array = res["lamps"]
	for li: int in range(4):
		var b := extra.get("signal_bulb_%d" % li) as MeshInstance3D
		if b != null and b.material_override is StandardMaterial3D:
			var sm := b.material_override as StandardMaterial3D
			var col: Color = Color(0.28, 0.92, 0.42) if bool(lamps[li]) else Color(0.85, 0.22, 0.18)
			sm.albedo_color = col
			sm.emission = col
	if bool(res["solved"]):
		puzzle_ctrl.apply_action(PuzzleAction.set_flag("c22_done", true))
		puzzle_ctrl.apply_action(PuzzleAction.unlock("exit_door"))
		AudioManager.play_unlock()
		hud.hide_puzzle_modal()
		hud.show_toast("Signal route matched — carriage exit unlocked!", 3.0)
		hud.set_objective("Step through the unlocked signal exit.")
	else:
		hud.update_puzzle_modal(_c22_modal_cfg(puzzle_ctrl.state))


# --- CARRIAGE 23: THE COLD STORAGE ---
static func _c23_interact(id: String, _io: InteractableObject, sel: String, puzzle_ctrl: PuzzleController, hud: HUDController) -> bool:
	var st: PuzzleState = puzzle_ctrl.state
	if id == "cooling_unit":
		if bool(st.get_flag("c23_done", false)):
			hud.show_inspect("Cooling Manifold", "Compartments stabilized; waste heat thawed the frozen exit lock.", "cold_storage")
			return true
		var pipes: int = int(st.get_flag("c23_pipes", 0))
		if pipes < 2:
			if sel in ["pipe_1", "pipe_2"]:
				puzzle_ctrl.apply_action(PuzzleAction.use_item(sel, id, true))
				pipes += 1
				puzzle_ctrl.apply_action(PuzzleAction.set_flag("c23_pipes", pipes))
				AudioManager.play_interact()
				hud.show_toast("Connected coolant pipe %d/2!" % pipes, 2.4)
				if pipes == 2:
					hud.show_puzzle_modal(_c23_modal_cfg(puzzle_ctrl.state))
			else:
				var msg: String = "Two copper coolant pipes are missing from the refrigeration header (%d/2 installed)." % pipes
				if st.has_item("pipe_1") or st.has_item("pipe_2"):
					msg += "\n\nSelect a Copper Coolant Pipe in your inventory to attach it."
				hud.show_inspect("Broken Cooling Unit", msg, "cold_storage")
			return true
		hud.show_puzzle_modal(_c23_modal_cfg(st))
		return true
	return false


static func _c23_temps(valves: Array) -> Array[float]:
	return [
		-6.0 - 4.0 * float(valves[0]),
		5.0 - 5.0 * float(valves[1]),
		10.0 - 4.0 * float(valves[2]),
	]


static func _c23_modal_cfg(st: PuzzleState, status_msg: String = "", status_col: Color = Color(0.96, 0.91, 0.81)) -> Dictionary:
	var valves: Array = st.get_flag("c23_valves", [0, 0, 0])
	var temps: Array[float] = _c23_temps(valves)
	var targets: Array[float] = [-18.0, -5.0, 2.0]
	var gauges: Array[Dictionary] = []
	for i: int in range(3):
		var cur_t: int = int(round(temps[i]))
		var tgt_t: int = int(targets[i])
		gauges.append({"label": "Vault %d" % (i + 1), "value": "%d°C" % cur_t, "target": "%d°C" % tgt_t, "ok": cur_t == tgt_t})
	return {
		"mode": "dials",
		"title": "Refrigeration Coolant Valves",
		"subtitle": "Balance the three cold compartments to -18°C, -5°C, and +2°C to redirect defrost heat.",
		"gauges": gauges,
		"dials": [
			{"label": "Vault 1 Valve", "value": int(valves[0]), "display": "Lvl %d" % int(valves[0])},
			{"label": "Vault 2 Valve", "value": int(valves[1]), "display": "Lvl %d" % int(valves[1])},
			{"label": "Vault 3 Valve", "value": int(valves[2]), "display": "Lvl %d" % int(valves[2])},
		],
		"submit_label": "Engage Thermal Cycle",
		"status": status_msg,
		"status_color": status_col,
	}


static func _c23_modal(action_id: String, payload: Dictionary, puzzle_ctrl: PuzzleController, hud: HUDController, extra: Dictionary) -> void:
	var valves: Array = (puzzle_ctrl.state.get_flag("c23_valves", [0, 0, 0]) as Array).duplicate()
	if action_id == "dial_step":
		var idx: int = int(payload.get("index", 0))
		valves[idx] = clampi(int(valves[idx]) + int(payload.get("delta", 1)), 0, 5)
		puzzle_ctrl.apply_action(PuzzleAction.set_flag("c23_valves", valves))
		hud.update_puzzle_modal(_c23_modal_cfg(puzzle_ctrl.state))
	elif action_id == "dial_submit":
		var temps: Array[float] = _c23_temps(valves)
		if CarriagePuzzleEvaluators.all_gauges_in_range(temps, [-18.0, -5.0, 2.0], 0.1):
			puzzle_ctrl.apply_action(PuzzleAction.set_flag("c23_done", true))
			puzzle_ctrl.apply_action(PuzzleAction.unlock("exit_door"))
			var ice := extra.get("frozen_lock_ice") as Node3D
			if ice != null:
				ice.visible = false
			AudioManager.play_unlock()
			hud.hide_puzzle_modal()
			hud.show_toast("Waste heat melts the ice off the exit lock!", 3.0)
			hud.set_objective("Step through the thawed exit door.")
		else:
			AudioManager.play_error()
			hud.update_puzzle_modal(_c23_modal_cfg(puzzle_ctrl.state, "Temperatures unbalanced! Target: -18°C / -5°C / +2°C.", Color(0.96, 0.36, 0.30)))


# --- CARRIAGE 24: THE ART GALLERY ---
static func _c24_interact(id: String, io: InteractableObject, obj_state: Dictionary, puzzle_ctrl: PuzzleController, hud: HUDController) -> bool:
	var st: PuzzleState = puzzle_ctrl.state
	if id.begins_with("pfrag_"):
		if not bool(obj_state.get("interacted", false)):
			puzzle_ctrl.apply_action(PuzzleAction.interact(id))
			var cnt: int = int(st.get_flag("c24_frags", 0)) + 1
			puzzle_ctrl.apply_action(PuzzleAction.set_flag("c24_frags", cnt))
			AudioManager.play_interact()
			hud.show_toast("Recovered Painting Fragment (%d/6)." % cnt, 2.2)
		else:
			hud.show_inspect(io.display_name, io.description, "photo_frame")
		return true

	if id in ["easel_1", "easel_2", "easel_3"]:
		var e_idx: int = int(id.substr(6, 1)) - 1
		var restored: Array = (st.get_flag("c24_easels", [false, false, false]) as Array).duplicate()
		if bool(restored[e_idx]):
			var sym: String = ["CHALICE", "FEATHER", "CROWN"][e_idx]
			hud.show_inspect(io.display_name, "Painting restored! Revealed golden motif: %s." % sym, "photo_frame")
			return true
		var cnt: int = int(st.get_flag("c24_frags", 0))
		if cnt < (e_idx + 1) * 2 and cnt < 6:
			hud.show_inspect(io.display_name, "Missing canvas fragments! Keep searching drawers and behind sofas (%d/6 found)." % cnt, "photo_frame")
			return true
		restored[e_idx] = true
		puzzle_ctrl.apply_action(PuzzleAction.set_flag("c24_easels", restored))
		var sym2: String = ["CHALICE", "FEATHER", "CROWN"][e_idx]
		AudioManager.play_interact()
		hud.show_toast("Restored Painting %d — reveals symbol: %s!" % [e_idx + 1, sym2], 2.8)
		return true

	if id == "gallery_vault":
		if bool(obj_state.get("unlocked", false)):
			hud.show_inspect("Hidden Gallery Display", "You already retrieved the Gallery Key.", "cabinet")
			return true
		hud.show_puzzle_modal(_c24_modal_cfg(st))
		return true
	return false


static func _c24_modal_cfg(st: PuzzleState, status_msg: String = "", status_col: Color = Color(0.96, 0.91, 0.81)) -> Dictionary:
	return {
		"mode": "keypad",
		"title": "Hidden Gallery Display",
		"subtitle": "Order the 3 painting symbols from Dawn to Midnight (Curator's Plaque).",
		"slots": 3,
		"options": ["CRWN", "CHAL", "FETH", "STAR"],
		"current": st.get_flag("c24_syms", ["STAR", "STAR", "STAR"]),
		"status": status_msg,
		"status_color": status_col,
		"submit_label": "Open Display",
	}


static func _c24_modal(action_id: String, payload: Dictionary, puzzle_ctrl: PuzzleController, hud: HUDController) -> void:
	var opts: Array[String] = ["CRWN", "CHAL", "FETH", "STAR"]
	var cur: Array = (puzzle_ctrl.state.get_flag("c24_syms", ["STAR", "STAR", "STAR"]) as Array).duplicate()
	if action_id == "keypad_step":
		var idx: int = int(payload.get("index", 0))
		var ci: int = maxi(0, opts.find(str(cur[idx])))
		cur[idx] = opts[posmod(ci + int(payload.get("delta", 1)), opts.size())]
		puzzle_ctrl.apply_action(PuzzleAction.set_flag("c24_syms", cur))
		hud.update_puzzle_modal(_c24_modal_cfg(puzzle_ctrl.state))
	elif action_id == "keypad_submit":
		if CarriagePuzzleEvaluators.matches_sequence(cur, ["CRWN", "CHAL", "FETH"]):
			puzzle_ctrl.apply_action(PuzzleAction.unlock("gallery_vault"))
			puzzle_ctrl.apply_action(PuzzleAction.pickup_item("gallery_key", "gallery_vault"))
			puzzle_ctrl.apply_action(PuzzleAction.select_item("gallery_key"))
			AudioManager.play_unlock()
			hud.hide_puzzle_modal()
			hud.show_toast("Gallery display opens — retrieved the Gallery Key!", 3.0)
			hud.set_objective("Unlock the exit door with the Gallery Key.")
		else:
			AudioManager.play_error()
			hud.update_puzzle_modal(_c24_modal_cfg(puzzle_ctrl.state, "Wrong symbol order! Restore all 3 paintings & check Curator's Plaque.", Color(0.96, 0.36, 0.30)))


# --- CARRIAGE 25: THE LABORATORY ---
static func _c25_interact(id: String, _io: InteractableObject, _obj_state: Dictionary, puzzle_ctrl: PuzzleController, hud: HUDController) -> bool:
	if id == "lab_bench":
		if bool(puzzle_ctrl.state.get_flag("c25_done", false)):
			hud.show_inspect("Reaction Chamber", "The pressurized compartment popped open cleanly.", "flask_a")
			return true
		hud.show_puzzle_modal(_c25_modal_cfg(puzzle_ctrl.state))
		return true
	return false


static func _c25_modal_cfg(st: PuzzleState, status_msg: String = "", status_col: Color = Color(0.96, 0.91, 0.81)) -> Dictionary:
	var mix: Array = st.get_flag("c25_mix", [])
	var seq_txt: String = " -> ".join(PackedStringArray(mix)) if not mix.is_empty() else "(empty)"
	return {
		"mode": "assembly",
		"title": "Pressurized Reaction Chamber",
		"subtitle": "Add the 3 safe reagents per the Lab Notebook formula. Current: " + seq_txt,
		"columns": 2,
		"slots": [
			{"id": "Amber", "label": "Amber Catalyst", "variant": "neutral", "action": "add_comp", "w": 220, "h": 48},
			{"id": "Crimson", "label": "Crimson Salt", "variant": "neutral", "action": "add_comp", "w": 220, "h": 48},
			{"id": "Ether", "label": "Emerald Ether", "variant": "neutral", "action": "add_comp", "w": 220, "h": 48},
			{"id": "Cobalt", "label": "Cobalt Reagent", "variant": "neutral", "action": "add_comp", "w": 220, "h": 48},
		],
		"actions": [
			{"label": "Clear Flask", "action": "clear_mix", "variant": "neutral"},
			{"label": "Ignite Reaction", "action": "ignite", "variant": "primary"},
		],
		"status": status_msg,
		"status_color": status_col,
	}


static func _c25_modal(action_id: String, payload: Dictionary, puzzle_ctrl: PuzzleController, hud: HUDController) -> void:
	var st: PuzzleState = puzzle_ctrl.state
	if action_id == "clear_mix":
		puzzle_ctrl.apply_action(PuzzleAction.set_flag("c25_mix", []))
		hud.update_puzzle_modal(_c25_modal_cfg(puzzle_ctrl.state))
	elif action_id == "add_comp":
		var mix: Array = (st.get_flag("c25_mix", []) as Array).duplicate()
		var cid: String = str(payload.get("id", ""))
		if mix.size() < 4:
			mix.append(cid)
			puzzle_ctrl.apply_action(PuzzleAction.set_flag("c25_mix", mix))
		hud.update_puzzle_modal(_c25_modal_cfg(puzzle_ctrl.state))
	elif action_id == "ignite":
		var mix2: Array = st.get_flag("c25_mix", [])
		if CarriagePuzzleEvaluators.matches_sequence(mix2, ["Ether", "Cobalt", "Amber"]):
			puzzle_ctrl.apply_action(PuzzleAction.set_flag("c25_done", true))
			puzzle_ctrl.apply_action(PuzzleAction.pickup_item("lab_key", "lab_bench"))
			puzzle_ctrl.apply_action(PuzzleAction.select_item("lab_key"))
			AudioManager.play_unlock()
			hud.hide_puzzle_modal()
			hud.show_toast("Controlled reaction forces open the sealed hatch — found Lab Key!", 3.0)
			hud.set_objective("Unlock the exit door with the Lab Key.")
		else:
			puzzle_ctrl.apply_action(PuzzleAction.set_flag("c25_mix", []))
			AudioManager.play_error()
			hud.update_puzzle_modal(_c25_modal_cfg(puzzle_ctrl.state, "Reaction fizzled! Check boiling points in the Lab Notebook.", Color(0.96, 0.36, 0.30)))


# --- CARRIAGE 26: THE PASSENGER CABIN (FIVE LOCKS) ---
static func _c26_interact(id: String, _io: InteractableObject, obj_state: Dictionary, puzzle_ctrl: PuzzleController, hud: HUDController) -> bool:
	var st: PuzzleState = puzzle_ctrl.state
	if id in ["lock_1", "lock_2", "lock_3", "lock_4", "lock_5"]:
		var l_idx: int = int(id.substr(5, 1)) - 1
		var solved: Array = st.get_flag("c26_solved", [false, false, false, false, false])
		var clues: Array[String] = ["A = 4", "B = 1", "C = 9", "D = 2", "E = 7"]
		if bool(solved[l_idx]):
			hud.show_inspect("Unlocked Compartment %d" % (l_idx + 1), "Inside is stamped clue: " + clues[l_idx], "cabinet")
			return true
		puzzle_ctrl.apply_action(PuzzleAction.set_flag("c26_active", id))
		hud.show_puzzle_modal(_c26_lock_cfg(st, l_idx))
		return true

	if id == "exit_door":
		if bool(obj_state.get("unlocked", false)):
			return false
		puzzle_ctrl.apply_action(PuzzleAction.set_flag("c26_active", "exit_door"))
		hud.show_puzzle_modal(_c26_door_cfg(st))
		return true
	return false


static func _c26_lock_cfg(st: PuzzleState, l_idx: int, status_msg: String = "", status_col: Color = Color(0.96, 0.91, 0.81)) -> Dictionary:
	match l_idx:
		0:
			return {
				"mode": "keypad",
				"title": "Lock 1: Brass Drawer",
				"subtitle": "Two digits: First is 3, and their sum equals 7.",
				"slots": 2, "options": ["0", "1", "2", "3", "4", "5", "6", "7", "8", "9"],
				"current": st.get_flag("c26_sub_0", ["0", "0"]),
				"status": status_msg, "status_color": status_col, "submit_label": "Open Drawer",
			}
		1:
			return {
				"mode": "wiring",
				"title": "Lock 2: Wall Safe Circuit",
				"subtitle": "Bridge safe latch terminals: Red -> LIVE, Blue -> COIL.",
				"sources": [{"id": "Red", "label": "Red"}, {"id": "Blue", "label": "Blue"}],
				"targets": [{"id": "LIVE", "label": "LIVE"}, {"id": "COIL", "label": "COIL"}],
				"connections": st.get_flag("c26_sub_1_w", {}), "selected_src": str(st.get_flag("c26_sub_1_sel", "")),
				"fuse_ok": true, "has_spare_fuse": false, "status": status_msg, "status_color": status_col, "submit_label": "Trip Safe Solenoid",
			}
		2:
			var cl: Array = st.get_flag("c26_sub_2", [12, 0])
			return {
				"mode": "dials",
				"title": "Lock 3: Cabin Trunk Chronometer",
				"subtitle": "Set the miniature clock dial to Quarter Past Three (03:15).",
				"dials": [
					{"label": "Hour", "value": int(cl[0]), "display": "%02d" % int(cl[0])},
					{"label": "Minute", "value": int(cl[1]), "display": "%02d" % int(cl[1])},
				],
				"submit_label": "Unlatch Trunk", "status": status_msg, "status_color": status_col,
			}
		3:
			var sw: Array = st.get_flag("c26_sub_3", [false, false])
			var res: Dictionary = CarriagePuzzleEvaluators.evaluate_coupled_lamps(sw, [[0, 1], [1]], [false, false], [true, true])
			return {
				"mode": "switches",
				"title": "Lock 4: Coupled Jewel Box",
				"subtitle": "Flip switches until both Latch Pins read ON (Sw1 toggles both, Sw2 toggles Pin 2).",
				"lamps": res["lamps"], "target_lamps": [true, true], "switches": sw,
				"status": status_msg, "status_color": status_col,
			}
		_:
			return {
				"mode": "keypad",
				"title": "Lock 5: Writing Desk",
				"subtitle": "Two identical digits whose product equals 16.",
				"slots": 2, "options": ["0", "1", "2", "3", "4", "5", "6", "7", "8", "9"],
				"current": st.get_flag("c26_sub_4", ["0", "0"]),
				"status": status_msg, "status_color": status_col, "submit_label": "Open Desk",
			}


static func _c26_door_cfg(st: PuzzleState, status_msg: String = "", status_col: Color = Color(0.96, 0.91, 0.81)) -> Dictionary:
	return {
		"mode": "keypad",
		"title": "Central Cabin Five-Lock Door",
		"subtitle": "Order the 5 clues per the Wall Combination Diagram on the desk.",
		"slots": 5,
		"options": ["0", "1", "2", "3", "4", "5", "6", "7", "8", "9"],
		"current": st.get_flag("c26_door_code", ["0", "0", "0", "0", "0"]),
		"status": status_msg,
		"status_color": status_col,
		"submit_label": "Unlock Central Door",
	}


static func _c26_modal(action_id: String, payload: Dictionary, puzzle_ctrl: PuzzleController, hud: HUDController) -> void:
	var st: PuzzleState = puzzle_ctrl.state
	var active: String = str(st.get_flag("c26_active", "exit_door"))
	if active == "exit_door":
		var code: Array = (st.get_flag("c26_door_code", ["0", "0", "0", "0", "0"]) as Array).duplicate()
		if action_id == "keypad_step":
			var idx: int = int(payload.get("index", 0))
			code[idx] = str(posmod(int(code[idx]) + int(payload.get("delta", 1)), 10))
			puzzle_ctrl.apply_action(PuzzleAction.set_flag("c26_door_code", code))
			hud.update_puzzle_modal(_c26_door_cfg(puzzle_ctrl.state))
		elif action_id == "keypad_submit":
			if CarriagePuzzleEvaluators.matches_sequence(code, ["9", "4", "7", "1", "2"]):
				puzzle_ctrl.apply_action(PuzzleAction.unlock("exit_door"))
				AudioManager.play_unlock()
				hud.hide_puzzle_modal()
				hud.show_toast("All five tumblers align — Central Cabin Door unlocked!", 3.0)
				hud.set_objective("Step through the central cabin exit.")
			else:
				AudioManager.play_error()
				hud.update_puzzle_modal(_c26_door_cfg(st, "Incorrect 5-digit sequence! Check the Wall Diagram & all 5 locks.", Color(0.96, 0.36, 0.30)))
	else:
		var l_idx: int = int(active.substr(5, 1)) - 1
		var clues: Array[String] = ["A = 4", "B = 1", "C = 9", "D = 2", "E = 7"]
		var finish_lock := func() -> void:
			var solved: Array = (puzzle_ctrl.state.get_flag("c26_solved", [false, false, false, false, false]) as Array).duplicate()
			solved[l_idx] = true
			puzzle_ctrl.apply_action(PuzzleAction.set_flag("c26_solved", solved))
			AudioManager.play_unlock()
			hud.hide_puzzle_modal()
			hud.show_toast("Compartment %d opened! Clue: %s" % [l_idx + 1, clues[l_idx]], 3.0)

		match l_idx:
			0, 4:
				var key_flag: String = "c26_sub_%d" % l_idx
				var sub: Array = (st.get_flag(key_flag, ["0", "0"]) as Array).duplicate()
				if action_id == "keypad_step":
					var idx: int = int(payload.get("index", 0))
					sub[idx] = str(posmod(int(sub[idx]) + int(payload.get("delta", 1)), 10))
					puzzle_ctrl.apply_action(PuzzleAction.set_flag(key_flag, sub))
					hud.update_puzzle_modal(_c26_lock_cfg(puzzle_ctrl.state, l_idx))
				elif action_id == "keypad_submit":
					var exp: Array = ["3", "4"] if l_idx == 0 else ["4", "4"]
					if CarriagePuzzleEvaluators.matches_sequence(sub, exp):
						finish_lock.call()
					else:
						AudioManager.play_error()
						hud.update_puzzle_modal(_c26_lock_cfg(st, l_idx, "Lock jammed — check the clue above.", Color(0.96, 0.36, 0.30)))
			1:
				var conns: Dictionary = (st.get_flag("c26_sub_1_w", {}) as Dictionary).duplicate()
				if action_id == "wire_select_src":
					puzzle_ctrl.apply_action(PuzzleAction.set_flag("c26_sub_1_sel", str(payload.get("id", ""))))
					hud.update_puzzle_modal(_c26_lock_cfg(puzzle_ctrl.state, l_idx))
				elif action_id == "wire_connect_dst":
					var src: String = str(st.get_flag("c26_sub_1_sel", ""))
					if not src.is_empty():
						conns[src] = str(payload.get("id", ""))
						puzzle_ctrl.apply_action(PuzzleAction.set_flag("c26_sub_1_w", conns))
						puzzle_ctrl.apply_action(PuzzleAction.set_flag("c26_sub_1_sel", ""))
						hud.update_puzzle_modal(_c26_lock_cfg(puzzle_ctrl.state, l_idx))
				elif action_id == "wire_clear":
					puzzle_ctrl.apply_action(PuzzleAction.set_flag("c26_sub_1_w", {}))
					puzzle_ctrl.apply_action(PuzzleAction.set_flag("c26_sub_1_sel", ""))
					hud.update_puzzle_modal(_c26_lock_cfg(puzzle_ctrl.state, l_idx))
				elif action_id == "wire_submit":
					var res: Dictionary = CarriagePuzzleEvaluators.evaluate_wiring(conns, {"Red": "LIVE", "Blue": "COIL"})
					if bool(res["complete"]):
						finish_lock.call()
					else:
						AudioManager.play_error()
						hud.update_puzzle_modal(_c26_lock_cfg(st, l_idx, "Wiring mismatch.", Color(0.96, 0.36, 0.30)))
			2:
				var cl: Array = (st.get_flag("c26_sub_2", [12, 0]) as Array).duplicate()
				if action_id == "dial_step":
					var di: int = int(payload.get("index", 0))
					var dlt: int = int(payload.get("delta", 1))
					if di == 0:
						cl[0] = posmod(int(cl[0]) - 1 + dlt, 12) + 1
					else:
						cl[1] = posmod(int(cl[1]) + dlt * 15, 60)
					puzzle_ctrl.apply_action(PuzzleAction.set_flag("c26_sub_2", cl))
					hud.update_puzzle_modal(_c26_lock_cfg(puzzle_ctrl.state, l_idx))
				elif action_id == "dial_submit":
					if int(cl[0]) == 3 and int(cl[1]) == 15:
						finish_lock.call()
					else:
						AudioManager.play_error()
						hud.update_puzzle_modal(_c26_lock_cfg(st, l_idx, "Set chronometer to 03:15.", Color(0.96, 0.36, 0.30)))
			3:
				if action_id == "toggle_switch":
					var sw: Array = (st.get_flag("c26_sub_3", [false, false]) as Array).duplicate()
					var si: int = int(payload.get("index", 0))
					sw[si] = not bool(sw[si])
					puzzle_ctrl.apply_action(PuzzleAction.set_flag("c26_sub_3", sw))
					var res2: Dictionary = CarriagePuzzleEvaluators.evaluate_coupled_lamps(sw, [[0, 1], [1]], [false, false], [true, true])
					if bool(res2["solved"]):
						finish_lock.call()
					else:
						hud.update_puzzle_modal(_c26_lock_cfg(puzzle_ctrl.state, l_idx))


# --- CARRIAGE 27: THE MECHANICAL CARRIAGE (CHAIN REACTION) ---
static func _c27_interact(id: String, _io: InteractableObject, sel: String, puzzle_ctrl: PuzzleController, hud: HUDController, _objects_by_id: Dictionary, _host: Node) -> bool:
	var st: PuzzleState = puzzle_ctrl.state
	if id == "reset_lever":
		puzzle_ctrl.apply_action(PuzzleAction.set_flag("c27_step", 0))
		puzzle_ctrl.apply_action(PuzzleAction.set_flag("c27_jammed", false))
		AudioManager.play_machine()
		hud.show_toast("Chain reaction mechanism rewound and reset!", 2.4)
		return true

	if id in ["stage_1", "stage_2", "stage_3", "stage_4"]:
		if bool(st.get_flag("c27_done", false)):
			hud.show_inspect("Active Chain Reaction", "All four stages engaged cleanly, holding the exit open.", "lever")
			return true
		if bool(st.get_flag("c27_jammed", false)):
			AudioManager.play_error()
			hud.show_toast("Mechanism jammed from out-of-order trigger! Pull the Reset Lever first.", 2.6)
			return true

		var s_num: int = int(id.substr(6, 1))
		var cur_step: int = int(st.get_flag("c27_step", 0))
		if s_num == 2 and not bool(st.get_flag("c27_weight_loaded", false)):
			if sel == "heavy_weight":
				puzzle_ctrl.apply_action(PuzzleAction.use_item("heavy_weight", id, true))
				puzzle_ctrl.apply_action(PuzzleAction.set_flag("c27_weight_loaded", true))
				AudioManager.play_interact()
				hud.show_toast("Loaded Heavy Weight onto the Release Latch!", 2.4)
			else:
				hud.show_inspect("Weight Release Latch", "Missing its heavy brass weight! Find and select the Heavy Weight first.", "heavy_weight")
			return true
		if s_num == 3 and not bool(st.get_flag("c27_gear_loaded", false)):
			if sel == "drive_gear":
				puzzle_ctrl.apply_action(PuzzleAction.use_item("drive_gear", id, true))
				puzzle_ctrl.apply_action(PuzzleAction.set_flag("c27_gear_loaded", true))
				AudioManager.play_interact()
				hud.show_toast("Fitted Drive Gear onto Stage 3 shaft!", 2.4)
			else:
				hud.show_inspect("Gear Drive Station", "Missing its main Drive Gear! Find and select the Drive Gear first.", "gear")
			return true

		if s_num == cur_step + 1:
			puzzle_ctrl.apply_action(PuzzleAction.set_flag("c27_step", s_num))
			AudioManager.play_machine()
			if s_num == 4:
				puzzle_ctrl.apply_action(PuzzleAction.set_flag("c27_done", true))
				puzzle_ctrl.apply_action(PuzzleAction.unlock("exit_door"))
				AudioManager.play_unlock()
				hud.show_toast("Stage 4 Winding Cam engages — exit door unlocks!", 3.2)
				hud.set_objective("Step through the unlocked mechanical exit.")
			else:
				hud.show_toast("Stage %d engaged! Trigger Stage %d next." % [s_num, s_num + 1], 2.5)
		else:
			puzzle_ctrl.apply_action(PuzzleAction.set_flag("c27_jammed", true))
			AudioManager.play_error()
			hud.show_toast("Wrong sequence! Mechanism jammed — pull the Reset Lever.", 2.8)
		return true
	return false


# --- CARRIAGE 28: THE MIRROR CARRIAGE ---
static func _c28_interact(id: String, _io: InteractableObject, puzzle_ctrl: PuzzleController, hud: HUDController) -> bool:
	if id == "mirror_console":
		if bool(puzzle_ctrl.state.get_flag("c28_done", false)):
			hud.show_inspect("Optical Mirror Array", "Both light sensors are bathed in golden laser beams.", "orrery")
			return true
		hud.show_puzzle_modal(_c28_modal_cfg(puzzle_ctrl.state))
		return true
	return false


static func _c28_grid_from_state(st: PuzzleState) -> Array:
	var rots: Array = st.get_flag("c28_rots", [0, 1, 1, 0])
	var lens_in: bool = bool(st.get_flag("c28_lens", false))
	return [
		[
			{"kind": "empty", "locked": true},
			{"kind": "empty", "locked": true},
			{"kind": "mirror", "rot": int(rots[2]), "locked": false, "m": 2},
			{"kind": "empty", "locked": true},
			{"kind": "sensor", "locked": true},
		],
		[
			{"kind": "emitter", "dir": 1, "locked": true},
			{"kind": "splitter", "present": lens_in, "rot": int(rots[0]), "locked": false, "m": 0},
			{"kind": "mirror", "rot": int(rots[1]), "locked": false, "m": 1},
			{"kind": "wall", "locked": true},
			{"kind": "empty", "locked": true},
		],
		[
			{"kind": "empty", "locked": true},
			{"kind": "empty", "locked": true},
			{"kind": "empty", "locked": true},
			{"kind": "empty", "locked": true},
			{"kind": "empty", "locked": true},
		],
		[
			{"kind": "empty", "locked": true},
			{"kind": "mirror", "rot": int(rots[3]), "locked": false, "m": 3},
			{"kind": "empty", "locked": true},
			{"kind": "empty", "locked": true},
			{"kind": "sensor", "locked": true},
		],
	]


static func _c28_modal_cfg(st: PuzzleState, status_msg: String = "", status_col: Color = Color(0.96, 0.91, 0.81)) -> Dictionary:
	var grid: Array = _c28_grid_from_state(st)
	var trace: Dictionary = CarriagePuzzleEvaluators.trace_light_beams(grid, 5, 4, [Vector2i(4, 0), Vector2i(4, 3)])
	var lit_sensors: Array = trace["lit_sensors"]
	for s: Vector2i in lit_sensors:
		(grid[s.y][s.x] as Dictionary)["lit"] = true
	for seg: Dictionary in trace["segments"]:
		var to_c: Vector2i = seg["to"]
		var cell_d: Dictionary = grid[to_c.y][to_c.x] as Dictionary
		if bool(cell_d.get("present", true)):
			cell_d["lit"] = true
	return {
		"mode": "grid_route",
		"title": "Optical Mirror & Lens Grid",
		"subtitle": "Mount the Splitting Lens in the empty slot and rotate mirrors to hit BOTH GOAL sensors (%d/2 lit)." % lit_sensors.size(),
		"cols": 5,
		"rows": 4,
		"grid": grid,
		"action_label": "Activate Light Sensors",
		"status": status_msg,
		"status_color": status_col,
	}


static func _c28_modal(action_id: String, payload: Dictionary, puzzle_ctrl: PuzzleController, hud: HUDController, _objects_by_id: Dictionary) -> void:
	var st: PuzzleState = puzzle_ctrl.state
	var grid: Array = _c28_grid_from_state(st)
	if action_id == "grid_tap":
		var x: int = int(payload.get("x", 0))
		var y: int = int(payload.get("y", 0))
		var cell: Dictionary = grid[y][x] as Dictionary
		if not bool(cell.get("present", true)):
			if st.has_item("splitting_lens"):
				puzzle_ctrl.apply_action(PuzzleAction.use_item("splitting_lens", "mirror_console", true))
				puzzle_ctrl.apply_action(PuzzleAction.set_flag("c28_lens", true))
				AudioManager.play_interact()
				hud.update_puzzle_modal(_c28_modal_cfg(puzzle_ctrl.state, "Splitting Lens mounted!", Color(0.45, 0.92, 0.55)))
			else:
				AudioManager.play_error()
				hud.update_puzzle_modal(_c28_modal_cfg(st, "Find the Splitting Lens on the pedestal first!", Color(0.96, 0.65, 0.30)))
			return
		if cell.has("m"):
			var mi: int = int(cell["m"])
			var rots: Array = (st.get_flag("c28_rots", [0, 1, 1, 0]) as Array).duplicate()
			rots[mi] = posmod(int(rots[mi]) + 1, 2)
			puzzle_ctrl.apply_action(PuzzleAction.set_flag("c28_rots", rots))
			hud.update_puzzle_modal(_c28_modal_cfg(puzzle_ctrl.state))
	elif action_id == "grid_action":
		var trace: Dictionary = CarriagePuzzleEvaluators.trace_light_beams(grid, 5, 4, [Vector2i(4, 0), Vector2i(4, 3)])
		if bool(trace["all_lit"]):
			puzzle_ctrl.apply_action(PuzzleAction.set_flag("c28_done", true))
			puzzle_ctrl.apply_action(PuzzleAction.unlock("exit_door"))
			AudioManager.play_unlock()
			hud.hide_puzzle_modal()
			hud.show_toast("Both optical sensors energized simultaneously — exit unlocked!", 3.2)
			hud.set_objective("Step through the light-unlocked exit.")
		else:
			AudioManager.play_error()
			hud.update_puzzle_modal(_c28_modal_cfg(st, "Both GOAL sensors must be hit simultaneously.", Color(0.96, 0.36, 0.30)))


# --- CARRIAGE 29: THE CONTROL CENTER ---
static func _c29_interact(id: String, _io: InteractableObject, puzzle_ctrl: PuzzleController, hud: HUDController) -> bool:
	var st: PuzzleState = puzzle_ctrl.state
	if id in ["power_console", "brake_console", "nav_console", "throttle_console"]:
		if bool(st.get_flag("c29_done", false)):
			hud.show_inspect("Control Center", "Power, Braking, and Navigation are all online. Destination code 4829 active.", "fuse_box")
			return true
		puzzle_ctrl.apply_action(PuzzleAction.set_flag("c29_modal", id))
		match id:
			"power_console": hud.show_puzzle_modal(_c29_power_cfg(st))
			"brake_console": hud.show_puzzle_modal(_c29_brake_cfg(st))
			"nav_console": hud.show_puzzle_modal(_c29_nav_cfg(st))
			"throttle_console":
				if not (bool(st.get_flag("c29_power", false)) and bool(st.get_flag("c29_brake", false)) and bool(st.get_flag("c29_nav", false))):
					AudioManager.play_error()
					hud.show_inspect("Main Throttle Locked", "Restore Power, Braking, and Navigation systems before entering Destination Code.", "fuse_box")
					return true
				hud.show_puzzle_modal(_c29_throttle_cfg(st))
		return true
	return false


static func _c29_power_cfg(st: PuzzleState, msg: String = "", col: Color = Color(0.96, 0.91, 0.81)) -> Dictionary:
	return {
		"mode": "wiring", "title": "System 1: Power Bus",
		"subtitle": "Connect each subsystem lead per the Route Dispatch Sheet.",
		"sources": [{"id": "Power", "label": "Power"}, {"id": "Brake", "label": "Brake"}, {"id": "Nav", "label": "Nav"}],
		"targets": [{"id": "MAIN", "label": "MAIN"}, {"id": "24V", "label": "24V"}, {"id": "COMP", "label": "COMP"}],
		"connections": st.get_flag("c29_pconns", {}), "selected_src": str(st.get_flag("c29_psel", "")),
		"fuse_ok": true, "has_spare_fuse": false, "status": msg, "status_color": col, "submit_label": "Bring Power Online",
	}


static func _c29_brake_cfg(st: PuzzleState, msg: String = "", col: Color = Color(0.96, 0.91, 0.81)) -> Dictionary:
	var v: Array = st.get_flag("c29_bval", [0, 0])
	var g1: int = 2 + 3 * int(v[0])
	var g2: int = 3 + 2 * int(v[1])
	return {
		"mode": "dials", "title": "System 2: Pneumatic Brakes",
		"subtitle": "Set Brake Valves to 8 bar and 9 bar.",
		"gauges": [
			{"label": "Front Line", "value": "%d bar" % g1, "target": "8 bar", "ok": g1 == 8},
			{"label": "Rear Line", "value": "%d bar" % g2, "target": "9 bar", "ok": g2 == 9},
		],
		"dials": [
			{"label": "Front Valve (+3)", "value": int(v[0]), "display": str(int(v[0]))},
			{"label": "Rear Valve (+2)", "value": int(v[1]), "display": str(int(v[1]))},
		],
		"submit_label": "Pressurize Brakes", "status": msg, "status_color": col,
	}


static func _c29_nav_cfg(st: PuzzleState, msg: String = "", col: Color = Color(0.96, 0.91, 0.81)) -> Dictionary:
	return {
		"mode": "keypad", "title": "System 3: Navigation Compass",
		"subtitle": "Set the 3 Route Bearings listed on the Route Dispatch Sheet.",
		"slots": 3, "options": ["N", "E", "S", "W"],
		"current": st.get_flag("c29_nav_dirs", ["S", "S", "S"]),
		"status": msg, "status_color": col, "submit_label": "Lock Navigation",
	}


static func _c29_throttle_cfg(st: PuzzleState, msg: String = "", col: Color = Color(0.96, 0.91, 0.81)) -> Dictionary:
	return {
		"mode": "keypad", "title": "Main Locomotive Throttle",
		"subtitle": "Enter Destination Code from the Route Dispatch Sheet.",
		"slots": 4, "options": ["0", "1", "2", "3", "4", "5", "6", "7", "8", "9"],
		"current": st.get_flag("c29_code", ["0", "0", "0", "0"]),
		"status": msg, "status_color": col, "submit_label": "Engage Destination",
	}


static func _c29_modal(action_id: String, payload: Dictionary, puzzle_ctrl: PuzzleController, hud: HUDController) -> void:
	var st: PuzzleState = puzzle_ctrl.state
	var which: String = str(st.get_flag("c29_modal", "power_console"))
	match which:
		"power_console":
			var conns: Dictionary = (st.get_flag("c29_pconns", {}) as Dictionary).duplicate()
			if action_id == "wire_select_src":
				puzzle_ctrl.apply_action(PuzzleAction.set_flag("c29_psel", str(payload.get("id", ""))))
				hud.update_puzzle_modal(_c29_power_cfg(puzzle_ctrl.state))
			elif action_id == "wire_connect_dst":
				var src: String = str(st.get_flag("c29_psel", ""))
				if not src.is_empty():
					conns[src] = str(payload.get("id", ""))
					puzzle_ctrl.apply_action(PuzzleAction.set_flag("c29_pconns", conns))
					puzzle_ctrl.apply_action(PuzzleAction.set_flag("c29_psel", ""))
					hud.update_puzzle_modal(_c29_power_cfg(puzzle_ctrl.state))
			elif action_id == "wire_clear":
				puzzle_ctrl.apply_action(PuzzleAction.set_flag("c29_pconns", {}))
				puzzle_ctrl.apply_action(PuzzleAction.set_flag("c29_psel", ""))
				hud.update_puzzle_modal(_c29_power_cfg(puzzle_ctrl.state))
			elif action_id == "wire_submit":
				var res: Dictionary = CarriagePuzzleEvaluators.evaluate_wiring(conns, {"Power": "MAIN", "Brake": "24V", "Nav": "COMP"})
				if bool(res["complete"]):
					puzzle_ctrl.apply_action(PuzzleAction.set_flag("c29_power", true))
					AudioManager.play_unlock()
					hud.hide_puzzle_modal()
					hud.show_toast("Power Bus online (1/3 systems)!", 2.5)
				else:
					AudioManager.play_error()
					hud.update_puzzle_modal(_c29_power_cfg(st, "Incorrect bus wiring.", Color(0.96, 0.36, 0.30)))
		"brake_console":
			var v: Array = (st.get_flag("c29_bval", [0, 0]) as Array).duplicate()
			if action_id == "dial_step":
				var idx: int = int(payload.get("index", 0))
				v[idx] = clampi(int(v[idx]) + int(payload.get("delta", 1)), 0, 5)
				puzzle_ctrl.apply_action(PuzzleAction.set_flag("c29_bval", v))
				hud.update_puzzle_modal(_c29_brake_cfg(puzzle_ctrl.state))
			elif action_id == "dial_submit":
				if int(v[0]) == 2 and int(v[1]) == 3:
					puzzle_ctrl.apply_action(PuzzleAction.set_flag("c29_brake", true))
					AudioManager.play_unlock()
					hud.hide_puzzle_modal()
					hud.show_toast("Braking system online (2/3 systems)!", 2.5)
				else:
					AudioManager.play_error()
					hud.update_puzzle_modal(_c29_brake_cfg(st, "Target pressure: 8 bar and 9 bar.", Color(0.96, 0.36, 0.30)))
		"nav_console":
			var opts: Array[String] = ["N", "E", "S", "W"]
			var dirs: Array = (st.get_flag("c29_nav_dirs", ["S", "S", "S"]) as Array).duplicate()
			if action_id == "keypad_step":
				var idx: int = int(payload.get("index", 0))
				var ci: int = maxi(0, opts.find(str(dirs[idx])))
				dirs[idx] = opts[posmod(ci + int(payload.get("delta", 1)), 4)]
				puzzle_ctrl.apply_action(PuzzleAction.set_flag("c29_nav_dirs", dirs))
				hud.update_puzzle_modal(_c29_nav_cfg(puzzle_ctrl.state))
			elif action_id == "keypad_submit":
				if CarriagePuzzleEvaluators.matches_sequence(dirs, ["N", "E", "N"]):
					puzzle_ctrl.apply_action(PuzzleAction.set_flag("c29_nav", true))
					AudioManager.play_unlock()
					hud.hide_puzzle_modal()
					hud.show_toast("Navigation online! Enter Destination Code at the Throttle Console.", 2.8)
				else:
					AudioManager.play_error()
					hud.update_puzzle_modal(_c29_nav_cfg(st, "Check Dispatch Sheet bearings (N - E - N).", Color(0.96, 0.36, 0.30)))
		"throttle_console":
			var code: Array = (st.get_flag("c29_code", ["0", "0", "0", "0"]) as Array).duplicate()
			if action_id == "keypad_step":
				var idx: int = int(payload.get("index", 0))
				code[idx] = str(posmod(int(code[idx]) + int(payload.get("delta", 1)), 10))
				puzzle_ctrl.apply_action(PuzzleAction.set_flag("c29_code", code))
				hud.update_puzzle_modal(_c29_throttle_cfg(puzzle_ctrl.state))
			elif action_id == "keypad_submit":
				if CarriagePuzzleEvaluators.matches_sequence(code, ["4", "8", "2", "9"]):
					puzzle_ctrl.apply_action(PuzzleAction.set_flag("c29_done", true))
					puzzle_ctrl.apply_action(PuzzleAction.unlock("exit_door"))
					AudioManager.play_unlock()
					hud.hide_puzzle_modal()
					hud.show_toast("Train responds at full speed — Final Carriage unlocked!", 3.2)
					hud.set_objective("Step into the Final Carriage.")
				else:
					AudioManager.play_error()
					hud.update_puzzle_modal(_c29_throttle_cfg(st, "Wrong Destination Code (check Dispatch Sheet: 4829).", Color(0.96, 0.36, 0.30)))


# --- CARRIAGE 30: THE FINAL CARRIAGE (THE MASTER PUZZLE) ---
static func _c30_interact(id: String, _io: InteractableObject, puzzle_ctrl: PuzzleController, hud: HUDController) -> bool:
	var st: PuzzleState = puzzle_ctrl.state
	if id == "master_core":
		var secs: Array = st.get_flag("c30_sections", [false, false, false, false, false, false])
		var active_count: int = secs.count(true)
		if active_count == 6:
			hud.show_inspect("Central Master Mechanism", "All 6 golden conduits pulse in harmony. The Final Exit Door stands unlocked!", "orrery")
		else:
			hud.show_inspect("Central Master Mechanism (%d/6 Active)" % active_count, "Activate all six surrounding subsystems:\n1. Gears • 2. Circuit • 3. Water Valves\n4. Clocks • 5. Counterweights • 6. Express Crest", "orrery")
		return true

	if id in ["station_gears", "station_circuit", "station_valves", "station_clocks", "station_weights", "station_crest"]:
		var s_idx: int = ["station_gears", "station_circuit", "station_valves", "station_clocks", "station_weights", "station_crest"].find(id)
		var secs: Array = st.get_flag("c30_sections", [false, false, false, false, false, false])
		if bool(secs[s_idx]):
			hud.show_inspect("Subsystem Online", "This section of the Central Master Mechanism is already glowing gold.", "gear")
			return true
		puzzle_ctrl.apply_action(PuzzleAction.set_flag("c30_active_station", id))
		hud.show_puzzle_modal(_c30_station_cfg(st, id))
		return true
	return false


static func _c30_station_cfg(st: PuzzleState, station_id: String, msg: String = "", col: Color = Color(0.96, 0.91, 0.81)) -> Dictionary:
	match station_id:
		"station_gears":
			return {
				"mode": "dials", "title": "Section I: Master Gear Train",
				"subtitle": "Set the gear tooth ratios specified on the Grand Express Master Plaque.",
				"dials": [
					{"label": "Pinion", "value": int(st.get_flag("c30_g", [1, 1, 1])[0]), "display": str(st.get_flag("c30_g", [1, 1, 1])[0])},
					{"label": "Idler", "value": int(st.get_flag("c30_g", [1, 1, 1])[1]), "display": str(st.get_flag("c30_g", [1, 1, 1])[1])},
					{"label": "Bull Gear", "value": int(st.get_flag("c30_g", [1, 1, 1])[2]), "display": str(st.get_flag("c30_g", [1, 1, 1])[2])},
				],
				"submit_label": "Mesh Gears", "status": msg, "status_color": col,
			}
		"station_circuit":
			return {
				"mode": "wiring", "title": "Section II: Core Electrical Bus",
				"subtitle": "Route the three core leads per the Grand Express Master Plaque.",
				"sources": [{"id": "HV", "label": "HV"}, {"id": "GND", "label": "GND"}, {"id": "SIG", "label": "SIG"}],
				"targets": [{"id": "CORE", "label": "CORE"}, {"id": "SHIELD", "label": "SHIELD"}, {"id": "LOCK", "label": "LOCK"}],
				"connections": st.get_flag("c30_wconns", {}), "selected_src": str(st.get_flag("c30_wsel", "")),
				"fuse_ok": true, "has_spare_fuse": false, "status": msg, "status_color": col, "submit_label": "Energize Section",
			}
		"station_valves":
			var v: Array = st.get_flag("c30_v", [0, 0])
			var g1: int = 3 + 2 * int(v[0])
			var g2: int = 2 + 2 * int(v[1])
			return {
				"mode": "dials", "title": "Section III: Hydraulic Valves",
				"subtitle": "Set both hydraulic lines to 7 bar and 6 bar.",
				"gauges": [
					{"label": "North Line", "value": "%d bar" % g1, "target": "7 bar", "ok": g1 == 7},
					{"label": "South Line", "value": "%d bar" % g2, "target": "6 bar", "ok": g2 == 6},
				],
				"dials": [
					{"label": "Valve North", "value": int(v[0]), "display": str(int(v[0]))},
					{"label": "Valve South", "value": int(v[1]), "display": str(int(v[1]))},
				],
				"submit_label": "Engage Hydraulics", "status": msg, "status_color": col,
			}
		"station_clocks":
			var cl: Array = st.get_flag("c30_cl", [3, 3])
			return {
				"mode": "dials", "title": "Section IV: Twin Chronometers",
				"subtitle": "Synchronize West to Midnight and East to Dawn per the Master Plaque.",
				"dials": [
					{"label": "West Dial", "value": int(cl[0]), "display": "%02d:00" % int(cl[0])},
					{"label": "East Dial", "value": int(cl[1]), "display": "%02d:00" % int(cl[1])},
				],
				"submit_label": "Chime Section", "status": msg, "status_color": col,
			}
		"station_weights":
			var w: Array = st.get_flag("c30_wt", [15, 10])
			return {
				"mode": "dials", "title": "Section V: Counterweight Scales",
				"subtitle": "Balance both brass pans at 35 kg.",
				"gauges": [
					{"label": "Left Pan", "value": "%d kg" % int(w[0]), "target": "35 kg", "ok": int(w[0]) == 35},
					{"label": "Right Pan", "value": "%d kg" % int(w[1]), "target": "35 kg", "ok": int(w[1]) == 35},
				],
				"dials": [
					{"label": "Left Load (5kg steps)", "value": int(w[0]), "display": "%d kg" % int(w[0])},
					{"label": "Right Load (5kg steps)", "value": int(w[1]), "display": "%d kg" % int(w[1])},
				],
				"submit_label": "Lock Balance", "status": msg, "status_color": col,
			}
		_:
			return {
				"mode": "keypad", "title": "Section VI: Express Crest Lock",
				"subtitle": "Enter the Royal Crest sequence from the Grand Express Master Plaque.",
				"slots": 4, "options": ["CRWN", "STAR", "KEY", "SUN", "OWL"],
				"current": st.get_flag("c30_crest", ["OWL", "OWL", "OWL", "OWL"]),
				"status": msg, "status_color": col, "submit_label": "Seal Final Crest",
			}


static func _c30_modal(action_id: String, payload: Dictionary, puzzle_ctrl: PuzzleController, hud: HUDController, extra: Dictionary) -> void:
	var st: PuzzleState = puzzle_ctrl.state
	var sid: String = str(st.get_flag("c30_active_station", "station_gears"))
	match sid:
		"station_gears":
			var g: Array = (st.get_flag("c30_g", [1, 1, 1]) as Array).duplicate()
			if action_id == "dial_step":
				var i: int = int(payload.get("index", 0))
				g[i] = posmod(int(g[i]) - 1 + int(payload.get("delta", 1)), 5) + 1
				puzzle_ctrl.apply_action(PuzzleAction.set_flag("c30_g", g))
				hud.update_puzzle_modal(_c30_station_cfg(puzzle_ctrl.state, sid))
			elif action_id == "dial_submit":
				if CarriagePuzzleEvaluators.matches_sequence(g, [2, 4, 3]):
					_c30_complete_section(0, puzzle_ctrl, hud, extra)
				else:
					AudioManager.play_error()
					hud.update_puzzle_modal(_c30_station_cfg(st, sid, "Target ratios: [2, 4, 3].", Color(0.96, 0.36, 0.30)))
		"station_circuit":
			var conns: Dictionary = (st.get_flag("c30_wconns", {}) as Dictionary).duplicate()
			if action_id == "wire_select_src":
				puzzle_ctrl.apply_action(PuzzleAction.set_flag("c30_wsel", str(payload.get("id", ""))))
				hud.update_puzzle_modal(_c30_station_cfg(puzzle_ctrl.state, sid))
			elif action_id == "wire_connect_dst":
				var src: String = str(st.get_flag("c30_wsel", ""))
				if not src.is_empty():
					conns[src] = str(payload.get("id", ""))
					puzzle_ctrl.apply_action(PuzzleAction.set_flag("c30_wconns", conns))
					puzzle_ctrl.apply_action(PuzzleAction.set_flag("c30_wsel", ""))
					hud.update_puzzle_modal(_c30_station_cfg(puzzle_ctrl.state, sid))
			elif action_id == "wire_clear":
				puzzle_ctrl.apply_action(PuzzleAction.set_flag("c30_wconns", {}))
				puzzle_ctrl.apply_action(PuzzleAction.set_flag("c30_wsel", ""))
				hud.update_puzzle_modal(_c30_station_cfg(puzzle_ctrl.state, sid))
			elif action_id == "wire_submit":
				var res: Dictionary = CarriagePuzzleEvaluators.evaluate_wiring(conns, {"HV": "CORE", "GND": "SHIELD", "SIG": "LOCK"})
				if bool(res["complete"]):
					_c30_complete_section(1, puzzle_ctrl, hud, extra)
				else:
					AudioManager.play_error()
					hud.update_puzzle_modal(_c30_station_cfg(st, sid, "Incorrect circuit routing.", Color(0.96, 0.36, 0.30)))
		"station_valves":
			var v: Array = (st.get_flag("c30_v", [0, 0]) as Array).duplicate()
			if action_id == "dial_step":
				var i: int = int(payload.get("index", 0))
				v[i] = clampi(int(v[i]) + int(payload.get("delta", 1)), 0, 4)
				puzzle_ctrl.apply_action(PuzzleAction.set_flag("c30_v", v))
				hud.update_puzzle_modal(_c30_station_cfg(puzzle_ctrl.state, sid))
			elif action_id == "dial_submit":
				if int(v[0]) == 2 and int(v[1]) == 2:
					_c30_complete_section(2, puzzle_ctrl, hud, extra)
				else:
					AudioManager.play_error()
					hud.update_puzzle_modal(_c30_station_cfg(st, sid, "Target lines: 7 bar and 6 bar.", Color(0.96, 0.36, 0.30)))
		"station_clocks":
			var cl: Array = (st.get_flag("c30_cl", [3, 3]) as Array).duplicate()
			if action_id == "dial_step":
				var i: int = int(payload.get("index", 0))
				cl[i] = posmod(int(cl[i]) - 1 + int(payload.get("delta", 1)), 12) + 1
				puzzle_ctrl.apply_action(PuzzleAction.set_flag("c30_cl", cl))
				hud.update_puzzle_modal(_c30_station_cfg(puzzle_ctrl.state, sid))
			elif action_id == "dial_submit":
				if int(cl[0]) == 12 and int(cl[1]) == 6:
					_c30_complete_section(3, puzzle_ctrl, hud, extra)
				else:
					AudioManager.play_error()
					hud.update_puzzle_modal(_c30_station_cfg(st, sid, "Set West to 12:00 and East to 06:00.", Color(0.96, 0.36, 0.30)))
		"station_weights":
			var w: Array = (st.get_flag("c30_wt", [15, 10]) as Array).duplicate()
			if action_id == "dial_step":
				var i: int = int(payload.get("index", 0))
				w[i] = clampi(int(w[i]) + int(payload.get("delta", 1)) * 5, 0, 50)
				puzzle_ctrl.apply_action(PuzzleAction.set_flag("c30_wt", w))
				hud.update_puzzle_modal(_c30_station_cfg(puzzle_ctrl.state, sid))
			elif action_id == "dial_submit":
				if int(w[0]) == 35 and int(w[1]) == 35:
					_c30_complete_section(4, puzzle_ctrl, hud, extra)
				else:
					AudioManager.play_error()
					hud.update_puzzle_modal(_c30_station_cfg(st, sid, "Both pans must hold 35 kg.", Color(0.96, 0.36, 0.30)))
		"station_crest":
			var opts: Array[String] = ["CRWN", "STAR", "KEY", "SUN", "OWL"]
			var cur: Array = (st.get_flag("c30_crest", ["OWL", "OWL", "OWL", "OWL"]) as Array).duplicate()
			if action_id == "keypad_step":
				var i: int = int(payload.get("index", 0))
				var ci: int = maxi(0, opts.find(str(cur[i])))
				cur[i] = opts[posmod(ci + int(payload.get("delta", 1)), opts.size())]
				puzzle_ctrl.apply_action(PuzzleAction.set_flag("c30_crest", cur))
				hud.update_puzzle_modal(_c30_station_cfg(puzzle_ctrl.state, sid))
			elif action_id == "keypad_submit":
				if CarriagePuzzleEvaluators.matches_sequence(cur, ["CRWN", "STAR", "KEY", "SUN"]):
					_c30_complete_section(5, puzzle_ctrl, hud, extra)
				else:
					AudioManager.play_error()
					hud.update_puzzle_modal(_c30_station_cfg(st, sid, "Check the Master Crest Plaque (CRWN-STAR-KEY-SUN).", Color(0.96, 0.36, 0.30)))


static func _c30_complete_section(sec_idx: int, puzzle_ctrl: PuzzleController, hud: HUDController, extra: Dictionary) -> void:
	var secs: Array = (puzzle_ctrl.state.get_flag("c30_sections", [false, false, false, false, false, false]) as Array).duplicate()
	secs[sec_idx] = true
	puzzle_ctrl.apply_action(PuzzleAction.set_flag("c30_sections", secs))
	var seg_node := extra.get("core_seg_%d" % sec_idx) as MeshInstance3D
	if seg_node != null:
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(1.0, 0.86, 0.34)
		mat.emission_enabled = true
		mat.emission = Color(1.0, 0.84, 0.30)
		mat.emission_energy_multiplier = 2.2
		seg_node.material_override = mat

	var active_count: int = secs.count(true)
	hud.hide_puzzle_modal()
	if active_count == 6:
		puzzle_ctrl.apply_action(PuzzleAction.unlock("exit_door"))
		AudioManager.play_unlock()
		hud.show_toast("All 6 Master Mechanism sections active — the Final Door opens!", 3.5)
		hud.set_objective("Step through the Final Door to complete Nocturne Express!")
	else:
		AudioManager.play_unlock()
		hud.show_toast("Master Mechanism Section %d/6 activated!" % active_count, 2.8)
		hud.set_objective("Activate the remaining Master Mechanism sections (%d/6)." % active_count)
