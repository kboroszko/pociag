class_name PlayerController
extends CharacterBody3D
## Handles player locomotion, carriage/island boundary clamping, held item display,
## and push/pull object manipulation.

signal position_updated(world_xz: Vector2)
signal push_move_requested(delta_xz: Vector2)
signal auto_walk_finished

@export var max_speed: float = GameConstants.PLAYER_DEFAULT_SPEED
@export var acceleration: float = 26.0
@export var deceleration: float = 22.0
@export var turn_speed: float = 12.0
@export var gravity_strength: float = 22.0
@export var island_walk_radius: float = 8.9
@export var use_rect_bounds: bool = false
@export var walk_rect_bounds: Rect2 = Rect2(-7.2, -2.7, 14.4, 5.4)

@onready var visual_root: Node3D = $VisualRoot
@onready var ground_ray: RayCast3D = $GroundRay
@onready var anim_controller: PlayerAnimation = $PlayerAnimation

var _external_move_input: Vector2 = Vector2.ZERO
var _forward_xz: Vector3 = Vector3(0.0, 0.0, -1.0)
var _right_xz: Vector3 = Vector3(1.0, 0.0, 0.0)
var _input_locked: bool = false

var _held_item_id: String = ""
var _held_mesh_node: Node3D
var _lantern_light: OmniLight3D
var _last_emitted_xz: Vector2 = Vector2(INF, INF)

var _grabbing_object: Node3D = null
var _grab_face_target_xz: Vector2 = Vector2.ZERO
var _is_in_carriage_transition: bool = false
var _is_auto_walking: bool = false
var _auto_walk_waypoints: Array[Vector3] = []
var _auto_walk_speed: float = 3.1
var _lantern_tween: Tween


func _ready() -> void:
	if anim_controller != null:
		var char_model: Node3D = visual_root.get_child(0) as Node3D if visual_root.get_child_count() > 0 else visual_root
		anim_controller.bind_to_root(char_model)
		anim_controller.footstep_triggered.connect(_on_footstep)
		anim_controller.wakeup_finished.connect(_on_wakeup_finished)

	_lantern_light = OmniLight3D.new()
	_lantern_light.name = "PlayerLanternLight"
	_lantern_light.position = Vector3(0.0, 1.35, 0.0)
	_lantern_light.light_color = Color(1.0, 0.85, 0.58)
	_lantern_light.light_energy = 0.0
	_lantern_light.omni_range = 4.6
	_lantern_light.omni_attenuation = 1.4
	_lantern_light.shadow_enabled = false
	_lantern_light.visible = false
	add_child(_lantern_light)


func set_movement_axes(forward_xz: Vector3, right_xz: Vector3) -> void:
	var f: Vector3 = Vector3(forward_xz.x, 0.0, forward_xz.z)
	var r: Vector3 = Vector3(right_xz.x, 0.0, right_xz.z)
	if f.length_squared() > 0.0001:
		_forward_xz = f.normalized()
	if r.length_squared() > 0.0001:
		_right_xz = r.normalized()


func set_virtual_input(vec: Vector2) -> void:
	_external_move_input = vec.limit_length(1.0)


func set_island_walk_radius(radius: float) -> void:
	use_rect_bounds = false
	island_walk_radius = maxf(2.0, radius)


func set_walk_bounds(rect: Rect2) -> void:
	use_rect_bounds = true
	walk_rect_bounds = rect


func set_lantern_energy(energy: float, range_m: float = 4.6) -> void:
	if _lantern_tween != null and _lantern_tween.is_valid():
		_lantern_tween.kill()
		_lantern_tween = null
	if _lantern_light == null:
		return
	_lantern_light.light_energy = energy
	_lantern_light.omni_range = range_m
	_lantern_light.visible = energy > 0.01


func tween_lantern_energy(energy: float, range_m: float = 4.6, duration: float = 0.8) -> void:
	if _lantern_light == null:
		return
	if duration <= 0.0 or DisplayServer.get_name() == "headless":
		set_lantern_energy(energy, range_m)
		return
	if _lantern_tween != null and _lantern_tween.is_valid():
		_lantern_tween.kill()
	_lantern_light.visible = true
	_lantern_light.omni_range = range_m
	_lantern_tween = create_tween()
	_lantern_tween.tween_property(_lantern_light, "light_energy", energy, duration)
	_lantern_tween.finished.connect(func() -> void:
		if _lantern_light != null:
			_lantern_light.visible = energy > 0.01
	)


