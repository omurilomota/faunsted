class_name TalkInteractable
extends Interactable
## Attached to each villager. Talking is the main social verb.

var villager: Node


func _ready() -> void:
	kind = "npc"
	radius = 1.5
	super._ready()


func focus_text() -> String:
	if villager != null and villager.has_method("focus_text"):
		return villager.focus_text()
	return prompt


func use(player: Node) -> void:
	if villager != null and villager.has_method("begin_dialogue"):
		villager.begin_dialogue(player)
