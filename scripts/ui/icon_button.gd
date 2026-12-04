class_name VintageIconButton
extends Button
## Subtle vintage dark-and-brass icon button (used for Help/Hints and Settings).

@export var icon_kind: String = "hint"


func _ready() -> void:
	text = ""
	UIThemeHelper.style_button(self, "neutral", 10)
	queue_redraw()


func _draw() -> void:
	var pad: float = 10.0
	var r := Rect2(Vector2(pad, pad), size - Vector2(pad * 2.0, pad * 2.0))
	VintageIcons.draw_icon(self, icon_kind, r, UIThemeHelper.COLOR_TEXT_CREAM)
