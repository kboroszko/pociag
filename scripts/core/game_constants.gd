class_name GameConstants
extends RefCounted
## Shared project-wide constants, 30-carriage catalog, and Act metadata for Nocturne Express.

const INITIAL_LEVEL_ID: String = "carriage_01"

const LEVEL_CATALOG: Dictionary = {
	"carriage_01": "res://data/levels/carriage_01.tres",
	"carriage_02": "res://data/levels/carriage_02.tres",
	"carriage_03": "res://data/levels/carriage_03.tres",
	"carriage_04": "res://data/levels/carriage_04.tres",
	"carriage_05": "res://data/levels/carriage_05.tres",
	"carriage_06": "res://data/levels/carriage_06.tres",
	"carriage_07": "res://data/levels/carriage_07.tres",
	"carriage_08": "res://data/levels/carriage_08.tres",
	"carriage_09": "res://data/levels/carriage_09.tres",
	"carriage_10": "res://data/levels/carriage_10.tres",
	"carriage_11": "res://data/levels/carriage_11.tres",
	"carriage_12": "res://data/levels/carriage_12.tres",
	"carriage_13": "res://data/levels/carriage_13.tres",
	"carriage_14": "res://data/levels/carriage_14.tres",
	"carriage_15": "res://data/levels/carriage_15.tres",
	"carriage_16": "res://data/levels/carriage_16.tres",
	"carriage_17": "res://data/levels/carriage_17.tres",
	"carriage_18": "res://data/levels/carriage_18.tres",
	"carriage_19": "res://data/levels/carriage_19.tres",
	"carriage_20": "res://data/levels/carriage_20.tres",
	"carriage_21": "res://data/levels/carriage_21.tres",
	"carriage_22": "res://data/levels/carriage_22.tres",
	"carriage_23": "res://data/levels/carriage_23.tres",
	"carriage_24": "res://data/levels/carriage_24.tres",
	"carriage_25": "res://data/levels/carriage_25.tres",
	"carriage_26": "res://data/levels/carriage_26.tres",
	"carriage_27": "res://data/levels/carriage_27.tres",
	"carriage_28": "res://data/levels/carriage_28.tres",
	"carriage_29": "res://data/levels/carriage_29.tres",
	"carriage_30": "res://data/levels/carriage_30.tres",
	"debug_mitch": "res://data/levels/debug_mitch.tres",
}

const CARRIAGE_ORDER: Array[String] = [
	"carriage_01", "carriage_02", "carriage_03", "carriage_04", "carriage_05",
	"carriage_06", "carriage_07", "carriage_08", "carriage_09", "carriage_10",
	"carriage_11", "carriage_12", "carriage_13", "carriage_14", "carriage_15",
	"carriage_16", "carriage_17", "carriage_18", "carriage_19", "carriage_20",
	"carriage_21", "carriage_22", "carriage_23", "carriage_24", "carriage_25",
	"carriage_26", "carriage_27", "carriage_28", "carriage_29", "carriage_30",
]

const ACT_TITLES: Array[String] = [
	"Act I — Exploration & Interaction",
	"Act II — Mechanical Puzzles",
	"Act III — Logic & Observation",
	"Act IV — Multi-Step Puzzles",
	"Act V — Advanced Combinations",
	"Act VI — Complex Challenges",
]

const CARRIAGE_TITLES: Dictionary = {
	"carriage_01": "Carriage 1 — The Awakening",
	"carriage_02": "Carriage 2 — The Lights",
	"carriage_03": "Carriage 3 — The Baggage Car",
	"carriage_04": "Carriage 4 — The Maintenance Car",
	"carriage_05": "Carriage 5 — The Dining Car",
	"carriage_06": "Carriage 6 — The Greenhouse",
	"carriage_07": "Carriage 7 — The Workshop",
	"carriage_08": "Carriage 8 — The Clockmaker",
	"carriage_09": "Carriage 9 — The Storage Room",
	"carriage_10": "Carriage 10 — The Railway Workshop",
	"carriage_11": "Carriage 11 — The Library",
	"carriage_12": "Carriage 12 — The Kitchen",
	"carriage_13": "Carriage 13 — The Aquarium",
	"carriage_14": "Carriage 14 — The Music Room",
	"carriage_15": "Carriage 15 — The Observatory",
	"carriage_16": "Carriage 16 — The Laundry Car",
	"carriage_17": "Carriage 17 — The Security Car",
	"carriage_18": "Carriage 18 — The Elevator Car",
	"carriage_19": "Carriage 19 — The Archive",
	"carriage_20": "Carriage 20 — The Boiler Room",
	"carriage_21": "Carriage 21 — The Printing Room",
	"carriage_22": "Carriage 22 — The Signal Room",
	"carriage_23": "Carriage 23 — The Cold Storage",
	"carriage_24": "Carriage 24 — The Art Gallery",
	"carriage_25": "Carriage 25 — The Laboratory",
	"carriage_26": "Carriage 26 — The Passenger Cabin",
	"carriage_27": "Carriage 27 — The Mechanical Carriage",
	"carriage_28": "Carriage 28 — The Mirror Carriage",
	"carriage_29": "Carriage 29 — The Control Center",
	"carriage_30": "Carriage 30 — The Final Carriage",
}

const DEFAULT_ISLAND_RADIUS: float = 10.0
const ISLAND_WALK_MARGIN: float = 1.1
const PLAYER_DEFAULT_SPEED: float = 4.2
const DEFAULT_CAMERA_ZOOM: float = 9.2
const MIN_CAMERA_ZOOM: float = 6.5
const MAX_CAMERA_ZOOM: float = 13.0

const MAIN_MENU_SCENE: String = "res://scenes/ui/main_menu.tscn"
const GAME_WORLD_SCENE: String = "res://scenes/gameplay/game_world.tscn"

const INVENTORY_SLOT_COUNT: int = 6
