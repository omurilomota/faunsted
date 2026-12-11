extends Node
## Single lookup point for all game data. Data files are preloaded here so they
## survive export (a directory scan would let the exporter strip them).

const ITEMS := [
	preload("res://resources/items/madeira.tres"),
	preload("res://resources/items/pedra.tres"),
	preload("res://resources/items/fruta.tres"),
	preload("res://resources/items/tabua.tres"),
]

const TRAITS := [
	preload("res://resources/creatures/traits/guloso.tres"),
	preload("res://resources/creatures/traits/curioso.tres"),
	preload("res://resources/creatures/traits/calmo.tres"),
]

const SPECIES := [
	preload("res://resources/creatures/farfalho.tres"),
]

const BUILDINGS := [
	preload("res://resources/buildings/bancada.tres"),
	preload("res://resources/buildings/ninho.tres"),
]

const GATHER_NODES := [
	preload("res://resources/gathering/arvore.tres"),
	preload("res://resources/gathering/rocha.tres"),
	preload("res://resources/gathering/arbusto.tres"),
]

var _items: Dictionary = {}
var _traits: Dictionary = {}
var _species: Dictionary = {}
var _buildings: Dictionary = {}
var _gather: Dictionary = {}


func _ready() -> void:
	_index(ITEMS, _items)
	_index(TRAITS, _traits)
	_index(SPECIES, _species)
	_index(BUILDINGS, _buildings)
	_index(GATHER_NODES, _gather)


func _index(list: Array, target: Dictionary) -> void:
	for entry in list:
		if entry == null:
			continue
		if entry.id == "":
			push_warning("Registry: entry without id: %s" % entry.resource_path)
			continue
		target[entry.id] = entry


func item(id: String) -> ItemData:
	return _items.get(id)


func item_name(id: String) -> String:
	var data: ItemData = _items.get(id)
	return data.display_name if data else id


func creature_species(id: String) -> CreatureSpecies:
	return _species.get(id)


func creature_trait(id: String) -> CreatureTrait:
	return _traits.get(id)


func building(id: String) -> BuildingData:
	return _buildings.get(id)


func gather(id: String) -> GatherData:
	return _gather.get(id)


func buildable_list() -> Array:
	return BUILDINGS


func format_cost(cost: Dictionary) -> String:
	var parts: PackedStringArray = []
	for id in cost.keys():
		parts.append("%d %s" % [cost[id], item_name(id)])
	return ", ".join(parts)
