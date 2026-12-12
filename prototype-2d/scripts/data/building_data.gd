class_name BuildingData
extends Resource
## Data driven structure. The nest is the same script as the workbench with a
## different resource, so new structures never need new code.

@export var id: String = ""
@export var display_name: String = ""
@export var description: String = ""
## Build cost in item ids, e.g. {"madeira": 5, "pedra": 3}.
@export var cost: Dictionary = {}
@export var texture: Texture2D
## Blender-rendered sprite scale (Fase 2 lote 2). 1.0 = legacy texture size.
## Building._display_height() multiplies the raw texture height by this.
@export var prop_scale: float = 1.0
## Size used for placement validation (world pixels).
@export var footprint: Vector2 = Vector2(56, 28)
@export var collider_size: Vector2 = Vector2(56, 16)
@export var collider_offset: Vector2 = Vector2(0, -6)
@export var accent: Color = Color(0.95, 0.7, 0.35, 1.0)
@export var max_workers: int = 1
## Optional production loop. Empty means the structure only offers a service.
@export var recipe: RecipeData
## Structures flagged as rest spots are where tired creatures recharge.
@export var rest_spot: bool = false
## Vehicles the "work slot" offset relative to the structure origin.
@export var work_slot_offset: Vector2 = Vector2(0, 14)
