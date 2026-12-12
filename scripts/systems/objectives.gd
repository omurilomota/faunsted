extends Node
## Daily objective (C1): collect N of a rotating resource each day.
## Progress is derived from Inventory changes; reward pays once per day.

const ROTATION := [
	{"id": "wood", "goal": 8},
	{"id": "stone", "goal": 6},
	{"id": "berry", "goal": 6},
]

var current_id := ""
var goal := 0
var progress := 0
var done := false
var day := 1

var _baseline := 0
var _busy := false


func _ready() -> void:
	day = WorldClock.day
	current_id = str(ROTATION[(day - 1) % ROTATION.size()]["id"])
	goal = int(ROTATION[(day - 1) % ROTATION.size()]["goal"])
	_baseline = Inventory.count(current_id)
	progress = 0
	Inventory.changed.connect(_on_inventory_changed)
	WorldClock.day_changed.connect(_on_day_changed)


func _on_day_changed(new_day: int) -> void:
	day = new_day
	var entry: Dictionary = ROTATION[(day - 1) % ROTATION.size()]
	current_id = str(entry["id"])
	goal = int(entry["goal"])
	_baseline = Inventory.count(current_id)
	progress = 0
	done = false
	_emit()


func _on_inventory_changed() -> void:
	if _busy or done:
		return
	var now := Inventory.count(current_id)
	var gained := now - _baseline
	if gained > 0:
		progress = mini(goal, progress + gained)
	_baseline = now
	if progress >= goal and not done:
		done = true
		_busy = true
		Inventory.add("coin", 5)
		Progression.add_xp("survival", 15.0)
		Bus.toast.emit("Objetivo do dia cumprido: %s. Recompensa: 5 moedas." % label_text(), "event")
		_busy = false
	_emit()


func label_text() -> String:
	var name := Registry.item_name(current_id)
	if done:
		return "Objetivo de hoje: feito (%s)" % name
	return "Objetivo: coletar %d/%d %s" % [progress, goal, name]


func _emit() -> void:
	Bus.objective_changed.emit(label_text(), progress, goal, done)
