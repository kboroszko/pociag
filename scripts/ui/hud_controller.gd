class_name HUDController
extends CanvasLayer
## Manages the vintage Orient Express mobile HUD: objective card, 6-slot inventory,
## virtual joystick, contextual interaction button, inspect modal, settings, and completion.

signal virtual_move_changed(dir: Vector2)
signal pause_requested
signal resume_requested
signal restart_requested
signal next_level_requested
signal main_menu_requested
signal hint_requested
signal interact_requested
signal inventory_selected(item_id: String)
signal inspect_closed
signal puzzle_modal_action(action_id: String, payload: Dictionary)
signal puzzle_modal_closed
signal prev_carriage_requested
signal next_carriage_requested
signal debug_skip_requested
signal wrestle_qte_pressed

@onready var safe_root: MarginContainer = $SafeRoot
@onready var object_badge: HUDBadge = %ObjectBadge
@onready var top_card: PanelContainer = %TopCard
@onready var level_name_label: Label = %LevelNameLabel
@onready var prev_carriage_btn: Button = %PrevCarriageButton
@onready var next_carriage_btn: Button = %NextCarriageButton
@onready var objective_label: Label = %ObjectiveLabel
@onready var hint_button: Button = %HintButton
@onready var debug_skip_btn: Button = %DebugSkipButton
@onready var pause_button: Button = %PauseButton
@onready var joystick: TouchJoystick = %VirtualJoystick
@onready var inventory_bar: InventoryBar = %InventoryBar
@onready var interact_button: InteractButton = %InteractButton
@onready var toast_panel: PanelContainer = %ToastPanel
@onready var toast_label: Label = %ToastLabel

@onready var inspect_overlay: ColorRect = %InspectOverlay
@onready var inspect_card: PanelContainer = %InspectCard
@onready var inspect_art: InspectArtWidget = %InspectArt
@onready var inspect_title: Label = %InspectTitle
@onready var inspect_desc: Label = %InspectDesc
@onready var inspect_close_btn: Button = %InspectCloseButton

@onready var pause_overlay: ColorRect = %PauseOverlay
@onready var pause_card: PanelContainer = %PauseCard
@onready var resume_btn: Button = %ResumeButton
@onready var restart_btn: Button = %RestartButton
@onready var menu_btn_pause: Button = %PauseMenuButton
@onready var music_check: CheckButton = %MusicCheck
@onready var sfx_check: CheckButton = %SfxCheck
@onready var joystick_check: CheckButton = %JoystickCheck

@onready var complete_overlay: ColorRect = %CompleteOverlay
@onready var complete_card: PanelContainer = %CompleteCard
@onready var complete_title: Label = %CompleteTitle
@onready var complete_subtitle: Label = %CompleteSubtitle
@onready var replay_btn: Button = %ReplayButton
@onready var next_level_btn: Button = %NextLevelButton
@onready var complete_menu_btn: Button = %CompleteMenuButton

var _toast_tween: Tween
var puzzle_modal: PuzzleModal
var _transition_hidden: bool = false
var wrestle_qte_btn: Button
var _qte_panel: PanelContainer
var _qte_progress: ProgressBar
var _qte_active: bool = false
var _qte_time_left: float = 0.0
var _qte_duration: float = 1.8


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_apply_styles()
	_sync_settings_toggles()
	_connect_signals()
	inspect_overlay.visible = false
	pause_overlay.visible = false
	complete_overlay.visible = false
	toast_panel.visible = false
	interact_button.set_context(false)
	object_badge.set_badge(false, "inspect", Vector2.ZERO)
	SaveManager.settings_changed.connect(_on_setting_changed)
	_apply_safe_area_margins()
	get_viewport().size_changed.connect(_apply_safe_area_margins)

	puzzle_modal = PuzzleModal.new()
	add_child(puzzle_modal)
	puzzle_modal.action_triggered.connect(func(aid: String, payload: Dictionary) -> void: puzzle_modal_action.emit(aid, payload))
	puzzle_modal.modal_closed.connect(func() -> void:
		joystick.visible = bool(SaveManager.get_setting("virtual_joystick_enabled", true)) and not pause_overlay.visible and not complete_overlay.visible and not inspect_overlay.visible
		puzzle_modal_closed.emit()
	)
	_build_wrestle_qte_ui()


