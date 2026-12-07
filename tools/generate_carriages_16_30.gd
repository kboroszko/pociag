class_name GenerateCarriages16To30
extends RefCounted
## Builds LevelDefinition .tres files for Carriages 16 through 30 (Acts 4-6).


static func build_all() -> void:
	_c16(); _c17(); _c18(); _c19(); _c20()
	_c21(); _c22(); _c23(); _c24(); _c25()
	_c26(); _c27(); _c28(); _c29(); _c30()


static func _m(cid: String, title: String, theme: String, mood: String, spawn: Vector3, objs: Array[Dictionary], init_objs: Array[Dictionary], obj_text: String, hints: Array[String]) -> void:
	var g1: GDScript = load("res://tools/generate_carriages_1_15.gd")
	g1.call("make_level", cid, title, theme, mood, spawn, objs, init_objs, obj_text, hints)


static func _c16() -> void:
	_m("carriage_16", "Carriage 16 — The Laundry Car", "laundry", "baggage_industrial", Vector3(-6.0, 0.0, 0.0), [
		{"type": "washer", "id": "washer_1", "position": Vector3(-3.6, 0, -2.2), "rotation_y_deg": 0.0, "display_name": "Washer 1 (Delicates)", "description": "Brass drum washer.", "art_id": "washer"},
		{"type": "washer", "id": "washer_2", "position": Vector3(-0.2, 0, -2.2), "rotation_y_deg": 0.0, "display_name": "Washer 2 (Heavy Linen)", "description": "Industrial steam drum washer.", "art_id": "washer"},
		{"type": "washer", "id": "washer_3", "position": Vector3(3.2, 0, -2.2), "rotation_y_deg": 0.0, "display_name": "Washer 3 (Travel Wool)", "description": "Wool-cycle drum washer.", "art_id": "washer"},
		{"type": "suitcase", "id": "basket_delicate", "position": Vector3(-4.8, 0, 2.0), "rotation_y_deg": 10.0, "display_name": "Silk Basket", "description": "Bundled silk evening scarves.", "art_id": "laundry_delicate"},
		{"type": "crate_wood", "id": "basket_linen", "position": Vector3(-1.4, 0, 2.0), "rotation_y_deg": 0.0, "display_name": "Linen Hamper", "description": "Heavy white dining-car tablecloths.", "art_id": "laundry_linen"},
		{"type": "suitcase", "id": "basket_wool", "position": Vector3(2.2, 0, 2.0), "rotation_y_deg": -15.0, "display_name": "Wool Trunk", "description": "Thick passenger wool coats.", "art_id": "laundry_wool"},
		{"type": "table", "position": Vector3(5.2, 0, 1.9), "rotation_y_deg": 0.0},
		{"type": "story_prop", "id": "laundry_cards", "prop_model": "newspaper", "position": Vector3(5.2, 0.59, 1.9), "rotation_y_deg": 0.0, "display_name": "Laundry Instruction Cards", "description": "Run strictly in sequence:\n1st: Washer 1 (Silk) -> Cold / Low\n2nd: Washer 2 (Linen) -> Hot / High\n3rd: Washer 3 (Wool) -> Warm / Med", "art_id": "note_clue"},
	], [
		{"id": "basket_delicate", "interacted": false, "is_container": true, "pickup_item": "laundry_delicate", "pickup_name": "Silk Bundle"},
		{"id": "basket_linen", "interacted": false, "is_container": true, "pickup_item": "laundry_linen", "pickup_name": "Linen Bundle"},
		{"id": "basket_wool", "interacted": false, "is_container": true, "pickup_item": "laundry_wool", "pickup_name": "Wool Bundle"},
		{"id": "washer_1", "unlocked": false}, {"id": "washer_2", "unlocked": false}, {"id": "washer_3", "unlocked": false},
		{"id": "exit_door", "unlocked": false},
	], "Sort laundry bundles, configure all 3 washers, and run them in order.", [
		"Collect Silk, Linen, and Wool bundles from the three baskets.",
		"Read the Instruction Cards: 1st Cold/Low, 2nd Hot/High, 3rd Warm/Med.",
		"Start Washer 1, then Washer 2, then Washer 3 to eject the Laundry Key.",
	])


