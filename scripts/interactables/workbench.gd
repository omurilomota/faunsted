class_name WorkbenchInteractable
extends Interactable
## Ivo's bench. First use turns scrap into a working hammer; after that it is
## a place to talk about the trade and gain a little crafting practice.

var _crafted := false


func _ready() -> void:
	prompt = "Usar a bancada"
	kind = "workbench"
	radius = 1.4
	super._ready()


func use(_player: Node) -> void:
	if not _crafted:
		if Inventory.has("scrap", 2):
			Inventory.remove("scrap", 2)
			Inventory.add("hammer", 1)
			_crafted = true
			Progression.add_xp("crafting", 30.0)
			Audio.play("pickup", -10.0)
			Bus.toast.emit("Você remendou um martelo com 2 sucatas.", "craft")
		else:
			Bus.toast.emit("Falta sucata. Ivo deixou um monte perto da forja.", "warn")
		return
	Progression.add_xp("crafting", 6.0)
	Audio.play("click", -16.0)
	Bus.toast.emit("A bancada está organizada. Cada ferramenta tem seu lugar.", "info")