func _process(delta: float) -> void:
	if _qte_active and not get_tree().paused:
		_qte_time_left -= delta
		if _qte_time_left <= 0.0:
			hide_wrestle_qte()
		elif _qte_progress != null:
			_qte_progress.value = clampf(_qte_time_left / _qte_duration, 0.0, 1.0)


func _build_wrestle_qte_ui() -> void:
	_qte_panel = PanelContainer.new()
	_qte_panel.name = "WrestleQTEPanel"
	_qte_panel.visible = false
	_qte_panel.anchor_left = 0.5
	_qte_panel.anchor_right = 0.5
	_qte_panel.anchor_top = 0.72
	_qte_panel.anchor_bottom = 0.72
	_qte_panel.offset_left = -110.0
	_qte_panel.offset_right = 110.0
	_qte_panel.offset_top = -44.0
	_qte_panel.offset_bottom = 44.0
	_qte_panel.add_theme_stylebox_override("panel", UIThemeHelper.make_panel_style(UIThemeHelper.COLOR_CARD_BG, UIThemeHelper.COLOR_GOLD_BRIGHT, 12, 2))
	add_child(_qte_panel)
	if safe_root != null:
		move_child(_qte_panel, safe_root.get_index() + 1)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 6)
	_qte_panel.add_child(vbox)

	wrestle_qte_btn = Button.new()
	wrestle_qte_btn.name = "WrestleQTEButton"
	wrestle_qte_btn.text = "WRESTLE!"
	wrestle_qte_btn.custom_minimum_size = Vector2(180, 44)
	wrestle_qte_btn.add_theme_font_size_override("font_size", 18)
	UIThemeHelper.style_button(wrestle_qte_btn, "secondary", 10)
	wrestle_qte_btn.pressed.connect(trigger_wrestle_qte)
	vbox.add_child(wrestle_qte_btn)

	_qte_progress = ProgressBar.new()
	_qte_progress.custom_minimum_size = Vector2(180, 8)
	_qte_progress.show_percentage = false
	_qte_progress.min_value = 0.0
	_qte_progress.max_value = 1.0
	_qte_progress.value = 1.0
	vbox.add_child(_qte_progress)


func show_wrestle_qte(duration: float = 1.8) -> void:
	_qte_duration = maxf(0.05, duration)
	_qte_time_left = _qte_duration
	_qte_active = true
	if _qte_progress != null:
		_qte_progress.value = 1.0
	if _qte_panel != null:
		_qte_panel.visible = true
	if wrestle_qte_btn != null:
		wrestle_qte_btn.disabled = false


func hide_wrestle_qte() -> void:
	_qte_active = false
	_qte_time_left = 0.0
	if _qte_panel != null:
		_qte_panel.visible = false


func is_wrestle_qte_active() -> bool:
	return _qte_active


func trigger_wrestle_qte() -> void:
	if not _qte_active:
		return
	hide_wrestle_qte()
	AudioManager.play_ui_click()
	wrestle_qte_pressed.emit()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause") and pause_overlay.visible and GameManager.current_state == GameManager.GameState.PAUSED:
		get_viewport().set_input_as_handled()
		resume_requested.emit()


