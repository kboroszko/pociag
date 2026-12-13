class_name CameraController
extends Node3D
## Orthographic isometric camera controller with bounded follow for wide train carriages.

@export var target_node: Node3D
@export var follow_speed: float = 6.0
@export var follow_bounds_radius: float = 6.5
@export var use_rect_follow_bounds: bool = true
@export var follow_rect_bounds: Rect2 = Rect2(-3.2, -0.7, 6.4, 1.4)
@export var zoom_size: float = GameConstants.DEFAULT_CAMERA_ZOOM
@export var zoom_step: float = 0.8
@export var zoom_lerp_speed: float = 8.0

@onready var camera: Camera3D = $Camera3D

var _desired_zoom: float = GameConstants.DEFAULT_CAMERA_ZOOM
var _base_y: float = 0.85
var _default_rotation_deg: Vector3 = Vector3(-39.0, -22.0, 0.0)
var _transition_locked: bool = false
var _is_transition_sliding: bool = false
var _slide_tween: Tween


func _ready() -> void:
	_default_rotation_deg = rotation_degrees
	zoom_size = clampf(
		float(SaveManager.get_setting("camera_zoom", GameConstants.DEFAULT_CAMERA_ZOOM)),
		GameConstants.MIN_CAMERA_ZOOM,
		GameConstants.MAX_CAMERA_ZOOM
	)
	_desired_zoom = zoom_size
	if camera != null:
		camera.projection = Camera3D.PROJECTION_ORTHOGONAL
		camera.size = zoom_size
		_update_camera_aspect()
	get_viewport().size_changed.connect(_update_camera_aspect)


func _update_camera_aspect() -> void:
	if camera == null:
		return
	var vp_size: Vector2 = get_viewport().get_visible_rect().size
	camera.keep_aspect = Camera3D.KEEP_WIDTH if vp_size.x < vp_size.y else Camera3D.KEEP_HEIGHT


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.pressed:
			if mb.button_index == MOUSE_BUTTON_WHEEL_UP:
				adjust_zoom(-zoom_step)
			elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
				adjust_zoom(zoom_step)


func adjust_zoom(delta_zoom: float) -> void:
	_desired_zoom = clampf(
		_desired_zoom + delta_zoom,
		GameConstants.MIN_CAMERA_ZOOM,
		GameConstants.MAX_CAMERA_ZOOM
	)


func set_zoom(new_zoom: float) -> void:
	_desired_zoom = clampf(new_zoom, GameConstants.MIN_CAMERA_ZOOM, GameConstants.MAX_CAMERA_ZOOM)


func set_follow_bounds(rect: Rect2) -> void:
	use_rect_follow_bounds = true
	follow_rect_bounds = rect


func _compute_desired_focus() -> Vector3:
	if target_node == null:
		return global_position
	var target_xz: Vector2 = Vector2(target_node.global_position.x, target_node.global_position.z)
	return compute_focus_for_point(target_xz)


func compute_focus_for_point(point_xz: Vector2) -> Vector3:
	if use_rect_follow_bounds:
		var fx: float = clampf(point_xz.x * 0.42, follow_rect_bounds.position.x, follow_rect_bounds.end.x)
		var fz: float = clampf(point_xz.y * 0.35, follow_rect_bounds.position.y, follow_rect_bounds.end.y)
		return Vector3(fx, _base_y, fz)
	var p: Vector2 = point_xz
	if p.length() > follow_bounds_radius:
		p = p.normalized() * follow_bounds_radius
	return Vector3(p.x * 0.55, _base_y, p.y * 0.55)


func slide_to_world_pos(target_pos: Vector3, duration: float) -> void:
	if _slide_tween != null and _slide_tween.is_valid():
		_slide_tween.kill()
		_slide_tween = null
	if duration <= 0.0 or DisplayServer.get_name() == "headless":
		_is_transition_sliding = false
		global_position = target_pos
		return
	_is_transition_sliding = true
	_slide_tween = create_tween()
	_slide_tween.set_trans(Tween.TRANS_SINE)
	_slide_tween.set_ease(Tween.EASE_IN_OUT)
	_slide_tween.tween_property(self, "global_position", target_pos, duration)
	await _slide_tween.finished
	_is_transition_sliding = false
	_slide_tween = null


func get_default_rotation_deg() -> Vector3:
	return _default_rotation_deg


func get_desired_zoom() -> float:
	return _desired_zoom


## Smoothly slides position, camera pitch/yaw, and orthographic zoom in parallel.
func slide_and_tilt_to(target_pos: Vector3, target_rot_deg: Vector3, target_zoom: float, duration: float) -> void:
	if _slide_tween != null and _slide_tween.is_valid():
		_slide_tween.kill()
		_slide_tween = null
	if duration <= 0.0 or DisplayServer.get_name() == "headless":
		_is_transition_sliding = false
		global_position = target_pos
		rotation_degrees = target_rot_deg
		_desired_zoom = target_zoom
		zoom_size = target_zoom
		if camera != null:
			camera.size = target_zoom
		return
	_is_transition_sliding = true
	_desired_zoom = target_zoom
	_slide_tween = create_tween()
	_slide_tween.set_parallel(true)
	_slide_tween.set_trans(Tween.TRANS_SINE)
	_slide_tween.set_ease(Tween.EASE_IN_OUT)
	_slide_tween.tween_property(self, "global_position", target_pos, duration)
	_slide_tween.tween_property(self, "rotation_degrees", target_rot_deg, duration)
	_slide_tween.tween_property(self, "zoom_size", target_zoom, duration)
	await _slide_tween.finished
	_is_transition_sliding = false
	_slide_tween = null


func set_transition_lock(locked: bool) -> void:
	_transition_locked = locked
	if not locked and _slide_tween != null and _slide_tween.is_valid():
		_slide_tween.kill()
		_slide_tween = null
		_is_transition_sliding = false


func is_transition_sliding() -> bool:
	return _is_transition_sliding or _transition_locked


func shift_origin(delta_x: float) -> void:
	global_position.x -= delta_x


func snap_to_target() -> void:
	if target_node == null:
		return
	global_position = _compute_desired_focus()


func get_horizontal_axes() -> Dictionary:
	if camera == null:
		return {
			"forward": Vector3(-0.34, 0.0, -0.94),
			"right": Vector3(0.94, 0.0, -0.34),
		}
	var b: Basis = camera.global_transform.basis
	var fwd: Vector3 = Vector3(-b.z.x, 0.0, -b.z.z).normalized()
	var rgt: Vector3 = Vector3(b.x.x, 0.0, b.x.z).normalized()
	return {"forward": fwd, "right": rgt}


func _process(delta: float) -> void:
	if camera != null:
		zoom_size = lerpf(zoom_size, _desired_zoom, minf(1.0, zoom_lerp_speed * delta))
		camera.size = zoom_size

	if _transition_locked or _is_transition_sliding or target_node == null:
		return

	var desired_pos: Vector3 = _compute_desired_focus()
	var t: float = 1.0 - exp(-follow_speed * delta)
	global_position = global_position.lerp(desired_pos, t)
