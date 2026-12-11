class_name HarvestNode
extends Interactable
## A tree, rock or berry bush. Gives resources through interaction, goes
## dormant when empty and regrows on its own set by GatherData.

var data: GatherData
var remaining := 0

var _sprite: Sprite2D
var _body: StaticBody2D
var _regrow_left := 0.0
var _shake_tween: Tween


func configure(gather_data: GatherData) -> void:
	data = gather_data


func _ready() -> void:
	super._ready()
	add_to_group("harvest")
	if data == null:
		push_error("HarvestNode without data")
		queue_free()
		return

	_sprite = Sprite2D.new()
	_sprite.centered = false
	_sprite.texture = data.texture
	_sprite.offset = Vector2(-data.texture.get_width() / 2.0, -data.texture.get_height())
	add_child(_sprite)

	var shadow := Juice.make_shadow(data.collider_size.x * 1.5, data.collider_size.y * 1.4)
	shadow.position = Vector2(0, -2)
	add_child(shadow)
	move_child(shadow, 0)

	_body = StaticBody2D.new()
	_body.collision_layer = 1
	_body.collision_mask = 0
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = data.collider_size
	shape.shape = rect
	shape.position = data.collider_offset
	_body.add_child(shape)
	add_child(_body)

	var zone := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = maxf(data.texture.get_width() * 0.45, 26.0)
	zone.shape = circle
	zone.position = Vector2(0, -data.texture.get_height() * 0.35)
	add_child(zone)

	remaining = data.capacity
	set_process(false)


## Slight per-instance size variation keeps the forest from looking stamped.
func apply_variation(scale_mul: float) -> void:
	if _sprite == null:
		return
	_sprite.scale = Vector2.ONE * scale_mul
	var tone := randf_range(0.9, 1.06)
	_sprite.modulate = Color(tone * 0.97, tone, tone * 0.94)


func get_prompt() -> String:
	if remaining <= 0:
		return ""
	return "%s  (%d)" % [data.prompt_verb, remaining]


func interact(_actor: Node) -> void:
	if remaining <= 0:
		return
	remaining -= 1
	Inventory.add(data.item_id, data.amount_per_gather)
	Bus.resource_gathered.emit(data.item_id, data.amount_per_gather)
	Bus.say("+%d %s" % [data.amount_per_gather, Registry.item_name(data.item_id)], "pickup")
	Juice.float_text(get_parent(), position + Vector2(0, -data.texture.get_height() - 6.0),
		"+%d %s" % [data.amount_per_gather, Registry.item_name(data.item_id)], UiTheme.ACCENT)
	Juice.burst(get_parent(), position + Vector2(0, -data.texture.get_height() * 0.45), UiTheme.ACCENT, 7, 140.0)
	_shake()

	if remaining <= 0:
		_deplete()


func _shake() -> void:
	if _shake_tween and _shake_tween.is_valid():
		_shake_tween.kill()
	_sprite.position = Vector2.ZERO
	_shake_tween = create_tween()
	_shake_tween.tween_property(_sprite, "position:x", 2.5, 0.05)
	_shake_tween.tween_property(_sprite, "position:x", -2.5, 0.06)
	_shake_tween.tween_property(_sprite, "position:x", 1.4, 0.06)
	_shake_tween.tween_property(_sprite, "position:x", 0.0, 0.06)


func _deplete() -> void:
	_sprite.texture = data.depleted_texture
	interact_enabled = false
	_regrow_left = data.regrow_time
	Juice.float_text(get_parent(), position + Vector2(0, -20), "esgotado", UiTheme.TEXT_DIM, 11)
	set_process(true)


func _process(delta: float) -> void:
	_regrow_left -= delta
	if _regrow_left > 0.0:
		return
	set_process(false)
	remaining = data.capacity
	_sprite.texture = data.texture
	interact_enabled = true
	Juice.pop(_sprite, 1.08, 0.22)
	Juice.burst(get_parent(), position + Vector2(0, -data.texture.get_height() * 0.4), UiTheme.GOOD, 6, 90.0)
