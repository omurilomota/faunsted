extends Node
## Slot-based inventory. Materials stack; equipment unlocks extra slots.

signal changed

const BASE_SLOTS := 16

var items: Dictionary = {}
var slots: int = BASE_SLOTS


func add(id: String, amount := 1) -> int:
	if amount <= 0:
		return 0
	if not items.has(id) and free_slots() <= 0:
		return amount
	items[id] = int(items.get(id, 0)) + amount
	changed.emit()
	Bus.inventory_changed.emit()
	return 0


func remove(id: String, amount := 1) -> bool:
	if count(id) < amount:
		return false
	items[id] = int(items[id]) - amount
	if int(items[id]) <= 0:
		items.erase(id)
	changed.emit()
	Bus.inventory_changed.emit()
	return true


func count(id: String) -> int:
	return int(items.get(id, 0))


func has(id: String, amount := 1) -> bool:
	return count(id) >= amount


func total() -> int:
	var sum := 0
	for id in items:
		sum += int(items[id])
	return sum


func free_slots() -> int:
	return maxi(0, slots - items.size())


func add_slots(extra: int) -> void:
	slots += extra
	changed.emit()


func use(id: String) -> bool:
	var data := Registry.item(id)
	if data.is_empty():
		return false
	if not has(id):
		return false
	var kind: String = data.get("kind", "")
	if kind != "food" and kind != "drink":
		return false
	remove(id, 1)
	Needs.consume(data)
	Bus.toast.emit("Você consumiu %s." % data.get("name", id), "info")
	return true


func summary() -> Array:
	var out: Array = []
	for id in items:
		out.append({"id": id, "amount": int(items[id]), "data": Registry.item(id)})
	out.sort_custom(func(a, b): return str(a["data"].get("name", "")) < str(b["data"].get("name", "")))
	return out
