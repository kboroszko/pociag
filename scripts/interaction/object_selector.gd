class_name ObjectSelector
extends Node
## Performs 3D camera raycasts from screen taps to select interactive diorama objects.

signal object_selected(target_node: Node3D)

@export var camera: Camera3D
@export var ray_length: float = 120.0
@export var collision_mask: int = 2


func try_select_at(screen_pos: Vector2) -> Node3D:
	if camera == null:
		return null
	var space_state: PhysicsDirectSpaceState3D = camera.get_world_3d().direct_space_state
	if space_state == null:
		return null

	var origin: Vector3 = camera.project_ray_origin(screen_pos)
	var direction: Vector3 = camera.project_ray_normal(screen_pos)
	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(
		origin,
		origin + direction * ray_length,
		collision_mask
	)
	var hit: Dictionary = space_state.intersect_ray(query)
	if hit.is_empty():
		return null

	var collider: Object = hit.get("collider")
	if collider is Node:
		var node: Node = collider as Node
		var owner_node: Node3D = node.get_parent() as Node3D if node.get_parent() is Node3D else (node as Node3D)
		if owner_node != null:
			AudioManager.play_interact()
			object_selected.emit(owner_node)
			return owner_node
	return null