func walk_along_path(waypoints: Array[Vector3], speed: float = 5.2) -> void:
	clear_grab_target()
	set_input_locked(true)
	velocity = Vector3.ZERO
	if waypoints.is_empty():
		auto_walk_finished.emit()
		return
	if DisplayServer.get_name() == "headless":
		var last_pt: Vector3 = waypoints[waypoints.size() - 1]
		var prev_pt: Vector3 = waypoints[waypoints.size() - 2] if waypoints.size() >= 2 else position
		var dir: Vector2 = Vector2(last_pt.x - prev_pt.x, last_pt.z - prev_pt.z)
		position = last_pt
		if visual_root != null and dir.length_squared() > 0.0001:
			visual_root.rotation.y = atan2(dir.x, dir.y)
		if anim_controller != null:
			anim_controller.update_animation(0.016, 0.0)
		_emit_pos_if_changed()
		auto_walk_finished.emit()
		return
	_auto_walk_waypoints = waypoints.duplicate()
	_auto_walk_speed = maxf(1.0, speed)
	_is_auto_walking = true
	await auto_walk_finished


func set_in_carriage_transition(active: bool) -> void:
	_is_in_carriage_transition = active
	if active:
		velocity = Vector3.ZERO
		set_input_locked(true)


func is_auto_walking() -> bool:
	return _is_auto_walking


func shift_origin(delta_x: float) -> void:
	position.x -= delta_x
	_last_emitted_xz = Vector2(position.x, position.z)


func set_input_locked(locked: bool) -> void:
	_input_locked = locked
	if locked:
		_external_move_input = Vector2.ZERO


func play_wakeup() -> void:
	set_input_locked(true)
	velocity = Vector3.ZERO
	if anim_controller != null:
		anim_controller.start_wakeup()


func play_knockdown() -> void:
	clear_grab_target()
	set_input_locked(true)
	velocity = Vector3.ZERO
	if anim_controller != null:
		anim_controller.set_pushing(false)
		var root: Node3D = anim_controller.character_visual_root
		if root != null:
			if DisplayServer.get_name() == "headless":
				root.rotation.x = -1.35
				root.position.y = 0.18
			else:
				var tw: Tween = create_tween()
				tw.set_parallel(true)
				tw.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
				tw.tween_property(root, "rotation:x", -1.35, 0.22)
				tw.tween_property(root, "position:y", 0.18, 0.22)


func _on_wakeup_finished() -> void:
	set_input_locked(false)


func play_celebration() -> void:
	clear_grab_target()
	set_input_locked(true)
	velocity = Vector3.ZERO
	if anim_controller != null:
		anim_controller.start_celebration()


func reset_for_spawn(spawn_pos: Vector3, yaw_rad: float = 0.0) -> void:
	clear_grab_target()
	position = spawn_pos
	velocity = Vector3.ZERO
	_input_locked = false
	if visual_root != null:
		visual_root.position.y = 0.0
		visual_root.rotation.y = yaw_rad
	if anim_controller != null:
		anim_controller.stop_celebration()
		anim_controller.skip_wakeup()


func set_held_item(item_id: String, prop_scene: PackedScene = null) -> void:
	if item_id == _held_item_id:
		var has_mesh: bool = _held_mesh_node != null and is_instance_valid(_held_mesh_node)
		var wants_mesh: bool = not item_id.is_empty() and prop_scene != null
		if has_mesh == wants_mesh:
			return
	_held_item_id = item_id
	if _held_mesh_node != null and is_instance_valid(_held_mesh_node):
		_held_mesh_node.queue_free()
		_held_mesh_node = null

	if anim_controller == null:
		return
	var socket: Node3D = anim_controller.get_held_item_socket()
	if socket == null:
		return

	var has_item: bool = not item_id.is_empty() and prop_scene != null
	anim_controller.set_holding_item(has_item)
	if has_item:
		_held_mesh_node = prop_scene.instantiate() as Node3D
		if _held_mesh_node != null:
			# Scale & orient handheld prop cleanly in right hand
			match item_id:
				"screwdriver":
					_held_mesh_node.scale = Vector3(1.1, 1.1, 1.1)
					_held_mesh_node.rotation_degrees = Vector3(15.0, 0.0, 0.0)
				"small_key", "carriage2_key":
					_held_mesh_node.scale = Vector3(1.25, 1.25, 1.25)
					_held_mesh_node.rotation_degrees = Vector3(0.0, 0.0, 0.0)
				"fuse":
					_held_mesh_node.scale = Vector3(1.15, 1.15, 1.15)
				"heavy_weight":
					_held_mesh_node.scale = Vector3(0.95, 0.95, 0.95)
					_held_mesh_node.position = Vector3(0.0, -0.08, 0.05)
				_:
					_held_mesh_node.scale = Vector3(1.0, 1.0, 1.0)
			socket.add_child(_held_mesh_node)


