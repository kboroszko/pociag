class_name MenuBackdrop
extends Node3D
## Slowly orbits the miniature diorama preview behind the main menu.

@export var orbit_speed: float = 0.16


func _ready() -> void:
	_update_preview_camera_aspect()
	get_viewport().size_changed.connect(_update_preview_camera_aspect)


func _update_preview_camera_aspect() -> void:
	var cam: Camera3D = get_parent().find_child("Camera3D", true, false) as Camera3D
	if cam == null:
		return
	var vp_size: Vector2 = get_viewport().get_visible_rect().size
	cam.keep_aspect = Camera3D.KEEP_WIDTH if vp_size.x < vp_size.y else Camera3D.KEEP_HEIGHT


func _process(delta: float) -> void:
	rotate_y(orbit_speed * delta)
