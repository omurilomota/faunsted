class_name AssetLibrary
extends RefCounted
## Bridge between the Blender pipeline (source_assets/blender -> .glb) and the
## game. Loads each asset once, fixes imported materials for the game's
## renderer, and returns instances ready to place in the world.

const TREE := preload("res://assets/models/nature/tree_temperate.glb")
const ROCK := preload("res://assets/models/nature/rock_boulder.glb")
const FERN := preload("res://assets/models/nature/fern.glb")
const BUSH := preload("res://assets/models/nature/bush.glb")
const AXE := preload("res://assets/models/tools/axe.glb")
const FARFALHO := preload("res://assets/models/creatures/farfalho.glb")
const CABIN := preload("res://assets/models/buildings/cabin.glb")

static var _prepared := false


static func _ensure_ready() -> void:
	if _prepared:
		return
	_prepared = true
	for packed in [TREE, ROCK, FERN, BUSH, AXE, FARFALHO, CABIN]:
		var probe: Node = packed.instantiate()
		_fix_materials(probe)
		probe.free()


## Foliage comes in as alpha-blended quads; alpha scissor is cheaper and avoids
## sorting artifacts. Also make leaf cards double sided.
static func _fix_materials(node: Node) -> void:
	if node is GeometryInstance3D:
		var geometry := node as GeometryInstance3D
		var mesh: Mesh = geometry.mesh
		if mesh != null:
			for i in range(mesh.get_surface_count()):
				var material: Material = mesh.surface_get_material(i)
				if material is BaseMaterial3D:
					var base := material as BaseMaterial3D
					var name_lower := String(base.resource_name).to_lower()
					if name_lower.contains("leaf") or name_lower.contains("fern"):
						base.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
						base.alpha_scissor_threshold = 0.35
						base.cull_mode = BaseMaterial3D.CULL_DISABLED
						base.vertex_color_use_as_albedo = false
	for child in node.get_children():
		_fix_materials(child)


static func tree(scale_mul := 1.0) -> Node3D:
	_ensure_ready()
	var node: Node3D = TREE.instantiate()
	node.name = "TreeBlender"
	node.scale = Vector3.ONE * scale_mul
	ModelKit.add_cylinder_collider(node, 0.38 * scale_mul, 6.0 * scale_mul, Vector3(0, 3.0 * scale_mul, 0))
	ModelKit.limit_visibility(node, 95.0)
	return node


static func rock(scale_mul := 1.0) -> Node3D:
	_ensure_ready()
	var node: Node3D = ROCK.instantiate()
	node.name = "RockBlender"
	node.scale = Vector3.ONE * scale_mul
	ModelKit.add_cylinder_collider(node, 0.75 * scale_mul, 0.9 * scale_mul, Vector3(0, 0.45 * scale_mul, 0))
	return node


static func fern(scale_mul := 1.0) -> Node3D:
	_ensure_ready()
	var node: Node3D = FERN.instantiate()
	node.name = "FernBlender"
	node.scale = Vector3.ONE * scale_mul
	return node


static func bush(scale_mul := 1.0) -> Node3D:
	_ensure_ready()
	var node: Node3D = BUSH.instantiate()
	node.name = "BushBlender"
	node.scale = Vector3.ONE * scale_mul
	return node


static func axe() -> Node3D:
	_ensure_ready()
	var node: Node3D = AXE.instantiate()
	node.name = "AxeBlender"
	return node


static func farfalho() -> Node3D:
	_ensure_ready()
	var node: Node3D = FARFALHO.instantiate()
	node.name = "FarfalhoModel"
	return node


## Returns the cabin root; "CabinRoof" and "CabinShell" are its children.
static func cabin() -> Node3D:
	_ensure_ready()
	var node: Node3D = CABIN.instantiate()
	node.name = "CabinBlender"
	return node