func get_held_item_id() -> String:
	return _held_item_id


func set_grab_target(target: Node3D) -> void:
	if _grabbing_object != null and _grabbing_object != target:
		clear_grab_target()
	_grabbing_object = target
	if _grabbing_object != null:
		var solid: StaticBody3D = _grabbing_object.find_child("SolidBody", false, false) as StaticBody3D
		if solid != null:
			solid.collision_layer = 2
	if anim_controller != null:
		anim_controller.set_pushing(target != null)
	if target != null and visual_root != null:
		_grab_face_target_xz = Vector2(target.global_position.x, target.global_position.z)
		var dir: Vector2 = _grab_face_target_xz - Vector2(global_position.x, global_position.z)
		if dir.length_squared() > 0.001:
			visual_root.rotation.y = atan2(dir.x, dir.y)


func clear_grab_target() -> void:
	if _grabbing_object != null and is_instance_valid(_grabbing_object):
		var solid: StaticBody3D = _grabbing_object.find_child("SolidBody", false, false) as StaticBody3D
		if solid != null:
			solid.collision_layer = 1
	_grabbing_object = null
	if anim_controller != null:
		anim_controller.set_pushing(false)


func is_grabbing() -> bool:
	return _grabbing_object != null and is_instance_valid(_grabbing_object)


func get_grab_target() -> Node3D:
	return _grabbing_object


func get_combined_move_input() -> Vector2:
	if _input_locked:
		return Vector2.ZERO
	var keyboard: Vector2 = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if keyboard.length_squared() > 0.01:
		return keyboard.limit_length(1.0)
	return _external_move_input


static func compute_next_horizontal_velocity(
	current_xz: Vector2,
	input_vec: Vector2,
	forward_xz: Vector3,
	right_xz: Vector3,
	speed: float,
	accel: float,
	decel: float,
	delta: float
) -> Vector2:
	var dir_3d: Vector3 = (right_xz * input_vec.x) + (-forward_xz * input_vec.y)
	var target_xz: Vector2 = Vector2(dir_3d.x, dir_3d.z)
	if target_xz.length() > 1.0:
		target_xz = target_xz.normalized()
	target_xz *= speed

	var rate: float = accel if input_vec.length_squared() > 0.001 else decel
	return current_xz.move_toward(target_xz, rate * delta)


static func clamp_to_island_radius(pos_xz: Vector2, vel_xz: Vector2, max_rad: float) -> Dictionary:
	var dist: float = pos_xz.length()
	if dist <= max_rad or dist <= 0.0001:
		return {"pos": pos_xz, "vel": vel_xz}
	var normal: Vector2 = pos_xz / dist
	var clamped_pos: Vector2 = normal * max_rad
	var outward_speed: float = vel_xz.dot(normal)
	var clamped_vel: Vector2 = vel_xz - normal * maxf(0.0, outward_speed)
	return {"pos": clamped_pos, "vel": clamped_vel}


static func clamp_to_rect_bounds(pos_xz: Vector2, vel_xz: Vector2, bounds: Rect2) -> Dictionary:
	var cx: float = clampf(pos_xz.x, bounds.position.x, bounds.end.x)
	var cz: float = clampf(pos_xz.y, bounds.position.y, bounds.end.y)
	var vx: float = vel_xz.x if is_equal_approx(cx, pos_xz.x) else 0.0
	var vz: float = vel_xz.y if is_equal_approx(cz, pos_xz.y) else 0.0
	return {"pos": Vector2(cx, cz), "vel": Vector2(vx, vz)}


