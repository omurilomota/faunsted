class_name ItemData
extends Resource
## Static description of a resource the player can hold.
## Kept as a Resource so new materials are pure data, never code.

@export var id: String = ""
@export var display_name: String = ""
@export var description: String = ""
@export var icon: Texture2D
@export var tint: Color = Color(1, 1, 1, 1)
## "material" for raw resources, "crafted" for things a creature makes.
@export var category: String = "material"