static func _c17() -> void:
	_m("carriage_17", "Carriage 17 — The Security Car", "security", "security_alert", Vector3(-6.0, 0.0, 0.0), [
		{"type": "security_camera", "id": "cam_1", "position": Vector3(-3.6, 0, -2.9), "rotation_y_deg": 0.0, "display_name": "West Corridor Camera", "description": "Sweeping brass lens monitoring the junction box.", "art_id": "fuse_box"},
		{"type": "security_camera", "id": "cam_2", "position": Vector3(4.8, 0, -2.9), "rotation_y_deg": 0.0, "display_name": "East Corridor Camera", "description": "Watches the control room entrance.", "art_id": "fuse_box"},
		{"type": "control_panel", "id": "camera_panel", "position": Vector3(-3.8, 0, -1.95), "rotation_y_deg": 0.0, "display_name": "Camera Gimbal Console", "description": "Redirects corridor security cameras.", "art_id": "fuse_box"},
		{"type": "fuse_box", "id": "sensor_box", "position": Vector3(0.0, 1.05, -3.1), "rotation_y_deg": 0.0, "display_name": "Sensor Junction Box", "description": "Disconnect and bridge the corridor sensor overrides.", "art_id": "wires"},
		{"type": "wall_panel", "id": "vent_panel", "position": Vector3(2.4, 0.45, -3.1), "rotation_y_deg": 0.0, "display_name": "Ventilation Duct Panel", "description": "Fastened with brass screws. Unscrew with a Screwdriver.", "art_id": "wall_panel"},
		{"type": "control_panel", "id": "alarm_console", "position": Vector3(5.2, 0, -1.95), "rotation_y_deg": 0.0, "display_name": "Control Room Alarm Console", "description": "Swipe the Security Keycard after disabling cameras and sensors.", "art_id": "keycard"},
		{"type": "suitcase", "id": "guard_desk", "position": Vector3(-3.6, 0, 2.0), "rotation_y_deg": 10.0, "display_name": "Guard Tool Case", "description": "Standard maintenance gear.", "art_id": "screwdriver"},
		{"type": "table", "position": Vector3(1.2, 0, 1.9), "rotation_y_deg": 0.0},
		{"type": "story_prop", "id": "sec_log", "prop_model": "blueprint", "position": Vector3(1.2, 0.59, 1.9), "rotation_y_deg": 0.0, "display_name": "Security Override Log", "description": "Sensor Override Pairs:\nCamFeed -> BYPASS\nMotion -> OFF\nDoorMag -> OPEN", "art_id": "blueprint"},
	], [
		{"id": "guard_desk", "interacted": false, "is_container": true, "pickup_item": "screwdriver", "pickup_name": "Screwdriver"},
		{"id": "vent_panel", "unlocked": false},
		{"id": "alarm_console", "unlocked": false},
		{"id": "exit_door", "unlocked": false},
	], "Redirect cameras, bypass sensor wires, get the keycard, and disable the alarm.", [
		"Aim both cameras to Ceiling at the Camera Gimbal Console.",
		"Use the Guard Case Screwdriver on the Ventilation Panel to grab the Keycard.",
		"Wire Sensor Box (CamFeed->BYPASS, Motion->OFF, DoorMag->OPEN), then swipe Keycard at Control Room Console.",
	])


static func _c18() -> void:
	_m("carriage_18", "Carriage 18 — The Elevator Car", "baggage", "baggage_industrial", Vector3(-6.0, 0.0, 0.0), [
		{"type": "elevator_rig", "id": "elevator_rig", "position": Vector3(1.2, 0, -1.6), "rotation_y_deg": 0.0, "display_name": "Counterweight Freight Elevator", "description": "Load >= 30 kg on the left platform and match the right counterweight to reach the upper mezzanine.", "art_id": "trolley"},
		{"type": "table", "position": Vector3(-4.2, 0, -1.9), "rotation_y_deg": 0.0},
		{"type": "story_prop", "id": "w10_prop", "prop_model": "heavy_weight", "position": Vector3(-4.2, 0.59, -1.9), "rotation_y_deg": 0.0, "display_name": "10 kg Iron Weight", "description": "Stamped '10 kg'.", "art_id": "heavy_weight"},
		{"type": "crate_wood", "id": "w20_crate", "position": Vector3(-3.6, 0, 2.0), "rotation_y_deg": 0.0, "display_name": "Counterweight Crate", "description": "Holds a 20 kg brass weight.", "art_id": "heavy_weight"},
		{"type": "crate_wood", "id": "w30_crate", "position": Vector3(4.8, 0, 2.0), "rotation_y_deg": 0.0, "display_name": "Ballast Crate", "description": "Holds a heavy 30 kg iron weight.", "art_id": "heavy_weight"},
		{"type": "table", "position": Vector3(0.4, 0, 2.0), "rotation_y_deg": 0.0},
		{"type": "story_prop", "id": "pulley_note", "prop_model": "newspaper", "position": Vector3(0.4, 0.59, 2.0), "rotation_y_deg": 0.0, "display_name": "Pulley Operator's Chart", "description": "To lift smoothly to the Upper Mezzanine:\nLoad at least 30 kg onto the Left Platform, then set Counterweight equal to Platform Load.", "art_id": "manifest"},
		{"type": "luggage_rack", "position": Vector3(5.6, 0, -2.5), "rotation_y_deg": 0.0},
	], [
		{"id": "w10_prop", "collected": false, "direct_pickup": "weight_10", "pickup_name": "10 kg Weight"},
		{"id": "w20_crate", "interacted": false, "is_container": true, "pickup_item": "weight_20", "pickup_name": "20 kg Weight"},
		{"id": "w30_crate", "interacted": false, "is_container": true, "pickup_item": "weight_30", "pickup_name": "30 kg Weight"},
		{"id": "elevator_rig", "unlocked": false},
		{"id": "exit_door", "unlocked": false},
	], "Collect weights, balance the pulley elevator, and ride up for the key.", [
		"Find the 10 kg, 20 kg, and 30 kg weights around the carriage.",
		"Open the Freight Elevator, load >= 30 kg onto the platform, and match the Counterweight.",
		"Click 'Ride Elevator Up' to claim the Elevator Key and unlock the exit.",
	])


