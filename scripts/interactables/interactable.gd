class_name Interactable
extends Area3D
## Base for everything the player can use. The player's probe finds these
## areas, the HUD shows the prompt, E calls use().

@export var prompt := "Interagir"
@export var kind := "generic"
@export var radius := 1.0

var enabled := true


func _ready() -> void:
	collision_layer = 16
	collision_mask = 0
	monitoring = false
	monitorable = true
	# Scenes (villager.tscn, farfalho.tscn) author their own shape; only fall
	# back to a generated sphere for interactables built entirely by code.
	for child in get_children():
		if child is CollisionShape3D:
			return
	var shape := CollisionShape3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius = radius
	shape.shape = sphere
	add_child(shape)


func can_use(_player: Node) -> bool:
	return enabled


func use(_player: Node) -> void:
	pass


func focus_text() -> String:
	return prompt
