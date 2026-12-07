class_name GenerateCarriages1To15
extends RefCounted
## Builds LevelDefinition .tres files for Carriages 4 through 15.


static func make_level(cid: String, title: String, theme: String, mood: String, spawn: Vector3, objs: Array[Dictionary], init_objs: Array[Dictionary], obj_text: String, hints: Array[String]) -> void:
	var pdef := PuzzleDefinition.new()
	pdef.puzzle_id = "puzzle_" + cid
	pdef.objective_text = obj_text
	pdef.goal_type = "carriage_exit"
	pdef.goal_position = Vector2(7.6, 0.0)
	pdef.goal_radius = 1.6
	pdef.boundary_radius = 12.0
	pdef.hints = hints
	pdef.initial_objects = init_objs

	var ldef := LevelDefinition.new()
	ldef.level_id = cid
	ldef.level_name = title
	ldef.carriage_theme = theme
	ldef.lighting_mood = mood
	ldef.walk_bounds = Rect2(-7.1, -2.45, 14.2, 4.9)
	ldef.wakeup_on_start = false
	ldef.player_spawn = spawn
	ldef.placed_objects = objs
	ldef.puzzle_definition = pdef
	ResourceSaver.save(ldef, "res://data/levels/%s.tres" % cid)


static func build_all() -> void:
	_c04(); _c05(); _c06(); _c07(); _c08(); _c09()
	_c10(); _c11(); _c12(); _c13(); _c14(); _c15()


static func _c04() -> void:
	make_level("carriage_04", "Carriage 4 — The Maintenance Car", "maintenance", "baggage_industrial", Vector3(-6.0, 0.0, 0.2), [
		{"type": "generator", "id": "generator", "position": Vector3(-3.8, 0, -2.05), "rotation_y_deg": 0.0, "display_name": "Disconnected Generator", "description": "Heavy brass terminals sit unhooked. Attach a Wire Bundle to power the Control Panel.", "art_id": "fuse_box"},
		{"type": "control_panel", "id": "control_panel", "position": Vector3(-0.2, 0, -2.2), "rotation_y_deg": 0.0, "display_name": "Maintenance Control Panel", "description": "Three terminal posts await generator leads.", "art_id": "fuse_box"},
		{"type": "suitcase", "id": "toolbox_wires", "position": Vector3(-5.2, 0, 2.0), "rotation_y_deg": 12.0, "display_name": "Electrician's Toolbox", "description": "You took the insulated Wire Bundle from inside.", "art_id": "wires"},
		{"type": "crate_wood", "id": "locker_fuse", "position": Vector3(3.4, 0, -2.1), "rotation_y_deg": 0.0, "display_name": "Spare Fuse Crate", "description": "A padded wooden case holding replacement porcelain fuses.", "art_id": "fuse"},
		{"type": "table", "position": Vector3(2.8, 0, 1.9), "rotation_y_deg": 0.0},
		{"type": "story_prop", "id": "wiring_diagram", "prop_model": "blueprint", "position": Vector3(2.8, 0.59, 1.9), "rotation_y_deg": -8.0, "display_name": "Generator Wiring Diagram", "description": "Maintenance Sheet:\n• Red Lead -> +12V Bus\n• Blue Lead -> GND Ground\n• Amber Lead -> AUX Relay\nWarning: Crossing terminals blows the panel fuse!", "art_id": "blueprint"},
		{"type": "luggage_rack", "position": Vector3(6.2, 0, -2.6), "rotation_y_deg": 0.0},
		{"type": "crate_heavy", "id": "spare_coil_crate", "position": Vector3(-0.8, 0, 2.0), "rotation_y_deg": 0.0, "display_name": "Heavy Coil Crate", "description": "Stamped 'Locomotive Maintenance Division'.", "art_id": "crate"},
		{"type": "table", "position": Vector3(5.6, 0.0, 2.0), "rotation_y_deg": 0.0},
		{"type": "lamp", "position": Vector3(5.6, 0.59, 2.0), "rotation_y_deg": 0.0},
	], [
		{"id": "toolbox_wires", "interacted": false, "is_container": true, "pickup_item": "wires", "pickup_name": "Wire Bundle"},
		{"id": "locker_fuse", "interacted": false, "is_container": true, "pickup_item": "spare_fuse", "pickup_name": "Box of Spare Fuses"},
		{"id": "generator", "unlocked": false},
		{"id": "control_panel", "unlocked": false},
		{"id": "exit_door", "unlocked": false},
	], "Find wires, connect the generator, and wire the control panel.", [
		"Search the Electrician's Toolbox for the Wire Bundle and the Spare Fuse Crate for fuses.",
		"Select the Wire Bundle and interact with the Generator, then inspect the Wiring Diagram.",
		"At the Control Panel connect Red->12V, Blue->GND, Amber->AUX.",
	])


