class_name MainMenuController
extends Control
## Controls the Main Menu, carriage selection, Play action, and persistent Settings modal.

@onready var main_card: PanelContainer = %MainCard
@onready var status_label: Label = %StatusLabel
@onready var carriage_1_btn: Button = %Carriage1Btn
@onready var carriage_2_btn: Button = %Carriage2Btn
@onready var carriage_3_btn: Button = %Carriage3Btn
@onready var play_button: Button = %PlayButton
@onready var settings_button: Button = %SettingsButton

@onready var settings_overlay: ColorRect = %SettingsOverlay
@onready var settings_card: PanelContainer = %SettingsCard
@onready var music_toggle: CheckButton = %MenuMusicCheck
@onready var sfx_toggle: CheckButton = %MenuSfxCheck
@onready var joystick_toggle: CheckButton = %MenuJoystickCheck
@onready var zoom_slider: HSlider = %ZoomSlider
@onready var reset_save_button: Button = %ResetSaveButton
@onready var close_settings_button: Button = %CloseSettingsButton

var _selected_carriage: String = GameConstants.INITIAL_LEVEL_ID


func _ready() -> void:
	_apply_styles()
	_refresh_status()
	_load_settings_ui()
	_connect_signals()
	settings_overlay.visible = false
	AudioManager.start_music()


func _apply_styles() -> void:
	main_card.add_theme_stylebox_override("panel", UIThemeHelper.make_panel_style())
	settings_card.add_theme_stylebox_override("panel", UIThemeHelper.make_panel_style())
	settings_overlay.color = UIThemeHelper.COLOR_OVERLAY_BG

	UIThemeHelper.style_button(play_button, "primary")
	UIThemeHelper.style_button(settings_button, "neutral")
	UIThemeHelper.style_button(reset_save_button, "secondary")
	UIThemeHelper.style_button(close_settings_button, "primary")


func _refresh_status() -> void:
	var btns: Array[Button] = [carriage_1_btn, carriage_2_btn, carriage_3_btn]
	var titles: Array[String] = [
		"Carriage 1 — The Awakening",
		"Carriage 2 — The Lights",
		"Carriage 3 — The Baggage Car",
	]
	for i: int in range(GameConstants.CARRIAGE_ORDER.size()):
		var cid: String = GameConstants.CARRIAGE_ORDER[i]
		var unlocked: bool = SaveManager.is_level_unlocked(cid)
		var done: bool = SaveManager.is_level_completed(cid)
		btns[i].disabled = not unlocked
		btns[i].text = ("✓ " if done else "") + "Car %d" % (i + 1)
		UIThemeHelper.style_button(btns[i], "primary" if cid == _selected_carriage else "neutral", 8)

	var sel_idx: int = maxi(0, GameConstants.CARRIAGE_ORDER.find(_selected_carriage))
	var sel_done: bool = SaveManager.is_level_completed(_selected_carriage)
	status_label.text = titles[sel_idx] + ("  •  Cleared" if sel_done else "")


func _load_settings_ui() -> void:
	music_toggle.set_pressed_no_signal(bool(SaveManager.get_setting("music_enabled", true)))
	sfx_toggle.set_pressed_no_signal(bool(SaveManager.get_setting("sfx_enabled", true)))
	joystick_toggle.set_pressed_no_signal(bool(SaveManager.get_setting("virtual_joystick_enabled", true)))
	zoom_slider.min_value = GameConstants.MIN_CAMERA_ZOOM
	zoom_slider.max_value = GameConstants.MAX_CAMERA_ZOOM
	zoom_slider.step = 0.5
	zoom_slider.set_value_no_signal(float(SaveManager.get_setting("camera_zoom", GameConstants.DEFAULT_CAMERA_ZOOM)))


func _connect_signals() -> void:
	carriage_1_btn.pressed.connect(func() -> void: _select_carriage("carriage_01"))
	carriage_2_btn.pressed.connect(func() -> void: _select_carriage("carriage_02"))
	carriage_3_btn.pressed.connect(func() -> void: _select_carriage("carriage_03"))

	play_button.pressed.connect(func() -> void:
		AudioManager.play_ui_click()
		GameManager.start_level(_selected_carriage)
	)
	settings_button.pressed.connect(func() -> void:
		AudioManager.play_ui_click()
		_load_settings_ui()
		settings_overlay.visible = true
	)
	close_settings_button.pressed.connect(func() -> void:
		AudioManager.play_ui_click()
		settings_overlay.visible = false
	)
	music_toggle.toggled.connect(func(on: bool) -> void:
		SaveManager.set_setting("music_enabled", on)
		if on:
			AudioManager.start_music()
	)
	sfx_toggle.toggled.connect(func(on: bool) -> void: SaveManager.set_setting("sfx_enabled", on))
	joystick_toggle.toggled.connect(func(on: bool) -> void: SaveManager.set_setting("virtual_joystick_enabled", on))
	zoom_slider.value_changed.connect(func(val: float) -> void: SaveManager.set_setting("camera_zoom", val))
	reset_save_button.pressed.connect(func() -> void:
		AudioManager.play_ui_click()
		SaveManager.reset_save()
		_selected_carriage = GameConstants.INITIAL_LEVEL_ID
		_load_settings_ui()
		_refresh_status()
	)


func _select_carriage(cid: String) -> void:
	if not SaveManager.is_level_unlocked(cid):
		return
	AudioManager.play_ui_click()
	_selected_carriage = cid
	_refresh_status()
