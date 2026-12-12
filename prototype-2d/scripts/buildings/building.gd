class_name Building
extends Interactable
## Data-driven structure. When its BuildingData carries a recipe the building
## runs an automatic production loop driven by whichever creature works there.

var data: BuildingData
var worker: Creature = null
var is_preview := false
var preview_valid := true

var progress := 0.0
var job_active := false

var _sprite: Sprite2D
var _shadow: Sprite2D
var _ring: ProgressRing
var _output_icon: Sprite2D
var _wobble := 0.0
var _blocked_timer := 0.0


func configure(building_data: BuildingData) -> void:
	data = building_data


## On-screen height of the sprite (Blender PNGs are 128px canvases scaled
## back by prop_scale; legacy SVGs keep prop_scale 1.0).
func _display_height() -> float:
	if data == null or data.texture == null:
		return 0.0
	return data.texture.get_height() * data.prop_scale


func _ready() -> void:
	super._ready()
	if data == null:
		push_error("Building without data")
		queue_free()
		return

	_shadow = Juice.make_shadow(data.footprint.x * 1.15, data.footprint.y * 1.05)
	_shadow.position = Vector2(0, -2)
	add_child(_shadow)

	_sprite = Sprite2D.new()
	_sprite.centered = false
	_sprite.texture = data.texture
	_sprite.scale = Vector2.ONE * data.prop_scale
	_sprite.offset = Vector2(-data.texture.get_width() / 2.0, -data.texture.get_height())
	add_child(_sprite)

	if not is_preview:
		add_to_group("buildings")
		if data.rest_spot:
			add_to_group("rest_spot")
		var body := StaticBody2D.new()
		body.collision_layer = 1
		body.collision_mask = 0
		var shape := CollisionShape2D.new()
		var rect := RectangleShape2D.new()
		rect.size = data.collider_size
		shape.shape = rect
		shape.position = data.collider_offset
		body.add_child(shape)
		add_child(body)

		var zone := CollisionShape2D.new()
		var circle := CircleShape2D.new()
		circle.radius = maxf(data.footprint.x * 0.6, 30.0)
		zone.shape = circle
		zone.position = Vector2(0, -data.footprint.y * 0.4)
		add_child(zone)

		if data.recipe != null:
			_ring = ProgressRing.new()
			_ring.position = Vector2(0, -_display_height() - 18.0)
			add_child(_ring)
			_output_icon = Sprite2D.new()
			_output_icon.centered = true
			_output_icon.texture = _output_texture()
			_output_icon.position = Vector2(0, -_display_height() - 38.0)
			_output_icon.scale = Vector2(0.7, 0.7)
			_output_icon.visible = false
			add_child(_output_icon)
	else:
		collision_layer = 0
		interact_enabled = false
		monitorable = false
		z_index = 40


func _output_texture() -> Texture2D:
	if data.recipe == null:
		return null
	var item := Registry.item(data.recipe.output_item_id)
	return item.icon if item else null


# ---------------------------------------------------------------------------
# Interaction
# ---------------------------------------------------------------------------

func get_prompt() -> String:
	if is_preview or data == null:
		return ""
	if data.recipe != null:
		if worker != null:
			return "Dispensar %s da bancada" % worker.creature_name
		var free_creature := _free_companion()
		if free_creature != null:
			return "Atribuir %s à bancada" % free_creature.creature_name
		return "Nenhuma criatura livre — recrute o Farfalho"
	if data.rest_spot:
		var sleeper := _resting_creature()
		if sleeper != null:
			return "%s descansa no ninho" % sleeper.creature_name
	return ""


func interact(_actor: Node) -> void:
	if data == null:
		return
	if data.recipe != null:
		if worker != null:
			var name_ref := worker.creature_name
			release_worker()
			Bus.say("%s foi dispensado e voltou para você." % name_ref, "info")
			return
		var free_creature := _free_companion()
		if free_creature != null:
			assign_worker(free_creature)
			return
		Bus.say("Nenhuma criatura disponível. Conquiste o Farfalho no Bosque de Musgo.", "warn")
		return
	if data.rest_spot:
		var sleeper := _resting_creature()
		if sleeper != null:
			Bus.say("%s está recuperando o vigor. Deixe-o descansar." % sleeper.creature_name, "info")
		else:
			Bus.say("Criaturas cansadas procuram este ninho sozinhas.", "info")


func _free_companion() -> Creature:
	for creature in get_tree().get_nodes_in_group("companion"):
		if creature.assignment == null:
			return creature
	return null