static func _c19() -> void:
	_m("carriage_19", "Carriage 19 — The Archive", "luxury", "luxury_warm", Vector3(-6.0, 0.0, 0.0), [
		{"type": "bookshelf", "id": "frag_1", "position": Vector3(-4.2, 0, -2.6), "display_name": "Filing Rack A", "description": "Page 1 Fragment.", "art_id": "menu_clue"},
		{"type": "bookshelf", "id": "frag_2", "position": Vector3(-1.2, 0, -2.6), "display_name": "Filing Rack B", "description": "Page 1 Margin.", "art_id": "menu_clue"},
		{"type": "cabinet", "id": "frag_3", "position": Vector3(-6.30, 0, -2.05), "rotation_y_deg": 90.0, "display_name": "Ledger Cabinet", "description": "Page 2 Fragment.", "art_id": "menu_clue"},
		{"type": "suitcase", "id": "frag_4", "position": Vector3(-4.6, 0, 2.0), "display_name": "Archive Satchel", "description": "Page 2 Strip.", "art_id": "menu_clue"},
		{"type": "velvet_sofa", "id": "frag_5", "position": Vector3(-1.2, 0, 2.2), "rotation_y_deg": 180.0, "display_name": "Reading Sofa", "description": "Page 3 Seal Fragment.", "art_id": "menu_clue"},
		{"type": "crate_wood", "id": "frag_6", "position": Vector3(2.2, 0, 2.0), "display_name": "Shredder Bin", "description": "Page 3 Corner.", "art_id": "menu_clue"},
		{"type": "table", "id": "evidence_table", "position": Vector3(0.0, 0, -0.3), "display_name": "Evidence Reconstruction Table", "description": "Assemble all 6 shredded document fragments here.", "art_id": "menu_clue"},
		{"type": "control_panel", "id": "archive_terminal", "position": Vector3(5.0, 0, -2.0), "display_name": "Archive Security Terminal", "description": "Enter the 4-digit override code from the reconstructed document.", "art_id": "fuse_box"},
	], [
		{"id": "frag_1", "interacted": false, "clue_bit": "Page 1 Top"},
		{"id": "frag_2", "interacted": false, "clue_bit": "Page 1 Digit 8"},
		{"id": "frag_3", "interacted": false, "clue_bit": "Page 2 Digit 4"},
		{"id": "frag_4", "interacted": false, "clue_bit": "Page 2 Digit 2"},
		{"id": "frag_5", "interacted": false, "clue_bit": "Page 3 Seal"},
		{"id": "frag_6", "interacted": false, "clue_bit": "Page 3 Digit 6"},
		{"id": "exit_door", "unlocked": false},
	], "Collect all 6 shredded fragments, reconstruct the pages, and unlock the terminal.", [
		"Search all 6 filing racks, cabinets, satchel, sofa, and shredder bin for fragments.",
		"Reconstruct the 3 pages at the center Evidence Table to reveal code 8426.",
		"Enter 8426 into the Archive Security Terminal.",
	])


static func _c20() -> void:
	_m("carriage_20", "Carriage 20 — The Boiler Room", "boiler", "boiler_ember", Vector3(-6.0, 0.0, 0.0), [
		{"type": "steam_pipe", "id": "leak_pipe_1", "position": Vector3(-3.8, 0, -2.6), "display_name": "Leaking Steam Pipe 1", "description": "Hissing steam escapes from a split copper flange.", "art_id": "boiler"},
		{"type": "steam_pipe", "id": "leak_pipe_2", "position": Vector3(-0.4, 0, -2.6), "display_name": "Leaking Steam Pipe 2", "description": "Scalding vapor vents from a broken joint.", "art_id": "boiler"},
		{"type": "steam_pipe", "id": "leak_pipe_3", "position": Vector3(3.0, 0, -2.6), "display_name": "Leaking Steam Pipe 3", "description": "Missing its copper coupler.", "art_id": "boiler"},
		{"type": "boiler", "id": "boiler_console", "position": Vector3(4.6, 0, -1.6), "display_name": "Main Boiler & Pressure Console", "description": "Targets: Gauge 1 = 10 bar, Gauge 2 = 7 bar, Gauge 3 = 9 bar.", "art_id": "boiler"},
		{"type": "crate_wood", "id": "pipe_bin_1", "position": Vector3(-4.4, 0, 2.0), "display_name": "Pipe Rack A", "description": "Spare copper couplings.", "art_id": "pipe_connector"},
		{"type": "crate_wood", "id": "pipe_bin_2", "position": Vector3(-1.2, 0, 2.0), "display_name": "Coal & Tool Bin", "description": "Spare brass-flanged pipe.", "art_id": "pipe_connector"},
		{"type": "suitcase", "id": "pipe_bin_3", "position": Vector3(2.0, 0, 2.0), "display_name": "Stoker's Kit", "description": "Emergency pipe connector.", "art_id": "pipe_connector"},
		{"type": "table", "position": Vector3(5.0, 0, 2.0)},
	], [
		{"id": "pipe_bin_1", "interacted": false, "is_container": true, "pickup_item": "pipe_1", "pickup_name": "Pipe Connector 1"},
		{"id": "pipe_bin_2", "interacted": false, "is_container": true, "pickup_item": "pipe_2", "pickup_name": "Pipe Connector 2"},
		{"id": "pipe_bin_3", "interacted": false, "is_container": true, "pickup_item": "pipe_3", "pickup_name": "Pipe Connector 3"},
		{"id": "leak_pipe_1", "unlocked": false}, {"id": "leak_pipe_2", "unlocked": false}, {"id": "leak_pipe_3", "unlocked": false},
		{"id": "exit_door", "unlocked": false},
	], "Seal the 3 leaking steam pipes and balance the boiler pressure gauges.", [
		"Find 3 Copper Pipe Connectors in the bins and stoker's kit.",
		"Select each Pipe Connector to patch all 3 leaking steam pipes.",
		"Set Boiler Valves to [3, 2, 3] so Gauges read 10, 7, and 9 bar.",
	])