func _apply_safe_area_margins() -> void:
	if safe_root == null:
		return
	var win_size: Vector2i = DisplayServer.window_get_size()
	var safe: Rect2i = DisplayServer.get_display_safe_area()
	var vp_size: Vector2 = get_viewport().get_visible_rect().size
	var base_x: int = 16
	var base_y: int = 12
	if win_size.x <= 0 or win_size.y <= 0 or safe.size.x <= 0 or safe.size.y <= 0:
		safe_root.add_theme_constant_override("margin_left", base_x)
		safe_root.add_theme_constant_override("margin_top", base_y)
		safe_root.add_theme_constant_override("margin_right", base_x)
		safe_root.add_theme_constant_override("margin_bottom", base_y)
		return

	var scale_x: float = vp_size.x / float(win_size.x)
	var scale_y: float = vp_size.y / float(win_size.y)
	var left_pad: int = base_x + int(round(float(safe.position.x) * scale_x))
	var top_pad: int = base_y + int(round(float(safe.position.y) * scale_y))
	var right_pad: int = base_x + int(round(float(win_size.x - safe.end.x) * scale_x))
	var bottom_pad: int = base_y + int(round(float(win_size.y - safe.end.y) * scale_y))

	safe_root.add_theme_constant_override("margin_left", maxi(base_x, left_pad))
	safe_root.add_theme_constant_override("margin_top", maxi(base_y, top_pad))
	safe_root.add_theme_constant_override("margin_right", maxi(base_x, right_pad))
	safe_root.add_theme_constant_override("margin_bottom", maxi(base_y, bottom_pad))


func _apply_styles() -> void:
	top_card.add_theme_stylebox_override("panel", UIThemeHelper.make_panel_style(UIThemeHelper.COLOR_CARD_HUD_BG, UIThemeHelper.COLOR_CARD_BORDER, 10, 2))
	toast_panel.add_theme_stylebox_override("panel", UIThemeHelper.make_panel_style(UIThemeHelper.COLOR_CARD_HUD_BG, UIThemeHelper.COLOR_CARD_BORDER, 10, 2))
	inspect_card.add_theme_stylebox_override("panel", UIThemeHelper.make_panel_style())
	pause_card.add_theme_stylebox_override("panel", UIThemeHelper.make_panel_style())
	complete_card.add_theme_stylebox_override("panel", UIThemeHelper.make_panel_style())

	inspect_overlay.color = UIThemeHelper.COLOR_OVERLAY_BG
	pause_overlay.color = UIThemeHelper.COLOR_OVERLAY_BG
	complete_overlay.color = UIThemeHelper.COLOR_OVERLAY_BG

	UIThemeHelper.style_button(inspect_close_btn, "primary")
	UIThemeHelper.style_button(resume_btn, "primary")
	UIThemeHelper.style_button(restart_btn, "secondary")
	UIThemeHelper.style_button(menu_btn_pause, "neutral")
	UIThemeHelper.style_button(next_level_btn, "primary")
	UIThemeHelper.style_button(replay_btn, "secondary")
	UIThemeHelper.style_button(complete_menu_btn, "neutral")
	UIThemeHelper.style_button(prev_carriage_btn, "neutral", 6)
	UIThemeHelper.style_button(next_carriage_btn, "neutral", 6)
	UIThemeHelper.style_button(debug_skip_btn, "secondary", 10)