func _resting_creature() -> Creature:
	for creature in get_tree().get_nodes_in_group("companion"):
		if creature.state == Creature.State.REST and creature.global_position.distance_to(global_position) < 70.0:
			return creature
	return null


func assign_worker(creature: Creature) -> void:
	if creature == null:
		return
	if creature.assignment != null and creature.assignment != self:
		creature.assignment.release_worker(creature)
	worker = creature
	creature.assign_to(self)
	Bus.worker_assigned.emit(self, creature)
	Bus.say("%s assumiu a bancada. A produção começa sozinha." % creature.creature_name, "good")
	Juice.burst(get_parent(), position + Vector2(0, -24), data.accent, 8, 120.0)


func release_worker(creature: Creature = null) -> void:
	if creature != null and worker != creature:
		return
	worker = null
	job_active = false
	progress = 0.0
	if _ring:
		_ring.update_state(0.0, false)
	if _output_icon:
		_output_icon.visible = false
	Bus.worker_assigned.emit(self, null)


func work_position() -> Vector2:
	return global_position + data.work_slot_offset


func get_rest_offset() -> Vector2:
	return Vector2(0, 10)


# ---------------------------------------------------------------------------
# Production loop
# ---------------------------------------------------------------------------

func _process(delta: float) -> void:
	if is_preview or data == null or data.recipe == null:
		return

	if worker != null and not is_instance_valid(worker):
		worker = null
		job_active = false
		progress = 0.0

	if worker == null or not worker.is_working_at(self):
		if job_active:
			# Worker left mid-cycle: pause without refunding, restart when back.
			job_active = false
			progress = 0.0
		if _ring:
			_ring.update_state(0.0, false)
		if _output_icon:
			_output_icon.visible = false
		return

	if not job_active:
		if Inventory.can_afford(data.recipe.cost):
			start_job()
		elif _blocked_timer <= 0.0:
			_blocked_timer = 5.0
			Bus.say("Bancada parada: faltam %s." % Registry.format_cost(Inventory.missing(data.recipe.cost)), "warn")
			Bus.production_blocked.emit(self, Inventory.missing(data.recipe.cost))
		_blocked_timer = maxf(0.0, _blocked_timer - delta)
		return

	_blocked_timer = maxf(0.0, _blocked_timer - delta)
	progress += delta * worker.work_factor()
	if _ring:
		_ring.update_state(progress / data.recipe.duration, true, data.accent)
	_wobble += delta * 7.0

	if progress >= data.recipe.duration:
		_finish_job()


func start_job() -> void:
	if data == null or data.recipe == null:
		return
	if not Inventory.spend(data.recipe.cost):
		return
	job_active = true
	progress = 0.0
	Bus.production_started.emit(self, data.recipe.output_item_id)
	if _output_icon:
		_output_icon.visible = true
	Juice.burst(get_parent(), position + Vector2(0, -22), data.accent, 6, 100.0)


func _finish_job() -> void:
	var recipe := data.recipe
	Inventory.add(recipe.output_item_id, recipe.output_amount)
	Bus.production_completed.emit(self, recipe.output_item_id, recipe.output_amount)
	Bus.say("Bancada: +%d %s" % [recipe.output_amount, Registry.item_name(recipe.output_item_id)], "good")
	Juice.float_text(get_parent(), position + Vector2(0, -_display_height() - 30.0),
		"+%d %s" % [recipe.output_amount, Registry.item_name(recipe.output_item_id)], UiTheme.ACCENT, 13)
	Juice.burst(get_parent(), position + Vector2(0, -28), data.accent, 10, 140.0)
	job_active = false
	progress = 0.0
	if _ring:
		_ring.update_state(0.0, false)
	if _output_icon:
		_output_icon.visible = false


func progress_ratio() -> float:
	if data == null or data.recipe == null or not job_active:
		return 0.0
	return clampf(progress / data.recipe.duration, 0.0, 1.0)


func _draw() -> void:
	if not is_preview or data == null:
		return
	var rect := Rect2(-data.footprint * 0.5, data.footprint)
	var color := Color(0.45, 0.85, 0.55, 0.85) if preview_valid else Color(0.9, 0.35, 0.3, 0.85)
	draw_rect(rect, Color(color, 0.16), true)
	draw_rect(rect, color, false, 1.5)
	draw_line(Vector2(rect.position.x - 6, 0), Vector2(rect.end.x + 6, 0), Color(color, 0.7), 1.0)


func set_preview_valid(value: bool) -> void:
	if preview_valid == value:
		return
	preview_valid = value
	_sprite.modulate = Color(1, 1, 1, 0.62) if value else Color(1.0, 0.55, 0.5, 0.62)
	queue_redraw()
