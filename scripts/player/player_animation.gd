class_name PlayerAnimation
extends Node
## Procedural limb animation controller for the jointed low-poly character model.

signal footstep_triggered
signal wakeup_finished

@export var character_visual_root: Node3D
@export var walk_cycle_speed: float = 10.5
@export var max_limb_swing_rad: float = 0.65

var _body: Node3D
var _head: Node3D
var _arm_left: Node3D
var _arm_right: Node3D
var _leg_left: Node3D
var _leg_right: Node3D
var _held_item_socket: Node3D

var _base_body_y: float = 0.46
var _base_head_y: float = 1.02
var _walk_phase: float = 0.0
var _idle_time: float = 0.0
var _last_step_half: int = 0
var _is_celebrating: bool = false
var _celebrate_time: float = 0.0
var _is_waking_up: bool = false
var _wakeup_elapsed: float = 0.0
var _wakeup_duration: float = 1.15
var _is_pushing: bool = false
var _is_holding_item: bool = false
var _is_wrestling: bool = false
var _wrestle_time: float = 0.0
var _is_knocked_down: bool = false
var _knockdown_elapsed: float = 0.0
var _knockdown_duration: float = 0.42


func _ready() -> void:
	_bind_limbs()


func bind_to_root(root: Node3D) -> void:
	character_visual_root = root
	_bind_limbs()


func _bind_limbs() -> void:
	if character_visual_root == null:
		return
	_body = _find_limb("Body", "Mitch_Body")
	_head = _find_limb("Head", "Mitch_Head")
	_arm_left = _find_limb("ArmLeft", "Mitch_ArmLeft")
	_arm_right = _find_limb("ArmRight", "Mitch_ArmRight")
	_leg_left = _find_limb("LegLeft", "Mitch_LegLeft")
	_leg_right = _find_limb("LegRight", "Mitch_LegRight")

	if _body != null:
		_base_body_y = _body.position.y
	if _head != null:
		_base_head_y = _head.position.y
	if _arm_right != null and _held_item_socket == null:
		_held_item_socket = _arm_right.find_child("HeldItemSocket", false, false) as Node3D
		if _held_item_socket == null:
			_held_item_socket = Node3D.new()
			_held_item_socket.name = "HeldItemSocket"
			_held_item_socket.position = Vector3(0.0, -0.35, 0.08)
			_arm_right.add_child(_held_item_socket)


func _find_limb(primary: String, fallback: String) -> Node3D:
	var node: Node3D = character_visual_root.find_child(primary, true, false) as Node3D
	if node == null:
		node = character_visual_root.find_child(fallback, true, false) as Node3D
	return node


func get_held_item_socket() -> Node3D:
	if _held_item_socket == null:
		_bind_limbs()
	return _held_item_socket


func set_holding_item(holding: bool) -> void:
	_is_holding_item = holding


func set_pushing(pushing: bool) -> void:
	_is_pushing = pushing


func set_wrestling(wrestling: bool) -> void:
	_is_wrestling = wrestling
	if wrestling:
		_wrestle_time = 0.0
		_is_knocked_down = false
		_is_waking_up = false
		_is_celebrating = false
	else:
		if _body != null:
			_body.rotation.x = 0.0
			_body.rotation.z = 0.0
			_body.position.y = _base_body_y
		if _head != null:
			_head.rotation.y = 0.0


func start_knockdown() -> void:
	_is_wrestling = false
	_is_pushing = false
	_is_waking_up = false
	_is_celebrating = false
	_is_knocked_down = true
	_knockdown_elapsed = 0.0
	if _body != null:
		_body.rotation.x = 0.0
		_body.rotation.z = 0.0
		_body.position.y = _base_body_y
	if _head != null:
		_head.rotation.y = 0.0


func start_wakeup() -> void:
	_is_waking_up = true
	_wakeup_elapsed = 0.0
	_is_celebrating = false
	_is_wrestling = false
	_is_knocked_down = false
	if character_visual_root != null:
		character_visual_root.rotation.x = -1.42
		character_visual_root.position.y = 0.16


