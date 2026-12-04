class_name TouchJoystick
extends Control
## Touch- and mouse-friendly on-screen virtual thumbstick for mobile movement.

signal direction_changed(direction: Vector2)

@export var max_radius: float = 56.0
@export var knob_radius: float = 24.0
@export var deadzone: float = 0.14

var _touch_index: int = -1
var _mouse_dragging: bool = false
var _knob_offset: Vector2 = Vector2.ZERO
var _current_dir: Vector2 = Vector2.ZERO


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	queue_redraw()


func _gui_input(event: InputEvent) -> void:
	if not visible:
		return

	if event is InputEventScreenTouch:
		var touch: InputEventScreenTouch = event as InputEventScreenTouch
		if touch.pressed and _touch_index == -1:
			_touch_index = touch.index
			_update_knob(touch.position)
			accept_event()
		elif not touch.pressed and touch.index == _touch_index:
			_reset_stick()
			accept_event()

	elif event is InputEventScreenDrag:
		var drag: InputEventScreenDrag = event as InputEventScreenDrag
		if drag.index == _touch_index:
			_update_knob(drag.position)
			accept_event()

	elif event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				_mouse_dragging = true
				_update_knob(mb.position)
			else:
				_reset_stick()
			accept_event()

	elif event is InputEventMouseMotion and _mouse_dragging:
		var mm: InputEventMouseMotion = event as InputEventMouseMotion
		_update_knob(mm.position)
		accept_event()


func _update_knob(local_pos: Vector2) -> void:
	var center: Vector2 = size * 0.5
	var delta: Vector2 = local_pos - center
	if delta.length() > max_radius:
		delta = delta.normalized() * max_radius
	_knob_offset = delta

	var normalized: Vector2 = delta / maxf(1.0, max_radius)
	if normalized.length() < deadzone:
		_set_direction(Vector2.ZERO)
	else:
		_set_direction(normalized)
	queue_redraw()


func _reset_stick() -> void:
	_touch_index = -1
	_mouse_dragging = false
	_knob_offset = Vector2.ZERO
	_set_direction(Vector2.ZERO)
	queue_redraw()


func _set_direction(dir: Vector2) -> void:
	if dir.is_equal_approx(_current_dir):
		return
	_current_dir = dir
	direction_changed.emit(_current_dir)


func _draw() -> void:
	var center: Vector2 = size * 0.5
	var ring_color: Color = Color(0.98, 0.96, 0.91, 0.28)
	var border_color: Color = Color(0.98, 0.96, 0.91, 0.72)
	var knob_color: Color = Color(0.98, 0.96, 0.91, 0.88)

	draw_circle(center, max_radius, ring_color)
	draw_arc(center, max_radius, 0.0, TAU, 36, border_color, 2.5, true)
	draw_circle(center + _knob_offset, knob_radius, knob_color)
	draw_arc(center + _knob_offset, knob_radius, 0.0, TAU, 24, Color(0.28, 0.62, 0.45, 0.85), 2.5, true)