static func _c05() -> void:
	make_level("carriage_05", "Carriage 5 — The Dining Car", "dining", "luxury_warm", Vector3(-6.0, 0.0, 0.0), [
		{"type": "cabinet", "id": "locked_cabinet", "position": Vector3(-5.5, 0, -2.35), "rotation_y_deg": 18.0, "display_name": "Combination Brass Cabinet", "description": "A 4-digit brass dial lock secures the conductor's key inside.", "art_id": "cabinet"},
		{"type": "dining_table", "id": "table_1", "position": Vector3(-3.0, 0, -1.55), "rotation_y_deg": 0.0, "display_name": "Window Bistro Table", "description": "Porcelain Soup Tureen — neatly engraved under the rim is the digit: 3.", "art_id": "coffee_cups"},
		{"type": "dining_table", "id": "table_2", "position": Vector3(0.6, 0, -1.75), "rotation_y_deg": 0.0, "display_name": "Chandelier Table", "description": "Crystal Wine Carafe — crimson neck tag reads: Reserve No. 7.", "art_id": "ticket"},
		{"type": "dining_table", "id": "table_3", "position": Vector3(-2.6, 0, 1.8), "rotation_y_deg": 0.0, "display_name": "Aisle Dining Table", "description": "Silver Bread Basket — stamped into the silver base is the digit: 9.", "art_id": "coffee_cups"},
		{"type": "dining_table", "id": "table_4", "position": Vector3(2.2, 0, 1.8), "rotation_y_deg": 0.0, "display_name": "Corner Brass Table", "description": "Gilt Tart Plate — painted beneath the sugar glaze is the digit: 1.", "art_id": "coffee_cups"},
		{"type": "velvet_sofa", "position": Vector3(4.6, 0, -2.35), "rotation_y_deg": 0.0},
		{"type": "table", "position": Vector3(5.2, 0, 1.9), "rotation_y_deg": 0.0},
		{"type": "story_prop", "id": "dinner_menu", "prop_model": "newspaper", "position": Vector3(5.2, 0.59, 1.9), "rotation_y_deg": -10.0, "display_name": "Grand Express Dinner Menu", "description": "Tonight's Four-Course Order:\nI. Soup Tureen\nII. Vintage Wine\nIII. Silver Bread\nIV. Porcelain Tart", "art_id": "menu_clue"},
	], [
		{"id": "locked_cabinet", "unlocked": false},
		{"id": "exit_door", "unlocked": false},
	], "Deduce the 4-digit combination from the Dinner Menu and tables.", [
		"Inspect all four dining tables to discover each course's hidden digit.",
		"Read the Dinner Menu for the exact course order: Soup (3), Wine (7), Bread (9), Tart (1).",
		"Enter 3791 on the Combination Brass Cabinet to claim the key.",
	])


static func _c06() -> void:
	make_level("carriage_06", "Carriage 6 — The Greenhouse", "greenhouse", "greenhouse_botanical", Vector3(-6.1, 0.0, 0.0), [
		{"type": "planter", "id": "flowerpot_1", "position": Vector3(-4.6, 0, -2.2), "rotation_y_deg": 0.0, "display_name": "Fern Planter", "description": "Lush silver ferns rooted in damp peat. Nothing hidden here.", "art_id": "fountain"},
		{"type": "planter", "id": "flowerpot_2", "position": Vector3(-4.4, 0, 2.1), "rotation_y_deg": 0.0, "display_name": "Orchid Planter", "description": "You retrieved the brass Water Pump Handle tucked among the roots.", "art_id": "pump_handle"},
		{"type": "planter", "id": "flowerpot_3", "position": Vector3(4.8, 0, 2.1), "rotation_y_deg": 0.0, "display_name": "Ivy Planter", "description": "Trailing ivy clings to terracotta.", "art_id": "fountain"},
		{"type": "machine", "id": "water_pump", "position": Vector3(-2.6, 0, -1.8), "rotation_y_deg": 0.0, "display_name": "Broken Water Pump", "description": "A heavy brass water pump missing its crank handle.", "art_id": "pump_handle"},
		{"type": "valve", "id": "gate_1", "position": Vector3(-0.6, 0, -1.4), "rotation_y_deg": 0.0, "display_name": "Water Gate 1", "description": "Rotating brass aqueduct valve.", "art_id": "fountain"},
		{"type": "valve", "id": "gate_2", "position": Vector3(1.2, 0, -1.4), "rotation_y_deg": 0.0, "display_name": "Water Gate 2", "description": "Rotating corner aqueduct valve.", "art_id": "fountain"},
		{"type": "valve", "id": "gate_3", "position": Vector3(1.2, 0, 1.2), "rotation_y_deg": 0.0, "display_name": "Water Gate 3", "description": "Rotating fountain intake valve.", "art_id": "fountain"},
		{"type": "fountain", "id": "fountain", "position": Vector3(4.2, 0, -1.2), "rotation_y_deg": 0.0, "display_name": "Dry Stone Fountain", "description": "A sunken brass platform sits inside the dry basin, holding a key.", "art_id": "fountain"},
	], [
		{"id": "flowerpot_2", "interacted": false, "is_container": true, "pickup_item": "pump_handle", "pickup_name": "Pump Handle"},
		{"id": "water_pump", "unlocked": false},
		{"id": "fountain", "unlocked": false},
		{"id": "exit_door", "unlocked": false},
	], "Find the pump handle, repair the pump, and redirect water to the fountain.", [
		"Search the greenhouse planters for the missing Pump Handle.",
		"Select the Pump Handle and repair the Water Pump.",
		"Open the Water Gates schematic at the Pump or Fountain to connect SRC to GOAL.",
	])


