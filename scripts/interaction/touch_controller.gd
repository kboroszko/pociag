class_name TouchController
extends Node
## Handles screen tap and pinch-to-zoom gestures for mobile devices.

signal tap_detected(screen_pos: Vector2)
signal pinch_zoom_detected(delta_zoom: float)

var _active_touches: Dictionary = {}
var _previous_pinch_dist: float = 0.0
var _tap_start_pos: Vector2 = Vector2.ZERO
var _tap_moved: bool = false


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var touch: InputEventScreenTouch = event as InputEventScreenTouch
		if touch.pressed:
			_active_touches[touch.index] = touch.position
			if _active_touches.size() == 1:
				_tap_start_pos = touch.position
				_tap_moved = false
		else:
			if _active_touches.size() == 1 and not _tap_moved and touch.position.distance_to(_tap_start_pos) < 18.0:
				tap_detected.emit(touch.position)
			_active_touches.erase(touch.index)
			_previous_pinch_dist = 0.0

	elif event is InputEventScreenDrag:
		var drag: InputEventScreenDrag = event as InputEventScreenDrag
		_active_touches[drag.index] = drag.position
		if _active_touches.size() == 1 and drag.position.distance_to(_tap_start_pos) > 18.0:
			_tap_moved = true
		elif _active_touches.size() == 2:
			var pts: Array = _active_touches.values()
			var dist: float = (pts[0] as Vector2).distance_to(pts[1] as Vector2)
			if _previous_pinch_dist > 0.0:
				var diff: float = _previous_pinch_dist - dist
				pinch_zoom_detected.emit(diff * 0.025)
			_previous_pinch_dist = dist