static func _c21() -> void:
	_m("carriage_21", "Carriage 21 — The Printing Room", "workshop", "luxury_warm", Vector3(-6.0, 0.0, 0.0), [
		{"type": "printing_press", "id": "printing_press", "position": Vector3(0.2, 0, -1.8), "display_name": "Express Printing Press", "description": "Arrange the 5 brass letter blocks in the chase to print the Express Ticket.", "art_id": "ticket"},
		{"type": "table", "position": Vector3(-4.2, 0, -2.0)},
		{"type": "story_prop", "id": "proof_sheet", "prop_model": "newspaper", "position": Vector3(-4.2, 0.59, -2.0), "display_name": "Printer's Proof Sheet", "description": "Headline missing 5-letter word:\n'POWERED BY _ _ _ _ _'\nSketched beside the margin is a boiling locomotive kettle.", "art_id": "newspaper"},
		{"type": "suitcase", "id": "block_1", "position": Vector3(-5.0, 0, 2.0), "display_name": "Type Tray 1", "description": "Found Block S.", "art_id": "ticket"},
		{"type": "cabinet", "id": "block_2", "position": Vector3(6.20, 0, 1.85), "rotation_y_deg": -105.0, "display_name": "Lead Type Cabinet", "description": "Found Block T.", "art_id": "ticket"},
		{"type": "crate_wood", "id": "block_3", "position": Vector3(-2.0, 0, 2.0), "display_name": "Ink Crate", "description": "Found Block E.", "art_id": "ticket"},
		{"type": "velvet_sofa", "id": "block_4", "position": Vector3(1.2, 0, 2.2), "rotation_y_deg": 180.0, "display_name": "Typesetter's Bench", "description": "Found Block A.", "art_id": "ticket"},
		{"type": "table", "id": "block_5", "position": Vector3(4.2, 0, -2.0), "display_name": "Binding Table", "description": "Found Block M.", "art_id": "ticket"},
	], [
		{"id": "block_1", "interacted": false, "letter": "S"},
		{"id": "block_2", "interacted": false, "letter": "T"},
		{"id": "block_3", "interacted": false, "letter": "E"},
		{"id": "block_4", "interacted": false, "letter": "A"},
		{"id": "block_5", "interacted": false, "letter": "M"},
		{"id": "exit_door", "unlocked": false},
	], "Find all 5 letter blocks, print the ticket, and enter its code at the exit.", [
		"Collect all 5 letter blocks (S, T, E, A, M) around the printing room.",
		"Arrange S-T-E-A-M in the Printing Press to print the ticket (code 5821).",
		"Enter 5821 on the Exit Door keypad.",
	])


static func _c22() -> void:
	_m("carriage_22", "Carriage 22 — The Signal Room", "security", "security_alert", Vector3(-6.0, 0.0, 0.0), [
		{"type": "control_panel", "id": "signal_console", "position": Vector3(-0.8, 0, -2.0), "display_name": "Signal Switchboard", "description": "Four coupled switches drive the four signal lamps.", "art_id": "fuse_box"},
		{"type": "signal_lamp_post", "id": "signal_lamps", "position": Vector3(3.4, 0, -2.3), "display_name": "Railway Signal Mast", "description": "Target Pattern: Lamp 1 ON, Lamp 2 OFF, Lamp 3 OFF, Lamp 4 ON.", "art_id": "fuse_box"},
		{"type": "table", "position": Vector3(-4.4, 0, -2.0)},
		{"type": "story_prop", "id": "dispatch_map", "prop_model": "newspaper", "position": Vector3(-4.4, 0.59, -2.0), "display_name": "Railway Signal Map", "description": "Route Clearance Pattern: [ON, OFF, OFF, ON]\nCoupling: Sw1(1,2) • Sw2(2,3) • Sw3(3,4) • Sw4(1,3)", "art_id": "blueprint"},
		{"type": "velvet_sofa", "position": Vector3(-3.8, 0, 2.2), "rotation_y_deg": 180.0},
		{"type": "table", "position": Vector3(0.4, 0, 2.0)},
		{"type": "lamp", "position": Vector3(0.4, 0.59, 2.0)},
		{"type": "cabinet", "id": "relay_cab", "position": Vector3(-6.30, 0, 1.85), "rotation_y_deg": 90.0, "display_name": "Relay Locker", "description": "Clicking brass relays synchronize with the track mast.", "art_id": "cabinet"},
	], [
		{"id": "signal_console", "unlocked": false},
		{"id": "exit_door", "unlocked": false},
	], "Route the coupled signal switches to match [ON, OFF, OFF, ON].", [
		"Inspect the Railway Signal Map on the left desk.",
		"Open the Signal Switchboard and toggle Switches 1, 2, and 3 UP (leave Switch 4 DOWN).",
		"Once all 4 lamps match [ON, OFF, OFF, ON], step through the exit.",
	])


