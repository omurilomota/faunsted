class_name UiTheme
extends RefCounted
## One place for the prototype's visual language: flat dark panels, thin
## borders, warm amber accent, restrained corner radius.

const INK := Color(0.055, 0.086, 0.086, 1.0)
const PANEL := Color(0.071, 0.106, 0.106, 0.92)
const PANEL_SOFT := Color(0.098, 0.137, 0.133, 0.86)
const BORDER := Color(0.176, 0.235, 0.216, 1.0)
const TEXT := Color(0.929, 0.906, 0.851, 1.0)
const TEXT_DIM := Color(0.604, 0.655, 0.604, 1.0)
const ACCENT := Color(0.941, 0.706, 0.353, 1.0)
const GOOD := Color(0.576, 0.788, 0.482, 1.0)
const BAD := Color(0.878, 0.478, 0.420, 1.0)
const COOL := Color(0.561, 0.827, 0.749, 1.0)

const SIZE_TINY := 11
const SIZE_SMALL := 12
const SIZE_BODY := 14
const SIZE_TITLE := 17
const SIZE_BANNER := 20


static func build_theme() -> Theme:
	var theme := Theme.new()
	theme.default_font_size = SIZE_BODY
	theme.set_color("font_color", "Label", TEXT)
	theme.set_color("font_shadow_color", "Label", Color(0, 0, 0, 0.55))
	theme.set_constant("shadow_offset_x", "Label", 0)
	theme.set_constant("shadow_offset_y", "Label", 1)
	theme.set_stylebox("panel", "PanelContainer", panel())
	return theme


static func panel(bg: Color = PANEL, radius: int = 5, pad: int = 12) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = bg
	style.border_color = BORDER
	style.set_border_width_all(1)
	style.set_corner_radius_all(radius)
	style.content_margin_left = pad
	style.content_margin_right = pad
	style.content_margin_top = pad - 2
	style.content_margin_bottom = pad - 2
	style.anti_aliasing = true
	return style


static func make_label(text: String, size: int = SIZE_BODY, color: Color = TEXT) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label


static func make_wrapped(text: String, size: int, color: Color, width: float) -> Label:
	var label := make_label(text, size, color)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.custom_minimum_size.x = width
	return label


static func hsep(height: int = 1, color: Color = BORDER) -> Control:
	var sep := ColorRect.new()
	sep.color = color
	sep.custom_minimum_size.y = height
	sep.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return sep


static func card(min_width: float = 0.0) -> PanelContainer:
	var c := PanelContainer.new()
	c.add_theme_stylebox_override("panel", panel())
	c.custom_minimum_size.x = min_width
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c


static func pad(inner: Control, left: int, top: int, right: int, bottom: int) -> MarginContainer:
	var m := MarginContainer.new()
	m.add_theme_constant_override("margin_left", left)
	m.add_theme_constant_override("margin_top", top)
	m.add_theme_constant_override("margin_right", right)
	m.add_theme_constant_override("margin_bottom", bottom)
	m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.add_child(inner)
	return m


static func bar(height: float, fill_color: Color, bg_color: Color = Color(0.09, 0.13, 0.13, 1.0)) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.show_percentage = false
	bar.custom_minimum_size.y = height
	bar.max_value = 100.0
	bar.value = 0.0
	var bg := StyleBoxFlat.new()
	bg.bg_color = bg_color
	bg.set_corner_radius_all(2)
	var fg := StyleBoxFlat.new()
	fg.bg_color = fill_color
	fg.set_corner_radius_all(2)
	bar.add_theme_stylebox_override("background", bg)
	bar.add_theme_stylebox_override("fill", fg)
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return bar
