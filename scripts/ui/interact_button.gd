class_name InteractButton
extends Control
## Large circular contextual interaction button in the bottom-right corner.
## Visible only when the player is near an interactive object or grabbing something.

signal pressed

@export var button_radius: float = 42.0

var _icon_kind: String = "hand"
var _is_pressed: bool = false
var _pulse_time: float = 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	custom_minimum_size = Vector2(button_radius * 2.0 + 12.0, button_radius * 2.0 + 12.0)
	visible = false


func set_context(show_btn: bool, icon_kind: String = "hand") -> void:
	visible = show_btn
	if _icon_kind != icon_kind:
		_icon_kind = icon_kind
		queue_redraw()
	if not show_btn:
		_is_pressed = false


func _process(delta: float) -> void:
	if visible:
		_pulse_time += delta * 3.2
		queue_redraw()


func _gui_input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventScreenTouch:
		var st: InputEventScreenTouch = event as InputEventScreenTouch
		if st.pressed:
			_is_pressed = true
			queue_redraw()
			accept_event()
		elif _is_pressed:
			_is_pressed = false
			queue_redraw()
			if Rect2(Vector2.ZERO, size).has_point(st.position):
				pressed.emit()
			accept_event()
	elif event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.device == InputEvent.DEVICE_ID_EMULATION:
			accept_event()
			return
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				_is_pressed = true
				queue_redraw()
				accept_event()
			elif _is_pressed:
				_is_pressed = false
				queue_redraw()
				if Rect2(Vector2.ZERO, size).has_point(mb.position):
					pressed.emit()
				accept_event()


func _draw() -> void:
	var c: Vector2 = size * 0.5
	var pulse: float = sin(_pulse_time) * 2.0
	var r: float = button_radius * (0.93 if _is_pressed else 1.0)

	# Outer glow ring
	draw_arc(c, r + 3.0 + pulse * 0.5, 0.0, TAU, 36, Color(1.0, 0.84, 0.34, 0.32), 2.5, true)
	# Dark mahogany circle + brass border
	var bg: Color = Color(0.22, 0.16, 0.10, 0.94) if _is_pressed else Color(0.11, 0.08, 0.06, 0.90)
	draw_circle(c, r, bg)
	draw_arc(c, r, 0.0, TAU, 36, UIThemeHelper.COLOR_GOLD_BRIGHT, 3.0, true)

	var icon_rect := Rect2(c - Vector2(r * 0.65, r * 0.65), Vector2(r * 1.30, r * 1.30))
	VintageIcons.draw_icon(self, _icon_kind, icon_rect, UIThemeHelper.COLOR_TEXT_CREAM)
