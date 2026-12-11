class_name FarmPlotInteractable
extends Interactable
## Tala's plot. Harvesting gives seeds and food and is the cheapest way to
## practice farming; the plot regrows with in-game time.

var _ready_to_harvest := true
var _regrow := 0.0


func _ready() -> void:
	prompt = "Colher a horta"
	kind = "farm"
	radius = 2.0
	super._ready()
	WorldClock.time_advanced.connect(_on_time)


func _on_time(hours: float) -> void:
	if _ready_to_harvest:
		return
	_regrow -= hours
	if _regrow <= 0.0:
		_ready_to_harvest = true
		prompt = "Colher a horta"


func can_use(_player: Node) -> bool:
	return _ready_to_harvest


func use(_player: Node) -> void:
	_ready_to_harvest = false
	_regrow = 10.0
	prompt = "A horta está crescendo"
	Inventory.add("seed", 2)
	Inventory.add("berry", 2)
	Inventory.add("mushroom", 1)
	Progression.add_xp("farming", 22.0)
	Progression.add_xp("survival", 6.0)
	Audio.play("pickup", -12.0)
	Bus.toast.emit("Você colheu sementes e frutas da horta de Tala.", "info")
