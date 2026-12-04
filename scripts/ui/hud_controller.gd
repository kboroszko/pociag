class_name HUDController
extends CanvasLayer
## Manages the gameplay HUD, virtual joystick, pause dialog, hint toast, and level completion modal.

signal virtual_move_changed(dir: Vector2)
signal pause_requested
signal resume_requested
signal restart_requested
signal main_menu_requested
signal zoom_in_requested
signal zoom_out_requested
signal hint_requested

@onready var safe_root: MarginContainer = $SafeRoot
@onready var top_card: PanelContainer = %TopCard
@onready var level_name_label: Label = %LevelNameLabel
@onready var objective_label: Label = %ObjectiveLabel
@onready var hint_button: Button = %HintButton
@onready var pause_button: Button = %PauseButton
@onready var joystick: TouchJoystick = %VirtualJoystick
@onready var zoom_in_btn: Button = %ZoomInButton
@onready var zoom_out_btn: Button = %ZoomOutButton
@onready var toast_panel: PanelContainer = %ToastPanel
@onready var toast_label: Label = %ToastLabel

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


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_apply_styles()
	_sync_settings_toggles()
	_connect_signals()
	pause_overlay.visible = false
	complete_overlay.visible = false
	toast_panel.visible = false
	SaveManager.settings_changed.connect(_on_setting_changed)
	_apply_safe_area_margins()
	get_viewport().size_changed.connect(_apply_safe_area_margins)


func _apply_safe_area_margins() -> void:
	if safe_root == null:
		return
	var win_size: Vector2i = DisplayServer.window_get_size()
	var safe: Rect2i = DisplayServer.get_display_safe_area()
	var vp_size: Vector2 = get_viewport().get_visible_rect().size
	var base_margin: int = 16
	if win_size.x <= 0 or win_size.y <= 0 or safe.size.x <= 0 or safe.size.y <= 0:
		safe_root.add_theme_constant_override("margin_left", base_margin)
		safe_root.add_theme_constant_override("margin_top", base_margin)
		safe_root.add_theme_constant_override("margin_right", base_margin)
		safe_root.add_theme_constant_override("margin_bottom", base_margin)
		return

	var scale_x: float = vp_size.x / float(win_size.x)
	var scale_y: float = vp_size.y / float(win_size.y)
	var left_pad: int = base_margin + int(round(float(safe.position.x) * scale_x))
	var top_pad: int = base_margin + int(round(float(safe.position.y) * scale_y))
	var right_pad: int = base_margin + int(round(float(win_size.x - safe.end.x) * scale_x))
	var bottom_pad: int = base_margin + int(round(float(win_size.y - safe.end.y) * scale_y))

	safe_root.add_theme_constant_override("margin_left", maxi(base_margin, left_pad))
	safe_root.add_theme_constant_override("margin_top", maxi(base_margin, top_pad))
	safe_root.add_theme_constant_override("margin_right", maxi(base_margin, right_pad))
	safe_root.add_theme_constant_override("margin_bottom", maxi(base_margin, bottom_pad))


func _apply_styles() -> void:
	top_card.add_theme_stylebox_override("panel", UIThemeHelper.make_panel_style())
	toast_panel.add_theme_stylebox_override("panel", UIThemeHelper.make_panel_style())
	pause_card.add_theme_stylebox_override("panel", UIThemeHelper.make_panel_style())
	complete_card.add_theme_stylebox_override("panel", UIThemeHelper.make_panel_style())

	pause_overlay.color = UIThemeHelper.COLOR_OVERLAY_BG
	complete_overlay.color = UIThemeHelper.COLOR_OVERLAY_BG

	UIThemeHelper.style_button(hint_button, "neutral", 14)
	UIThemeHelper.style_button(pause_button, "neutral", 14)
	UIThemeHelper.style_button(zoom_in_btn, "neutral", 14)
	UIThemeHelper.style_button(zoom_out_btn, "neutral", 14)

	UIThemeHelper.style_button(resume_btn, "primary")
	UIThemeHelper.style_button(restart_btn, "secondary")
	UIThemeHelper.style_button(menu_btn_pause, "neutral")

	UIThemeHelper.style_button(replay_btn, "secondary")
	UIThemeHelper.style_button(next_level_btn, "primary")
	UIThemeHelper.style_button(complete_menu_btn, "neutral")


func _connect_signals() -> void:
	joystick.direction_changed.connect(func(dir: Vector2) -> void: virtual_move_changed.emit(dir))
	pause_button.pressed.connect(func() -> void:
		AudioManager.play_ui_click()
		pause_requested.emit()
	)
	hint_button.pressed.connect(func() -> void:
		AudioManager.play_ui_click()
		hint_requested.emit()
	)
	zoom_in_btn.pressed.connect(func() -> void:
		AudioManager.play_ui_click()
		zoom_in_requested.emit()
	)
	zoom_out_btn.pressed.connect(func() -> void:
		AudioManager.play_ui_click()
		zoom_out_requested.emit()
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
		joystick.visible = joy_on
		joystick_check.set_pressed_no_signal(joy_on)


func set_level_info(level_name: String, objective_text: String) -> void:
	level_name_label.text = level_name
	objective_label.text = objective_text


func set_paused_visible(show_pause: bool) -> void:
	pause_overlay.visible = show_pause
	joystick.visible = (not show_pause) and bool(SaveManager.get_setting("virtual_joystick_enabled", true)) and (not complete_overlay.visible)


func show_level_complete(level_name: String, has_next: bool) -> void:
	complete_title.text = "Level Complete!"
	complete_subtitle.text = "You reached the cozy cottage in %s!" % level_name
	next_level_btn.disabled = not has_next
	next_level_btn.text = "Next Level" if has_next else "Next Level (Soon)"
	pause_overlay.visible = false
	joystick.visible = false
	complete_overlay.visible = true


func show_toast(message: String, duration: float = 3.2) -> void:
	if _toast_tween != null and _toast_tween.is_valid():
		_toast_tween.kill()
	toast_label.text = message
	toast_panel.modulate.a = 1.0
	toast_panel.visible = true
	_toast_tween = create_tween()
	_toast_tween.tween_interval(duration)
	_toast_tween.tween_property(toast_panel, "modulate:a", 0.0, 0.35)
	_toast_tween.finished.connect(func() -> void: toast_panel.visible = false)
