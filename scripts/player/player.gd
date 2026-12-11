class_name Player
extends CharacterBody2D
## Eight-direction walker. Velocity is set directly (no artificial
## acceleration) so movement feels immediate.

signal interaction_target_changed(target: Interactable)

const SPEED := 168.0
const TEX_DOWN := preload("res://assets/sprites/player_down.svg")
const TEX_UP := preload("res://assets/sprites/player_up.svg")
const TEX_SIDE := preload("res://assets/sprites/player_side.svg")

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


func _ready() -> void:
	add_to_group("player")
	body.texture = TEX_DOWN
	body.offset = Vector2(0, -15)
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