func skip_wakeup() -> void:
	_is_waking_up = false
	_is_knocked_down = false
	_is_wrestling = false
	if character_visual_root != null:
		character_visual_root.rotation.x = 0.0
		character_visual_root.position.y = 0.0
	if _body != null:
		_body.rotation.x = 0.0
		_body.rotation.z = 0.0
		_body.position.y = _base_body_y
	if _head != null:
		_head.rotation = Vector3.ZERO
	if _arm_left != null:
		_arm_left.rotation = Vector3(0.0, 0.0, 0.08)
	if _arm_right != null:
		_arm_right.rotation = Vector3(0.0, 0.0, -0.08)
	if _leg_left != null:
		_leg_left.rotation = Vector3.ZERO
	if _leg_right != null:
		_leg_right.rotation = Vector3.ZERO


func start_celebration() -> void:
	_is_celebrating = true
	_is_waking_up = false
	_celebrate_time = 0.0


func stop_celebration() -> void:
	_is_celebrating = false
	_is_waking_up = false
	if character_visual_root != null:
		character_visual_root.rotation.x = 0.0
		character_visual_root.position.y = 0.0


func update_animation(delta: float, speed_ratio: float) -> void:
	if _body == null:
		_bind_limbs()
		if _body == null:
			return

	if _is_knocked_down:
		_update_knockdown(delta)
		return

	if _is_waking_up:
		_wakeup_elapsed += delta
		var t: float = clampf(_wakeup_elapsed / _wakeup_duration, 0.0, 1.0)
		var eased: float = t * t * (3.0 - 2.0 * t)
		if character_visual_root != null:
			character_visual_root.rotation.x = lerpf(-1.42, 0.0, eased)
			character_visual_root.position.y = lerpf(0.16, 0.0, eased)
		if _head != null:
			_head.rotation.x = lerpf(-0.32, 0.0, eased)
		if _arm_left != null:
			_arm_left.rotation.x = lerpf(-1.05, 0.0, eased)
			_arm_left.rotation.z = lerpf(0.65, 0.08, eased)
		if _arm_right != null:
			_arm_right.rotation.x = lerpf(-0.92, 0.0, eased)
			_arm_right.rotation.z = lerpf(-0.65, -0.08, eased)
		if _leg_left != null:
			_leg_left.rotation.x = lerpf(0.28, 0.0, eased)
		if _leg_right != null:
			_leg_right.rotation.x = lerpf(-0.18, 0.0, eased)
		if t >= 1.0:
			_is_waking_up = false
			wakeup_finished.emit()
		return

	if _is_wrestling:
		_update_wrestling(delta)
		return

	if _is_celebrating:
		_update_celebration(delta)
		return

	var clamped_speed: float = clampf(speed_ratio, 0.0, 1.0)
	var blend: float = minf(1.0, delta * 12.0)

	if clamped_speed > 0.05:
		_walk_phase += delta * walk_cycle_speed * (0.45 + 0.55 * clamped_speed)
		var swing: float = sin(_walk_phase) * max_limb_swing_rad * clamped_speed
		var bob: float = absf(sin(_walk_phase)) * 0.06 * clamped_speed

		if _leg_left != null:
			_leg_left.rotation.x = swing
		if _leg_right != null:
			_leg_right.rotation.x = -swing

		if _is_pushing:
			if _arm_left != null:
				_arm_left.rotation.x = lerpf(_arm_left.rotation.x, -1.38, blend)
				_arm_left.rotation.z = lerpf(_arm_left.rotation.z, 0.04, blend)
			if _arm_right != null:
				_arm_right.rotation.x = lerpf(_arm_right.rotation.x, -1.38, blend)
				_arm_right.rotation.z = lerpf(_arm_right.rotation.z, -0.04, blend)
			_body.rotation.x = lerpf(_body.rotation.x, 0.24, blend)
		else:
			_body.rotation.x = lerpf(_body.rotation.x, 0.0, blend)
			if _arm_left != null:
				_arm_left.rotation.x = -swing * 0.85
				_arm_left.rotation.z = 0.08
			if _arm_right != null:
				var hold_bias: float = -0.68 if _is_holding_item else 0.0
				var swing_scale: float = 0.25 if _is_holding_item else 0.85
				_arm_right.rotation.x = hold_bias + swing * swing_scale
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

		if _leg_left != null:
			_leg_left.rotation.x = lerpf(_leg_left.rotation.x, 0.0, blend)
		if _leg_right != null:
			_leg_right.rotation.x = lerpf(_leg_right.rotation.x, 0.0, blend)

		if _is_pushing:
			if _arm_left != null:
				_arm_left.rotation.x = lerpf(_arm_left.rotation.x, -1.38, blend)
				_arm_left.rotation.z = lerpf(_arm_left.rotation.z, 0.04, blend)
			if _arm_right != null:
				_arm_right.rotation.x = lerpf(_arm_right.rotation.x, -1.38, blend)
				_arm_right.rotation.z = lerpf(_arm_right.rotation.z, -0.04, blend)
			_body.rotation.x = lerpf(_body.rotation.x, 0.24, blend)
		else:
			_body.rotation.x = lerpf(_body.rotation.x, 0.0, blend)
			if _arm_left != null:
				_arm_left.rotation.x = lerpf(_arm_left.rotation.x, sin(_idle_time * 0.7) * 0.05, blend)
				_arm_left.rotation.z = lerpf(_arm_left.rotation.z, 0.08, blend)
			if _arm_right != null:
				var target_arm_x: float = -0.68 + sin(_idle_time * 0.7) * 0.03 if _is_holding_item else -sin(_idle_time * 0.7) * 0.05
				_arm_right.rotation.x = lerpf(_arm_right.rotation.x, target_arm_x, blend)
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