static func _c07() -> void:
	make_level("carriage_07", "Carriage 7 — The Workshop", "workshop", "workshop_brass", Vector3(-6.0, 0.0, 0.0), [
		{"type": "suitcase", "id": "drawer_small", "position": Vector3(-4.8, 0, -2.1), "rotation_y_deg": 10.0, "display_name": "Precision Drawer", "description": "Padded velvet slots. You took the Small Gear.", "art_id": "gear_small"},
		{"type": "crate_wood", "id": "toolbox_med", "position": Vector3(-1.4, 0, 2.0), "rotation_y_deg": 0.0, "display_name": "Machinist's Chest", "description": "Oily rags and calipers. You took the Medium Gear.", "art_id": "gear_medium"},
		{"type": "cabinet", "id": "cabinet_large", "position": Vector3(-6.35, 0, 1.80), "rotation_y_deg": 90.0, "display_name": "Workshop Tool Cabinet", "description": "Heavy iron shelves. You took the Large Gear.", "art_id": "gear_large"},
		{"type": "machine", "id": "workshop_machine", "position": Vector3(-0.6, 0, -2.0), "rotation_y_deg": 0.0, "display_name": "Broken Hoist Machine", "description": "Three exposed gear shafts (Small, Medium, Large) power the overhead crane.", "art_id": "gear"},
		{"type": "crate_heavy", "id": "blocking_cargo", "position": Vector3(6.85, 0, 0.0), "rotation_y_deg": 0.0, "display_name": "Jammed Iron Freight", "description": "Too heavy to push by hand — only the workshop crane can haul it aside.", "art_id": "crate"},
		{"type": "table", "position": Vector3(3.4, 0, -2.0), "rotation_y_deg": 0.0},
		{"type": "lamp", "position": Vector3(3.4, 0.59, -2.0), "rotation_y_deg": 0.0},
		{"type": "velvet_sofa", "position": Vector3(3.4, 0, 2.2), "rotation_y_deg": 180.0},
	], [
		{"id": "drawer_small", "interacted": false, "is_container": true, "pickup_item": "gear_small", "pickup_name": "Small Gear"},
		{"id": "toolbox_med", "interacted": false, "is_container": true, "pickup_item": "gear_medium", "pickup_name": "Medium Gear"},
		{"id": "cabinet_large", "interacted": false, "is_container": true, "pickup_item": "gear_large", "pickup_name": "Large Gear"},
		{"id": "workshop_machine", "unlocked": false},
		{"id": "exit_door", "unlocked": false},
	], "Find the three gears and repair the Workshop Hoist Machine.", [
		"Search the Precision Drawer, Machinist's Chest, and Tool Cabinet for 3 gears.",
		"Select each gear in your inventory and fit it onto its matching shaft in the Hoist Machine.",
		"Activate the Hoist Machine to haul the heavy freight clear of the exit.",
	])


