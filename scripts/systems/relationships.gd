extends Node
## Relationship values per villager. Small numbers, slow growth: trust is
## earned by showing up, not by grinding a dialogue button.

signal changed(npc_id: String, value: float)

const TIERS := [
	{"min": 0.0, "label": "Estranho"},
	{"min": 20.0, "label": "Conhecido"},
	{"min": 50.0, "label": "Vizinho"},
	{"min": 80.0, "label": "Amigo"},
]

var values: Dictionary = {}


func value(npc_id: String) -> float:
	return float(values.get(npc_id, 0.0))


func add(npc_id: String, amount: float) -> void:
	var next := clampf(value(npc_id) + amount, 0.0, 100.0)
	values[npc_id] = next
	changed.emit(npc_id, next)
	Bus.relationship_changed.emit(npc_id, next)


func tier(npc_id: String) -> String:
	var v := value(npc_id)
	var label := TIERS[0]["label"]
	for tier in TIERS:
		if v >= float(tier["min"]):
			label = tier["label"]
	return label


func met(npc_id: String) -> bool:
	return value(npc_id) > 0.0
