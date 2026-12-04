class_name UIThemeHelper
extends RefCounted
## Programmatic cozy diorama UI theme builder using StyleBoxFlat for crisp scaling on mobile.

const COLOR_CARD_BG: Color = Color(0.98, 0.96, 0.91, 0.94)
const COLOR_CARD_BORDER: Color = Color(0.84, 0.78, 0.67, 1.0)
const COLOR_OVERLAY_BG: Color = Color(0.11, 0.16, 0.20, 0.56)
const COLOR_TEXT_DARK: Color = Color(0.18, 0.24, 0.24, 1.0)
const COLOR_TEXT_MUTED: Color = Color(0.39, 0.45, 0.43, 1.0)
const COLOR_PRIMARY: Color = Color(0.28, 0.62, 0.45, 1.0)
const COLOR_PRIMARY_HOVER: Color = Color(0.34, 0.70, 0.51, 1.0)
const COLOR_PRIMARY_PRESSED: Color = Color(0.22, 0.50, 0.36, 1.0)
const COLOR_SECONDARY: Color = Color(0.86, 0.46, 0.34, 1.0)
const COLOR_SECONDARY_HOVER: Color = Color(0.92, 0.54, 0.41, 1.0)
const COLOR_SECONDARY_PRESSED: Color = Color(0.73, 0.37, 0.27, 1.0)
const COLOR_NEUTRAL: Color = Color(0.89, 0.85, 0.77, 1.0)
const COLOR_NEUTRAL_HOVER: Color = Color(0.94, 0.90, 0.83, 1.0)


static func make_panel_style(
	bg_color: Color = COLOR_CARD_BG,
	border_color: Color = COLOR_CARD_BORDER,
	radius: int = 20,
	border_width: int = 2
) -> StyleBoxFlat:
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = bg_color
	sb.border_color = border_color
	sb.set_border_width_all(border_width)
	sb.set_corner_radius_all(radius)
	sb.shadow_color = Color(0.08, 0.12, 0.14, 0.18)
	sb.shadow_size = 8
	sb.shadow_offset = Vector2(0, 4)
	sb.content_margin_left = 20
	sb.content_margin_right = 20
	sb.content_margin_top = 16
	sb.content_margin_bottom = 16
	return sb


static func style_button(btn: Button, variant: String = "primary", radius: int = 16) -> void:
	var base: Color
	var hover: Color
	var pressed: Color
	var text_col: Color = Color.WHITE

	match variant:
		"secondary":
			base = COLOR_SECONDARY
			hover = COLOR_SECONDARY_HOVER
			pressed = COLOR_SECONDARY_PRESSED
		"neutral":
			base = COLOR_NEUTRAL
			hover = COLOR_NEUTRAL_HOVER
			pressed = COLOR_CARD_BORDER
			text_col = COLOR_TEXT_DARK
		_:
			base = COLOR_PRIMARY
			hover = COLOR_PRIMARY_HOVER
			pressed = COLOR_PRIMARY_PRESSED

	btn.add_theme_stylebox_override("normal", make_panel_style(base, base.darkened(0.15), radius, 2))
	btn.add_theme_stylebox_override("hover", make_panel_style(hover, hover.darkened(0.12), radius, 2))
	btn.add_theme_stylebox_override("pressed", make_panel_style(pressed, pressed.darkened(0.15), radius, 2))
	var disabled_sb: StyleBoxFlat = make_panel_style(Color(0.75, 0.76, 0.74, 0.7), Color(0.65, 0.66, 0.64, 0.7), radius, 1)
	btn.add_theme_stylebox_override("disabled", disabled_sb)
	btn.add_theme_color_override("font_color", text_col)
	btn.add_theme_color_override("font_hover_color", text_col)
	btn.add_theme_color_override("font_pressed_color", text_col)
	btn.add_theme_color_override("font_disabled_color", Color(0.45, 0.47, 0.46, 0.8))
	btn.focus_mode = Control.FOCUS_NONE
