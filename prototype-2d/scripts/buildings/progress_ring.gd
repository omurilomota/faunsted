class_name ProgressRing
extends Node2D
## World-space production indicator drawn above a station.

var progress := 0.0
var accent := Color(0.94, 0.71, 0.35, 1.0)
var active := false


func _ready() -> void:
	z_index = 20


func update_state(value: float, is_active: bool, color: Color = accent) -> void:
	progress = clampf(value, 0.0, 1.0)
	active = is_active
	accent = color
	queue_redraw()


func _draw() -> void:
	if not active:
		return
	draw_circle(Vector2.ZERO, 11.0, Color(0.04, 0.07, 0.07, 0.8))
	draw_arc(Vector2.ZERO, 11.0, 0.0, TAU, 28, Color(1, 1, 1, 0.12), 2.0, true)
	if progress > 0.001:
		draw_arc(Vector2.ZERO, 11.0, -PI * 0.5, -PI * 0.5 + TAU * progress, 32, accent, 2.6, true)
