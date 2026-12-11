class_name CreatureTrait
extends Resource
## An individual personality quirk. Every creature of a species rolls one of
## these when it spawns, which is what makes two Farfalhos feel different.

@export var id: String = ""
@export var display_name: String = ""
@export var description: String = ""
## Multiplies the speed of work done at a station.
@export var work_speed_mult: float = 1.0
## Multiplies how fast the creature burns vigor while working.
@export var vigor_drain_mult: float = 1.0
## Flavour lines shown in the creature card / emotes.
@export var chatter: PackedStringArray = PackedStringArray()
