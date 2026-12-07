extends SceneTree
## Generates the 3 Orient Express carriage LevelDefinition resources cleanly.

func _init() -> void:
	_build_c1()
	_build_c2()
	_build_c3()
	var g1: GDScript = load("res://tools/generate_carriages_1_15.gd")
	var g2: GDScript = load("res://tools/generate_carriages_16_30.gd")
	g1.call("build_all")
	g2.call("build_all")
	print("Generated carriage_01.tres .. carriage_30.tres")
	quit()


func _build_c1() -> void:
	var pdef := PuzzleDefinition.new()
	pdef.puzzle_id = "puzzle_carriage_01"
	pdef.objective_text = "Search the suitcases for tools."
	pdef.goal_type = "carriage_exit"
	pdef.goal_position = Vector2(7.6, 0.0)
	pdef.goal_radius = 1.6
	pdef.boundary_radius = 12.0
	pdef.hints = [
		"Open every suitcase in the carriage — one holds a useful tool.",
		"Use the Screwdriver on the loose mahogany wall panel between the back windows.",
		"Select the Small Brass Key in your inventory bar to unlock the exit door.",
	]
	pdef.initial_objects = [
		{"id": "suitcase_1", "interacted": false},
		{"id": "suitcase_2", "interacted": false},
		{"id": "suitcase_3", "interacted": false, "pickup_item": "screwdriver", "pickup_name": "Screwdriver"},
		{"id": "suitcase_4", "interacted": false},
		{"id": "loose_panel", "unlocked": false},
		{"id": "glass_cabinet", "unlocked": false},
		{"id": "exit_door", "unlocked": false},
	]

	var ldef := LevelDefinition.new()
	ldef.level_id = "carriage_01"
	ldef.level_name = "Carriage 1 — The Awakening"
	ldef.carriage_theme = "luxury"
	ldef.lighting_mood = "luxury_warm"
	ldef.walk_bounds = Rect2(-7.1, -2.45, 14.2, 4.9)
	ldef.wakeup_on_start = true
	ldef.player_spawn = Vector3(-5.6, 0.0, 0.3)
	ldef.placed_objects = [
		{"type": "suitcase", "id": "suitcase_1", "position": Vector3(-6.2, 0, -2.0), "rotation_y_deg": 20.0, "display_name": "Leather Suitcase", "description": "Neatly folded silk scarves inside, smelling faintly of lavender. Nothing useful here.", "art_id": "suitcase"},
		{"type": "velvet_sofa", "position": Vector3(-3.6, 0, -2.35), "rotation_y_deg": 0.0},
		{"type": "table", "position": Vector3(-3.6, 0, -1.05), "rotation_y_deg": 0.0},
		{"type": "story_prop", "id": "coffee_cups", "prop_model": "coffee_cups", "position": Vector3(-3.75, 0.59, -1.05), "rotation_y_deg": 12.0, "display_name": "Two Coffee Cups", "description": "Both porcelain cups are still half-full, though stone cold. Whoever sat here left in a hurry.", "art_id": "coffee_cups"},
		{"type": "lamp", "position": Vector3(-3.28, 0.59, -1.05), "rotation_y_deg": 0.0},
		{"type": "suitcase", "id": "suitcase_2", "position": Vector3(-1.3, 0, -2.1), "rotation_y_deg": -16.0, "display_name": "Passenger Valise", "description": "A tarnished brass monocle and blank calling cards — nothing that will open a locked door.", "art_id": "suitcase"},
		{"type": "wall_panel", "id": "loose_panel", "position": Vector3(0.0, 0.45, -3.10), "rotation_y_deg": 0.0, "display_name": "Loose Wooden Panel", "description": "Four brass screws along the mahogany trim sit half-unthreaded. A screwdriver could pry this panel off.", "art_id": "wall_panel"},
		{"type": "suitcase", "id": "suitcase_3", "position": Vector3(3.3, 0, -2.05), "rotation_y_deg": -28.0, "display_name": "Checked Suitcase", "description": "You already took the screwdriver from inside.", "art_id": "screwdriver"},
		{"type": "cabinet", "id": "glass_cabinet", "position": Vector3(6.35, 0, -1.85), "rotation_y_deg": -90.0, "display_name": "Glass Display Cabinet", "description": "Behind the locked glass gleams an ornate golden pocket astrolabe. There is no keyhole in sight.", "art_id": "cabinet"},
		{"type": "suitcase", "id": "suitcase_4", "position": Vector3(-5.6, 0, 2.15), "rotation_y_deg": 18.0, "display_name": "Traveler's Case", "description": "A pair of mothballed leather gloves and a snapped luggage strap.", "art_id": "suitcase"},
		{"type": "velvet_sofa", "position": Vector3(-3.0, 0, 2.25), "rotation_y_deg": 180.0},
		{"type": "table", "position": Vector3(-0.8, 0, 2.1), "rotation_y_deg": 0.0},
		{"type": "story_prop", "id": "newspaper", "prop_model": "newspaper", "position": Vector3(-0.98, 0.59, 2.1), "rotation_y_deg": -10.0, "display_name": "Old Newspaper", "description": "Headlines announce a midnight express departure, yet the printed date is smudged beyond recognition.", "art_id": "newspaper"},
		{"type": "story_prop", "id": "wristwatch", "prop_model": "wristwatch", "position": Vector3(-0.52, 0.59, 2.1), "rotation_y_deg": 25.0, "display_name": "Stopped Wristwatch", "description": "A tarnished brass wristwatch frozen at 11:47. No matter how you turn the crown, the hands refuse to move.", "art_id": "wristwatch"},
		{"type": "velvet_sofa", "position": Vector3(1.8, 0, 2.25), "rotation_y_deg": 180.0},
		{"type": "table", "position": Vector3(4.3, 0, 2.1), "rotation_y_deg": 0.0},
		{"type": "story_prop", "id": "photo_frame", "prop_model": "photo_frame", "position": Vector3(4.15, 0.59, 2.1), "rotation_y_deg": -18.0, "display_name": "Scratched Photograph", "description": "Two travelers stand beside a snowy railway platform. One face has been violently scratched out.", "art_id": "photo_frame"},
		{"type": "lamp", "position": Vector3(4.56, 0.59, 2.1), "rotation_y_deg": 0.0},
	]
	ldef.puzzle_definition = pdef
	ResourceSaver.save(ldef, "res://data/levels/carriage_01.tres")


