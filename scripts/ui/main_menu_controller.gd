class_name MainMenuController
extends Control
## Controls the Main Menu, Play action, and persistent Settings modal.

@onready var main_card: PanelContainer = %MainCard
@onready var status_label: Label = %StatusLabel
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
	var completed: bool = SaveManager.is_level_completed(GameConstants.INITIAL_LEVEL_ID)
	status_label.text = "Level 1: Sunlit Meadow  •  Completed" if completed else "Level 1: Sunlit Meadow"


func _load_settings_ui() -> void:
	music_toggle.set_pressed_no_signal(bool(SaveManager.get_setting("music_enabled", true)))
	sfx_toggle.set_pressed_no_signal(bool(SaveManager.get_setting("sfx_enabled", true)))
	joystick_toggle.set_pressed_no_signal(bool(SaveManager.get_setting("virtual_joystick_enabled", true)))
	zoom_slider.min_value = GameConstants.MIN_CAMERA_ZOOM
	zoom_slider.max_value = GameConstants.MAX_CAMERA_ZOOM
	zoom_slider.step = 0.5
	zoom_slider.set_value_no_signal(float(SaveManager.get_setting("camera_zoom", GameConstants.DEFAULT_CAMERA_ZOOM)))


func _connect_signals() -> void:
	play_button.pressed.connect(func() -> void:
		AudioManager.play_ui_click()
		GameManager.start_level(GameConstants.INITIAL_LEVEL_ID)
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
		_load_settings_ui()
		_refresh_status()
	)
