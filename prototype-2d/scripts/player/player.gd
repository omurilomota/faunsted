class_name Player
extends CharacterBody2D
## Eight-direction walker. Velocity is set directly (no artificial
## acceleration) so movement feels immediate.

signal interaction_target_changed(target: Interactable)

const SPEED := 168.0
const TEX_DOWN := preload("res://assets/sprites/player_down.svg")
const TEX_UP := preload("res://assets/sprites/player_up.svg")
const TEX_SIDE := preload("res://assets/sprites/player_side.svg")
## Blender-rendered sheets (Fase 2, docs/ART_DIRECTION.md). Rows are
## [down, up, side]; the engine flips the profile row for the 4th direction.
## When a sheet is missing the player falls back to the legacy SVG above.
const IDLE_SHEET := preload("res://assets/sprites/player/player_idle.png")
const WALK_SHEET := preload("res://assets/sprites/player/player_walk.png")
const SHEET_CELL := 128
## Foot line in the cell: art bottom sits at y=112, so at scale 0.34 the
## center offset puts the feet on the node origin.
const SHEET_SCALE := 0.34
const SHEET_CENTER_Y := -15.9

@onready var body: Sprite2D = $Body
@onready var shadow: Sprite2D = $Shadow
@onready var probe: Area2D = $InteractionProbe
@onready var camera: Camera2D = $Camera

var facing := Vector2.DOWN
var input_enabled := true
var interaction_enabled := true
var current_target: Interactable = null

var _walk_time := 0.0
var _idle_time := 0.0
var _dust: CPUParticles2D
var _sheet_sprite: AnimatedSprite2D = null
var _sheet_dir := "down"
var _sheet_flip := false


func _ready() -> void:
	add_to_group("player")
	body.texture = TEX_DOWN
	body.offset = Vector2(0, -15)
	_setup_sheet_sprite()
	shadow.texture = Juice.radial_texture(64)
	shadow.scale = Vector2(0.3, 0.13)
	shadow.modulate = Color(0.02, 0.05, 0.05, 0.45)
	shadow.position = Vector2(0, -1)

	_dust = CPUParticles2D.new()
	_dust.texture = Juice.radial_texture(24)
	_dust.amount = 8
	_dust.lifetime = 0.5
	_dust.emitting = false
	_dust.local_coords = false
	_dust.direction = Vector2.DOWN
	_dust.spread = 40.0
	_dust.gravity = Vector2(0, -12)
	_dust.initial_velocity_min = 6.0
	_dust.initial_velocity_max = 18.0
	_dust.scale_amount_min = 0.18
	_dust.scale_amount_max = 0.38
	_dust.color = Color(0.72, 0.74, 0.62, 0.45)
	_dust.position = Vector2(0, -1)
	_dust.z_index = -1
	add_child(_dust)


## Builds the Blender sheet sprite when both sheets are present. The legacy
## Sprite2D stays in the scene (hidden) so removing the sheets restores the
## old SVG look exactly, with no other code change.
func _setup_sheet_sprite() -> void:
	if IDLE_SHEET == null or WALK_SHEET == null:
		return
	var frames := _build_sprite_frames()
	if frames == null:
		return
	_sheet_sprite = AnimatedSprite2D.new()
	_sheet_sprite.name = "SheetBody"
	_sheet_sprite.sprite_frames = frames
	_sheet_sprite.scale = Vector2.ONE * SHEET_SCALE
	_sheet_sprite.position = Vector2(0, SHEET_CENTER_Y)
	add_child(_sheet_sprite)
	body.visible = false
	_sheet_sprite.play("idle_down")


func _build_sprite_frames() -> SpriteFrames:
	if SHEET_CELL <= 0:
		return null
	var sheets := {"idle": IDLE_SHEET, "walk": WALK_SHEET}
	var fps := {"idle": 3.0, "walk": 8.0}
	var rows := ["down", "up", "side"]
	var frames := SpriteFrames.new()
	for clip in sheets.keys():
		var sheet: Texture2D = sheets[clip]
		var cols := int(sheet.get_width() / SHEET_CELL)
		for row in range(rows.size()):
			var anim := "%s_%s" % [clip, rows[row]]
			if not frames.has_animation(anim):
				frames.add_animation(anim)
			frames.set_animation_loop(anim, true)
			frames.set_animation_speed(anim, float(fps[clip]))
			for col in range(cols):
				var atlas := AtlasTexture.new()
				atlas.atlas = sheet
				atlas.region = Rect2i(col * SHEET_CELL, row * SHEET_CELL, SHEET_CELL, SHEET_CELL)
				frames.add_frame(anim, atlas)
	return frames


