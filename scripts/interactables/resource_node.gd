class_name ResourceNode
extends Interactable
## A gatherable tree, bush or rock. Each node has a few uses, then it rests and
## comes back after a day, so exploration keeps paying without grinding.

@export var resource_id := "wood"
@export var amount := 2
@export var uses := 3
@export var respawn_hours := 20.0

var _remaining := 3
var _regrow := 0.0
var _visual: Node3D


func _ready() -> void:
	_remaining = uses
	kind = "resource"
	radius = 1.6
	prompt = "Coletar %s" % Registry.item_name(resource_id).to_lower()
	super._ready()
	WorldClock.time_advanced.connect(_on_time)


func set_visual(node: Node3D) -> void:
	_visual = node


func _on_time(hours: float) -> void:
	if _remaining > 0:
		return
	_regrow -= hours
	if _regrow <= 0.0:
		_remaining = uses
		enabled = true
		prompt = "Coletar %s" % Registry.item_name(resource_id).to_lower()
		if _visual != null:
			_visual.visible = true


func can_use(_player: Node) -> bool:
	return _remaining > 0


func use(_player: Node) -> void:
	if _remaining <= 0:
		return
	_remaining -= 1
	var gained := amount
	Inventory.add(resource_id, gained)
	Progression.add_xp("survival", 4.0)
	Audio.play("pickup", -12.0, randf_range(0.95, 1.1))
	Bus.toast.emit("+%d %s" % [gained, Registry.item_name(resource_id)], "pickup")
	if _remaining <= 0:
		enabled = false
		_regrow = respawn_hours
		prompt = "Esgotado"
		if _visual != null:
			_visual.visible = false