static func _c23() -> void:
	_m("carriage_23", "Carriage 23 — The Cold Storage", "cold_storage", "cold_frost", Vector3(-6.0, 0.0, 0.0), [
		{"type": "boiler", "id": "cooling_unit", "position": Vector3(-2.6, 0, -2.0), "display_name": "Refrigeration Unit", "description": "Missing 2 copper coolant pipes. Targets: -18°C, -5°C, +2°C.", "art_id": "cold_storage"},
		{"type": "frozen_lock", "id": "frozen_lock", "position": Vector3(6.6, 0, -1.2), "display_name": "Frozen Exit Lock", "description": "Encased in solid blue ice. Redirect thermal exhaust by balancing all 3 vaults.", "art_id": "cold_storage"},
		{"type": "crate_wood", "id": "ice_crate_1", "position": Vector3(-4.4, 0, 2.0), "display_name": "Frosted Crate A", "description": "Contains a Copper Coolant Pipe.", "art_id": "pipe_connector"},
		{"type": "crate_wood", "id": "ice_crate_2", "position": Vector3(0.2, 0, 2.0), "display_name": "Frosted Crate B", "description": "Contains a second Copper Coolant Pipe.", "art_id": "pipe_connector"},
		{"type": "cabinet", "id": "vault_1", "position": Vector3(0.6, 0, -2.5), "display_name": "Vault 1 (-18°C)", "description": "Deep-freeze compartment.", "art_id": "cold_storage"},
		{"type": "cabinet", "id": "vault_2", "position": Vector3(2.8, 0, -2.5), "display_name": "Vault 2 (-5°C)", "description": "Chilled produce compartment.", "art_id": "cold_storage"},
		{"type": "cabinet", "id": "vault_3", "position": Vector3(5.0, 0, -2.5), "display_name": "Vault 3 (+2°C)", "description": "Cellar-cool compartment.", "art_id": "cold_storage"},
		{"type": "table", "position": Vector3(3.8, 0, 2.0)},
	], [
		{"id": "ice_crate_1", "interacted": false, "is_container": true, "pickup_item": "pipe_1", "pickup_name": "Coolant Pipe 1"},
		{"id": "ice_crate_2", "interacted": false, "is_container": true, "pickup_item": "pipe_2", "pickup_name": "Coolant Pipe 2"},
		{"id": "cooling_unit", "unlocked": false},
		{"id": "exit_door", "unlocked": false},
	], "Connect the coolant pipes and balance temperatures to thaw the exit.", [
		"Collect both Copper Coolant Pipes from the frosted crates.",
		"Attach both pipes to the Refrigeration Unit.",
		"Set Coolant Valves to [3, 2, 2] to hit -18°C, -5°C, and +2°C and melt the frozen lock.",
	])


static func _c24() -> void:
	_m("carriage_24", "Carriage 24 — The Art Gallery", "gallery", "gallery_warm", Vector3(-6.0, 0.0, 0.0), [
		{"type": "easel", "id": "easel_1", "position": Vector3(-3.4, 0, -2.1), "display_name": "Painting I (Noon)", "description": "Missing canvas fragments.", "art_id": "photo_frame"},
		{"type": "easel", "id": "easel_2", "position": Vector3(-0.2, 0, -2.1), "display_name": "Painting II (Midnight)", "description": "Missing canvas fragments.", "art_id": "photo_frame"},
		{"type": "easel", "id": "easel_3", "position": Vector3(3.0, 0, -2.1), "display_name": "Painting III (Dawn)", "description": "Missing canvas fragments.", "art_id": "photo_frame"},
		{"type": "cabinet", "id": "gallery_vault", "position": Vector3(-6.25, 0, 1.85), "rotation_y_deg": 90.0, "display_name": "Hidden Gallery Display", "description": "Requires 3 symbols ordered Dawn -> Noon -> Midnight.", "art_id": "cabinet"},
		{"type": "table", "position": Vector3(-4.2, 0, 1.9)},
		{"type": "story_prop", "id": "curator_plaque", "prop_model": "newspaper", "position": Vector3(-4.2, 0.59, 1.9), "display_name": "Curator's Exhibition Plaque", "description": "Order symbols Dawn -> Noon -> Midnight:\nPainting III (Dawn), Painting I (Noon), Painting II (Midnight).", "art_id": "note_clue"},
		{"type": "suitcase", "id": "pfrag_1", "position": Vector3(-5.4, 0, -2.1), "display_name": "Curator Case", "description": "Canvas shard 1.", "art_id": "photo_frame"},
		{"type": "velvet_sofa", "id": "pfrag_2", "position": Vector3(-1.4, 0, 2.2), "rotation_y_deg": 180.0, "display_name": "Velvet Bench 1", "description": "Canvas shard 2.", "art_id": "photo_frame"},
		{"type": "velvet_sofa", "id": "pfrag_3", "position": Vector3(2.0, 0, 2.2), "rotation_y_deg": 180.0, "display_name": "Velvet Bench 2", "description": "Canvas shard 3.", "art_id": "photo_frame"},
		{"type": "crate_wood", "id": "pfrag_4", "position": Vector3(5.2, 0, -2.1), "display_name": "Art Crate A", "description": "Canvas shard 4.", "art_id": "photo_frame"},
		{"type": "table", "id": "pfrag_5", "position": Vector3(-2.8, 0, 0.4), "display_name": "Side Pedestal A", "description": "Canvas shard 5.", "art_id": "photo_frame"},
		{"type": "table", "id": "pfrag_6", "position": Vector3(2.2, 0, 0.4), "display_name": "Side Pedestal B", "description": "Canvas shard 6.", "art_id": "photo_frame"},
	], [
		{"id": "pfrag_1", "interacted": false}, {"id": "pfrag_2", "interacted": false},
		{"id": "pfrag_3", "interacted": false}, {"id": "pfrag_4", "interacted": false},
		{"id": "pfrag_5", "interacted": false}, {"id": "pfrag_6", "interacted": false},
		{"id": "gallery_vault", "unlocked": false}, {"id": "exit_door", "unlocked": false},
	], "Recover 6 painting fragments, restore all 3 paintings, and open the display.", [
		"Collect all 6 canvas fragments hidden around the gallery.",
		"Interact with all 3 Easels to restore them (CRWN=Dawn, CHAL=Noon, FETH=Midnight).",
		"Enter CRWN - CHAL - FETH on the Hidden Gallery Display.",
	])


