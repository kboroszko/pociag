class_name InteractableObject
extends Node3D
## Represents an interactive 3D object inside a train carriage with subtle golden highlight,
## proximity icon projection, and dynamic action type (inspect, hand, push_pull).

@export var object_id: String = ""
@export var display_name: String = "Object"
@export var description: String = ""
@export var art_id: String = "inspect"
@export var interaction_radius: float = 1.85
@export var badge_height: float = 1.25
@export var default_action_kind: String = "inspect"
@export var is_pushable: bool = false
@export var is_interact_enabled: bool = true
@export var collision_half_extents: Vector2 = Vector2(0.48, 0.48)

var _highlighted: bool = false
var _highlight_time: float = 0.0
var _highlight_mat: StandardMaterial3D
var _meshes: Array[MeshInstance3D] = []


func _ready() -> void:
	_highlight_mat = StandardMaterial3D.new()
	_highlight_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_highlight_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_highlight_mat.albedo_color = Color(1.0, 0.86, 0.36, 0.08)
	_highlight_mat.no_depth_test = false
	set_process(false)
	refresh_meshes()


func _collect_meshes(node: Node) -> void:
	for child: Node in node.get_children():
		if child is MeshInstance3D:
			_meshes.append(child as MeshInstance3D)
		_collect_meshes(child)


func refresh_meshes() -> void:
	_meshes.clear()
	var target_root: Node = get_parent() if get_parent() is Node3D else self
	_collect_meshes(target_root)
	if _highlighted:
		_apply_overlay(_highlight_mat)


func set_highlighted(active: bool) -> void:
	if _highlighted == active:
		return
	_highlighted = active
	_highlight_time = 0.0
	set_process(active)
	_apply_overlay(_highlight_mat if active else null)


func _apply_overlay(mat: Material) -> void:
	for m: MeshInstance3D in _meshes:
		if is_instance_valid(m) and m.visible:
			m.material_overlay = mat


func _process(delta: float) -> void:
	if _highlighted and _highlight_mat != null:
		_highlight_time += delta * 4.2
		_highlight_mat.albedo_color.a = 0.05 + 0.05 * (0.5 + 0.5 * sin(_highlight_time))


func get_badge_world_pos() -> Vector3:
	return global_position + Vector3(0.0, badge_height, 0.0)


func get_distance_xz(world_pos: Vector3) -> float:
	return Vector2(global_position.x, global_position.z).distance_to(Vector2(world_pos.x, world_pos.z))