func _build_c2() -> void:
	var pdef := PuzzleDefinition.new()
	pdef.puzzle_id = "puzzle_carriage_02"
	pdef.objective_text = "Search the luggage for a replacement fuse."
	pdef.goal_type = "carriage_exit"
	pdef.goal_position = Vector2(7.6, 0.0)
	pdef.goal_radius = 1.6
	pdef.boundary_radius = 12.0
	pdef.hints = [
		"Inspect the wall fuse box near the back-left corner, then search the suitcases for a spare fuse.",
		"Once the lights are back on, look for a Heavy Brass Weight on a table to break the glass cabinet.",
		"Select the Carriage Key from the cabinet to unlock the exit door.",
	]
	pdef.initial_objects = [
		{"id": "fuse_box", "unlocked": false},
		{"id": "suitcase_c2_1", "interacted": false},
		{"id": "suitcase_c2_2", "interacted": false, "pickup_item": "fuse", "pickup_name": "Replacement Fuse"},
		{"id": "heavy_weight", "collected": false},
		{"id": "glass_cabinet", "unlocked": false},
		{"id": "exit_door", "unlocked": false},
	]

	var ldef := LevelDefinition.new()
	ldef.level_id = "carriage_02"
	ldef.level_name = "Carriage 2 — The Lights"
	ldef.carriage_theme = "dark_luxury"
	ldef.lighting_mood = "dark_suspense"
	ldef.walk_bounds = Rect2(-7.1, -2.45, 14.2, 4.9)
	ldef.wakeup_on_start = false
	ldef.player_spawn = Vector3(-6.0, 0.0, 0.0)
	ldef.placed_objects = [
		{"type": "cabinet", "id": "glass_cabinet", "position": Vector3(-6.35, 0, -1.95), "rotation_y_deg": 90.0, "display_name": "Glass Display Cabinet", "description": "A brass carriage key hangs behind thick glass.", "art_id": "cabinet"},
		{"type": "fuse_box", "id": "fuse_box", "position": Vector3(-3.6, 1.06, -3.10), "rotation_y_deg": 0.0, "display_name": "Electrical Fuse Box", "description": "One porcelain fuse is missing, leaving the entire carriage shrouded in darkness.", "art_id": "fuse_box"},
		{"type": "mirror", "id": "mirror", "position": Vector3(-1.8, 0.0, -3.08), "rotation_y_deg": 0.0, "display_name": "Tall Vanity Mirror", "description": "Your reflection stayed staring back from the glass a full heartbeat after you stepped away.", "art_id": "mirror"},
		{"type": "suitcase", "id": "suitcase_c2_2", "position": Vector3(0.2, 0, -2.15), "rotation_y_deg": 14.0, "display_name": "Technician's Case", "description": "You already took the replacement fuse from inside.", "art_id": "fuse"},
		{"type": "window_silhouette", "id": "window_silhouette", "position": Vector3(1.8, 0.0, -2.90), "rotation_y_deg": 0.0, "display_name": "Shadow in the Window", "description": "A motionless passenger silhouette stood just outside the glass... yet the train is rushing through the night.", "art_id": "window_silhouette"},
		{"type": "velvet_sofa", "id": "engraved_seat", "action_kind": "inspect", "position": Vector3(4.2, 0, -2.35), "rotation_y_deg": 0.0, "display_name": "Engraved Velvet Seat", "description": "Carved neatly into the dark mahogany armrest is a passenger's name... your own name.", "art_id": "engraved_seat"},
		{"type": "luggage_rack", "position": Vector3(6.3, 0, -2.65), "rotation_y_deg": 0.0},
		{"type": "table", "position": Vector3(-3.2, 0, -1.25), "rotation_y_deg": 0.0},
		{"type": "story_prop", "id": "ticket", "prop_model": "ticket", "position": Vector3(-3.2, 0.59, -1.25), "rotation_y_deg": -20.0, "display_name": "Punched Train Ticket", "description": "Class I Passage. Someone violently crossed out the destination city in black ink.", "art_id": "ticket"},
		{"type": "suitcase", "id": "suitcase_c2_1", "position": Vector3(-5.6, 0, 2.1), "rotation_y_deg": 24.0, "display_name": "Overnight Bag", "description": "A folded railway timetable with half the station names inked out.", "art_id": "suitcase"},
		{"type": "velvet_sofa", "position": Vector3(-2.8, 0, 2.25), "rotation_y_deg": 180.0},
		{"type": "table", "position": Vector3(0.2, 0, 2.1), "rotation_y_deg": 0.0},
		{"type": "story_prop", "id": "heavy_weight", "prop_model": "heavy_weight", "pickup_item": "heavy_weight", "position": Vector3(0.2, 0.59, 2.1), "rotation_y_deg": 0.0, "display_name": "Heavy Brass Weight", "description": "A solid brass-and-iron counterweight. Heavy enough to shatter glass.", "art_id": "heavy_weight"},
		{"type": "velvet_sofa", "position": Vector3(2.9, 0, 2.25), "rotation_y_deg": 180.0},
		{"type": "table", "position": Vector3(5.4, 0, 2.05), "rotation_y_deg": 0.0},
		{"type": "lamp", "position": Vector3(5.4, 0.59, 2.05), "rotation_y_deg": 0.0},
	]
	ldef.puzzle_definition = pdef
	ResourceSaver.save(ldef, "res://data/levels/carriage_02.tres")


