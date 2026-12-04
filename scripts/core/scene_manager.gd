extends Node
## Handles top-level scene transitions with an optional smooth fade overlay.

var _fade_layer: CanvasLayer
var _fade_rect: ColorRect
var _is_transitioning: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_fade_layer = CanvasLayer.new()
	_fade_layer.layer = 100
	_fade_rect = ColorRect.new()
	_fade_rect.color = Color(0.11, 0.14, 0.18, 0.0)
	_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fade_layer.add_child(_fade_rect)
	add_child(_fade_layer)


func change_scene(scene_path: String, fade_duration: float = 0.22) -> void:
	if _is_transitioning:
		return
	if not ResourceLoader.exists(scene_path):
		push_error("SceneManager: Scene does not exist: %s" % scene_path)
		return

	_is_transitioning = true
	if fade_duration <= 0.0 or DisplayServer.get_name() == "headless":
		get_tree().change_scene_to_file(scene_path)
		_is_transitioning = false
		return

	var tween_out: Tween = create_tween()
	tween_out.tween_property(_fade_rect, "color:a", 1.0, fade_duration)
	await tween_out.finished

	get_tree().change_scene_to_file(scene_path)
	await get_tree().process_frame

	var tween_in: Tween = create_tween()
	tween_in.tween_property(_fade_rect, "color:a", 0.0, fade_duration)
	await tween_in.finished
	_is_transitioning = false
