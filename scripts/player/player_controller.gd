class_name PlayerController
extends CharacterBody3D
## Handles player locomotion, island boundary clamping, ground detection, and facing rotation.
## Movement input is projected onto externally supplied XZ axes so it stays independent of camera code.

signal position_updated(world_xz: Vector2)

@export var max_speed: float = GameConstants.PLAYER_DEFAULT_SPEED
@export var acceleration: float = 24.0
@export var deceleration: float = 20.0
@export var turn_speed: float = 12.0
@export var gravity_strength: float = 22.0
@export var island_walk_radius: float = 8.9

@onready var visual_root: Node3D = $VisualRoot
@onready var ground_ray: RayCast3D = $GroundRay
@onready var anim_controller: PlayerAnimation = $PlayerAnimation

var _external_move_input: Vector2 = Vector2.ZERO
var _forward_xz: Vector3 = Vector3(0.0, 0.0, -1.0)
var _right_xz: Vector3 = Vector3(1.0, 0.0, 0.0)
var _input_locked: bool = false


func _ready() -> void:
	if anim_controller != null:
		var char_model: Node3D = visual_root.get_child(0) as Node3D if visual_root.get_child_count() > 0 else visual_root
		anim_controller.bind_to_root(char_model)
		anim_controller.footstep_triggered.connect(_on_footstep)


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
	island_walk_radius = maxf(2.0, radius)


func set_input_locked(locked: bool) -> void:
	_input_locked = locked
	if locked:
		_external_move_input = Vector2.ZERO


func play_celebration() -> void:
	set_input_locked(true)
	velocity = Vector3.ZERO
	if anim_controller != null:
		anim_controller.start_celebration()


func reset_for_spawn(spawn_pos: Vector3) -> void:
	position = spawn_pos
	velocity = Vector3.ZERO
	_input_locked = false
	if visual_root != null:
		visual_root.position.y = 0.0
	if anim_controller != null:
		anim_controller.stop_celebration()


func get_combined_move_input() -> Vector2:
	if _input_locked:
		return Vector2.ZERO
	var keyboard: Vector2 = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if keyboard.length_squared() > 0.01:
		return keyboard.limit_length(1.0)
	return _external_move_input


## Pure calculation helper useful for unit testing movement velocity updates.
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


func _physics_process(delta: float) -> void:
	var input_vec: Vector2 = get_combined_move_input()
	var current_xz: Vector2 = Vector2(velocity.x, velocity.z)
	var next_xz: Vector2 = compute_next_horizontal_velocity(
		current_xz,
		input_vec,
		_forward_xz,
		_right_xz,
		max_speed,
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

	# Keep player safely on the island surface
	var clamped: Dictionary = clamp_to_island_radius(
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

	position_updated.emit(Vector2(position.x, position.z))


func _on_footstep() -> void:
	AudioManager.play_footstep()