func _build_c3() -> void:
	var pdef := PuzzleDefinition.new()
	pdef.puzzle_id = "puzzle_carriage_03"
	pdef.objective_text = "Activate the lever and the floor platform."
	pdef.goal_type = "carriage_exit"
	pdef.goal_position = Vector2(7.6, 0.0)
	pdef.goal_radius = 1.6
	pdef.boundary_radius = 12.0
	pdef.hints = [
		"Push or pull the Luggage Trolley next to the Heavy Steamer Trunk to load and move it.",
		"Moving the Heavy Trunk reveals a hidden mechanical lever against the back wall.",
		"Push the Heavy Cargo Crate onto the brass Floor Pressure Platform to unlock the exit.",
	]
	pdef.initial_objects = [
		{"id": "conductor_trunk", "interacted": false},
		{"id": "hidden_lever", "interacted": false},
		{"id": "exit_door", "unlocked": false},
	]

	var ldef := LevelDefinition.new()
	ldef.level_id = "carriage_03"
	ldef.level_name = "Carriage 3 — The Baggage Car"
	ldef.carriage_theme = "baggage"
	ldef.lighting_mood = "baggage_industrial"
	ldef.walk_bounds = Rect2(-7.1, -2.45, 14.2, 4.9)
	ldef.wakeup_on_start = false
	ldef.player_spawn = Vector3(-6.3, 0.0, 0.0)
	ldef.placed_objects = [
		{"type": "luggage_rack", "position": Vector3(-6.3, 0, -2.72), "rotation_y_deg": 0.0},
		{"type": "suitcase", "id": "label_personal", "action_kind": "inspect", "position": Vector3(-5.9, 0, -1.95), "rotation_y_deg": 16.0, "display_name": "Tag: Personal Belongings", "description": "A strapped leather case tagged 'Personal Belongings — Compartment 4'.", "art_id": "luggage_tag"},
		{"type": "crate_wood", "id": "crate_light", "position": Vector3(-4.0, 0, -1.75), "rotation_y_deg": 0.0, "scale": 0.72, "movable": true, "display_name": "Small Hatbox Crate", "description": "A light wooden crate — easy to push and pull, though too light to hold down a floor switch.", "art_id": "crate"},
		{"type": "crate_heavy", "id": "crate_heavy_1", "position": Vector3(-1.6, 0, -1.85), "rotation_y_deg": 0.0, "display_name": "Tag: Confiscated Items", "description": "An iron-bound crate stamped 'Confiscated Items' in red ink. Far too heavy to budge by hand.", "art_id": "luggage_tag"},
		{"type": "suitcase", "id": "label_unclaimed", "action_kind": "inspect", "position": Vector3(0.6, 0, -2.1), "rotation_y_deg": -14.0, "display_name": "Tag: Unclaimed Luggage", "description": "A dusty trunk labeled 'Unclaimed Luggage'. Nobody stepped off to claim it.", "art_id": "luggage_tag"},
		{"type": "lever", "id": "hidden_lever", "position": Vector3(3.8, 0, -2.82), "rotation_y_deg": 0.0, "display_name": "Hidden Mechanical Lever", "description": "A heavy brass-and-iron lever linked to the baggage car exit bolts.", "art_id": "lever"},
		{"type": "trunk", "id": "heavy_trunk", "position": Vector3(3.8, 0, -1.95), "rotation_y_deg": 0.0, "display_name": "Heavy Steamer Trunk", "description": "Far too heavy to move without the luggage trolley. Tucked inside the top strap is a child's crayon drawing:\n\"Daddy said we would get off together.\"", "art_id": "child_drawing"},
		{"type": "luggage_rack", "position": Vector3(6.3, 0, -2.72), "rotation_y_deg": 0.0},
		{"type": "trolley", "id": "luggage_trolley", "position": Vector3(-1.8, 0, 0.0), "rotation_y_deg": 0.0, "display_name": "Luggage Trolley", "description": "A brass-railed wheeled luggage trolley.", "art_id": "trolley"},
		{"type": "trunk", "id": "conductor_trunk", "position": Vector3(-5.4, 0, 1.95), "rotation_y_deg": 180.0, "display_name": "Old Conductor's Trunk", "description": "Inside lies an old navy conductor's uniform with tarnished brass buttons. The name badge has been torn away.", "art_id": "conductor_uniform"},
		{"type": "crate_wood", "id": "crate_cargo", "position": Vector3(-2.6, 0, 1.65), "rotation_y_deg": 0.0, "scale": 1.0, "movable": true, "display_name": "Heavy Cargo Crate", "description": "Solid timber packed with brass fittings. Heavy enough to trigger a floor pressure platform.", "art_id": "crate"},
		{"type": "crate_heavy", "id": "crate_heavy_2", "position": Vector3(1.2, 0, 1.85), "rotation_y_deg": 0.0, "display_name": "Tag: Evidence", "description": "A sealed iron-strapped crate tagged 'Evidence'. Completely immovable.", "art_id": "luggage_tag"},
		{"type": "pressure_plate", "id": "pressure_plate", "position": Vector3(4.8, 0, 1.05), "rotation_y_deg": 0.0, "display_name": "Floor Pressure Platform", "description": "A spring-loaded brass floor platform wired to the exit lock. Requires a heavy wooden crate on top.", "art_id": "pressure_plate"},
	]
	ldef.puzzle_definition = pdef
	ResourceSaver.save(ldef, "res://data/levels/carriage_03.tres")
