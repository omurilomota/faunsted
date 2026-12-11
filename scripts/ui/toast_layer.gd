class_name ToastLayer
extends VBoxContainer
## Short lived messages. Oldest disappear first, never more than four.

const MAX_TOASTS := 4
const HOLD_TIME := 2.8


func _ready() -> void:
	alignment = BoxContainer.ALIGNMENT_END
	add_theme_constant_override("separation", 4)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	grow_vertical = Control.GROW_DIRECTION_BEGIN


func push(text: String, kind := "info") -> void:
	while get_child_count() >= MAX_TOASTS:
		var oldest := get_child(0)
		oldest.queue_free()
		remove_child(oldest)

	var panel := PanelContainer.new()
	var style := UiTheme.panel(UiTheme.PANEL_SOFT, 4, 10)
	style.border_color = _border_for(kind)
	panel.add_theme_stylebox_override("panel", style)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER

	var label := UiTheme.make_wrapped(text, 13, _color_for(kind), 520.0)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	panel.add_child(label)
	add_child(panel)

	panel.modulate.a = 0.0
	var tween := panel.create_tween()
	tween.tween_property(panel, "modulate:a", 1.0, 0.16)
	tween.tween_interval(HOLD_TIME)
	tween.tween_property(panel, "modulate:a", 0.0, 0.45)
	tween.tween_callback(panel.queue_free)


func _color_for(kind: String) -> Color:
	match kind:
		"good":
			return UiTheme.GOOD
		"warn":
			return UiTheme.BAD
		"pickup":
			return UiTheme.ACCENT
		_:
			return UiTheme.TEXT


func _border_for(kind: String) -> Color:
	match kind:
		"good":
			return Color(UiTheme.GOOD, 0.55)
		"warn":
			return Color(UiTheme.BAD, 0.55)
		"pickup":
			return Color(UiTheme.ACCENT, 0.5)
		_:
			return UiTheme.BORDER
