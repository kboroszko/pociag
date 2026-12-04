class_name PropVariant
extends Node3D
## Switches between child model variants by name (e.g., tree_pine vs tree_round).

@export var default_variant: String = ""

var _variant_applied: bool = false


func _ready() -> void:
	if not _variant_applied and not default_variant.is_empty():
		set_variant(default_variant)


func set_variant(variant_name: String) -> void:
	_variant_applied = true
	for child: Node in get_children():
		if child is Node3D and child.name.begins_with("Model_"):
			var node3d: Node3D = child as Node3D
			var key: String = node3d.name.substr(6)
			node3d.visible = (key == variant_name)
