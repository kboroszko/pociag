class_name HUDBadge
extends Control
## Small floating contextual icon badge projected above nearby interactive 3D objects.

var icon_kind: String = "inspect"


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(36, 36)
	size = Vector2(36, 36)
	visible = false


func set_badge(show_badge: bool, kind: String, screen_pos: Vector2) -> void:
	visible = show_badge
	if not show_badge:
		return
	if icon_kind != kind:
		icon_kind = kind
		queue_redraw()
	position = screen_pos - size * 0.5


func _draw() -> void:
	var c: Vector2 = size * 0.5
	var r: float = minf(size.x, size.y) * 0.44
	draw_circle(c, r, Color(0.08, 0.06, 0.05, 0.88))
	draw_arc(c, r, 0.0, TAU, 24, UIThemeHelper.COLOR_GOLD_BRIGHT, 2.0, true)
	VintageIcons.draw_icon(self, icon_kind, Rect2(c - Vector2(r * 0.65, r * 0.65), Vector2(r * 1.30, r * 1.30)), UIThemeHelper.COLOR_TEXT_CREAM)
