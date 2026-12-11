class_name CreatureInteractable
extends Interactable
## Feeding and petting. Trust is the whole point: the creature decides when it
## is close enough to accept the gift.

var creature: Node


func _ready() -> void:
	kind = "creature"
	radius = 1.4
	super._ready()


func focus_text() -> String:
	if creature != null and creature.has_method("focus_text"):
		return creature.focus_text()
	return "Observar o Farfalho"


func can_use(_player: Node) -> bool:
	if creature == null:
		return false
	return creature.can_interact()


func use(player: Node) -> void:
	if creature != null and creature.has_method("interact"):
		creature.interact(player)
