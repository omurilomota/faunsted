class_name GroundRenderer
extends Node2D
## Painted-looking ground built from deterministic noise, paths and tufts.
## Drawn once (cached canvas commands) so it costs nothing per frame.

@export var world_size := Vector2(2240, 1440)
@export var noise_seed := 20261211

const GRASS_BASE := Color(0.259, 0.376, 0.304, 1.0)
const GRASS_DARK := Color(0.196, 0.298, 0.243, 1.0)
const GRASS_LIGHT := Color(0.290, 0.400, 0.318, 1.0)
const GROVE_TINT := Color(0.196, 0.373, 0.361, 1.0)
const GROVE_MOSS := Color(0.373, 0.678, 0.596, 1.0)
const QUARRY_TINT := Color(0.318, 0.325, 0.337, 1.0)
const PATH_COLOR := Color(0.400, 0.341, 0.263, 1.0)
const PATH_LIGHT := Color(0.451, 0.388, 0.302, 1.0)

const CAMP := Vector2(620, 900)
const GROVE := Vector2(1600, 560)
const QUARRY := Vector2(430, 330)
const MEADOW := Vector2(1120, 1180)

var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	z_index = -20
	queue_redraw()


func _draw() -> void:
	_rng.seed = noise_seed
	draw_rect(Rect2(Vector2.ZERO, world_size), GRASS_BASE)

	# Soft mottling: overlapping translucent blobs give the grass depth.
	for i in range(900):
		var pos := Vector2(_rng.randf_range(0, world_size.x), _rng.randf_range(0, world_size.y))
		var radius := _rng.randf_range(26.0, 88.0)
		var tone := GRASS_DARK if _rng.randf() < 0.55 else GRASS_LIGHT
		draw_circle(pos, radius, Color(tone, _rng.randf_range(0.05, 0.14)))

	# Region personality: cool moss in the grove, bare slate in the quarry.
	for i in range(70):
		var offset := Vector2(_rng.randf_range(-240, 240), _rng.randf_range(-220, 220))
		draw_circle(GROVE + offset, _rng.randf_range(50.0, 130.0), Color(GROVE_TINT, 0.10))
	for i in range(16):
		var offset := Vector2(_rng.randf_range(-220, 220), _rng.randf_range(-170, 170))
		draw_circle(GROVE + offset, _rng.randf_range(12.0, 34.0), Color(GROVE_MOSS, 0.10))
	for i in range(60):
		var offset := Vector2(_rng.randf_range(-260, 260), _rng.randf_range(-220, 220))
		draw_circle(QUARRY + offset, _rng.randf_range(40.0, 120.0), Color(QUARRY_TINT, 0.12))
	for i in range(24):
		var offset := Vector2(_rng.randf_range(-250, 250), _rng.randf_range(-200, 200))
		draw_circle(QUARRY + offset, _rng.randf_range(8.0, 22.0), Color(0.36, 0.37, 0.40, 0.22))

	# Paths are drawn after grass details so they read cleanly.
	_draw_paths()
	_draw_tufts()
	_draw_pebbles()
	_draw_flowers()


func _draw_paths() -> void:
	var camp_to_grove := PackedVector2Array([
		CAMP + Vector2(40, 20), Vector2(820, 880), Vector2(1000, 800),
		Vector2(1180, 720), Vector2(1360, 660), GROVE + Vector2(-60, 40),
	])
	var camp_to_quarry := PackedVector2Array([
		CAMP + Vector2(-20, -30), Vector2(560, 800), Vector2(520, 660),
		Vector2(480, 520), QUARRY + Vector2(40, 60),
	])
	var camp_to_meadow := PackedVector2Array([
		CAMP + Vector2(30, 40), Vector2(760, 1010), Vector2(940, 1120), MEADOW,
	])
	for path in [camp_to_grove, camp_to_quarry, camp_to_meadow]:
		draw_polyline(path, Color(PATH_COLOR, 0.85), 34.0, true)
		draw_polyline(path, Color(PATH_LIGHT, 0.55), 26.0, true)


func _draw_tufts() -> void:
	for i in range(1500):
		var pos := Vector2(_rng.randf_range(8, world_size.x - 8), _rng.randf_range(8, world_size.y - 8))
		if pos.distance_to(GROVE) < 150.0:
			continue
		var tuft := _rng.randf_range(2.5, 5.0)
		var color := Color(GRASS_DARK, _rng.randf_range(0.35, 0.7))
		if _rng.randf() < 0.18:
			color = Color(GRASS_LIGHT, 0.5)
		draw_line(pos, pos + Vector2(-1.2, -tuft), color, 1.0, true)
		draw_line(pos, pos + Vector2(1.2, -tuft * 0.85), color, 1.0, true)


func _draw_pebbles() -> void:
	for i in range(320):
		var pos := Vector2(_rng.randf_range(20, world_size.x - 20), _rng.randf_range(20, world_size.y - 20))
		var radius := _rng.randf_range(1.2, 2.8)
		draw_circle(pos, radius, Color(0.42, 0.44, 0.42, _rng.randf_range(0.18, 0.4)))


func _draw_flowers() -> void:
	for i in range(140):
		var pos := Vector2(_rng.randf_range(700, 1500), _rng.randf_range(950, 1380))
		var color := Color(0.93, 0.72, 0.45, 0.55) if _rng.randf() < 0.5 else Color(0.85, 0.87, 0.72, 0.45)
		draw_circle(pos, _rng.randf_range(1.4, 2.4), color)
