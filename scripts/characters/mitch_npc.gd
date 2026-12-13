class_name MitchNPC
extends Node3D
## Scripted NPC controller for Mitch using the jointed character rig and PlayerAnimation.

signal path_finished

@onready var visual_root: Node3D = $VisualRoot
@onready var anim_controller: PlayerAnimation = $PlayerAnimation

var _waypoints: Array[Vector3] = []
var _move_speed: float = 6.2
var _is_moving: bool = false
var _is_struggling: bool = false
var _struggle_time: float = 0.0
var _shove_timer: float = 0.0


func _ready() -> void:
	if anim_controller != null and visual_root != null:
		var char_model: Node3D = visual_root.get_child(0) as Node3D if visual_root.get_child_count() > 0 else visual_root
		anim_controller.bind_to_root(char_model)
		_apply_mitch_palette(char_model)


func _apply_mitch_palette(char_model: Node3D) -> void:
	if char_model == null:
		return
	var coat_mat := StandardMaterial3D.new()
	coat_mat.albedo_color = Color(0.36, 0.14, 0.16)
	coat_mat.roughness = 0.78

	var trouser_mat := StandardMaterial3D.new()
	trouser_mat.albedo_color = Color(0.16, 0.17, 0.21)
	trouser_mat.roughness = 0.85

	for part_name: String in ["Body", "ArmLeft", "ArmRight"]:
		var part: Node3D = char_model.find_child(part_name, true, false) as Node3D
		_tint_meshes(part, coat_mat)
	for leg_name: String in ["LegLeft", "LegRight"]:
		var leg: Node3D = char_model.find_child(leg_name, true, false) as Node3D
		_tint_meshes(leg, trouser_mat)


func _tint_meshes(root_node: Node3D, mat: Material) -> void:
	if root_node == null:
		return
	if root_node is MeshInstance3D:
		(root_node as MeshInstance3D).material_override = mat
	for child: Node in root_node.get_children():
		if child is Node3D:
			_tint_meshes(child as Node3D, mat)


func set_facing_yaw(yaw_rad: float) -> void:
	if visual_root != null:
		visual_root.rotation.y = yaw_rad


func set_struggling(active: bool) -> void:
	_is_struggling = active
	_struggle_time = 0.0
	if anim_controller != null:
		anim_controller.set_wrestling(active)
	if not active and visual_root != null:
		visual_root.rotation.z = 0.0
		visual_root.position.x = 0.0


func play_shove() -> void:
	_shove_timer = 0.42
	if anim_controller != null:
		anim_controller.set_pushing(true)
	if DisplayServer.get_name() != "headless":
		var start_x: float = position.x
		var tw: Tween = create_tween()
		tw.tween_property(self, "position:x", start_x + 0.34, 0.14).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.tween_property(self, "position:x", start_x + 0.12, 0.18).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func sprint_along_path(waypoints: Array[Vector3], speed: float = 6.4) -> void:
	_waypoints = waypoints.duplicate()
	_move_speed = maxf(1.0, speed)
	if _waypoints.is_empty():
		path_finished.emit()
		return
	if DisplayServer.get_name() == "headless":
		var last_pt: Vector3 = _waypoints[_waypoints.size() - 1]
		var prev_pt: Vector3 = _waypoints[_waypoints.size() - 2] if _waypoints.size() >= 2 else position
		var dir: Vector2 = Vector2(last_pt.x - prev_pt.x, last_pt.z - prev_pt.z)
		position = last_pt
		if visual_root != null and dir.length_squared() > 0.0001:
			visual_root.rotation.y = atan2(dir.x, dir.y)
		if anim_controller != null:
			anim_controller.update_animation(0.016, 0.0)
		_is_moving = false
		_waypoints.clear()
		path_finished.emit()
		return
	_is_moving = true
	await path_finished


func _process(delta: float) -> void:
	var speed_ratio: float = 0.0

	if _shove_timer > 0.0:
		_shove_timer -= delta
		if _shove_timer <= 0.0 and not _is_struggling and anim_controller != null:
			anim_controller.set_pushing(false)

	if _is_struggling and visual_root != null:
		_struggle_time += delta * 14.0
		visual_root.rotation.z = sin(_struggle_time) * 0.10
		visual_root.position.x = sin(_struggle_time * 0.8) * 0.05
		speed_ratio = 0.35

	if _is_moving:
		if _waypoints.is_empty():
			_is_moving = false
			path_finished.emit()
		else:
			var target: Vector3 = _waypoints[0]
			var to_target: Vector3 = Vector3(target.x - position.x, 0.0, target.z - position.z)
			var dist: float = to_target.length()
			var step: float = _move_speed * delta
			if dist <= maxf(0.05, step):
				position = target
				_waypoints.remove_at(0)
				if _waypoints.is_empty():
					_is_moving = false
					path_finished.emit()
			else:
				var dir: Vector3 = to_target / dist
				position += dir * step
				if visual_root != null:
					var target_yaw: float = atan2(dir.x, dir.z)
					visual_root.rotation.y = lerp_angle(visual_root.rotation.y, target_yaw, minf(1.0, delta * 14.0))
				speed_ratio = 1.0

	if anim_controller != null:
		anim_controller.update_animation(delta, speed_ratio)
