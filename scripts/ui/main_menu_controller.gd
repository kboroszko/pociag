class_name MainMenuController
extends Control
## Controls the Main Menu, 6-Act / 30-Carriage selector, Play action, and persistent Settings modal.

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
var _selected_act: int = 0
var _act_buttons: Array[Button] = []
var _car_buttons: Array[Button] = []
var _act_title_label: Label
var _debug_mitch_btn: Button


func _ready() -> void:
	_pick_initial_selection()
	_build_30_carriage_selector()
	_build_debug_mitch_button()
	_apply_styles()
	_refresh_status()
	_load_settings_ui()
	_connect_signals()
	settings_overlay.visible = false
	AudioManager.start_music()


func _pick_initial_selection() -> void:
	_selected_carriage = GameConstants.INITIAL_LEVEL_ID
	for cid: String in GameConstants.CARRIAGE_ORDER:
		if SaveManager.is_level_unlocked(cid):
			_selected_carriage = cid
			if not SaveManager.is_level_completed(cid):
				break
	var idx: int = maxi(0, GameConstants.CARRIAGE_ORDER.find(_selected_carriage))
	_selected_act = idx / 5


func _build_30_carriage_selector() -> void:
	var old_row: Control = carriage_1_btn.get_parent() as Control
	var vbox: VBoxContainer = old_row.get_parent() as VBoxContainer
	var insert_idx: int = old_row.get_index()
	old_row.visible = false

	var selector_box := VBoxContainer.new()
	selector_box.name = "ActCarriageSelector"
	selector_box.add_theme_constant_override("separation", 6)
	vbox.add_child(selector_box)
	vbox.move_child(selector_box, insert_idx)

	_act_title_label = Label.new()
	_act_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_act_title_label.add_theme_font_size_override("font_size", 12)
	_act_title_label.add_theme_color_override("font_color", UIThemeHelper.COLOR_TEXT_MUTED)
	selector_box.add_child(_act_title_label)

	var act_row := HBoxContainer.new()
	act_row.add_theme_constant_override("separation", 5)
	selector_box.add_child(act_row)

	var romans: Array[String] = ["I", "II", "III", "IV", "V", "VI"]
	_act_buttons.clear()
	for a_i: int in range(6):
		var ab := Button.new()
		ab.text = "Act " + romans[a_i]
		ab.custom_minimum_size = Vector2(0, 30)
		ab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ab.add_theme_font_size_override("font_size", 11)
		var captured_act: int = a_i
		ab.pressed.connect(func() -> void: _select_act(captured_act))
		act_row.add_child(ab)
		_act_buttons.append(ab)

	var car_row := HBoxContainer.new()
	car_row.add_theme_constant_override("separation", 6)
	selector_box.add_child(car_row)

	_car_buttons.clear()
	for c_i: int in range(5):
		var cb := Button.new()
		cb.custom_minimum_size = Vector2(0, 36)
		cb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cb.add_theme_font_size_override("font_size", 12)
		var slot_idx: int = c_i
		cb.pressed.connect(func() -> void:
			var global_idx: int = _selected_act * 5 + slot_idx
			if global_idx < GameConstants.CARRIAGE_ORDER.size():
				_select_carriage(GameConstants.CARRIAGE_ORDER[global_idx])
		)
		car_row.add_child(cb)
		_car_buttons.append(cb)


func _apply_styles() -> void:
	main_card.add_theme_stylebox_override("panel", UIThemeHelper.make_panel_style())
	settings_card.add_theme_stylebox_override("panel", UIThemeHelper.make_panel_style())
	settings_overlay.color = UIThemeHelper.COLOR_OVERLAY_BG

	UIThemeHelper.style_button(play_button, "primary")
	UIThemeHelper.style_button(settings_button, "neutral")
	if _debug_mitch_btn != null:
		UIThemeHelper.style_button(_debug_mitch_btn, "neutral", 8)
	UIThemeHelper.style_button(reset_save_button, "secondary")
	UIThemeHelper.style_button(close_settings_button, "primary")


func _refresh_status() -> void:
	if _act_title_label != null and _selected_act < GameConstants.ACT_TITLES.size():
		_act_title_label.text = GameConstants.ACT_TITLES[_selected_act]

	for a_i: int in range(_act_buttons.size()):
		var act_first_cid: String = GameConstants.CARRIAGE_ORDER[a_i * 5]
		var act_unlocked: bool = SaveManager.is_level_unlocked(act_first_cid)
		_act_buttons[a_i].disabled = not act_unlocked
		UIThemeHelper.style_button(_act_buttons[a_i], "primary" if a_i == _selected_act else "neutral", 6)

	for c_i: int in range(_car_buttons.size()):
		var g_idx: int = _selected_act * 5 + c_i
		var cid: String = GameConstants.CARRIAGE_ORDER[g_idx]
		var unlocked: bool = SaveManager.is_level_unlocked(cid)
		var done: bool = SaveManager.is_level_completed(cid)
		_car_buttons[c_i].disabled = not unlocked
		_car_buttons[c_i].text = ("✓ " if done else "") + "%d" % (g_idx + 1)
		UIThemeHelper.style_button(_car_buttons[c_i], "primary" if cid == _selected_carriage else "neutral", 8)

	var sel_title: String = str(GameConstants.CARRIAGE_TITLES.get(_selected_carriage, _selected_carriage))
	var sel_done: bool = SaveManager.is_level_completed(_selected_carriage)
	status_label.text = sel_title + ("  •  Cleared" if sel_done else "")


func _select_act(act_idx: int) -> void:
	var first_cid: String = GameConstants.CARRIAGE_ORDER[act_idx * 5]
	if not SaveManager.is_level_unlocked(first_cid):
		return
	AudioManager.play_ui_click()
	_selected_act = act_idx
	# Auto-pick highest unlocked carriage in this Act
	var best_cid: String = first_cid
	for c_i: int in range(5):
		var cid: String = GameConstants.CARRIAGE_ORDER[act_idx * 5 + c_i]
		if SaveManager.is_level_unlocked(cid):
			best_cid = cid
			if not SaveManager.is_level_completed(cid):
				break
	_selected_carriage = best_cid
	_refresh_status()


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
		GameManager.clear_all_snapshots()
		_selected_carriage = GameConstants.INITIAL_LEVEL_ID
		_selected_act = 0
		_load_settings_ui()
		_refresh_status()
	)


func _build_debug_mitch_button() -> void:
	var parent_vbox: Node = settings_button.get_parent()
	if parent_vbox == null:
		return
	_debug_mitch_btn = Button.new()
	_debug_mitch_btn.name = "DebugMitchButton"
	_debug_mitch_btn.text = "Debug: Inspect Mitch"
	_debug_mitch_btn.custom_minimum_size = Vector2(0, 32)
	_debug_mitch_btn.add_theme_font_size_override("font_size", 12)
	_debug_mitch_btn.pressed.connect(func() -> void:
		AudioManager.play_ui_click()
		GameManager.start_level("debug_mitch")
	)
	parent_vbox.add_child(_debug_mitch_btn)
	parent_vbox.move_child(_debug_mitch_btn, settings_button.get_index() + 1)


func _select_carriage(cid: String) -> void:
	if not SaveManager.is_level_unlocked(cid):
		return
	AudioManager.play_ui_click()
	_selected_carriage = cid
	_selected_act = maxi(0, GameConstants.CARRIAGE_ORDER.find(cid)) / 5
	_refresh_status()
