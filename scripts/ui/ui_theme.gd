class_name UIThemeHelper
extends RefCounted
## Programmatic vintage Orient Express UI theme builder using StyleBoxFlat for crisp scaling on mobile.

const COLOR_CARD_BG: Color = Color(0.08, 0.06, 0.05, 0.88)
const COLOR_CARD_HUD_BG: Color = Color(0.08, 0.06, 0.05, 0.72)
const COLOR_CARD_BORDER: Color = Color(0.78, 0.62, 0.29, 0.88)
const COLOR_GOLD_BRIGHT: Color = Color(1.0, 0.85, 0.34, 1.0)
const COLOR_OVERLAY_BG: Color = Color(0.04, 0.03, 0.03, 0.86)
const COLOR_TEXT_CREAM: Color = Color(0.96, 0.91, 0.81, 1.0)
const COLOR_TEXT_MUTED: Color = Color(0.82, 0.74, 0.58, 0.92)
const COLOR_PRIMARY: Color = Color(0.62, 0.45, 0.16, 1.0)
const COLOR_PRIMARY_HOVER: Color = Color(0.73, 0.54, 0.20, 1.0)
const COLOR_PRIMARY_PRESSED: Color = Color(0.49, 0.35, 0.11, 1.0)
const COLOR_SECONDARY: Color = Color(0.55, 0.11, 0.14, 1.0)
const COLOR_SECONDARY_HOVER: Color = Color(0.67, 0.15, 0.19, 1.0)
const COLOR_SECONDARY_PRESSED: Color = Color(0.42, 0.08, 0.10, 1.0)
const COLOR_NEUTRAL: Color = Color(0.14, 0.10, 0.08, 0.88)
const COLOR_NEUTRAL_HOVER: Color = Color(0.22, 0.16, 0.12, 0.94)


static func make_panel_style(
	bg_color: Color = COLOR_CARD_BG,
	border_color: Color = COLOR_CARD_BORDER,
	radius: int = 12,
	border_width: int = 2
) -> StyleBoxFlat:
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = bg_color
	sb.border_color = border_color
	sb.set_border_width_all(border_width)
	sb.set_corner_radius_all(radius)
	sb.shadow_color = Color(0.0, 0.0, 0.0, 0.38)
	sb.shadow_size = 8
	sb.shadow_offset = Vector2(0, 3)
	sb.content_margin_left = 14
	sb.content_margin_right = 14
	sb.content_margin_top = 10
	sb.content_margin_bottom = 10
	return sb


static var _btn_style_cache: Dictionary = {}


static func style_button(btn: Button, variant: String = "primary", radius: int = 10) -> void:
	var cache_key: String = "%s_%d" % [variant, radius]
	var entry: Dictionary
	if _btn_style_cache.has(cache_key):
		entry = _btn_style_cache[cache_key]
	else:
		var base: Color
		var hover: Color
		var pressed: Color
		var border_col: Color = COLOR_CARD_BORDER

		match variant:
			"secondary":
				base = COLOR_SECONDARY
				hover = COLOR_SECONDARY_HOVER
				pressed = COLOR_SECONDARY_PRESSED
			"neutral":
				base = COLOR_NEUTRAL
				hover = COLOR_NEUTRAL_HOVER
				pressed = Color(0.10, 0.07, 0.06, 0.95)
				border_col = Color(0.78, 0.62, 0.29, 0.65)
			_:
				base = COLOR_PRIMARY
				hover = COLOR_PRIMARY_HOVER
				pressed = COLOR_PRIMARY_PRESSED
				border_col = COLOR_GOLD_BRIGHT

		entry = {
			"normal": make_panel_style(base, border_col, radius, 2),
			"hover": make_panel_style(hover, COLOR_GOLD_BRIGHT, radius, 2),
			"pressed": make_panel_style(pressed, border_col, radius, 2),
			"disabled": make_panel_style(Color(0.12, 0.10, 0.09, 0.55), Color(0.42, 0.36, 0.25, 0.45), radius, 1),
		}
		_btn_style_cache[cache_key] = entry

	btn.add_theme_stylebox_override("normal", entry["normal"] as StyleBoxFlat)
	btn.add_theme_stylebox_override("hover", entry["hover"] as StyleBoxFlat)
	btn.add_theme_stylebox_override("pressed", entry["pressed"] as StyleBoxFlat)
	btn.add_theme_stylebox_override("disabled", entry["disabled"] as StyleBoxFlat)
	btn.add_theme_color_override("font_color", COLOR_TEXT_CREAM)
	btn.add_theme_color_override("font_hover_color", COLOR_GOLD_BRIGHT)
	btn.add_theme_color_override("font_pressed_color", COLOR_TEXT_CREAM)
	btn.add_theme_color_override("font_disabled_color", Color(0.60, 0.55, 0.46, 0.65))
	btn.focus_mode = Control.FOCUS_NONE