static func _c08() -> void:
	make_level("carriage_08", "Carriage 8 — The Clockmaker", "luxury", "luxury_warm", Vector3(-6.0, 0.0, 0.0), [
		{"type": "clock", "id": "clock_1", "position": Vector3(-4.0, 0, -2.45), "rotation_y_deg": 0.0, "display_name": "Clock I", "description": "A tall mahogany grandfather clock with intact hands.", "art_id": "clock"},
		{"type": "clock", "id": "clock_2", "position": Vector3(-1.3, 0, -2.45), "rotation_y_deg": 0.0, "display_name": "Clock II (Broken)", "description": "The hour hand is missing from the brass spindle.", "art_id": "clock"},
		{"type": "clock", "id": "clock_3", "position": Vector3(1.5, 0, -2.45), "rotation_y_deg": 0.0, "display_name": "Clock III", "description": "A polished brass regulator clock.", "art_id": "clock"},
		{"type": "clock", "id": "clock_4", "position": Vector3(4.2, 0, -2.45), "rotation_y_deg": 0.0, "display_name": "Clock IV (Broken)", "description": "Missing its brass clock hand; a small keyhole sits below its pendulum.", "art_id": "clock"},
		{"type": "table", "position": Vector3(-3.6, 0, 1.9), "rotation_y_deg": 0.0},
		{"type": "story_prop", "id": "clockmaker_note", "prop_model": "newspaper", "position": Vector3(-3.6, 0.59, 1.9), "rotation_y_deg": 12.0, "display_name": "Clockmaker's Note", "description": "Synchronize the Four Chronometers in Quarter-Day Harmony:\n• Clock I -> 03:00\n• Clock II -> 06:00\n• Clock III -> 09:00\n• Clock IV -> 12:00", "art_id": "note_clue"},
		{"type": "suitcase", "id": "clock_drawer", "position": Vector3(-0.2, 0, 2.0), "rotation_y_deg": -15.0, "display_name": "Watchmaker's Case", "description": "Velvet tray holding spare brass hands.", "art_id": "clock_hand"},
		{"type": "velvet_sofa", "id": "clock_sofa", "position": Vector3(3.4, 0, 2.2), "rotation_y_deg": 180.0, "display_name": "Clockmaker's Sofa", "description": "Tucked behind the velvet cushion was a spare brass Clock Hand.", "art_id": "clock_hand"},
	], [
		{"id": "clock_drawer", "interacted": false, "is_container": true, "pickup_item": "clock_hand", "pickup_name": "Brass Clock Hand"},
		{"id": "clock_sofa", "interacted": false, "is_container": true, "pickup_item": "clock_hand_2", "pickup_name": "Second Clock Hand"},
		{"id": "clock_1", "repaired": true},
		{"id": "clock_2", "needs_hand": true, "repaired": false},
		{"id": "clock_3", "repaired": true},
		{"id": "clock_4", "needs_hand": true, "repaired": false},
		{"id": "exit_door", "unlocked": false},
	], "Find missing clock hands, repair all 4 clocks, and synchronize them.", [
		"Check the Watchmaker's Case and behind the velvet sofa for two missing Clock Hands.",
		"Select each Clock Hand to repair Clock II and Clock IV.",
		"Set the clocks to 03:00, 06:00, 09:00, and 12:00.",
	])


