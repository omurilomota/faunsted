class_name WellInteractable
extends Interactable
## The well is the village's water source: free, always available, and the
## reason the plaza is where people meet.

var _cooldown := 0.0


func _ready() -> void:
	prompt = "Beber água"
	kind = "well"
	radius = 1.6
	super._ready()


func can_use(_player: Node) -> bool:
	return _cooldown <= 0.0


func use(_player: Node) -> void:
	_cooldown = 2.0
	Needs.thirst = minf(100.0, Needs.thirst + 26.0)
	Needs.changed.emit()
	Audio.play("pickup", -16.0, 0.7)
	Bus.toast.emit("A água do poço está fria e limpa.", "info")
	await get_tree().create_timer(2.0).timeout
	_cooldown = 0.0