static func _c25() -> void:
	_m("carriage_25", "Carriage 25 — The Laboratory", "laboratory", "lab_alchemical", Vector3(-6.0, 0.0, 0.0), [
		{"type": "lab_bench", "id": "lab_bench", "position": Vector3(0.4, 0, -2.0), "display_name": "Pressurized Reaction Chamber", "description": "Combine the correct reagents in order to pressurize the sealed compartment.", "art_id": "flask_a"},
		{"type": "table", "position": Vector3(4.6, 0, -2.0)},
		{"type": "story_prop", "id": "lab_notebook", "prop_model": "blueprint", "position": Vector3(4.6, 0.59, -2.0), "display_name": "Chemist's Lab Notebook", "description": "Formula: Mix strictly from Lowest to Highest Boiling Point:\n1. Emerald Ether (35°C)\n2. Cobalt Reagent (62°C)\n3. Amber Catalyst (88°C)\nNever add Crimson Salt!", "art_id": "notebook"},
		{"type": "table", "position": Vector3(-4.2, 0, 1.9)},
		{"type": "story_prop", "id": "comp_ether", "prop_model": "flask_a", "position": Vector3(-4.2, 0.59, 1.9), "display_name": "Emerald Ether", "description": "Boiling point: 35°C.", "art_id": "flask_a"},
		{"type": "table", "position": Vector3(-0.8, 0, 1.9)},
		{"type": "story_prop", "id": "comp_cobalt", "prop_model": "flask_b", "position": Vector3(-0.8, 0.59, 1.9), "display_name": "Cobalt Reagent", "description": "Boiling point: 62°C.", "art_id": "flask_b"},
		{"type": "table", "position": Vector3(2.8, 0, 1.9)},
		{"type": "story_prop", "id": "comp_amber", "prop_model": "flask_c", "position": Vector3(2.8, 0.59, 1.9), "display_name": "Amber Catalyst", "description": "Boiling point: 88°C.", "art_id": "flask_c"},
		{"type": "cabinet", "id": "chem_cab", "position": Vector3(-6.30, 0, -1.95), "rotation_y_deg": 90.0, "display_name": "Reagent Locker", "description": "Sealed glass vials of Crimson Salt sit labeled 'VOLATILE'.", "art_id": "cabinet"},
	], [
		{"id": "lab_bench", "unlocked": false},
		{"id": "exit_door", "unlocked": false},
	], "Deduce the safe chemical sequence and trigger the reaction.", [
		"Read the Chemist's Lab Notebook on the front-left table.",
		"Order by boiling point: Emerald Ether (35°C) -> Cobalt Reagent (62°C) -> Amber Catalyst (88°C).",
		"Mix those three in order at the Reaction Chamber to pop open the Lab Key.",
	])


static func _c26() -> void:
	_m("carriage_26", "Carriage 26 — The Passenger Cabin", "luxury", "luxury_warm", Vector3(-6.0, 0.0, 0.0), [
		{"type": "cabinet", "id": "lock_1", "position": Vector3(-4.8, 0, -2.5), "display_name": "Lock 1: Brass Drawer", "description": "Mini-puzzle compartment A.", "art_id": "cabinet"},
		{"type": "fuse_box", "id": "lock_2", "position": Vector3(-1.8, 1.05, -3.1), "display_name": "Lock 2: Wall Safe", "description": "Mini-puzzle compartment B.", "art_id": "fuse_box"},
		{"type": "trunk", "id": "lock_3", "position": Vector3(1.2, 0, -2.2), "display_name": "Lock 3: Cabin Trunk", "description": "Mini-puzzle compartment C.", "art_id": "clock"},
		{"type": "suitcase", "id": "lock_4", "position": Vector3(-3.8, 0, 2.0), "display_name": "Lock 4: Jewel Box", "description": "Mini-puzzle compartment D.", "art_id": "suitcase"},
		{"type": "table", "id": "lock_5", "position": Vector3(0.4, 0, 2.0), "display_name": "Lock 5: Writing Desk", "description": "Mini-puzzle compartment E.", "art_id": "table"},
		{"type": "table", "position": Vector3(4.2, 0, -1.9)},
		{"type": "story_prop", "id": "wall_diagram", "prop_model": "newspaper", "position": Vector3(4.2, 0.59, -1.9), "display_name": "Wall Combination Diagram", "description": "Central Door Ordering Rule:\n[C] - [A] - [E] - [B] - [D]", "art_id": "blueprint"},
		{"type": "velvet_sofa", "position": Vector3(4.0, 0, 2.2), "rotation_y_deg": 180.0},
	], [
		{"id": "lock_1", "unlocked": false}, {"id": "lock_2", "unlocked": false},
		{"id": "lock_3", "unlocked": false}, {"id": "lock_4", "unlocked": false},
		{"id": "lock_5", "unlocked": false}, {"id": "exit_door", "unlocked": false},
	], "Unlock all 5 compartments and deduce the central door combination.", [
		"Solve each of the 5 compartment locks to reveal clues A=4, B=1, C=9, D=2, E=7.",
		"Read the Wall Diagram: order is [C]-[A]-[E]-[B]-[D] -> 9-4-7-1-2.",
		"Enter 94712 on the Exit Door.",
	])


