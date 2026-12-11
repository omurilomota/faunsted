class_name GatherData
extends Resource
## A resource node in the world: tree, rock or berry bush.

@export var id: String = ""
@export var display_name: String = ""
@export var item_id: String = ""
@export var amount_per_gather: int = 1
## How many times it can be gathered before it goes dormant.
@export var capacity: int = 3
@export var regrow_time: float = 20.0
@export var texture: Texture2D
@export var depleted_texture: Texture2D
## Blender-rendered sprites (Fase 2) use larger canvases than the legacy
## SVGs; prop_scale brings the rendered canvas back to the on-screen size
## the collision/prompt layout was tuned for. 1.0 = legacy size.
@export var prop_scale: float = 1.0
@export var collider_size: Vector2 = Vector2(20, 10)
@export var collider_offset: Vector2 = Vector2(0, -5)
@export var prompt_verb: String = "Coletar"
