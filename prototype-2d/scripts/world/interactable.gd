class_name Interactable
extends Area2D
## Anything the player can aim at with the interaction key. Lives on physics
## layer 4 so the player's probe can find it without any hard-coded lists.

var interact_enabled := true


func _ready() -> void:
	add_to_group("interactable")
	collision_layer = 8
	collision_mask = 0
	monitoring = false
	monitorable = true


## Text shown in the interaction prompt. Keep it short and verb-first.
func get_prompt() -> String:
	return ""


## True when the prompt should appear at all.
func is_interactable() -> bool:
	return interact_enabled and get_prompt() != ""


func interact(_actor: Node) -> void:
	pass