static func _c27() -> void:
	_m("carriage_27", "Carriage 27 — The Mechanical Carriage", "workshop", "workshop_brass", Vector3(-6.0, 0.0, 0.0), [
		{"type": "lever", "id": "stage_1", "position": Vector3(-4.2, 0, -2.2), "display_name": "Track Switch Lever", "description": "Chain mechanism 1: shifts the overhead platform.", "art_id": "lever"},
		{"type": "table", "id": "stage_2", "position": Vector3(-1.4, 0, -2.0), "display_name": "Weight Release Latch", "description": "Chain mechanism 2: drops a Heavy Weight onto the gear trigger.", "art_id": "heavy_weight"},
		{"type": "machine", "id": "stage_3", "position": Vector3(1.8, 0, -2.0), "display_name": "Gear Drive Station", "description": "Chain mechanism 3: requires the Drive Gear and spins the winding cam.", "art_id": "gear"},
		{"type": "lever", "id": "stage_4", "position": Vector3(5.0, 0, -2.2), "display_name": "Winding Cam Bolt", "description": "Chain mechanism 4: retracts the final carriage exit bolt.", "art_id": "lever"},
		{"type": "lever", "id": "reset_lever", "position": Vector3(-4.6, 0, 2.0), "display_name": "System Reset Lever", "description": "Rewinds the entire chain reaction if triggered out of order.", "art_id": "lever"},
		{"type": "crate_wood", "id": "chest_weight", "position": Vector3(-1.2, 0, 2.0), "display_name": "Ballast Chest", "description": "Contains the Heavy Weight.", "art_id": "heavy_weight"},
		{"type": "suitcase", "id": "chest_gear", "position": Vector3(2.4, 0, 2.0), "display_name": "Clockwork Chest", "description": "Contains the missing Drive Gear.", "art_id": "gear"},
		{"type": "velvet_sofa", "position": Vector3(5.0, 0, 2.2), "rotation_y_deg": 180.0},
	], [
		{"id": "chest_weight", "interacted": false, "is_container": true, "pickup_item": "heavy_weight", "pickup_name": "Heavy Weight"},
		{"id": "chest_gear", "interacted": false, "is_container": true, "pickup_item": "drive_gear", "pickup_name": "Drive Gear"},
		{"id": "stage_2", "unlocked": false}, {"id": "stage_3", "unlocked": false},
		{"id": "exit_door", "unlocked": false},
	], "Install missing parts and trigger the chain reaction in order.", [
		"Find the Heavy Weight and Drive Gear in the two chests.",
		"Load the Weight at Stage 2 and Drive Gear at Stage 3.",
		"Activate Stage 1 -> Stage 2 -> Stage 3 -> Stage 4 in strict order (use Reset Lever if jammed).",
	])


static func _c28() -> void:
	_m("carriage_28", "Carriage 28 — The Mirror Carriage", "mirror_hall", "observatory_starlight", Vector3(-6.0, 0.0, 0.0), [
		{"type": "control_panel", "id": "mirror_console", "position": Vector3(-4.2, 0, -2.0), "display_name": "Optical Mirror Alignment Board", "description": "Mount the Splitting Lens and aim mirrors so beams hit both exit sensors simultaneously.", "art_id": "mirror_laser"},
		{"type": "mirror_stand", "id": "mir_1", "position": Vector3(-1.6, 0, -1.2), "display_name": "Mirror Stand A", "description": "Polished silvered optical mirror.", "art_id": "mirror"},
		{"type": "mirror_stand", "id": "mir_2", "position": Vector3(1.6, 0, -1.8), "display_name": "Mirror Stand B", "description": "Polished upper-corridor mirror.", "art_id": "mirror"},
		{"type": "mirror_stand", "id": "mir_3", "position": Vector3(1.6, 0, 1.4), "display_name": "Mirror Stand C", "description": "Polished lower-corridor mirror.", "art_id": "mirror"},
		{"type": "table", "position": Vector3(-4.0, 0, 2.0)},
		{"type": "story_prop", "id": "lens_pedestal", "prop_model": "splitting_lens", "position": Vector3(-4.0, 0.59, 2.0), "display_name": "Crystal Splitting Lens", "description": "Splits a beam straight forward and 90 degrees sideways.", "art_id": "splitting_lens"},
		{"type": "crate_heavy", "id": "pillar_obs", "position": Vector3(4.2, 0, -0.2), "display_name": "Optical Pillar", "description": "Blocks direct straight beams — reflect around it!", "art_id": "crate"},
		{"type": "table", "position": Vector3(5.6, 0, 2.0)},
		{"type": "lamp", "position": Vector3(5.6, 0.59, 2.0)},
	], [
		{"id": "lens_pedestal", "collected": false, "direct_pickup": "splitting_lens", "pickup_name": "Splitting Lens"},
		{"id": "mirror_console", "unlocked": false},
		{"id": "exit_door", "unlocked": false},
	], "Mount the Splitting Lens and align mirrors to hit both light sensors.", [
		"Pick up the Crystal Splitting Lens from the front-left table.",
		"Open the Optical Mirror Alignment Board and tap (1,1) to insert the Lens.",
		"Rotate mirrors so both GOAL sensors light up: Lens \\, (2,1) /, (2,0) /, (1,3) \\.",
	])


