class_name InventoryBar
extends Control
## Horizontal 6-slot vintage inventory bar with single active golden selection.

signal slot_selected(item_id: String)

const SLOT_SIZE: float = 54.0
const SLOT_GAP: float = 8.0

var _items: Array[String] = []
var _selected_item: String = ""
var _hovered_slot: int = -1
var _last_touch_msec: int = -1000


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	var total_w: float = SLOT_SIZE * GameConstants.INVENTORY_SLOT_COUNT + SLOT_GAP * (GameConstants.INVENTORY_SLOT_COUNT - 1) + 16.0
	custom_minimum_size = Vector2(total_w, SLOT_SIZE + 14.0)
	queue_redraw()


func set_inventory(items: Array[String], selected_item: String) -> void:
	_items = items.duplicate()
	_selected_item = selected_item
	queue_redraw()


func _slot_rect(index: int) -> Rect2:
	var total_w: float = SLOT_SIZE * GameConstants.INVENTORY_SLOT_COUNT + SLOT_GAP * (GameConstants.INVENTORY_SLOT_COUNT - 1)
	var start_x: float = (size.x - total_w) * 0.5
	var start_y: float = (size.y - SLOT_SIZE) * 0.5
	return Rect2(start_x + float(index) * (SLOT_SIZE + SLOT_GAP), start_y, SLOT_SIZE, SLOT_SIZE)


func _gui_input(event: InputEvent) -> void:
	var tap_pos: Vector2 = Vector2(-1, -1)
	if event is InputEventScreenTouch:
		var st: InputEventScreenTouch = event as InputEventScreenTouch
		if st.pressed:
			_last_touch_msec = Time.get_ticks_msec()
			tap_pos = st.position
			accept_event()
	elif event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
			# Ignore mouse events synthesized from touch (emulate_mouse_from_touch / emulate_touch_from_mouse)
			if mb.device == InputEvent.DEVICE_ID_EMULATION or (Time.get_ticks_msec() - _last_touch_msec) < 120:
				accept_event()
				return
			tap_pos = mb.position
			accept_event()
	elif event is InputEventMouseMotion:
		var mm: InputEventMouseMotion = event as InputEventMouseMotion
		var prev: int = _hovered_slot
		_hovered_slot = _hit_slot(mm.position)
		if prev != _hovered_slot:
			queue_redraw()
		return

	if tap_pos.x >= 0.0:
		var idx: int = _hit_slot(tap_pos)
		if idx >= 0:
			if idx < _items.size():
				var tapped_id: String = _items[idx]
				if tapped_id != _selected_item:
					AudioManager.play_ui_click()
					slot_selected.emit(tapped_id)
			elif not _selected_item.is_empty():
				AudioManager.play_ui_click()
				slot_selected.emit("")


func _hit_slot(pos: Vector2) -> int:
	for i: int in range(GameConstants.INVENTORY_SLOT_COUNT):
		if _slot_rect(i).has_point(pos):
			return i
	return -1


func _draw() -> void:
	var bar_w: float = SLOT_SIZE * GameConstants.INVENTORY_SLOT_COUNT + SLOT_GAP * (GameConstants.INVENTORY_SLOT_COUNT - 1) + 16.0
	var bar_rect := Rect2((size.x - bar_w) * 0.5, 0.0, bar_w, size.y)
	draw_rect(bar_rect, Color(0.07, 0.05, 0.04, 0.80), true)
	draw_rect(bar_rect, Color(0.75, 0.59, 0.27, 0.72), false, 1.8)

	for i: int in range(GameConstants.INVENTORY_SLOT_COUNT):
		var r: Rect2 = _slot_rect(i)
		var item_id: String = _items[i] if i < _items.size() else ""
		var is_sel: bool = (not item_id.is_empty()) and (item_id == _selected_item)

		var bg: Color = Color(0.18, 0.13, 0.09, 0.92) if is_sel else Color(0.11, 0.08, 0.07, 0.88)
		if i == _hovered_slot and not is_sel:
			bg = Color(0.15, 0.11, 0.09, 0.92)
		draw_rect(r, bg, true)

		var border_col: Color = UIThemeHelper.COLOR_GOLD_BRIGHT if is_sel else Color(0.64, 0.50, 0.24, 0.58)
		var border_w: float = 3.0 if is_sel else 1.5
		draw_rect(r, border_col, false, border_w)

		if not item_id.is_empty():
			VintageIcons.draw_icon(self, item_id, r.grow(-6.0), UIThemeHelper.COLOR_TEXT_CREAM)
