class_name BuildMenu
extends PanelContainer
## Build picker. Keyboard first (1/2), mouse optional.

signal chosen(building_id: String)

var _rows: Array[Button] = []
var _tooltip: Dictionary = {}


func _ready() -> void:
	visible = false
	mouse_filter = Control.MOUSE_FILTER_STOP
	add_theme_stylebox_override("panel", UiTheme.panel(UiTheme.PANEL, 5, 14))
	custom_minimum_size.x = 470

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 7)
	add_child(box)

	var header := HBoxContainer.new()
	header.add_child(UiTheme.make_label("CONSTRUIR", 11, UiTheme.ACCENT))
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	header.add_child(spacer)
	header.add_child(UiTheme.make_label("Esc fecha", 11, UiTheme.TEXT_DIM))
	box.add_child(header)
	box.add_child(UiTheme.hsep())

	var index := 0
	for data in Registry.buildable_list():
		var key_hint := "[%d]  " % (index + 1) if index < 2 else ""
		var button := Button.new()
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.custom_minimum_size.y = 34
		button.add_theme_font_size_override("font_size", 13)
		button.add_theme_stylebox_override("normal", _row_style(UiTheme.PANEL_SOFT, UiTheme.BORDER))
		button.add_theme_stylebox_override("hover", _row_style(Color(0.14, 0.19, 0.18, 1.0), UiTheme.ACCENT))
		button.add_theme_stylebox_override("pressed", _row_style(Color(0.17, 0.23, 0.21, 1.0), UiTheme.ACCENT))
		button.add_theme_stylebox_override("disabled", _row_style(Color(0.07, 0.09, 0.09, 1.0), Color(0.15, 0.19, 0.18, 1.0)))
		button.add_theme_color_override("font_color", UiTheme.TEXT)
		button.add_theme_color_override("font_hover_color", UiTheme.ACCENT)
		button.add_theme_color_override("font_disabled_color", Color(0.38, 0.42, 0.40, 1.0))
		button.pressed.connect(_on_row_pressed.bind(data.id))
		box.add_child(button)
		_rows.append(button)
		_tooltip[data.id] = data.description
		index += 1

	var hint := UiTheme.make_wrapped(
		"Cada criatura trabalha sozinha. Mantenha Madeira no inventário para a produção não parar.",
		11, UiTheme.TEXT_DIM, 430.0)
	box.add_child(hint)
	refresh()


func _row_style(bg: Color, border: Color) -> StyleBoxFlat:
	var style := UiTheme.panel(bg, 4, 10)
	style.border_color = border
	style.content_margin_top = 6
	style.content_margin_bottom = 6
	return style


func refresh() -> void:
	var index := 0
	for data in Registry.buildable_list():
		if index >= _rows.size():
			break
		var button := _rows[index]
		var affordable := Inventory.can_afford(data.cost)
		var key_hint := "[%d]  " % (index + 1) if index < 2 else ""
		button.text = "%s%s   ·   %s" % [key_hint, data.display_name, Registry.format_cost(data.cost)]
		button.tooltip_text = _tooltip.get(data.id, "")
		button.disabled = not affordable
		if not affordable:
			button.text += "   (faltam %s)" % Registry.format_cost(Inventory.missing(data.cost))
		index += 1


func choose(index: int) -> void:
	if index < 0 or index >= _rows.size():
		return
	var buildings := Registry.buildable_list()
	if index >= buildings.size():
		return
	if _rows[index].disabled:
		Bus.say("Faltam %s." % Registry.format_cost(Inventory.missing(buildings[index].cost)), "warn")
		return
	_on_row_pressed(buildings[index].id)


func _on_row_pressed(building_id: String) -> void:
	chosen.emit(building_id)
