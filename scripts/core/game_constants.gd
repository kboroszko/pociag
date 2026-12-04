class_name GameConstants
extends RefCounted
## Shared project-wide constants for Nocturne Express (and legacy diorama helpers).

const INITIAL_LEVEL_ID: String = "carriage_01"

const LEVEL_CATALOG: Dictionary = {
	"carriage_01": "res://data/levels/carriage_01.tres",
	"carriage_02": "res://data/levels/carriage_02.tres",
	"carriage_03": "res://data/levels/carriage_03.tres",
}

const CARRIAGE_ORDER: Array[String] = [
	"carriage_01",
	"carriage_02",
	"carriage_03",
]

const DEFAULT_ISLAND_RADIUS: float = 10.0
const ISLAND_WALK_MARGIN: float = 1.1
const PLAYER_DEFAULT_SPEED: float = 4.2
const DEFAULT_CAMERA_ZOOM: float = 9.2
const MIN_CAMERA_ZOOM: float = 6.5
const MAX_CAMERA_ZOOM: float = 13.0

const MAIN_MENU_SCENE: String = "res://scenes/ui/main_menu.tscn"
const GAME_WORLD_SCENE: String = "res://scenes/gameplay/game_world.tscn"

const INVENTORY_SLOT_COUNT: int = 5