func _connect_signals() -> void:
	joystick.direction_changed.connect(func(dir: Vector2) -> void: virtual_move_changed.emit(dir))
	inventory_bar.slot_selected.connect(func(item_id: String) -> void: inventory_selected.emit(item_id))
	interact_button.pressed.connect(func() -> void:
		AudioManager.play_ui_click()
		interact_requested.emit()
	)

	pause_button.pressed.connect(func() -> void:
		AudioManager.play_ui_click()
		pause_requested.emit()
	)
	hint_button.pressed.connect(func() -> void:
		AudioManager.play_ui_click()
		hint_requested.emit()
	)
	prev_carriage_btn.pressed.connect(func() -> void:
		AudioManager.play_ui_click()
		prev_carriage_requested.emit()
	)
	next_carriage_btn.pressed.connect(func() -> void:
		AudioManager.play_ui_click()
		next_carriage_requested.emit()
	)
	debug_skip_btn.pressed.connect(func() -> void:
		AudioManager.play_ui_click()
		debug_skip_requested.emit()
	)
	inspect_close_btn.pressed.connect(func() -> void:
		AudioManager.play_ui_click()
		hide_inspect()
	)

	resume_btn.pressed.connect(func() -> void:
		AudioManager.play_ui_click()
		resume_requested.emit()
	)
	restart_btn.pressed.connect(func() -> void:
		AudioManager.play_ui_click()
		restart_requested.emit()
	)
	menu_btn_pause.pressed.connect(func() -> void:
		AudioManager.play_ui_click()
		main_menu_requested.emit()
	)

	next_level_btn.pressed.connect(func() -> void:
		AudioManager.play_ui_click()
		next_level_requested.emit()
	)
	replay_btn.pressed.connect(func() -> void:
		AudioManager.play_ui_click()
		restart_requested.emit()
	)
	complete_menu_btn.pressed.connect(func() -> void:
		AudioManager.play_ui_click()
		main_menu_requested.emit()
	)

	music_check.toggled.connect(func(on: bool) -> void: SaveManager.set_setting("music_enabled", on))
	sfx_check.toggled.connect(func(on: bool) -> void: SaveManager.set_setting("sfx_enabled", on))
	joystick_check.toggled.connect(func(on: bool) -> void: SaveManager.set_setting("virtual_joystick_enabled", on))


func _sync_settings_toggles() -> void:
	music_check.set_pressed_no_signal(bool(SaveManager.get_setting("music_enabled", true)))
	sfx_check.set_pressed_no_signal(bool(SaveManager.get_setting("sfx_enabled", true)))
	var joy_on: bool = bool(SaveManager.get_setting("virtual_joystick_enabled", true))
	joystick_check.set_pressed_no_signal(joy_on)
	joystick.visible = joy_on


func _on_setting_changed(key: String, value: Variant) -> void:
	if key == "virtual_joystick_enabled":
		var joy_on: bool = bool(value)
		joystick.visible = joy_on and not _transition_hidden and not pause_overlay.visible and not complete_overlay.visible and not inspect_overlay.visible
		joystick_check.set_pressed_no_signal(joy_on)


func set_transition_controls_visible(visible_state: bool) -> void:
	_transition_hidden = not visible_state
	if _transition_hidden:
		if _toast_tween != null and _toast_tween.is_valid():
			_toast_tween.kill()
		toast_panel.visible = false
		top_card.visible = false
		inventory_bar.visible = false
		joystick.visible = false
		interact_button.set_context(false)
		object_badge.set_badge(false, "inspect", Vector2.ZERO)
	else:
		top_card.visible = true
		inventory_bar.visible = true
		var modal_open: bool = puzzle_modal != null and puzzle_modal.visible
		joystick.visible = bool(SaveManager.get_setting("virtual_joystick_enabled", true)) and not pause_overlay.visible and not complete_overlay.visible and not inspect_overlay.visible and not modal_open


func is_transition_controls_hidden() -> bool:
	return _transition_hidden


func set_level_info(level_name: String, objective_text: String) -> void:
	level_name_label.text = level_name
	objective_label.text = objective_text


func set_carriage_nav(can_prev: bool, can_next: bool) -> void:
	if prev_carriage_btn != null:
		prev_carriage_btn.visible = can_prev
		prev_carriage_btn.disabled = not can_prev
	if next_carriage_btn != null:
		next_carriage_btn.visible = can_next
		next_carriage_btn.disabled = not can_next


func set_objective(objective_text: String) -> void:
	objective_label.text = objective_text


func set_inventory(items: Array[String], selected_item: String) -> void:
	inventory_bar.set_inventory(items, selected_item)


