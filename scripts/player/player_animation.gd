class_name PlayerAnimation
extends Node
## Procedural limb animation controller for the jointed low-poly character model.

signal footstep_triggered

@export var character_visual_root: Node3D
@export var walk_cycle_speed: float = 10.5
@export var max_limb_swing_rad: float = 0.65

var _body: Node3D
var _head: Node3D
var _arm_left: Node3D
var _arm_right: Node3D
var _leg_left: Node3D
var _leg_right: Node3D

var _base_body_y: float = 0.46
var _base_head_y: float = 1.02
var _walk_phase: float = 0.0
var _idle_time: float = 0.0
var _last_step_half: int = 0
var _is_celebrating: bool = false
var _celebrate_time: float = 0.0


func _ready() -> void:
	_bind_limbs()


func bind_to_root(root: Node3D) -> void:
	character_visual_root = root
	_bind_limbs()


func _bind_limbs() -> void:
	if character_visual_root == null:
		return
	_body = character_visual_root.find_child("Body", true, false) as Node3D
	_head = character_visual_root.find_child("Head", true, false) as Node3D
	_arm_left = character_visual_root.find_child("ArmLeft", true, false) as Node3D
	_arm_right = character_visual_root.find_child("ArmRight", true, false) as Node3D
	_leg_left = character_visual_root.find_child("LegLeft", true, false) as Node3D
	_leg_right = character_visual_root.find_child("LegRight", true, false) as Node3D

	if _body != null:
		_base_body_y = _body.position.y
	if _head != null:
		_base_head_y = _head.position.y


func start_celebration() -> void:
	_is_celebrating = true
	_celebrate_time = 0.0


func stop_celebration() -> void:
	_is_celebrating = false


func update_animation(delta: float, speed_ratio: float) -> void:
	if _body == null:
		_bind_limbs()
		if _body == null:
			return

	if _is_celebrating:
		_update_celebration(delta)
		return

	var clamped_speed: float = clampf(speed_ratio, 0.0, 1.0)
	if clamped_speed > 0.05:
		_walk_phase += delta * walk_cycle_speed * (0.45 + 0.55 * clamped_speed)
		var swing: float = sin(_walk_phase) * max_limb_swing_rad * clamped_speed
		var bob: float = absf(sin(_walk_phase)) * 0.065 * clamped_speed

		if _leg_left != null:
			_leg_left.rotation.x = swing
		if _leg_right != null:
			_leg_right.rotation.x = -swing
		if _arm_left != null:
			_arm_left.rotation.x = -swing * 0.85
			_arm_left.rotation.z = 0.08
		if _arm_right != null:
			_arm_right.rotation.x = swing * 0.85
			_arm_right.rotation.z = -0.08

		_body.position.y = _base_body_y + bob
		_body.rotation.z = sin(_walk_phase) * 0.04 * clamped_speed
		if _head != null:
			_head.position.y = _base_head_y + bob * 1.1
			_head.rotation.x = 0.05 * clamped_speed

		var current_half: int = int(floor(_walk_phase / PI))
		if current_half != _last_step_half:
			_last_step_half = current_half
			footstep_triggered.emit()
	else:
		_idle_time += delta * 2.2
		var breathe: float = sin(_idle_time) * 0.015
		var blend: float = minf(1.0, delta * 12.0)

		if _leg_left != null:
			_leg_left.rotation.x = lerpf(_leg_left.rotation.x, 0.0, blend)
		if _leg_right != null:
			_leg_right.rotation.x = lerpf(_leg_right.rotation.x, 0.0, blend)
		if _arm_left != null:
			_arm_left.rotation.x = lerpf(_arm_left.rotation.x, sin(_idle_time * 0.7) * 0.05, blend)
			_arm_left.rotation.z = lerpf(_arm_left.rotation.z, 0.08, blend)
		if _arm_right != null:
			_arm_right.rotation.x = lerpf(_arm_right.rotation.x, -sin(_idle_time * 0.7) * 0.05, blend)
			_arm_right.rotation.z = lerpf(_arm_right.rotation.z, -0.08, blend)

		_body.position.y = lerpf(_body.position.y, _base_body_y + breathe, blend)
		_body.rotation.z = lerpf(_body.rotation.z, 0.0, blend)
		if _head != null:
			_head.position.y = lerpf(_head.position.y, _base_head_y + breathe * 1.15, blend)
			_head.rotation.x = lerpf(_head.rotation.x, sin(_idle_time * 0.5) * 0.03, blend)


func _update_celebration(delta: float) -> void:
	_celebrate_time += delta * 6.5
	var jump_height: float = absf(sin(_celebrate_time)) * 0.28
	if character_visual_root != null:
		character_visual_root.position.y = jump_height
	if _arm_left != null:
		_arm_left.rotation.x = 0.0
		_arm_left.rotation.z = 2.4 + sin(_celebrate_time * 2.0) * 0.35
	if _arm_right != null:
		_arm_right.rotation.x = 0.0
		_arm_right.rotation.z = -2.4 - sin(_celebrate_time * 2.0) * 0.35
	if _leg_left != null:
		_leg_left.rotation.x = sin(_celebrate_time) * 0.25
	if _leg_right != null:
		_leg_right.rotation.x = -sin(_celebrate_time) * 0.25
	if _head != null:
		_head.rotation.y = sin(_celebrate_time * 0.8) * 0.18
