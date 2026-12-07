extends Node
## Handles top-level scene transitions with smooth fades and a threaded loading bar.

var _fade_layer: CanvasLayer
var _fade_rect: ColorRect
var _loading_center: CenterContainer
var _loading_card: PanelContainer
var _loading_title: Label
var _loading_bar: ProgressBar
var _loading_pct: Label
var _is_transitioning: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_fade_layer = CanvasLayer.new()
	_fade_layer.layer = 100

	_fade_rect = ColorRect.new()
	_fade_rect.color = Color(0.05, 0.04, 0.04, 0.0)
	_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fade_layer.add_child(_fade_rect)

	_build_loading_ui()
	add_child(_fade_layer)


func _build_loading_ui() -> void:
	_loading_center = CenterContainer.new()
	_loading_center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_loading_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_loading_center.visible = false
	_fade_layer.add_child(_loading_center)

	_loading_card = PanelContainer.new()
	_loading_card.custom_minimum_size = Vector2(360, 0)
	_loading_card.add_theme_stylebox_override("panel", UIThemeHelper.make_panel_style())
	_loading_center.add_child(_loading_card)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	_loading_card.add_child(vbox)

	_loading_title = Label.new()
	_loading_title.text = "Loading Carriage..."
	_loading_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_loading_title.add_theme_color_override("font_color", UIThemeHelper.COLOR_GOLD_BRIGHT)
	_loading_title.add_theme_font_size_override("font_size", 18)
	vbox.add_child(_loading_title)

	_loading_bar = ProgressBar.new()
	_loading_bar.min_value = 0.0
	_loading_bar.max_value = 100.0
	_loading_bar.value = 0.0
	_loading_bar.show_percentage = false
	_loading_bar.custom_minimum_size = Vector2(310, 18)
	var bg_sb := StyleBoxFlat.new()
	bg_sb.bg_color = Color(0.14, 0.10, 0.08, 0.95)
	bg_sb.border_color = UIThemeHelper.COLOR_CARD_BORDER
	bg_sb.set_border_width_all(1)
	bg_sb.set_corner_radius_all(8)
	var fill_sb := StyleBoxFlat.new()
	fill_sb.bg_color = UIThemeHelper.COLOR_GOLD_BRIGHT
	fill_sb.set_corner_radius_all(7)
	_loading_bar.add_theme_stylebox_override("background", bg_sb)
	_loading_bar.add_theme_stylebox_override("fill", fill_sb)
	vbox.add_child(_loading_bar)

	_loading_pct = Label.new()
	_loading_pct.text = "0%"
	_loading_pct.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_loading_pct.add_theme_color_override("font_color", UIThemeHelper.COLOR_TEXT_CREAM)
	_loading_pct.add_theme_font_size_override("font_size", 12)
	vbox.add_child(_loading_pct)


func get_loading_bar() -> ProgressBar:
	return _loading_bar


func is_transitioning() -> bool:
	return _is_transitioning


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


func change_scene_with_loading(scene_path: String, loading_title: String = "Entering Carriage...", level_resource_path: String = "") -> void:
	if _is_transitioning:
		return
	if not ResourceLoader.exists(scene_path):
		push_error("SceneManager: Scene does not exist: %s" % scene_path)
		return

	_is_transitioning = true
	if DisplayServer.get_name() == "headless":
		get_tree().change_scene_to_file(scene_path)
		_is_transitioning = false
		return

	_fade_rect.mouse_filter = Control.MOUSE_FILTER_STOP
	_loading_title.text = loading_title
	_set_loading_progress(5.0)
	_loading_center.visible = true

	var tween_out: Tween = create_tween()
	tween_out.tween_property(_fade_rect, "color:a", 1.0, 0.16)
	await tween_out.finished

	var has_level_res: bool = not level_resource_path.is_empty() and ResourceLoader.exists(level_resource_path)
	if has_level_res:
		ResourceLoader.load_threaded_request(level_resource_path)
	ResourceLoader.load_threaded_request(scene_path)

	var scene_packed: PackedScene = null
	var shown_pct: float = 10.0
	while scene_packed == null:
		var prog_scene: Array = []
		var status_scene: ResourceLoader.ThreadLoadStatus = ResourceLoader.load_threaded_get_status(scene_path, prog_scene)
		var p_val: float = float(prog_scene[0]) if not prog_scene.is_empty() else 0.0

		var level_done: bool = true
		var l_val: float = 1.0
		if has_level_res:
			var prog_lvl: Array = []
			var status_lvl: ResourceLoader.ThreadLoadStatus = ResourceLoader.load_threaded_get_status(level_resource_path, prog_lvl)
			l_val = float(prog_lvl[0]) if not prog_lvl.is_empty() else 0.0
			if status_lvl == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
				level_done = false
			elif status_lvl == ResourceLoader.THREAD_LOAD_LOADED:
				ResourceLoader.load_threaded_get(level_resource_path)

		var target_pct: float = 15.0 + ((p_val + l_val) * 0.5 if has_level_res else p_val) * 65.0
		shown_pct = maxf(shown_pct, target_pct)
		_set_loading_progress(shown_pct)

		if status_scene == ResourceLoader.THREAD_LOAD_LOADED and level_done:
			scene_packed = ResourceLoader.load_threaded_get(scene_path) as PackedScene
			break
		elif status_scene == ResourceLoader.THREAD_LOAD_FAILED or status_scene == ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
			scene_packed = ResourceLoader.load(scene_path) as PackedScene
			break
		await get_tree().process_frame

	_set_loading_progress(85.0)
	if scene_packed != null:
		get_tree().change_scene_to_packed(scene_packed)
	else:
		get_tree().change_scene_to_file(scene_path)
	await get_tree().process_frame
	_set_loading_progress(95.0)
	await get_tree().process_frame
	_set_loading_progress(100.0)

	var hold_tw: Tween = create_tween()
	hold_tw.tween_interval(0.10)
	await hold_tw.finished

	_loading_center.visible = false
	var tween_in: Tween = create_tween()
	tween_in.tween_property(_fade_rect, "color:a", 0.0, 0.18)
	await tween_in.finished
	_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_is_transitioning = false


func _set_loading_progress(pct: float) -> void:
	var clamped: float = clampf(pct, 0.0, 100.0)
	if _loading_bar != null:
		_loading_bar.value = clamped
	if _loading_pct != null:
		_loading_pct.text = "%d%%" % int(round(clamped))
