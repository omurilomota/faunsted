extends Node
## Guided onboarding. One objective at a time, checked by polling so no event
## can be missed. It also doubles as the player's mental map of the loop.

signal step_changed(index: int)
signal all_completed()

var _steps: Array = []
var _index := 0
var _poll := 0.0
var _finished := false
## Cumulative totals, so spending materials never undoes an objective.
var _gathered: Dictionary = {}


func _ready() -> void:
	Bus.resource_gathered.connect(_on_gathered)
	_steps = [
		{
			"title": "Colete 3 Madeiras",
			"hint": "As árvores de orvalho cercam o acampamento. Aproxime-se e pressione E.",
			"progress": _progress_gathered.bind("madeira", 3),
			"check": func() -> bool: return _gathered_total("madeira") >= 3,
		},
		{
			"title": "Colete 2 Pedras",
			"hint": "As rochas de ardósia ficam na pedreira, ao norte.",
			"progress": _progress_gathered.bind("pedra", 2),
			"check": func() -> bool: return _gathered_total("pedra") >= 2,
		},
		{
			"title": "Colha 2 Frutas",
			"hint": "Arbustos de bagas crescem na campina, ao sul do acampamento.",
			"progress": _progress_gathered.bind("fruta", 2),
			"check": func() -> bool: return _gathered_total("fruta") >= 2,
		},
		{
			"title": "Conquiste o Farfalho",
			"hint": "Ele vive no Bosque de Musgo, a leste. Ofereça frutas até confiar em você.",
			"progress": _progress_trust,
			"check": func() -> bool: return get_tree().get_first_node_in_group("companion") != null,
		},
		{
			"title": "Construa uma Bancada",
			"hint": "Pressione B para abrir a construção. Custa 5 Madeiras e 3 Pedras.",
			"progress": _progress_buildings,
			"check": _has_building,
		},
		{
			"title": "Atribua o Farfalho à bancada",
			"hint": "Com a criatura por perto, aproxime-se da bancada e pressione E.",
			"progress": _progress_workers,
			"check": _has_worker,
		},
		{
			"title": "Veja a bancada produzir uma Tábua",
			"hint": "A criatura trabalha sozinha, mas cada ciclo consome 2 Madeiras. Colha mais se a bancada parar.",
			"progress": _progress_inventory.bind("tabua", 1),
			"check": func() -> bool: return Inventory.count("tabua") >= 1,
		},
	]


func _process(delta: float) -> void:
	if _finished:
		return
	_poll += delta
	if _poll < 0.25:
		return
	_poll = 0.0
	if _index >= _steps.size():
		return
	var check: Callable = _steps[_index]["check"]
	if check.call():
		_advance()


func _on_gathered(item_id: String, amount: int) -> void:
	_gathered[item_id] = _gathered_total(item_id) + amount


func _gathered_total(item_id: String) -> int:
	return int(_gathered.get(item_id, 0))


func _advance() -> void:
	var step: Dictionary = _steps[_index]
	_index += 1
	step_changed.emit(_index)
	if _index >= _steps.size():
		_finished = true
		Bus.say("Objetivo final concluído. A colônia começou a respirar.", "good")
		all_completed.emit()
	else:
		Bus.say("Concluído: %s" % step["title"], "good")


func current_step() -> Dictionary:
	if _index >= _steps.size():
		return {}
	return _steps[_index]


func step_index() -> int:
	return _index


func total_steps() -> int:
	return _steps.size()


func is_finished() -> bool:
	return _finished


# --- progress providers -----------------------------------------------------

func _progress_gathered(item_id: String, target: int) -> String:
	return "%d / %d" % [min(_gathered_total(item_id), target), target]


func _progress_inventory(item_id: String, target: int) -> String:
	return "%d / %d" % [min(Inventory.count(item_id), target), target]


func _progress_trust() -> String:
	var creature := get_tree().get_first_node_in_group("creature")
	if creature == null:
		return "0 / 3"
	return "%d / %d" % [creature.trust, creature.trust_required]


func _progress_buildings() -> String:
	return "%d / 1" % min(get_tree().get_nodes_in_group("buildings").size(), 1)


func _progress_workers() -> String:
	return "1 / 1" if _has_worker() else "0 / 1"


func _has_building() -> bool:
	return get_tree().get_first_node_in_group("buildings") != null


func _has_worker() -> bool:
	for building in get_tree().get_nodes_in_group("buildings"):
		if building.worker != null:
			return true
	return false
