class_name GameConstants
extends RefCounted
## Shared project-wide constants for Islet Bloom.

const INITIAL_LEVEL_ID: String = "level_001"

const LEVEL_CATALOG: Dictionary = {
	"level_001": "res://data/levels/level_001.tres",
}

const DEFAULT_ISLAND_RADIUS: float = 10.0
const ISLAND_WALK_MARGIN: float = 1.1
const PLAYER_DEFAULT_SPEED: float = 4.6
const DEFAULT_CAMERA_ZOOM: float = 13.5
const MIN_CAMERA_ZOOM: float = 8.0
const MAX_CAMERA_ZOOM: float = 20.0

const MAIN_MENU_SCENE: String = "res://scenes/ui/main_menu.tscn"
const GAME_WORLD_SCENE: String = "res://scenes/gameplay/game_world.tscn"
