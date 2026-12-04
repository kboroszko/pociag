class_name InspectArtWidget
extends Control
## Renders an ornate close-up vintage illustration for the InspectPanel.

var art_id: String = "inspect"


func _ready() -> void:
	custom_minimum_size = Vector2(148, 148)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func set_art(new_art_id: String) -> void:
	art_id = new_art_id
	queue_redraw()


func _draw() -> void:
	var f: Font = ThemeDB.fallback_font
	VintageIcons.draw_inspect_closeup(self, art_id, Rect2(Vector2.ZERO, size), f)