static func _c09() -> void:
	make_level("carriage_09", "Carriage 9 — The Storage Room", "baggage", "baggage_industrial", Vector3(-6.2, 0.0, 0.0), [
		{"type": "table", "position": Vector3(-5.0, 0, -2.2), "rotation_y_deg": 0.0},
		{"type": "story_prop", "id": "cargo_manifest", "prop_model": "newspaper", "position": Vector3(-5.0, 0.59, -2.2), "rotation_y_deg": 8.0, "display_name": "Cargo Manifest", "description": "Platform Sorting Rules:\n• Platform A: Lightest Crate (10 kg)\n• Platform B: Crate Number 1\n• Platform C: Sun Symbol Crate\n• Platform D: Heaviest Crate (25 kg)", "art_id": "manifest"},
		{"type": "crate_wood", "id": "crate_star", "position": Vector3(-3.4, 0, -1.6), "scale": 0.84, "movable": true, "badge_color": Color(0.95, 0.80, 0.25), "display_name": "Crate [STAR]", "description": "Symbol: STAR  |  Number: 2  |  Weight: 10 kg", "art_id": "crate"},
		{"type": "crate_wood", "id": "crate_moon", "position": Vector3(-3.4, 0, 1.6), "scale": 0.88, "movable": true, "badge_color": Color(0.42, 0.72, 0.96), "display_name": "Crate [MOON]", "description": "Symbol: MOON  |  Number: 1  |  Weight: 15 kg", "art_id": "crate"},
		{"type": "crate_wood", "id": "crate_sun", "position": Vector3(-1.0, 0, -1.6), "scale": 0.92, "movable": true, "badge_color": Color(0.96, 0.45, 0.22), "display_name": "Crate [SUN]", "description": "Symbol: SUN   |  Number: 3  |  Weight: 20 kg", "art_id": "crate"},
		{"type": "crate_wood", "id": "crate_anchor", "position": Vector3(-1.0, 0, 1.6), "scale": 0.98, "movable": true, "badge_color": Color(0.32, 0.78, 0.48), "display_name": "Crate [ANCHOR]", "description": "Symbol: ANCHOR|  Number: 4  |  Weight: 25 kg", "art_id": "crate"},
		{"type": "pressure_plate", "id": "plat_a", "position": Vector3(2.2, 0, -1.6), "pad_color": Color(0.95, 0.80, 0.25), "display_name": "Platform A", "description": "Manifest Slot A: Lightest Crate (10 kg).", "art_id": "pressure_plate"},
		{"type": "pressure_plate", "id": "plat_b", "position": Vector3(2.2, 0, 1.6), "pad_color": Color(0.42, 0.72, 0.96), "display_name": "Platform B", "description": "Manifest Slot B: Number 1 Crate.", "art_id": "pressure_plate"},
		{"type": "pressure_plate", "id": "plat_c", "position": Vector3(5.0, 0, -1.6), "pad_color": Color(0.96, 0.45, 0.22), "display_name": "Platform C", "description": "Manifest Slot C: Sun Symbol Crate.", "art_id": "pressure_plate"},
		{"type": "pressure_plate", "id": "plat_d", "position": Vector3(5.0, 0, 1.6), "pad_color": Color(0.32, 0.78, 0.48), "display_name": "Platform D", "description": "Manifest Slot D: Heaviest Crate (25 kg).", "art_id": "pressure_plate"},
	], [
		{"id": "exit_door", "unlocked": false},
	], "Sort all 4 cargo crates onto their matching platforms.", [
		"Read the Cargo Manifest on the table to see which crate belongs on Platforms A-D.",
		"Grab each crate to read its Symbol, Number, and Weight, then push it onto the right platform.",
		"A=Star (10kg), B=Moon (#1), C=Sun, D=Anchor (25kg).",
	])


static func _c10() -> void:
	make_level("carriage_10", "Carriage 10 — The Railway Workshop", "workshop", "workshop_brass", Vector3(-6.0, 0.0, 0.0), [
		{"type": "railway_table", "id": "railway_table", "position": Vector3(0.4, 0, -0.4), "rotation_y_deg": 0.0, "display_name": "Miniature Railway Model", "description": "A brass model train layout missing two track sections and its locomotive.", "art_id": "trolley"},
		{"type": "suitcase", "id": "parts_drawer", "position": Vector3(-4.4, 0, -2.1), "rotation_y_deg": 15.0, "display_name": "Track Parts Box", "description": "Spare brass rails and oak sleepers.", "art_id": "track_piece"},
		{"type": "crate_wood", "id": "shelf_box", "position": Vector3(4.6, 0, -2.1), "rotation_y_deg": 0.0, "display_name": "Modeler's Crate", "description": "Packed with miniature railway switches.", "art_id": "track_piece"},
		{"type": "table", "position": Vector3(-4.0, 0, 2.0), "rotation_y_deg": 0.0},
		{"type": "story_prop", "id": "mini_loco_prop", "prop_model": "mini_loco", "position": Vector3(-4.0, 0.59, 2.0), "rotation_y_deg": 20.0, "display_name": "Miniature Brass Locomotive", "description": "A heavy clockwork brass steam engine.", "art_id": "mini_loco"},
		{"type": "lamp", "position": Vector3(-3.5, 0.59, 2.0), "rotation_y_deg": 0.0},
		{"type": "velvet_sofa", "position": Vector3(3.6, 0, 2.2), "rotation_y_deg": 180.0},
		{"type": "luggage_rack", "position": Vector3(6.2, 0, -2.6), "rotation_y_deg": 0.0},
	], [
		{"id": "parts_drawer", "interacted": false, "is_container": true, "pickup_item": "track_piece", "pickup_name": "Track Section"},
		{"id": "shelf_box", "interacted": false, "is_container": true, "pickup_item": "track_piece_2", "pickup_name": "Curved Track Section"},
		{"id": "mini_loco_prop", "collected": false, "direct_pickup": "mini_loco", "pickup_name": "Miniature Locomotive"},
		{"id": "railway_table", "unlocked": false},
		{"id": "exit_door", "unlocked": false},
	], "Repair the miniature railway, place the locomotive, and trip the switch.", [
		"Find the 2 missing Track Pieces and the Miniature Locomotive on the side table.",
		"Inspect the Miniature Railway Model, tap the [Gap] tiles to lay missing tracks, and rotate corners.",
		"Connect SRC to GOAL and press 'Run Locomotive'.",
	])


