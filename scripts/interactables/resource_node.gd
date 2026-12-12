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


func use(player_node: Node) -> void:
	if _remaining <= 0:
		return
	_remaining -= 1
	var gained := amount
	var tool := ""
	if player_node != null and "equipped_tool" in player_node:
		tool = str(player_node.equipped_tool)
	var bonus := 0
	if tool == "axe" and resource_id == "wood":
		bonus = 2
	elif tool == "pickaxe" and resource_id == "stone":
		bonus = 2
	gained += bonus
	Inventory.add(resource_id, gained)
	if player_node != null and player_node.has_method("swing_tool"):
		player_node.swing_tool("chop" if resource_id == "wood" else "mine")
	elif player_node is Player3D:
		var p := player_node as Player3D
		if p.rig != null:
			p.rig.play_tool_swing("chop" if resource_id == "wood" else "mine")
	Progression.add_xp("survival", 4.0)
	Audio.play("pickup", -12.0, randf_range(0.95, 1.1))
	Bus.toast.emit("+%d %s" % [gained, Registry.item_name(resource_id)], "pickup")
	if _remaining <= 0:
		enabled = false
		_regrow = respawn_hours
		prompt = "Esgotado"
		if _visual != null:
			_visual.visible = false