static func _c29() -> void:
	_m("carriage_29", "Carriage 29 — The Control Center", "security", "security_alert", Vector3(-6.0, 0.0, 0.0), [
		{"type": "generator", "id": "power_console", "position": Vector3(-4.0, 0, -2.0), "display_name": "Power Bus Console", "description": "Connect the Power Bus per the Route Dispatch Sheet.", "art_id": "fuse_box"},
		{"type": "boiler", "id": "brake_console", "position": Vector3(-0.4, 0, -2.0), "display_name": "Pneumatic Brake Console", "description": "Pressurize Front & Rear brake lines to 8 bar and 9 bar.", "art_id": "boiler"},
		{"type": "orrery", "id": "nav_console", "position": Vector3(3.0, 0, -1.8), "display_name": "Navigation Compass Console", "description": "Set route bearings per the Route Dispatch Sheet.", "art_id": "orrery"},
		{"type": "control_panel", "id": "throttle_console", "position": Vector3(5.4, 0, 0.8), "display_name": "Main Locomotive Throttle", "description": "Enter Destination Code once Power, Braking, and Navigation are online.", "art_id": "fuse_box"},
		{"type": "table", "position": Vector3(-3.8, 0, 2.0)},
		{"type": "story_prop", "id": "dispatch_sheet", "prop_model": "blueprint", "position": Vector3(-3.8, 0.59, 2.0), "display_name": "Route Dispatch Sheet", "description": "Express Final Approach:\n• Power Bus: Power->MAIN, Brake->24V, Nav->COMP\n• Bearings: N - E - N\n• Destination Code: 4829", "art_id": "blueprint"},
		{"type": "velvet_sofa", "position": Vector3(0.4, 0, 2.2), "rotation_y_deg": 180.0},
		{"type": "table", "position": Vector3(3.4, 0, 2.0)},
		{"type": "lamp", "position": Vector3(3.4, 0.59, 2.0)},
	], [
		{"id": "power_console", "unlocked": false}, {"id": "brake_console", "unlocked": false},
		{"id": "nav_console", "unlocked": false}, {"id": "throttle_console", "unlocked": false},
		{"id": "exit_door", "unlocked": false},
	], "Restore Power, Braking, and Navigation, then enter Destination Code 4829.", [
		"Restore Power (Power->MAIN, Brake->24V, Nav->COMP), Brakes (Valves [2, 3]), and Nav (N-E-N).",
		"Read the Route Dispatch Sheet for Destination Code 4829.",
		"Enter 4829 at the Main Locomotive Throttle.",
	])


static func _c30() -> void:
	_m("carriage_30", "Carriage 30 — The Final Carriage", "finale", "finale_royal", Vector3(-6.2, 0.0, 0.0), [
		{"type": "master_core", "id": "master_core", "position": Vector3(0.0, 0, 0.40), "display_name": "Central Master Mechanism", "description": "Six interconnected subsystems power the final locomotive seal.", "art_id": "orrery"},
		{"type": "machine", "id": "station_gears", "position": Vector3(-4.2, 0, -2.15), "display_name": "Section I: Master Gears", "description": "Align the Master Gear Train.", "art_id": "gear"},
		{"type": "generator", "id": "station_circuit", "position": Vector3(0.0, 0, -2.35), "display_name": "Section II: Core Circuit", "description": "Route the Core Electrical Bus.", "art_id": "fuse_box"},
		{"type": "valve", "id": "station_valves", "position": Vector3(4.2, 0, -2.15), "display_name": "Section III: Hydraulic Valves", "description": "Target pressure: 7 bar and 6 bar.", "art_id": "fountain"},
		{"type": "clock", "id": "station_clocks", "position": Vector3(-4.6, 0, 2.05), "rotation_y_deg": 25.0, "display_name": "Section IV: Twin Chronometers", "description": "Synchronize Midnight & Dawn.", "art_id": "clock"},
		{"type": "control_panel", "id": "station_weights", "position": Vector3(3.4, 0, 1.95), "rotation_y_deg": -25.0, "display_name": "Section V: Counterweight Scales", "description": "Balance both pans at 35 kg.", "art_id": "heavy_weight"},
		{"type": "cabinet", "id": "station_crest", "position": Vector3(5.6, 0, -2.35), "rotation_y_deg": 0.0, "display_name": "Section VI: Express Crest", "description": "Seal the Royal Express Crest.", "art_id": "cabinet"},
		{"type": "table", "position": Vector3(-6.0, 0, -2.1)},
		{"type": "story_prop", "id": "master_plaque", "prop_model": "blueprint", "position": Vector3(-6.0, 0.59, -2.1), "display_name": "Grand Express Master Plaque", "description": "Activate all 6 subsystems:\nI Gears [2,4,3] • II HV->CORE/GND->SHIELD/SIG->LOCK\nIII Valves [2,2] • IV Clocks 12:00 & 06:00\nV Scales 35kg/35kg • VI Crest CRWN-STAR-KEY-SUN", "art_id": "note_clue"},
	], [
		{"id": "master_core", "unlocked": false},
		{"id": "exit_door", "unlocked": false},
	], "Activate all 6 sections of the Central Master Mechanism.", [
		"Read the Master Plaque near the entrance for all 6 subsystem specifications.",
		"Solve each of the 6 stations around the Central Master Mechanism.",
		"Once all 6 conduits glow gold, step through the Final Door!",
	])