func set_interact_prompt(show_prompt: bool, icon_kind: String = "hand", badge_screen_pos: Vector2 = Vector2.ZERO, show_badge: bool = false) -> void:
	var modal_open: bool = puzzle_modal != null and puzzle_modal.visible
	var allow: bool = show_prompt and not _transition_hidden and not inspect_overlay.visible and not pause_overlay.visible and not complete_overlay.visible and not modal_open
	interact_button.set_context(allow, icon_kind)
	object_badge.set_badge(allow and show_badge, icon_kind, badge_screen_pos)


func show_puzzle_modal(cfg: Dictionary) -> void:
	if _toast_tween != null and _toast_tween.is_valid():
		_toast_tween.kill()
	toast_panel.visible = false
	interact_button.set_context(false)
	object_badge.set_badge(false, "inspect", Vector2.ZERO)
	joystick.visible = false
	if puzzle_modal != null:
		puzzle_modal.open_with_config(cfg)


func update_puzzle_modal(cfg: Dictionary) -> void:
	if puzzle_modal != null and puzzle_modal.visible:
		puzzle_modal.update_config(cfg)


func hide_puzzle_modal() -> void:
	if puzzle_modal != null and puzzle_modal.visible:
		puzzle_modal.close_modal()


func is_puzzle_modal_open() -> bool:
	return puzzle_modal != null and puzzle_modal.visible


func show_inspect(title: String, description: String, art_id: String) -> void:
	if _toast_tween != null and _toast_tween.is_valid():
		_toast_tween.kill()
	toast_panel.visible = false
	inspect_title.text = title
	inspect_desc.text = description
	inspect_art.set_art(art_id)
	inspect_overlay.visible = true
	interact_button.set_context(false)
	object_badge.set_badge(false, "inspect", Vector2.ZERO)
	joystick.visible = false


func hide_inspect() -> void:
	if not inspect_overlay.visible:
		return
	inspect_overlay.visible = false
	joystick.visible = bool(SaveManager.get_setting("virtual_joystick_enabled", true)) and not pause_overlay.visible and not complete_overlay.visible
	inspect_closed.emit()


func is_inspect_open() -> bool:
	return inspect_overlay.visible


func set_paused_visible(show_pause: bool) -> void:
	pause_overlay.visible = show_pause
	joystick.visible = (not show_pause) and not _transition_hidden and bool(SaveManager.get_setting("virtual_joystick_enabled", true)) and (not complete_overlay.visible) and (not inspect_overlay.visible)
	if show_pause:
		interact_button.set_context(false)
		object_badge.set_badge(false, "inspect", Vector2.ZERO)


func show_level_complete(level_name: String, has_next: bool) -> void:
	if has_next:
		complete_title.text = "Carriage Cleared"
		complete_subtitle.text = "You unlocked the passage out of %s." % level_name
		next_level_btn.visible = true
		next_level_btn.disabled = false
		next_level_btn.text = "Enter Next Carriage"
	else:
		complete_title.text = "End of the Line — Train Cleared!"
		complete_subtitle.text = "You solved the Master Mechanism of %s and conquered the Nocturne Express!" % level_name
		next_level_btn.visible = false
	pause_overlay.visible = false
	inspect_overlay.visible = false
	hide_puzzle_modal()
	joystick.visible = false
	interact_button.set_context(false)
	object_badge.set_badge(false, "inspect", Vector2.ZERO)
	complete_overlay.visible = true


func show_toast(message: String, duration: float = 2.8) -> void:
	if _toast_tween != null and _toast_tween.is_valid():
		_toast_tween.kill()
	toast_label.text = message
	toast_panel.modulate.a = 1.0
	toast_panel.visible = true
	_toast_tween = create_tween()
	_toast_tween.tween_interval(duration)
	_toast_tween.tween_property(toast_panel, "modulate:a", 0.0, 0.35)
	_toast_tween.finished.connect(func() -> void: toast_panel.visible = false)
