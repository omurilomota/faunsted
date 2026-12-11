class_name CreatureSpecies
extends Resource
## Everything that defines a species. Adding a second species means adding a
## .tres file plus art — no changes to the creature AI.

@export var id: String = ""
@export var display_name: String = ""
@export var description: String = ""
@export var body_texture: Texture2D
@export var eyes_open_texture: Texture2D
@export var eyes_closed_texture: Texture2D
@export var glow_color: Color = Color(0.95, 0.7, 0.35, 1.0)
## Sprite scale used when the art is drawn at a different size than intended.
@export var sprite_scale: float = 1.0

@export_group("Movement")
@export var move_speed: float = 62.0
@export var wander_radius: float = 120.0

@export_group("Work")
@export var base_work_speed: float = 1.0
## Vigor lost per second while working (multiplied by the trait).
@export var vigor_drain: float = 0.02

@export_group("Recruitment")
@export var recruit_item_id: String = "fruta"
@export var trust_required: int = 3
@export var recruit_line: String = ""
@export var recruited_line: String = ""
@export var individual_names: PackedStringArray = PackedStringArray()
@export var trait_ids: PackedStringArray = PackedStringArray()