static func _c11() -> void:
	make_level("carriage_11", "Carriage 11 — The Library", "library", "library_amber", Vector3(-6.0, 0.0, 0.0), [
		{"type": "bookshelf", "id": "shelf_1", "position": Vector3(-5.2, 0, -2.65), "rotation_y_deg": 0.0, "display_name": "Oak Folio Shelf", "description": "Gilt Spine Symbol: CRWN (1899 — Royal Atlas).", "art_id": "bookshelf"},
		{"type": "bookshelf", "id": "shelf_2", "position": Vector3(-2.6, 0, -2.65), "rotation_y_deg": 0.0, "display_name": "Brass Archive Shelf", "description": "Gilt Spine Symbol: COMP (1883 — Maiden Express Log).", "art_id": "bookshelf"},
		{"type": "cabinet", "id": "library_cabinet", "position": Vector3(0.0, 0, -2.60), "rotation_y_deg": 0.0, "display_name": "Five-Symbol Rare Cabinet", "description": "Requires a 5-symbol sequence from the bookshelves.", "art_id": "cabinet"},
		{"type": "bookshelf", "id": "shelf_3", "position": Vector3(4.6, 0, -2.65), "rotation_y_deg": 0.0, "display_name": "Velvet Alcove Shelf", "description": "Gilt Spine Symbol: LANT (1904 — Midnight Signals).", "art_id": "bookshelf"},
		{"type": "bookshelf", "id": "shelf_4", "position": Vector3(-3.6, 0, 2.35), "rotation_y_deg": 180.0, "display_name": "Aisle Reading Shelf", "description": "Gilt Spine Symbol: OWL (1891 — Winter Studies).", "art_id": "bookshelf"},
		{"type": "bookshelf", "id": "shelf_5", "position": Vector3(0.8, 0, 2.35), "rotation_y_deg": 180.0, "display_name": "Corner Study Shelf", "description": "Gilt Spine Symbol: ROSE (1912 — Final Memoir).", "art_id": "bookshelf"},
		{"type": "table", "position": Vector3(3.6, 0, 1.9), "rotation_y_deg": 0.0},
		{"type": "story_prop", "id": "librarian_note", "prop_model": "newspaper", "position": Vector3(3.6, 0.59, 1.9), "rotation_y_deg": -10.0, "display_name": "Librarian's Ledger", "description": "Arrange the 5 gilt spine symbols strictly by Publication Year (Oldest -> Newest):\n1883 -> 1891 -> 1899 -> 1904 -> 1912", "art_id": "note_clue"},
	], [
		{"id": "library_cabinet", "unlocked": false},
		{"id": "exit_door", "unlocked": false},
	], "Order the 5 bookshelf symbols chronologically to unlock the cabinet.", [
		"Inspect all 5 mahogany bookshelves to read each volume's year and spine symbol.",
		"Read the Librarian's Ledger for the chronological order (1883 -> 1912).",
		"Enter COMP - OWL - CRWN - LANT - ROSE on the Rare Cabinet.",
	])