func _physics_process(delta: float) -> void:
	if _is_auto_walking:
		_process_auto_walk(delta)
		return
	if _is_in_carriage_transition:
		if anim_controller != null:
			anim_controller.update_animation(delta, 0.0)
		return

	var input_vec: Vector2 = get_combined_move_input()
	var effective_speed: float = max_speed * 0.62 if is_grabbing() else max_speed

	if is_grabbing():
		if input_vec.length_squared() > 0.01:
			var dir_3d: Vector3 = (_right_xz * input_vec.x) + (-_forward_xz * input_vec.y)
			var delta_xz: Vector2 = Vector2(dir_3d.x, dir_3d.z).normalized() * effective_speed * delta
			push_move_requested.emit(delta_xz)
			if anim_controller != null:
				anim_controller.update_animation(delta, 0.7)
		else:
			if anim_controller != null:
				anim_controller.update_animation(delta, 0.0)
		if visual_root != null and is_instance_valid(_grabbing_object):
			var to_obj: Vector2 = Vector2(_grabbing_object.global_position.x - global_position.x, _grabbing_object.global_position.z - global_position.z)
			if to_obj.length_squared() > 0.001:
				visual_root.rotation.y = lerp_angle(visual_root.rotation.y, atan2(to_obj.x, to_obj.y), minf(1.0, turn_speed * delta))
		_emit_pos_if_changed()
		return

	var current_xz: Vector2 = Vector2(velocity.x, velocity.z)
	var next_xz: Vector2 = compute_next_horizontal_velocity(
		current_xz,
		input_vec,
		_forward_xz,
		_right_xz,
		effective_speed,
		acceleration,
		deceleration,
		delta
	)
	velocity.x = next_xz.x
	velocity.z = next_xz.y

	if not is_on_floor():
		velocity.y -= gravity_strength * delta
	elif velocity.y < 0.0:
		velocity.y = 0.0

	move_and_slide()

	var clamped: Dictionary
	if use_rect_bounds:
		clamped = clamp_to_rect_bounds(
			Vector2(position.x, position.z),
			Vector2(velocity.x, velocity.z),
			walk_rect_bounds
		)
	else:
		clamped = clamp_to_island_radius(
			Vector2(position.x, position.z),
			Vector2(velocity.x, velocity.z),
			island_walk_radius
		)

	var clamped_pos: Vector2 = clamped["pos"]
	var clamped_vel: Vector2 = clamped["vel"]
	position.x = clamped_pos.x
	position.z = clamped_pos.y
	velocity.x = clamped_vel.x
	velocity.z = clamped_vel.y

	if position.y < -0.5 or (ground_ray != null and not ground_ray.is_colliding() and position.y < 0.0):
		position.y = 0.0
		velocity.y = 0.0

	var horiz_speed: float = Vector2(velocity.x, velocity.z).length()
	if horiz_speed > 0.15 and visual_root != null:
		var target_yaw: float = atan2(velocity.x, velocity.z)
		visual_root.rotation.y = lerp_angle(visual_root.rotation.y, target_yaw, minf(1.0, turn_speed * delta))

	if anim_controller != null:
		anim_controller.update_animation(delta, horiz_speed / maxf(0.1, max_speed))

	_emit_pos_if_changed()


func _emit_pos_if_changed() -> void:
	var cur_xz := Vector2(position.x, position.z)
	if cur_xz.distance_squared_to(_last_emitted_xz) > 0.0001:
		_last_emitted_xz = cur_xz
		position_updated.emit(cur_xz)


func _on_footstep() -> void:
	AudioManager.play_footstep()


func _process_auto_walk(delta: float) -> void:
	if _auto_walk_waypoints.is_empty():
		_is_auto_walking = false
		if anim_controller != null:
			anim_controller.update_animation(delta, 0.0)
		auto_walk_finished.emit()
		return

	var target: Vector3 = _auto_walk_waypoints[0]
	var to_target := Vector3(target.x - position.x, 0.0, target.z - position.z)
	var dist: float = to_target.length()
	var step: float = _auto_walk_speed * delta
	if dist <= step or dist < 0.05:
		position.x = target.x
		position.z = target.z
		_auto_walk_waypoints.remove_at(0)
		if _auto_walk_waypoints.is_empty():
			_is_auto_walking = false
			if anim_controller != null:
				anim_controller.update_animation(delta, 0.0)
			_emit_pos_if_changed()
			auto_walk_finished.emit()
			return
	else:
		var dir: Vector3 = to_target / dist
		position.x += dir.x * step
		position.z += dir.z * step
		if visual_root != null:
			var target_yaw: float = atan2(dir.x, dir.z)
			visual_root.rotation.y = lerp_angle(visual_root.rotation.y, target_yaw, minf(1.0, turn_speed * delta))

	if anim_controller != null:
		anim_controller.update_animation(delta, 1.0)
	_emit_pos_if_changed()
