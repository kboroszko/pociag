class_name TouchJoystick
extends Control
## Vintage semi-transparent virtual thumbstick with 4-direction cardinal markers for mobile landscape play.

signal direction_changed(direction: Vector2)

@export var max_radius: float = 52.0
@export var knob_radius: float = 21.0
@export var deadzone: float = 0.14

var _touch_index: int = -1
var _mouse_dragging: bool = false
var _knob_offset: Vector2 = Vector2.ZERO
var _current_dir: Vector2 = Vector2.ZERO


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	queue_redraw()


func _notification(what: int) -> void:
	if what == NOTIFICATION_VISIBILITY_CHANGED and not is_visible_in_tree():
		_reset_stick()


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


func get_direction() -> Vector2:
	return _current_dir


func _set_direction(dir: Vector2) -> void:
	if dir.is_equal_approx(_current_dir):
		return
	_current_dir = dir
	direction_changed.emit(_current_dir)


func _draw() -> void:
	var center: Vector2 = size * 0.5
	var ring_bg: Color = Color(0.08, 0.06, 0.05, 0.52)
	var border_gold: Color = Color(0.80, 0.64, 0.30, 0.72)
	var tick_col: Color = Color(0.94, 0.85, 0.62, 0.42)
	var knob_fill: Color = Color(0.18, 0.13, 0.10, 0.90)
	var knob_ring: Color = Color(0.96, 0.80, 0.36, 0.95)

	draw_circle(center, max_radius, ring_bg)
	draw_arc(center, max_radius, 0.0, TAU, 40, border_gold, 2.2, true)
	draw_arc(center, max_radius * 0.62, 0.0, TAU, 32, Color(0.80, 0.64, 0.30, 0.22), 1.2, true)

	# 4-direction cardinal ticks (up, down, left, right)
	for dir: Vector2 in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]:
		var tip: Vector2 = center + dir * (max_radius - 7.0)
		var perp: Vector2 = Vector2(-dir.y, dir.x)
		var pts := PackedVector2Array([
			tip,
			tip - dir * 7.0 + perp * 5.0,
			tip - dir * 7.0 - perp * 5.0,
		])
		draw_polygon(pts, PackedColorArray([tick_col, tick_col, tick_col]))

	var knob_c: Vector2 = center + _knob_offset
	draw_circle(knob_c, knob_radius, knob_fill)
	draw_arc(knob_c, knob_radius, 0.0, TAU, 28, knob_ring, 2.6, true)
	draw_circle(knob_c, knob_radius * 0.36, Color(0.96, 0.88, 0.72, 0.85))