static func _c12() -> void:
	make_level("carriage_12", "Carriage 12 — The Kitchen", "kitchen", "workshop_brass", Vector3(-6.0, 0.0, 0.0), [
		{"type": "table", "position": Vector3(-4.2, 0, -1.9), "rotation_y_deg": 0.0},
		{"type": "story_prop", "id": "recipe_book", "prop_model": "newspaper", "position": Vector3(-4.2, 0.59, -1.9), "rotation_y_deg": 10.0, "display_name": "Chef's Incomplete Recipe", "description": "Steam Kettle Tonic:\nMeasure Water, Mint, Sugar, and Cinnamon. Check the etched kitchen utensils for exact quantities!", "art_id": "recipe"},
		{"type": "table", "position": Vector3(-1.4, 0, -1.9), "rotation_y_deg": 0.0},
		{"type": "story_prop", "id": "copper_ladle", "prop_model": "coffee_cups", "position": Vector3(-1.4, 0.59, -1.9), "rotation_y_deg": 0.0, "display_name": "Copper Water Ladle", "description": "Etched along the bowl: 'Water = 3 cups'.", "art_id": "coffee_cups"},
		{"type": "table", "position": Vector3(-2.6, 0, 1.9), "rotation_y_deg": 0.0},
		{"type": "story_prop", "id": "brass_mortar", "prop_model": "heavy_weight", "position": Vector3(-2.6, 0.59, 1.9), "rotation_y_deg": 0.0, "display_name": "Brass Herb Mortar", "description": "Stamped inside the rim: 'Mint = 2 leaves'.", "art_id": "heavy_weight"},
		{"type": "table", "position": Vector3(1.6, 0, 1.9), "rotation_y_deg": 0.0},
		{"type": "story_prop", "id": "sugar_scoop", "prop_model": "ticket", "position": Vector3(1.4, 0.59, 1.9), "rotation_y_deg": 0.0, "display_name": "Sugar & Spice Rack", "description": "Etched on the scoop & tin:\n'Sugar = 1 spoon'  •  'Cinnamon = 4 pinches'", "art_id": "recipe"},
		{"type": "boiler", "id": "heating_stove", "position": Vector3(4.2, 0, -2.0), "rotation_y_deg": 0.0, "display_name": "Steam Heating Stove", "description": "Mix ingredients in exact proportions to build exit-latch steam pressure.", "art_id": "boiler"},
	], [
		{"id": "heating_stove", "unlocked": false},
		{"id": "exit_door", "unlocked": false},
	], "Find the etched utensil clues and heat the exact mixture.", [
		"Inspect the Recipe Book and all kitchen utensils on the prep tables.",
		"Quantities: Water=3, Mint=2, Sugar=1, Cinnamon=4.",
		"Enter [3, 2, 1, 4] at the Steam Heating Stove and heat the mixture.",
	])


static func _c13() -> void:
	make_level("carriage_13", "Carriage 13 — The Aquarium", "aquarium", "aquatic_cyan", Vector3(-6.0, 0.0, 0.0), [
		{"type": "aquarium", "id": "tank_1", "position": Vector3(-4.2, 0, -2.2), "rotation_y_deg": 0.0, "display_name": "Tank 1 (Overflowing)", "description": "Starts at 7 L. Target: 4 L.", "art_id": "aquarium"},
		{"type": "aquarium", "id": "tank_2", "position": Vector3(-1.4, 0, -2.2), "rotation_y_deg": 0.0, "display_name": "Tank 2 (Empty)", "description": "Starts at 0 L. Target: 4 L.", "art_id": "aquarium"},
		{"type": "aquarium", "id": "tank_3", "position": Vector3(1.4, 0, -2.2), "rotation_y_deg": 0.0, "display_name": "Tank 3 (Overflowing)", "description": "Starts at 7 L. Target: 4 L.", "art_id": "aquarium"},
		{"type": "aquarium", "id": "tank_4", "position": Vector3(4.2, 0, -2.2), "rotation_y_deg": 0.0, "display_name": "Tank 4 (Low)", "description": "Starts at 2 L. Target: 4 L.", "art_id": "aquarium"},
		{"type": "control_panel", "id": "aquarium_panel", "position": Vector3(-0.2, 0, -0.4), "rotation_y_deg": 0.0, "display_name": "Aquarium Valve Manifold", "description": "Adjust Valves A, B, and C so every tank balances at 4 L.", "art_id": "aquarium"},
		{"type": "velvet_sofa", "position": Vector3(-3.8, 0, 2.2), "rotation_y_deg": 180.0},
		{"type": "velvet_sofa", "position": Vector3(3.8, 0, 2.2), "rotation_y_deg": 180.0},
		{"type": "table", "position": Vector3(-5.8, 0, 1.9), "rotation_y_deg": 0.0},
		{"type": "lamp", "position": Vector3(-5.8, 0.59, 1.9), "rotation_y_deg": 0.0},
	], [
		{"id": "aquarium_panel", "unlocked": false},
		{"id": "exit_door", "unlocked": false},
	], "Balance all four aquarium tanks to 4 L each.", [
		"Inspect the Aquarium Valve Manifold or any tank to adjust Valves A, B, and C.",
		"Valve A sends T1->T2 (need 3), Valve B sends T3->T2 (need 1), Valve C sends T3->T4 (need 2).",
		"When all 4 tanks show 4 L, check the pressure sensors to claim the key.",
	])


