extends Node
## Flat resource inventory. Deliberately simple: the prototype needs to prove
## the gather → spend → craft loop, not item management.

signal changed(item_id: String, total: int)
signal gained(item_id: String, amount: int)
signal spent(item_id: String, amount: int)

var _counts: Dictionary = {}


func count(item_id: String) -> int:
	return int(_counts.get(item_id, 0))


func add(item_id: String, amount: int = 1) -> void:
	if amount <= 0:
		return
	_counts[item_id] = count(item_id) + amount
	changed.emit(item_id, _counts[item_id])
	gained.emit(item_id, amount)


func remove(item_id: String, amount: int = 1) -> bool:
	if amount <= 0:
		return true
	if count(item_id) < amount:
		return false
	_counts[item_id] = count(item_id) - amount
	changed.emit(item_id, _counts[item_id])
	spent.emit(item_id, amount)
	return true


func can_afford(cost: Dictionary) -> bool:
	for id in cost.keys():
		if count(id) < int(cost[id]):
			return false
	return true


## What is still missing from a cost, so the UI can say "faltam 2 Pedras".
func missing(cost: Dictionary) -> Dictionary:
	var gaps: Dictionary = {}
	for id in cost.keys():
		var need := int(cost[id]) - count(id)
		if need > 0:
			gaps[id] = need
	return gaps


func spend(cost: Dictionary) -> bool:
	if not can_afford(cost):
		return false
	for id in cost.keys():
		remove(id, int(cost[id]))
	return true


func snapshot() -> Dictionary:
	return _counts.duplicate()
