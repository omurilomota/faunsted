class_name RecipeData
extends Resource
## A repeatable production cycle performed by a creature at a station.

@export var id: String = ""
@export var display_name: String = ""
@export var output_item_id: String = ""
@export var output_amount: int = 1
@export var duration: float = 8.0
## Materials consumed when a cycle starts, e.g. {"madeira": 2}.
@export var cost: Dictionary = {}
@export var verb: String = "Produzir"