static func _c14() -> void:
	make_level("carriage_14", "Carriage 14 — The Music Room", "music", "luxury_warm", Vector3(-6.0, 0.0, 0.0), [
		{"type": "piano", "id": "piano", "position": Vector3(0.2, 0, -2.1), "rotation_y_deg": 0.0, "display_name": "Grand Parlor Piano", "description": "Plays 7 crisp notes. A hidden lock sits behind the music desk.", "art_id": "piano"},
		{"type": "cabinet", "id": "violin_case", "position": Vector3(-6.25, 0, -2.0), "rotation_y_deg": 90.0, "display_name": "Violin Display", "description": "Inlaid ivory tag: [STAR] = Note C.", "art_id": "piano"},
		{"type": "table", "position": Vector3(4.4, 0, -2.0), "rotation_y_deg": 0.0},
		{"type": "story_prop", "id": "music_sheet", "prop_model": "newspaper", "position": Vector3(4.4, 0.59, -2.0), "rotation_y_deg": -8.0, "display_name": "Incomplete Music Sheet", "description": "5-Note Motif Symbols:\n[STAR] - [CRESCENT] - [SUN] - [LYRE] - [CRESCENT]\nFind each symbol's note on the instruments around the parlor.", "art_id": "music_sheet"},
		{"type": "table", "position": Vector3(-3.8, 0, 1.9), "rotation_y_deg": 0.0},
		{"type": "story_prop", "id": "metronome", "prop_model": "wristwatch", "position": Vector3(-3.8, 0.59, 1.9), "rotation_y_deg": 0.0, "display_name": "Brass Metronome", "description": "Engraved pendulum weight: [CRESCENT] = Note E.", "art_id": "piano"},
		{"type": "velvet_sofa", "id": "trumpet_sofa", "position": Vector3(0.4, 0, 2.2), "rotation_y_deg": 180.0, "display_name": "Horn Stand", "description": "Brass plaque: [SUN] = Note G.", "art_id": "piano"},
		{"type": "table", "position": Vector3(4.2, 0, 1.9), "rotation_y_deg": 0.0},
		{"type": "story_prop", "id": "music_box", "prop_model": "photo_frame", "position": Vector3(4.2, 0.59, 1.9), "rotation_y_deg": -12.0, "display_name": "Chime Music Box", "description": "Painted inside the lid: [LYRE] = Note A.", "art_id": "piano"},
	], [
		{"id": "piano", "unlocked": false},
		{"id": "exit_door", "unlocked": false},
	], "Reconstruct the 5-note melody and play it on the piano.", [
		"Inspect the Music Sheet and the 4 musical props around the parlor.",
		"Decoded melody: C - E - G - A - E.",
		"Play C, E, G, A, E on the Parlor Piano keyboard.",
	])


static func _c15() -> void:
	make_level("carriage_15", "Carriage 15 — The Observatory", "observatory", "observatory_starlight", Vector3(-6.0, 0.0, 0.0), [
		{"type": "orrery", "id": "orrery", "position": Vector3(0.2, 0, -0.4), "rotation_y_deg": 0.0, "display_name": "Mechanical Brass Planetarium", "description": "Four concentric celestial rings focus starlight onto the wall prism.", "art_id": "orrery"},
		{"type": "table", "position": Vector3(-4.2, 0, -2.0), "rotation_y_deg": 0.0},
		{"type": "story_prop", "id": "star_chart", "prop_model": "newspaper", "position": Vector3(-4.2, 0.59, -2.0), "rotation_y_deg": 10.0, "display_name": "Astronomer's Star Chart", "description": "Alignment Constellation:\n• Outer Orbit Ring -> North (0°)\n• Middle Brass Ring -> East (90°)\n• Inner Copper Ring -> South (180°)\n• Prism Focuser -> West (270°)", "art_id": "star_chart"},
		{"type": "bookshelf", "id": "astro_books", "position": Vector3(4.8, 0, -2.65), "rotation_y_deg": 0.0, "display_name": "Star Atlases", "description": "Brass-bound volumes charting nocturnal rail routes.", "art_id": "bookshelf"},
		{"type": "velvet_sofa", "position": Vector3(-3.8, 0, 2.2), "rotation_y_deg": 180.0},
		{"type": "table", "position": Vector3(3.8, 0, 2.0), "rotation_y_deg": 0.0},
		{"type": "lamp", "position": Vector3(3.8, 0.59, 2.0), "rotation_y_deg": 0.0},
		{"type": "cabinet", "id": "lens_case", "position": Vector3(-5.6, 0, 2.0), "rotation_y_deg": 0.0, "display_name": "Telescope Cabinet", "description": "Polished brass eyepieces and star-filters.", "art_id": "cabinet"},
	], [
		{"id": "orrery", "unlocked": false},
		{"id": "exit_door", "unlocked": false},
	], "Align the planetarium rings to match the Star Chart.", [
		"Read the Star Chart on the front-left desk.",
		"Rotate the planetarium rings to North (0°), East (90°), South (180°), West (270°).",
		"Focus the starbeam to reveal the Observatory Key and unlock the exit.",
	])
