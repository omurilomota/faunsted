class_name ChestInteractable
extends Interactable
## Simple storage: deposit all food and drink, or take them back. No extra UI,
## but the chest is a real place to keep supplies for the bad days.

var stored: Dictionary = {}


func _ready() -> void:
	prompt = "Abrir baú"
	kind = "chest"
	radius = 1.1
	super._ready()


func focus_text() -> String:
	var total := 0
	for id in stored:
		total += int(stored[id])
	if total > 0:
		return "Baú (%d itens)" % total
	return "Abrir baú"


func use(_player: Node) -> void:
	var moved := 0
	for id in Inventory.items.keys():
		var data := Registry.item(id)
		var kind_name: String = data.get("kind", "")
		if kind_name == "food" or kind_name == "drink":
			var amount := Inventory.count(id)
			Inventory.remove(id, amount)
			stored[id] = int(stored.get(id, 0)) + amount
			moved += amount
	if moved > 0:
		Audio.play("click", -14.0)
		Bus.toast.emit("Você guardou %d mantimentos no baú." % moved, "info")
		return
	if stored.is_empty():
		Bus.toast.emit("O baú está vazio. Guarde comida e água para os dias difíceis.", "info")
		return
	var taken := 0
	for id in stored.keys():
		var amount := int(stored[id])
		Inventory.add(id, amount)
		taken += amount
	stored.clear()
	Audio.play("pickup", -14.0)
	Bus.toast.emit("Você retirou %d mantimentos do baú." % taken, "info")
