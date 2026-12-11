class_name PlacementController
extends Node2D
## Build mode: ghost follows the mouse (or the keyboard cursor fallback), turns
## red on collisions, and only spends resources on a valid confirmation.

signal placement_finished()

const BUILDING_SCENE := preload("res://scenes/buildings/building.tscn")
const GRID := 8.0

var active := false
var data: BuildingData
var preview: Building
var valid := false

var _player: Player
var _actors: Node2D
var _bounds := Rect2()
var _last_mouse := Vector2.ZERO


func setup(player: Player, actors: Node2D, bounds: Rect2) -> void:
	_player = player
	_actors = actors
	_bounds = bounds


func begin(building_id: String) -> void:
	cancel()
	var building_data := Registry.building(building_id)
	if building_data == null:
		return
	if not Inventory.can_afford(building_data.cost):
		Bus.say("Faltam %s." % Registry.format_cost(Inventory.missing(building_data.cost)), "warn")
		return

	data = building_data
	preview = BUILDING_SCENE.instantiate()
	preview.data = data
	preview.is_preview = true
	_actors.add_child(preview)
	var spawn := _player.global_position + Vector2(0, 48)
	if _bounds.size != Vector2.ZERO:
		spawn = spawn.clamp(_bounds.position + Vector2(24, 24), _bounds.end - Vector2(24, 24))
	preview.global_position = _snap(spawn)
	if _player:
		_player.interaction_enabled = false
	active = true
	_last_mouse = get_global_mouse_position()
	Bus.placement_changed.emit(true)
	Bus.say("Posicione a %s com o mouse. Clique ou E para construir, Esc para cancelar." % data.display_name, "info")
	_evaluate()


func cancel() -> void:
	var was_active := active
	if preview != null and is_instance_valid(preview):
		preview.queue_free()
	preview = null
	active = false
	valid = false
	data = null
	if _player:
		_player.interaction_enabled = true
	if was_active:
		Bus.placement_changed.emit(false)
		placement_finished.emit()


func _process(_delta: float) -> void:
	if not active or preview == null:
		return
	var mouse := get_global_mouse_position()
	if mouse.distance_to(_last_mouse) > 0.5:
		_last_mouse = mouse
		preview.global_position = _snap(mouse)
	_evaluate()


func _snap(point: Vector2) -> Vector2:
	return Vector2(snappedf(point.x, GRID), snappedf(point.y, GRID))


func _evaluate() -> void:
	if preview == null:
		return
	var point := preview.global_position
	var fits := _bounds.size == Vector2.ZERO or _bounds.grow(-16).has_point(point)
	var clear := fits and _is_clear(point)
	valid = clear
	preview.set_preview_valid(valid)


func _is_clear(point: Vector2) -> bool:
	var params := PhysicsShapeQueryParameters2D.new()
	var shape := RectangleShape2D.new()
	shape.size = data.footprint
	params.shape = shape
	params.transform = Transform2D(0.0, point + Vector2(0, -6))
	params.collision_mask = 1 | 4  # world geometry + creatures
	params.collide_with_areas = false
	var hits := get_world_2d().direct_space_state.intersect_shape(params, 1)
	return hits.is_empty()


## Builds immediately at a world position. Used by the smoke test and by any
## future controller-style input scheme.
func try_place_at(point: Vector2) -> bool:
	if not active or preview == null:
		return false
	preview.global_position = _snap(point)
	_evaluate()
	return _confirm()


func _confirm() -> bool:
	if not active or preview == null:
		return false
	if not valid:
		Bus.say("Local ocupado. Escolha outro ponto.", "warn")
		preview.set_preview_valid(false)
		return false
	if not Inventory.can_afford(data.cost):
		Bus.say("Faltam %s." % Registry.format_cost(Inventory.missing(data.cost)), "warn")
		cancel()
		return false

	var spawn := preview.global_position
	var name_ref := data.display_name
	var built: Building = BUILDING_SCENE.instantiate()
	built.data = data
	_actors.add_child(built)
	built.global_position = spawn
	Inventory.spend(data.cost)
	Juice.burst(_actors, spawn + Vector2(0, -20), data.accent, 14, 160.0)
	Juice.float_text(_actors, spawn + Vector2(0, -data.texture.get_height() - 10.0), name_ref, UiTheme.TEXT, 12)
	Bus.building_placed.emit(built)
	Bus.say("%s construída. %s" % [name_ref, data.description], "good")
	cancel()
	return true


func _unhandled_input(event: InputEvent) -> void:
	if not active:
		return
	if event.is_action_pressed("cancel"):
		Bus.say("Construção cancelada.", "info")
		cancel()
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("interact"):
		_confirm()
		get_viewport().set_input_as_handled()
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_confirm()
		get_viewport().set_input_as_handled()