func _physics_process(delta: float) -> void:
	var direction := Vector2.ZERO
	if input_enabled:
		direction = Input.get_vector("move_left", "move_right", "move_up", "move_down")

	if direction.length_squared() > 0.001:
		facing = direction
		velocity = direction * SPEED
		_walk_time += delta
		if _dust:
			_dust.emitting = true
	else:
		velocity = Vector2.ZERO
		_idle_time += delta
		if _dust:
			_dust.emitting = false

	move_and_slide()
	_update_visuals(direction)
	_refresh_target()


func _update_visuals(direction: Vector2) -> void:
	if _sheet_sprite != null:
		_update_sheet_visuals(direction)
		return

	if absf(facing.x) >= absf(facing.y) * 0.85:
		body.texture = TEX_SIDE
		body.flip_h = facing.x < 0.0
	elif facing.y < 0.0:
		body.texture = TEX_UP
		body.flip_h = false
	else:
		body.texture = TEX_DOWN
		body.flip_h = false

	if direction.length_squared() > 0.001:
		body.position.y = -absf(sin(_walk_time * 11.5)) * 2.4
		body.rotation = sin(_walk_time * 11.5) * 0.045 * signf(direction.x if direction.x != 0.0 else 1.0)
		shadow.scale = Vector2(0.3 - absf(sin(_walk_time * 11.5)) * 0.03, 0.13)
	else:
		body.position.y = sin(_idle_time * 2.1) * 0.7
		body.rotation = 0.0
		shadow.scale = Vector2(0.3, 0.13)


## Sheet-driven presentation: walk while moving, idle while standing.
## Direction follows the dominant axis; the Blender profile faces
## screen-left, so moving right flips it (the 4th direction). No procedural
## bob/tilt on top of the animated sheet (double animation = robotic).
func _update_sheet_visuals(direction: Vector2) -> void:
	var moving := direction.length_squared() > 0.001
	if moving:
		if absf(direction.x) >= absf(direction.y) * 0.85:
			_sheet_dir = "side"
			_sheet_flip = direction.x > 0.0
		elif direction.y < 0.0:
			_sheet_dir = "up"
			_sheet_flip = false
		else:
			_sheet_dir = "down"
			_sheet_flip = false
	var clip := "walk" if moving else "idle"
	var anim := "%s_%s" % [clip, _sheet_dir]
	if _sheet_sprite.animation != anim or not _sheet_sprite.is_playing():
		_sheet_sprite.animation = anim
		_sheet_sprite.play()
	_sheet_sprite.flip_h = _sheet_flip and _sheet_dir == "side"
	_sheet_sprite.position = Vector2(0, SHEET_CENTER_Y)
	_sheet_sprite.rotation = 0.0
	if moving:
		shadow.scale = Vector2(0.3, 0.13)
	else:
		shadow.scale = Vector2(0.3, 0.13)


func _refresh_target() -> void:
	var best: Interactable = null
	var best_distance := INF
	for area in probe.get_overlapping_areas():
		if area is Interactable and area.is_interactable():
			var distance := global_position.distance_squared_to(area.global_position)
			if distance < best_distance:
				best_distance = distance
				best = area
	if best != current_target:
		current_target = best
		interaction_target_changed.emit(current_target)


func _unhandled_input(event: InputEvent) -> void:
	if not interaction_enabled or not input_enabled:
		return
	if event.is_action_pressed("interact") and current_target and current_target.is_interactable():
		current_target.interact(self)
		get_viewport().set_input_as_handled()


func set_bounds(bounds: Rect2) -> void:
	camera.limit_left = int(bounds.position.x)
	camera.limit_top = int(bounds.position.y)
	camera.limit_right = int(bounds.end.x)
	camera.limit_bottom = int(bounds.end.y)


func teleport(to: Vector2) -> void:
	global_position = to
	velocity = Vector2.ZERO