func _update_wrestling(delta: float) -> void:
	_wrestle_time += delta
	var grapple: float = sin(_wrestle_time * 14.0)
	var brace: float = sin(_wrestle_time * 10.0)
	if _arm_left != null:
		_arm_left.rotation.x = -1.25 + grapple * 0.34
		_arm_left.rotation.z = -0.18
	if _arm_right != null:
		_arm_right.rotation.x = -1.25 - grapple * 0.34
		_arm_right.rotation.z = 0.18
	if _leg_left != null:
		_leg_left.rotation.x = brace * 0.36
	if _leg_right != null:
		_leg_right.rotation.x = -brace * 0.36
	if _body != null:
		_body.rotation.x = 0.22
		_body.rotation.z = sin(_wrestle_time * 12.0) * 0.12
		_body.position.y = _base_body_y - 0.04 + absf(sin(_wrestle_time * 12.0)) * 0.03
	if _head != null:
		_head.position.y = _base_head_y - 0.03
		_head.rotation.x = 0.12
		_head.rotation.y = sin(_wrestle_time * 9.0) * 0.16


func _update_knockdown(delta: float) -> void:
	_knockdown_elapsed += delta
	var t: float = clampf(_knockdown_elapsed / _knockdown_duration, 0.0, 1.0)
	if t < 0.35:
		var p: float = t / 0.35
		var ease_up: float = 1.0 - (1.0 - p) * (1.0 - p)
		if character_visual_root != null:
			character_visual_root.rotation.x = lerpf(0.0, -0.35, ease_up)
			character_visual_root.position.y = 0.0
		if _head != null:
			_head.rotation.x = lerpf(0.0, -0.25, ease_up)
		if _arm_left != null:
			_arm_left.rotation.x = lerpf(0.0, -2.4, ease_up)
			_arm_left.rotation.z = lerpf(0.08, 0.55, ease_up)
		if _arm_right != null:
			_arm_right.rotation.x = lerpf(0.0, -2.4, ease_up)
			_arm_right.rotation.z = lerpf(-0.08, -0.55, ease_up)
	else:
		var p: float = (t - 0.35) / 0.65
		var eased: float = 1.0 - (1.0 - p) * (1.0 - p)
		if character_visual_root != null:
			character_visual_root.rotation.x = lerpf(-0.35, -1.42, eased)
			character_visual_root.position.y = lerpf(0.0, 0.16, eased)
		if _head != null:
			_head.rotation.x = lerpf(-0.25, -0.32, eased)
		if _arm_left != null:
			_arm_left.rotation.x = lerpf(-2.4, -1.05, eased)
			_arm_left.rotation.z = lerpf(0.55, 0.65, eased)
		if _arm_right != null:
			_arm_right.rotation.x = lerpf(-2.4, -0.92, eased)
			_arm_right.rotation.z = lerpf(-0.55, -0.65, eased)
		if _leg_left != null:
			_leg_left.rotation.x = lerpf(0.0, 0.28, eased)
		if _leg_right != null:
			_leg_right.rotation.x = lerpf(0.0, -0.18, eased)
