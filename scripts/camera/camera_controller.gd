class_name CameraController
extends Node3D
## Orthographic isometric diorama camera controller with smooth player follow and zoom.

@export var target_node: Node3D
@export var follow_speed: float = 5.5
@export var follow_bounds_radius: float = 6.5
@export var zoom_size: float = GameConstants.DEFAULT_CAMERA_ZOOM
@export var zoom_step: float = 1.1
@export var zoom_lerp_speed: float = 8.0

@onready var camera: Camera3D = $Camera3D

var _desired_zoom: float = GameConstants.DEFAULT_CAMERA_ZOOM


func _ready() -> void:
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


func snap_to_target() -> void:
	if target_node == null:
		return
	var target_xz: Vector2 = Vector2(target_node.global_position.x, target_node.global_position.z)
	if target_xz.length() > follow_bounds_radius:
		target_xz = target_xz.normalized() * follow_bounds_radius
	global_position = Vector3(target_xz.x * 0.55, 0.8, target_xz.y * 0.55)


func get_horizontal_axes() -> Dictionary:
	if camera == null:
		return {
			"forward": Vector3(-0.707, 0.0, -0.707),
			"right": Vector3(0.707, 0.0, -0.707),
		}
	var b: Basis = camera.global_transform.basis
	var fwd: Vector3 = Vector3(-b.z.x, 0.0, -b.z.z).normalized()
	var rgt: Vector3 = Vector3(b.x.x, 0.0, b.x.z).normalized()
	return {"forward": fwd, "right": rgt}


func _process(delta: float) -> void:
	if camera != null:
		zoom_size = lerpf(zoom_size, _desired_zoom, minf(1.0, zoom_lerp_speed * delta))
		camera.size = zoom_size

	if target_node == null:
		return

	var target_xz: Vector2 = Vector2(target_node.global_position.x, target_node.global_position.z)
	if target_xz.length() > follow_bounds_radius:
		target_xz = target_xz.normalized() * follow_bounds_radius
	# Gentle 55% follow keeps the whole island nicely framed while centering the traveler
	var desired_pos: Vector3 = Vector3(target_xz.x * 0.55, 0.8, target_xz.y * 0.55)
	var t: float = 1.0 - exp(-follow_speed * delta)
	global_position = global_position.lerp(desired_pos, t)
