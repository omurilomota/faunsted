class_name ModelKit
extends RefCounted
## Procedural model kit. Everything in the village is assembled from these
## builders so the blockout already has a coherent silhouette, palette and
## material language instead of raw primitives scattered on a plane.
##
## Art direction: stylized, near-realistic proportions, soft shapes, warm wood
## and plaster against cool stone, with a few emissive accents (windows, lamps,
## the creature core).

static var _materials: Dictionary = {}
static var _window_material: StandardMaterial3D
static var _lamp_material: StandardMaterial3D


# ---------------------------------------------------------------------------
# Materials and primitives
# ---------------------------------------------------------------------------

static func mat(color: Color, roughness := 0.9, metallic := 0.0,
		emission := Color(0, 0, 0, 0), emission_energy := 0.0) -> StandardMaterial3D:
	var key := "%s|%.2f|%.2f|%s|%.2f" % [color.to_html(), roughness, metallic, emission.to_html(), emission_energy]
	if _materials.has(key):
		return _materials[key]
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	material.metallic = metallic
	# A4: low specular keeps matte kit materials from reading as shiny plastic;
	# glass/windows override this where a reflection is intended.
	material.metallic_specular = 0.18
	if emission_energy > 0.0:
		material.emission_enabled = true
		material.emission = emission
		material.emission_energy_multiplier = emission_energy
	_materials[key] = material
	return material


static func window_material() -> StandardMaterial3D:
	if _window_material == null:
		_window_material = StandardMaterial3D.new()
		_window_material.albedo_color = Color("3a4a52")
		_window_material.roughness = 0.35
		_window_material.emission_enabled = true
		_window_material.emission = Color("ffc978")
		_window_material.emission_energy_multiplier = 0.0
	return _window_material


static func lamp_material() -> StandardMaterial3D:
	if _lamp_material == null:
		_lamp_material = StandardMaterial3D.new()
		_lamp_material.albedo_color = Color("ffe6b0")
		_lamp_material.emission_enabled = true
		_lamp_material.emission = Color("ffc978")
		_lamp_material.emission_energy_multiplier = 0.0
	return _lamp_material


static func _add(parent: Node3D, mesh: Mesh, material: Material, pos: Vector3,
		rot := Vector3.ZERO, scl := Vector3.ONE) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.material_override = material
	instance.position = pos
	instance.rotation_degrees = rot
	instance.scale = scl
	if parent != null:
		parent.add_child(instance)
	return instance


static func box(parent: Node3D, size: Vector3, pos: Vector3, color: Color,
		rot := Vector3.ZERO, roughness := 0.9) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	return _add(parent, mesh, mat(color, roughness), pos, rot)


static func cyl(parent: Node3D, radius: float, height: float, pos: Vector3, color: Color,
		rot := Vector3.ZERO, sides := 12, top_radius := -1.0, roughness := 0.9) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.bottom_radius = radius
	mesh.top_radius = radius if top_radius < 0.0 else top_radius
	mesh.height = height
	mesh.radial_segments = sides
	mesh.rings = 1
	return _add(parent, mesh, mat(color, roughness), pos, rot)


static func sphere(parent: Node3D, radius: float, pos: Vector3, color: Color,
		scl := Vector3.ONE, segments := 16, rings := 8, roughness := 0.9) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	mesh.radial_segments = segments
	mesh.rings = rings
	return _add(parent, mesh, mat(color, roughness), pos, Vector3.ZERO, scl)


static func prism(parent: Node3D, size: Vector3, pos: Vector3, color: Color,
		rot := Vector3.ZERO) -> MeshInstance3D:
	var mesh := PrismMesh.new()
	mesh.size = size
	return _add(parent, mesh, mat(color), pos, rot)


static func capsule(parent: Node3D, radius: float, height: float, pos: Vector3, color: Color,
		rot := Vector3.ZERO) -> MeshInstance3D:
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = height
	mesh.radial_segments = 12
	mesh.rings = 4
	return _add(parent, mesh, mat(color), pos, rot)


## Distant props fade out instead of popping: cheap LOD for a village that
## only needs to look right where the player can actually walk.
static func limit_visibility(node: Node, distance: float) -> void:
	for child in node.get_children():
		if child is GeometryInstance3D:
			var geometry := child as GeometryInstance3D
			geometry.visibility_range_end = distance
			geometry.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
		limit_visibility(child, distance)


static func add_box_collider(parent: Node3D, size: Vector3, pos: Vector3,
		rot := Vector3.ZERO) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.collision_layer = 1
	body.collision_mask = 0
	var shape := CollisionShape3D.new()
	var box_shape := BoxShape3D.new()
	box_shape.size = size
	shape.shape = box_shape
	shape.position = pos
	shape.rotation_degrees = rot
	body.add_child(shape)
	parent.add_child(body)
	return body


static func add_cylinder_collider(parent: Node3D, radius: float, height: float,
		pos: Vector3) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.collision_layer = 1
	body.collision_mask = 0
	var shape := CollisionShape3D.new()
	var cyl_shape := CylinderShape3D.new()
	cyl_shape.radius = radius
	cyl_shape.height = height
	shape.shape = cyl_shape
	shape.position = pos
	body.add_child(shape)
	parent.add_child(body)
	return body


# ---------------------------------------------------------------------------
# Buildings
# ---------------------------------------------------------------------------

## A house with walls, a gable roof, a porch and (optionally) a furnished
## interior. Returns the root; the roof node is stored in metadata so the
## village can hide it while the player is inside.
static func house(opts: Dictionary) -> Node3D:
	var width: float = opts.get("width", 7.0)
	var depth: float = opts.get("depth", 6.0)
	var height: float = opts.get("height", 2.7)
	var wall_color: Color = opts.get("wall_color", Palette.PLASTER)
	var trim_color: Color = opts.get("trim_color", Palette.WOOD_DARK)
	var roof_color: Color = opts.get("roof_color", Palette.ROOF)
	var kind: String = opts.get("kind", "simple")
	var furnished: bool = kind != "simple"
	var porch: bool = opts.get("porch", true)
	var door_width := 1.25
	var door_height := 2.15
	var thickness := 0.18

	var root := Node3D.new()
	root.name = "House"

	# Floor slab, slightly above the terrain so the interior reads as a room.
	box(root, Vector3(width, 0.12, depth), Vector3(0, 0.06, 0), Palette.WOOD)
	box(root, Vector3(width - 0.5, 0.025, depth - 0.5), Vector3(0, 0.13, 0), Palette.PLANK)

	# Back and side walls.
	box(root, Vector3(width, height, thickness), Vector3(0, height * 0.5, -depth * 0.5), wall_color)
	box(root, Vector3(thickness, height, depth), Vector3(-width * 0.5, height * 0.5, 0), wall_color)
	box(root, Vector3(thickness, height, depth), Vector3(width * 0.5, height * 0.5, 0), wall_color)

	# Front wall split around the doorway.
	var side_width := (width - door_width) * 0.5
	box(root, Vector3(side_width, height, thickness),
		Vector3(-(door_width * 0.5 + side_width * 0.5), height * 0.5, depth * 0.5), wall_color)
	box(root, Vector3(side_width, height, thickness),
		Vector3(door_width * 0.5 + side_width * 0.5, height * 0.5, depth * 0.5), wall_color)
	box(root, Vector3(door_width, height - door_height, thickness),
		Vector3(0, door_height + (height - door_height) * 0.5, depth * 0.5), wall_color)

	# Trim: baseboards and corner posts give the walls a built look.
	box(root, Vector3(width + 0.1, 0.22, depth + 0.1), Vector3(0, 0.11, 0), trim_color)
	for corner in [Vector3(-1, 0, -1), Vector3(1, 0, -1), Vector3(-1, 0, 1), Vector3(1, 0, 1)]:
		box(root, Vector3(0.2, height, 0.2),
			Vector3(corner.x * width * 0.5, height * 0.5, corner.z * depth * 0.5), trim_color)

	# Door frame and door.
	box(root, Vector3(door_width + 0.18, 0.14, 0.22), Vector3(0, door_height + 0.07, depth * 0.5), trim_color)
	box(root, Vector3(0.14, door_height, 0.22), Vector3(-door_width * 0.5, door_height * 0.5, depth * 0.5), trim_color)
	box(root, Vector3(0.14, door_height, 0.22), Vector3(door_width * 0.5, door_height * 0.5, depth * 0.5), trim_color)
	# The door stands open against the inside wall, so the doorway reads as a
	# way in instead of a closed slab.
	var door := box(root, Vector3(door_width - 0.12, door_height - 0.1, 0.07),
		Vector3(-door_width * 0.5 + 0.03, door_height * 0.5, depth * 0.5 - 0.56),
		Palette.WOOD, Vector3(0, 90.0, 0))
	door.name = "Door"
	sphere(root, 0.04, Vector3(-door_width * 0.5 + 0.03, 1.05, depth * 0.5 - 1.08), Palette.METAL, Vector3.ONE, 8, 4)

	# Windows with frames and a warm emissive pane.
	var window_y := height * 0.58
	for side in [-1.0, 1.0]:
		box(root, Vector3(0.06, 1.0, 1.0), Vector3(side * (width * 0.5 + 0.02), window_y, 0), trim_color)
		_add(root, _quad(0.82, 0.82), window_material(),
			Vector3(side * (width * 0.5 + 0.06), window_y, 0), Vector3(0, 90.0 * side, 0))
	for side in [-1.0, 1.0]:
		box(root, Vector3(0.95, 0.06, 0.06), Vector3(side * width * 0.26, window_y + 0.5, depth * 0.5 + 0.02), trim_color)
		box(root, Vector3(0.95, 0.06, 0.06), Vector3(side * width * 0.26, window_y - 0.5, depth * 0.5 + 0.02), trim_color)
		_add(root, _quad(0.86, 0.9), window_material(),
			Vector3(side * width * 0.26, window_y, depth * 0.5 + 0.04))

	# Roof: a gable prism with eaves and a ridge beam.
	var roof := Node3D.new()
	roof.name = "Roof"
	root.add_child(roof)
	prism(roof, Vector3(width + 0.9, 1.5, depth + 0.9), Vector3(0, height + 0.72, 0), roof_color)
	box(roof, Vector3(width + 1.0, 0.12, depth + 1.0), Vector3(0, height + 0.02, 0), Palette.ROOF_DARK)
	# Ceiling: with the roof hidden from outside, the room still needs a lid so
	# the sky does not show through when the camera is indoors.
	box(roof, Vector3(width - 0.3, 0.12, depth - 0.3), Vector3(0, height + 0.08, 0), Palette.WOOD_DARK)
	box(roof, Vector3(0.16, 0.16, depth + 1.0), Vector3(0, height + 1.46, 0), Palette.ROOF_DARK)
	# Chimney.
	box(roof, Vector3(0.55, 1.3, 0.55), Vector3(width * 0.28, height + 1.15, -depth * 0.2), Palette.STONE_DARK)
	box(roof, Vector3(0.7, 0.12, 0.7), Vector3(width * 0.28, height + 1.82, -depth * 0.2), Palette.STONE)

	if porch:
		var porch_z := depth * 0.5 + 0.85
		box(root, Vector3(3.4, 0.14, 1.7), Vector3(0, 0.07, porch_z), Palette.WOOD_DARK)
		for side in [-1.0, 1.0]:
			cyl(root, 0.09, 2.3, Vector3(side * 1.55, 1.15, porch_z + 0.7), Palette.WOOD, Vector3.ZERO, 8)
		prism(roof, Vector3(3.9, 0.7, 2.0), Vector3(0, 2.35, porch_z + 0.2), roof_color)
		box(roof, Vector3(3.6, 0.1, 1.9), Vector3(0, 2.0, porch_z + 0.2), Palette.ROOF_DARK)

	if furnished:
		match kind:
			"shop":
				_furnish_shop(root, width, depth)
			"workshop":
				_furnish_workshop(root, width, depth)
			_:
				_furnish(root, width, depth)

	# Collision: walls only, with the doorway left open.
	add_box_collider(root, Vector3(width, height, thickness), Vector3(0, height * 0.5, -depth * 0.5))
	add_box_collider(root, Vector3(thickness, height, depth), Vector3(-width * 0.5, height * 0.5, 0))
	add_box_collider(root, Vector3(thickness, height, depth), Vector3(width * 0.5, height * 0.5, 0))
	add_box_collider(root, Vector3(side_width, height, thickness),
		Vector3(-(door_width * 0.5 + side_width * 0.5), height * 0.5, depth * 0.5))
	add_box_collider(root, Vector3(side_width, height, thickness),
		Vector3(door_width * 0.5 + side_width * 0.5, height * 0.5, depth * 0.5))

	root.set_meta("roof", roof)
	root.set_meta("interior", Rect2(-width * 0.5 + 0.3, -depth * 0.5 + 0.3, width - 0.6, depth - 0.6))
	root.set_meta("door_local", Vector3(0, 0, depth * 0.5))
	return root


static func _furnish_shop(root: Node3D, width: float, depth: float) -> void:
	var half_w := width * 0.5
	var half_d := depth * 0.5
	# Counter along the back wall.
	box(root, Vector3(width - 1.2, 0.95, 0.7), Vector3(0, 0.48, -half_d + 0.7), Palette.WOOD)
	box(root, Vector3(width - 1.0, 0.08, 0.85), Vector3(0, 0.98, -half_d + 0.7), Palette.PLANK)
	for i in range(4):
		box(root, Vector3(0.28, 0.22, 0.28), Vector3(-1.8 + i * 1.2, 1.13, -half_d + 0.7),
			[Palette.CLOTH_CREAM, Palette.CLOTH_YELLOW, Palette.BERRY, Palette.CLOTH_GREEN][i])
	# Shelves with goods.
	for row in range(2):
		box(root, Vector3(width - 1.4, 0.08, 0.4), Vector3(0, 1.35 + row * 0.55, -half_d + 0.35), Palette.WOOD_DARK)
		for i in range(5):
			cyl(root, 0.09, 0.24, Vector3(-2.0 + i * 1.0, 1.52 + row * 0.55, -half_d + 0.35),
				[Palette.CLOTH_YELLOW, Palette.CLOTH_RED, Palette.CLOTH_CREAM, Palette.CLOTH_BLUE, Palette.CLOTH_GREEN][i],
				Vector3.ZERO, 8)
	# Crates and a stool.
	box(root, Vector3(0.7, 0.7, 0.7), Vector3(half_w - 0.8, 0.35, half_d - 1.0), Palette.WOOD)
	box(root, Vector3(0.5, 0.5, 0.5), Vector3(half_w - 1.6, 0.25, half_d - 0.8), Palette.WOOD_LIGHT)
	cyl(root, 0.22, 0.5, Vector3(1.2, 0.25, -half_d + 1.6), Palette.WOOD_DARK, Vector3.ZERO, 10)
	var lamp := OmniLight3D.new()
	lamp.name = "InteriorLamp"
	lamp.position = Vector3(0, 2.2, 0)
	lamp.light_color = Color("ffc978")
	lamp.light_energy = 0.0
	lamp.omni_range = 7.0
	lamp.add_to_group("interior_light")
	root.add_child(lamp)


static func _furnish_workshop(root: Node3D, width: float, depth: float) -> void:
	var half_w := width * 0.5
	var half_d := depth * 0.5
	# Heavy bench.
	box(root, Vector3(2.6, 0.12, 0.9), Vector3(-0.4, 0.92, -half_d + 1.0), Palette.PLANK)
	for corner in [Vector3(-1.5, 0, -0.3), Vector3(0.7, 0, -0.3), Vector3(-1.5, 0, 0.3), Vector3(0.7, 0, 0.3)]:
		box(root, Vector3(0.12, 0.9, 0.12), Vector3(-0.4 + corner.x, 0.45, -half_d + 1.0 + corner.z), Palette.WOOD_DARK)
	box(root, Vector3(0.5, 0.12, 0.12), Vector3(-0.9, 1.02, -half_d + 1.0), Palette.METAL)
	box(root, Vector3(0.3, 0.2, 0.3), Vector3(0.2, 1.08, -half_d + 1.0), Palette.RUST)
	# Tool rack on the wall.
	box(root, Vector3(2.4, 0.1, 0.1), Vector3(0, 1.9, -half_d + 0.2), Palette.WOOD_DARK)
	for i in range(4):
		box(root, Vector3(0.06, 0.55, 0.06), Vector3(-0.9 + i * 0.6, 1.6, -half_d + 0.22), Palette.METAL)
	# Forge with a warm glow.
	box(root, Vector3(1.0, 1.0, 0.9), Vector3(half_w - 1.0, 0.5, -half_d + 1.0), Palette.STONE_DARK)
	_add(root, _quad(0.5, 0.3), mat(Palette.AMBER_DEEP, 0.6, 0.0, Palette.AMBER, 1.6),
		Vector3(half_w - 1.0, 0.55, -half_d + 1.46))
	cyl(root, 0.12, 1.8, Vector3(half_w - 1.0, 1.6, -half_d + 0.8), Palette.METAL_DARK, Vector3.ZERO, 8)
	# Scrap pile.
	for i in range(5):
		box(root, Vector3(0.3, 0.1, 0.4), Vector3(-half_w + 1.0 + i * 0.25, 0.2 + i * 0.08, half_d - 1.2),
			Palette.RUST, Vector3(0, i * 24.0, 0))
	var lamp := OmniLight3D.new()
	lamp.name = "InteriorLamp"
	lamp.position = Vector3(0, 2.2, 0)
	lamp.light_color = Color("ffb45a")
	lamp.light_energy = 0.0
	lamp.omni_range = 8.0
	lamp.add_to_group("interior_light")
	root.add_child(lamp)


static func _quad(width: float, height: float) -> QuadMesh:
	var mesh := QuadMesh.new()
	mesh.size = Vector2(width, height)
	return mesh


static func _furnish(root: Node3D, width: float, depth: float) -> void:
	var half_w := width * 0.5
	var half_d := depth * 0.5
	# Bed against the back-left wall.
	var bed := Node3D.new()
	bed.name = "Bed"
	bed.position = Vector3(-half_w + 1.1, 0.14, -half_d + 1.3)
	root.add_child(bed)
	box(bed, Vector3(1.15, 0.35, 2.1), Vector3(0, 0.18, 0), Palette.WOOD_DARK)
	box(bed, Vector3(1.05, 0.18, 1.95), Vector3(0, 0.42, 0), Palette.CLOTH_CREAM)
	box(bed, Vector3(1.05, 0.12, 1.3), Vector3(0, 0.5, 0.3), Palette.CLOTH_RED)
	box(bed, Vector3(0.8, 0.14, 0.4), Vector3(0, 0.52, -0.72), Palette.CLOTH_CREAM)
	box(bed, Vector3(1.2, 0.9, 0.12), Vector3(0, 0.55, -1.05), Palette.WOOD)

	# Chest.
	var chest := Node3D.new()
	chest.name = "Chest"
	chest.position = Vector3(half_w - 1.0, 0.14, -half_d + 0.9)
	root.add_child(chest)
	box(chest, Vector3(1.0, 0.55, 0.6), Vector3(0, 0.28, 0), Palette.WOOD)
	box(chest, Vector3(1.02, 0.12, 0.62), Vector3(0, 0.6, 0), Palette.WOOD_DARK)
	box(chest, Vector3(0.08, 0.6, 0.64), Vector3(-0.3, 0.3, 0), Palette.METAL_DARK)
	box(chest, Vector3(0.08, 0.6, 0.64), Vector3(0.3, 0.3, 0), Palette.METAL_DARK)

	# Table with two stools.
	var table := Node3D.new()
	table.name = "Table"
	table.position = Vector3(0.4, 0.14, -half_d + 1.6)
	root.add_child(table)
	box(table, Vector3(1.5, 0.1, 0.9), Vector3(0, 0.72, 0), Palette.PLANK)
	for corner in [Vector3(-0.6, 0, -0.3), Vector3(0.6, 0, -0.3), Vector3(-0.6, 0, 0.3), Vector3(0.6, 0, 0.3)]:
		box(table, Vector3(0.08, 0.72, 0.08), Vector3(corner.x, 0.36, corner.z), Palette.WOOD_DARK)
	cyl(table, 0.22, 0.06, Vector3(0.1, 0.8, 0), Palette.CLOTH_CREAM, Vector3.ZERO, 12)
	box(table, Vector3(0.3, 0.22, 0.3), Vector3(-0.35, 0.88, 0.05), Palette.CLOTH_BLUE)
	for side in [-1.0, 1.0]:
		box(table, Vector3(0.4, 0.45, 0.4), Vector3(side * 0.9, 0.22, 0.55), Palette.WOOD)

	# Stove with a warm firebox.
	var stove := Node3D.new()
	stove.name = "Stove"
	stove.position = Vector3(-half_w + 0.9, 0.14, half_d - 1.2)
	root.add_child(stove)
	box(stove, Vector3(1.0, 1.0, 0.8), Vector3(0, 0.5, 0), Palette.METAL_DARK)
	box(stove, Vector3(0.7, 0.4, 0.06), Vector3(0, 0.45, 0.42), Palette.METAL)
	_add(stove, _quad(0.5, 0.24), mat(Palette.AMBER_DEEP, 0.6, 0.0, Palette.AMBER, 1.4),
		Vector3(0, 0.45, 0.46))
	cyl(stove, 0.1, 1.6, Vector3(0.3, 1.6, -0.2), Palette.METAL_DARK, Vector3.ZERO, 8)

	# Rug and shelf.
	box(root, Vector3(2.4, 0.02, 1.6), Vector3(0.2, 0.15, 0.6), Palette.CLOTH_PURPLE)
	box(root, Vector3(1.4, 0.08, 0.35), Vector3(half_w - 0.9, 1.5, 0.4), Palette.WOOD_DARK)
	for i in range(3):
		cyl(root, 0.07, 0.22, Vector3(half_w - 1.3 + i * 0.3, 1.65, 0.4), Palette.CLOTH_YELLOW, Vector3.ZERO, 8)

	# Interior lamp.
	var lamp := OmniLight3D.new()
	lamp.name = "InteriorLamp"
	lamp.position = Vector3(0, 2.15, 0)
	lamp.light_color = Color("ffc978")
	lamp.light_energy = 0.0
	lamp.omni_range = 7.5
	lamp.shadow_enabled = false
	lamp.add_to_group("interior_light")
	root.add_child(lamp)
	cyl(root, 0.02, 0.45, Vector3(0, 2.6, 0), Palette.METAL_DARK, Vector3.ZERO, 6)
	var shade := CylinderMesh.new()
	shade.bottom_radius = 0.26
	shade.top_radius = 0.1
	shade.height = 0.26
	shade.radial_segments = 12
	_add(root, shade, mat(Palette.CLOTH_CREAM, 0.8), Vector3(0, 2.42, 0))
	sphere(root, 0.075, Vector3(0, 2.3, 0), Palette.AMBER, Vector3.ONE, 10, 6)


# ---------------------------------------------------------------------------
# Nature
# ---------------------------------------------------------------------------

static func tree(rng: RandomNumberGenerator, scale_mul := 1.0) -> Node3D:
	var root := Node3D.new()
	root.name = "Tree"
	var height := rng.randf_range(2.4, 3.4) * scale_mul
	var trunk_r := rng.randf_range(0.16, 0.24) * scale_mul
	cyl(root, trunk_r, height, Vector3(0, height * 0.5, 0), Palette.WOOD_DARK,
		Vector3.ZERO, 8, trunk_r * 0.65)
	# A couple of roots and branches break the "pole" silhouette.
	for i in range(3):
		var angle := rng.randf() * TAU
		cyl(root, 0.05 * scale_mul, 0.5 * scale_mul,
			Vector3(cos(angle) * 0.2, 0.12, sin(angle) * 0.2), Palette.WOOD_DARK,
			Vector3(70.0, rad_to_deg(angle), 0), 6)
	var canopy_base := height * 0.82
	var blobs := rng.randi_range(3, 5)
	for i in range(blobs):
		var offset := Vector3(rng.randf_range(-0.9, 0.9), rng.randf_range(-0.2, 0.9),
			rng.randf_range(-0.9, 0.9)) * scale_mul
		var radius := rng.randf_range(0.95, 1.5) * scale_mul
		var tone := Palette.FOLIAGE
		if i % 3 == 1:
			tone = Palette.FOLIAGE_LIGHT
		elif i % 3 == 2:
			tone = Palette.FOLIAGE_DARK
		sphere(root, radius, Vector3(offset.x, canopy_base + offset.y, offset.z), tone,
			Vector3(1.0, 0.78, 1.0), 12, 7)
	add_cylinder_collider(root, trunk_r + 0.12, height, Vector3(0, height * 0.5, 0))
	return root


static func pine(rng: RandomNumberGenerator, scale_mul := 1.0) -> Node3D:
	var root := Node3D.new()
	root.name = "Pine"
	var height := rng.randf_range(3.2, 4.6) * scale_mul
	cyl(root, 0.16 * scale_mul, height * 0.55, Vector3(0, height * 0.27, 0), Palette.WOOD_DARK,
		Vector3.ZERO, 8, 0.1)
	for i in range(3):
		var y := height * (0.35 + i * 0.2)
		var radius := (1.25 - i * 0.28) * scale_mul
		var cone := CylinderMesh.new()
		cone.bottom_radius = radius
		cone.top_radius = 0.02
		cone.height = height * 0.42
		cone.radial_segments = 9
		_add(root, cone, mat(Palette.PINE if i % 2 == 0 else Palette.FOLIAGE_DARK),
			Vector3(0, y, 0))
	add_cylinder_collider(root, 0.3, height, Vector3(0, height * 0.5, 0))
	return root


static func bush(rng: RandomNumberGenerator) -> Node3D:
	var root := Node3D.new()
	root.name = "Bush"
	for i in range(3):
		var offset := Vector3(rng.randf_range(-0.35, 0.35), rng.randf_range(0.1, 0.35),
			rng.randf_range(-0.35, 0.35))
		sphere(root, rng.randf_range(0.3, 0.45), offset,
			Palette.FOLIAGE if i % 2 == 0 else Palette.FOLIAGE_LIGHT, Vector3(1, 0.8, 1), 10, 6)
	for i in range(4):
		sphere(root, 0.055, Vector3(rng.randf_range(-0.3, 0.3), rng.randf_range(0.3, 0.55),
			rng.randf_range(-0.3, 0.3)), Palette.BERRY, Vector3.ONE, 8, 4)
	return root


static func rock(rng: RandomNumberGenerator, scale_mul := 1.0) -> Node3D:
	var root := Node3D.new()
	root.name = "Rock"
	var radius := rng.randf_range(0.5, 0.9) * scale_mul
	sphere(root, radius, Vector3(0, radius * 0.45, 0), Palette.STONE,
		Vector3(1.2, 0.72, 1.0), 7, 4)
	sphere(root, radius * 0.55, Vector3(radius * 0.8, radius * 0.25, radius * 0.3), Palette.STONE_DARK,
		Vector3(1.1, 0.7, 1.0), 6, 4)
	add_cylinder_collider(root, radius * 0.9, radius, Vector3(0, radius * 0.4, 0))
	return root


# ---------------------------------------------------------------------------
# Props
# ---------------------------------------------------------------------------

static func fence(length: float) -> Node3D:
	var root := Node3D.new()
	root.name = "Fence"
	var posts := int(maxf(2.0, round(length / 1.6)))
	for i in range(posts + 1):
		var x := -length * 0.5 + length * float(i) / float(posts)
		box(root, Vector3(0.12, 1.1, 0.12), Vector3(x, 0.55, 0), Palette.WOOD_DARK)
	for y in [0.45, 0.85]:
		box(root, Vector3(length, 0.09, 0.07), Vector3(0, y, 0), Palette.WOOD)
	add_box_collider(root, Vector3(length, 1.0, 0.2), Vector3(0, 0.5, 0))
	return root


static func lamp() -> Node3D:
	var root := Node3D.new()
	root.name = "Lamp"
	cyl(root, 0.09, 3.0, Vector3(0, 1.5, 0), Palette.WOOD_DARK, Vector3.ZERO, 8, 0.06)
	box(root, Vector3(0.34, 0.42, 0.34), Vector3(0, 3.1, 0), Palette.METAL_DARK)
	_add(root, _quad(0.26, 0.3), lamp_material(), Vector3(0, 3.1, 0.18))
	_add(root, _quad(0.26, 0.3), lamp_material(), Vector3(0, 3.1, -0.18), Vector3(0, 180, 0))
	prism(root, Vector3(0.46, 0.22, 0.46), Vector3(0, 3.36, 0), Palette.ROOF_DARK)
	var light := OmniLight3D.new()
	light.name = "LampLight"
	light.position = Vector3(0, 3.0, 0)
	light.light_color = Color("ffc978")
	light.light_energy = 0.0
	light.omni_range = 9.0
	light.shadow_enabled = false
	root.add_child(light)
	add_cylinder_collider(root, 0.14, 3.0, Vector3(0, 1.5, 0))
	return root


static func well() -> Node3D:
	var root := Node3D.new()
	root.name = "Well"
	cyl(root, 1.15, 0.9, Vector3(0, 0.45, 0), Palette.STONE, Vector3.ZERO, 14)
	cyl(root, 0.95, 0.1, Vector3(0, 0.92, 0), Palette.WATER, Vector3.ZERO, 14)
	for side in [-1.0, 1.0]:
		box(root, Vector3(0.14, 2.0, 0.14), Vector3(side * 0.95, 1.0, 0), Palette.WOOD_DARK)
	prism(root, Vector3(2.6, 0.7, 1.4), Vector3(0, 2.2, 0), Palette.ROOF)
	cyl(root, 0.07, 1.8, Vector3(0, 1.9, 0), Palette.WOOD, Vector3(0, 0, 90), 8)
	cyl(root, 0.02, 0.9, Vector3(0, 1.45, 0), Palette.WOOD_DARK, Vector3.ZERO, 4)
	cyl(root, 0.18, 0.28, Vector3(0, 1.0, 0), Palette.WOOD, Vector3.ZERO, 10)
	add_cylinder_collider(root, 1.2, 1.0, Vector3(0, 0.5, 0))
	return root


static func crate(size := 0.8) -> Node3D:
	var root := Node3D.new()
	root.name = "Crate"
	box(root, Vector3(size, size, size), Vector3(0, size * 0.5, 0), Palette.WOOD)
	box(root, Vector3(size + 0.02, 0.08, 0.08), Vector3(0, size * 0.8, size * 0.5), Palette.WOOD_DARK)
	box(root, Vector3(size + 0.02, 0.08, 0.08), Vector3(0, size * 0.2, size * 0.5), Palette.WOOD_DARK)
	box(root, Vector3(0.08, size + 0.02, 0.08), Vector3(size * 0.5, size * 0.5, size * 0.5), Palette.WOOD_DARK)
	add_box_collider(root, Vector3(size, size, size), Vector3(0, size * 0.5, 0))
	return root


static func barrel() -> Node3D:
	var root := Node3D.new()
	root.name = "Barrel"
	cyl(root, 0.34, 0.9, Vector3(0, 0.45, 0), Palette.WOOD, Vector3.ZERO, 12, 0.3)
	cyl(root, 0.36, 0.08, Vector3(0, 0.25, 0), Palette.METAL_DARK, Vector3.ZERO, 12)
	cyl(root, 0.36, 0.08, Vector3(0, 0.68, 0), Palette.METAL_DARK, Vector3.ZERO, 12)
	add_cylinder_collider(root, 0.36, 0.9, Vector3(0, 0.45, 0))
	return root


static func bench() -> Node3D:
	var root := Node3D.new()
	root.name = "Bench"
	box(root, Vector3(1.8, 0.1, 0.5), Vector3(0, 0.45, 0), Palette.PLANK)
	box(root, Vector3(1.8, 0.5, 0.08), Vector3(0, 0.75, -0.22), Palette.WOOD)
	for side in [-1.0, 1.0]:
		box(root, Vector3(0.1, 0.45, 0.45), Vector3(side * 0.75, 0.22, 0), Palette.WOOD_DARK)
	add_box_collider(root, Vector3(1.8, 0.5, 0.5), Vector3(0, 0.3, 0))
	return root


static func sign(text: String, color := Palette.WOOD) -> Node3D:
	var root := Node3D.new()
	root.name = "Sign"
	for side in [-1.0, 1.0]:
		cyl(root, 0.07, 2.2, Vector3(side * 0.7, 1.1, 0), Palette.WOOD_DARK, Vector3.ZERO, 6)
	box(root, Vector3(1.9, 0.7, 0.1), Vector3(0, 1.85, 0), color)
	var label := Label3D.new()
	label.text = text
	label.font_size = 64
	label.pixel_size = 0.0045
	label.modulate = Color("f4ead6")
	label.outline_size = 8
	label.outline_modulate = Color(0.08, 0.1, 0.1, 0.9)
	label.position = Vector3(0, 1.85, 0.07)
	label.no_depth_test = false
	root.add_child(label)
	add_box_collider(root, Vector3(1.9, 0.7, 0.2), Vector3(0, 1.85, 0))
	return root


static func scarecrow() -> Node3D:
	var root := Node3D.new()
	root.name = "Scarecrow"
	cyl(root, 0.08, 2.0, Vector3(0, 1.0, 0), Palette.WOOD_DARK, Vector3.ZERO, 6)
	box(root, Vector3(1.5, 0.1, 0.1), Vector3(0, 1.55, 0), Palette.WOOD_DARK)
	box(root, Vector3(0.6, 0.8, 0.3), Vector3(0, 1.35, 0), Palette.CLOTH_RED)
	sphere(root, 0.22, Vector3(0, 1.9, 0), Palette.CLOTH_CREAM, Vector3.ONE, 10, 6)
	cyl(root, 0.3, 0.06, Vector3(0, 2.06, 0), Palette.CLOTH_YELLOW, Vector3.ZERO, 10)
	cyl(root, 0.18, 0.16, Vector3(0, 2.14, 0), Palette.CLOTH_YELLOW, Vector3.ZERO, 10)
	add_cylinder_collider(root, 0.2, 2.0, Vector3(0, 1.0, 0))
	return root


static func car_wreck() -> Node3D:
	var root := Node3D.new()
	root.name = "CarWreck"
	box(root, Vector3(3.6, 0.7, 1.7), Vector3(0, 0.55, 0), Palette.RUST)
	box(root, Vector3(1.9, 0.6, 1.55), Vector3(-0.2, 1.15, 0), Palette.RUST)
	box(root, Vector3(1.7, 0.4, 1.45), Vector3(-0.2, 1.2, 0), Palette.METAL_DARK)
	for side in [-1.0, 1.0]:
		for front in [-1.0, 1.0]:
			cyl(root, 0.34, 0.24, Vector3(front * 1.2, 0.34, side * 0.82), Palette.METAL_DARK,
				Vector3(90, 0, 0), 10)
	box(root, Vector3(0.9, 0.1, 1.6), Vector3(1.4, 0.95, 0), Palette.RUST)
	add_box_collider(root, Vector3(3.6, 1.2, 1.8), Vector3(0, 0.6, 0))
	return root


static func sandbags() -> Node3D:
	var root := Node3D.new()
	root.name = "Sandbags"
	for row in range(2):
		for i in range(4):
			var offset := 0.0 if row == 0 else 0.35
			box(root, Vector3(0.7, 0.28, 0.4), Vector3(-1.05 + i * 0.7 + offset, 0.16 + row * 0.28, 0),
				Palette.DIRT_DARK, Vector3(0, 0, 0))
	add_box_collider(root, Vector3(3.0, 0.7, 0.6), Vector3(0, 0.35, 0))
	return root


static func barricade() -> Node3D:
	var root := Node3D.new()
	root.name = "Barricade"
	for i in range(3):
		box(root, Vector3(2.6, 0.18, 0.12), Vector3(0, 0.5 + i * 0.35, 0),
			Palette.WOOD, Vector3(0, 0, 8.0 * (1 if i % 2 == 0 else -1)))
	for side in [-1.0, 1.0]:
		box(root, Vector3(0.14, 1.5, 0.14), Vector3(side * 1.2, 0.75, 0), Palette.WOOD_DARK)
	add_box_collider(root, Vector3(2.8, 1.4, 0.5), Vector3(0, 0.7, 0))
	return root


static func radio() -> Node3D:
	var root := Node3D.new()
	root.name = "Radio"
	box(root, Vector3(0.5, 0.32, 0.24), Vector3(0, 0.16, 0), Palette.WOOD_DARK)
	box(root, Vector3(0.36, 0.2, 0.02), Vector3(0, 0.18, 0.13), Palette.METAL)
	_add(root, _quad(0.12, 0.12), mat(Palette.AMBER, 0.5, 0.0, Palette.AMBER, 0.8),
		Vector3(0.1, 0.18, 0.145))
	cyl(root, 0.012, 0.5, Vector3(-0.18, 0.55, 0), Palette.METAL, Vector3(0, 0, 18), 4)
	return root


static func notice_board() -> Node3D:
	var root := Node3D.new()
	root.name = "NoticeBoard"
	for side in [-1.0, 1.0]:
		cyl(root, 0.08, 2.0, Vector3(side * 0.9, 1.0, 0), Palette.WOOD_DARK, Vector3.ZERO, 6)
	box(root, Vector3(1.7, 0.95, 0.1), Vector3(0, 1.5, 0), Palette.WOOD)
	for i in range(3):
		box(root, Vector3(0.34, 0.42, 0.02), Vector3(-0.46 + i * 0.46, 1.55, 0.07), Color("d6c8ab"))
	prism(root, Vector3(2.3, 0.3, 0.5), Vector3(0, 2.15, 0), Palette.ROOF_DARK)
	add_box_collider(root, Vector3(2.0, 1.1, 0.2), Vector3(0, 1.55, 0))
	return root


static func clothesline(length := 4.0) -> Node3D:
	var root := Node3D.new()
	root.name = "Clothesline"
	for side in [-1.0, 1.0]:
		cyl(root, 0.06, 2.0, Vector3(side * length * 0.5, 1.0, 0), Palette.WOOD_DARK, Vector3.ZERO, 6)
	box(root, Vector3(length, 0.02, 0.02), Vector3(0, 1.9, 0), Palette.CLOTH_CREAM)
	for i in range(3):
		box(root, Vector3(0.5, 0.6, 0.02), Vector3(-length * 0.3 + i * 1.1, 1.55, 0),
			[Palette.CLOTH_BLUE, Palette.CLOTH_CREAM, Palette.CLOTH_RED][i])
	return root


static func log_pile() -> Node3D:
	var root := Node3D.new()
	root.name = "LogPile"
	for i in range(4):
		cyl(root, 0.16, 1.2, Vector3(-0.5 + i * 0.33, 0.16, 0), Palette.WOOD,
			Vector3(0, 0, 90), 8)
	for i in range(3):
		cyl(root, 0.16, 1.2, Vector3(-0.33 + i * 0.33, 0.45, 0), Palette.WOOD_LIGHT,
			Vector3(0, 0, 90), 8)
	add_box_collider(root, Vector3(1.4, 0.7, 0.4), Vector3(0, 0.35, 0))
	return root


static func planter() -> Node3D:
	var root := Node3D.new()
	root.name = "Planter"
	box(root, Vector3(1.2, 0.4, 0.5), Vector3(0, 0.2, 0), Palette.WOOD_DARK)
	box(root, Vector3(1.1, 0.08, 0.4), Vector3(0, 0.42, 0), Palette.DIRT_DARK)
	for i in range(3):
		sphere(root, 0.14, Vector3(-0.35 + i * 0.35, 0.52, 0), Palette.FOLIAGE_LIGHT,
			Vector3(1, 0.8, 1), 8, 5)
	return root


# ---------------------------------------------------------------------------
# Characters
# ---------------------------------------------------------------------------

## Builds a stylized humanoid with pivots for procedural animation.
## Returns a dictionary with the rig references.
static func character(opts: Dictionary) -> Dictionary:
	var skin: Color = opts.get("skin", Palette.SKIN)
	var hair: Color = opts.get("hair", Palette.HAIR)
	var shirt: Color = opts.get("shirt", Palette.CLOTH_BLUE)
	var pants: Color = opts.get("pants", Palette.WOOD_DARK)
	var boots: Color = opts.get("boots", Palette.WOOD_DARK)
	var accent: Color = opts.get("accent", Palette.CLOTH_YELLOW)
	var hat: bool = opts.get("hat", false)
	var apron: bool = opts.get("apron", false)
	var backpack: bool = opts.get("backpack", false)
	var scale_mul: float = opts.get("scale", 1.0)

	var root := Node3D.new()
	root.name = "Character"
	root.scale = Vector3.ONE * scale_mul

	var body := Node3D.new()
	body.name = "Body"
	root.add_child(body)

	# Legs pivot at the hips.
	var leg_l := Node3D.new()
	leg_l.name = "LegL"
	leg_l.position = Vector3(-0.11, 0.88, 0)
	body.add_child(leg_l)
	var leg_r := Node3D.new()
	leg_r.name = "LegR"
	leg_r.position = Vector3(0.11, 0.88, 0)
	body.add_child(leg_r)
	for leg in [leg_l, leg_r]:
		# Hip and knee joints keep the limbs visibly linked to the body.
		sphere(leg, 0.105, Vector3.ZERO, pants, Vector3.ONE, 10, 6)
		sphere(leg, 0.085, Vector3(0, -0.5, 0), pants, Vector3.ONE, 10, 6)
		capsule(leg, 0.085, 0.5, Vector3(0, -0.24, 0), pants)
		capsule(leg, 0.075, 0.42, Vector3(0, -0.62, 0), pants)
		box(leg, Vector3(0.16, 0.12, 0.28), Vector3(0, -0.84, 0.05), boots)

	# Torso.
	capsule(body, 0.2, 0.62, Vector3(0, 1.2, 0), shirt)
	box(body, Vector3(0.36, 0.1, 0.24), Vector3(0, 0.94, 0), Palette.WOOD_DARK)
	box(body, Vector3(0.1, 0.1, 0.02), Vector3(0, 0.94, 0.13), accent)
	# Collar and shoulder detail.
	box(body, Vector3(0.3, 0.06, 0.22), Vector3(0, 1.46, 0), accent)

	# Arms pivot at the shoulders.
	var arm_l := Node3D.new()
	arm_l.name = "ArmL"
	arm_l.position = Vector3(-0.24, 1.42, 0)
	body.add_child(arm_l)
	var arm_r := Node3D.new()
	arm_r.name = "ArmR"
	arm_r.position = Vector3(0.24, 1.42, 0)
	body.add_child(arm_r)
	# Neck joint links head to torso.
	sphere(body, 0.085, Vector3(0, 1.5, 0), skin, Vector3.ONE, 10, 6)
	for arm in [arm_l, arm_r]:
		# Shoulder and elbow joints keep the arms attached through the swing.
		sphere(arm, 0.095, Vector3.ZERO, shirt, Vector3.ONE, 10, 6)
		sphere(arm, 0.07, Vector3(0, -0.32, 0), skin, Vector3.ONE, 10, 6)
		capsule(arm, 0.07, 0.34, Vector3(0, -0.16, 0), shirt)
		capsule(arm, 0.06, 0.3, Vector3(0, -0.46, 0), skin)
		sphere(arm, 0.075, Vector3(0, -0.62, 0), skin, Vector3.ONE, 8, 5)

	# Head.
	var head := Node3D.new()
	head.name = "Head"
	head.position = Vector3(0, 1.56, 0)
	body.add_child(head)
	sphere(head, 0.135, Vector3(0, 0.1, 0), skin, Vector3(0.92, 1.05, 0.95), 14, 8)
	sphere(head, 0.145, Vector3(0, 0.15, -0.02), hair, Vector3(1.0, 0.85, 1.0), 14, 8)
	box(head, Vector3(0.24, 0.1, 0.2), Vector3(0, 0.2, -0.03), hair)
	for side in [-1.0, 1.0]:
		sphere(head, 0.018, Vector3(side * 0.05, 0.11, 0.115), Palette.HAIR, Vector3.ONE, 6, 4)
	sphere(head, 0.02, Vector3(0, 0.06, 0.13), skin, Vector3.ONE, 6, 4)
	if hat:
		cyl(head, 0.2, 0.03, Vector3(0, 0.22, 0), Palette.CLOTH_YELLOW, Vector3.ZERO, 12)
		cyl(head, 0.12, 0.14, Vector3(0, 0.29, 0), Palette.CLOTH_YELLOW, Vector3.ZERO, 12)
	if apron:
		box(body, Vector3(0.34, 0.5, 0.02), Vector3(0, 1.1, 0.19), Palette.CLOTH_CREAM)
	if backpack:
		box(body, Vector3(0.3, 0.36, 0.16), Vector3(0, 1.22, -0.22), Palette.WOOD_DARK)
		box(body, Vector3(0.26, 0.08, 0.18), Vector3(0, 1.4, -0.22), Palette.WOOD)

	return {
		"root": root,
		"body": body,
		"head": head,
		"arm_l": arm_l,
		"arm_r": arm_r,
		"leg_l": leg_l,
		"leg_r": leg_r,
	}


## A stylized axe: haft along +Y with the blade forward at the top.
## The head box is offset toward the blade side so the profile reads as
## an axe instead of a plain square block (BUG-013).
static func axe_tool() -> Node3D:
	var root := Node3D.new()
	root.name = "AxeTool"
	cyl(root, 0.022, 0.55, Vector3(0, 0.1, 0), Palette.WOOD_DARK, Vector3.ZERO, 8)
	box(root, Vector3(0.16, 0.18, 0.04), Vector3(0.07, 0.35, 0), Palette.METAL)
	box(root, Vector3(0.05, 0.2, 0.05), Vector3(0, 0.35, 0), Palette.METAL_DARK)
	return root


static func pickaxe_tool() -> Node3D:
	var root := Node3D.new()
	root.name = "PickaxeTool"
	cyl(root, 0.022, 0.55, Vector3(0, 0.1, 0), Palette.WOOD_DARK, Vector3.ZERO, 8)
	cyl(root, 0.018, 0.42, Vector3(0.08, 0.36, 0), Palette.METAL, Vector3(0, 0, 68), 8)
	cyl(root, 0.018, 0.42, Vector3(-0.08, 0.36, 0), Palette.METAL, Vector3(0, 0, -68), 8)
	return root


## The Farfalho in 3D: a round mossy body, leaf ears, a glowing seed core.
static func creature() -> Dictionary:
	var root := Node3D.new()
	root.name = "Farfalho"

	var body := Node3D.new()
	body.name = "Body"
	root.add_child(body)

	sphere(body, 0.34, Vector3(0, 0.36, 0), Palette.FOLIAGE_LIGHT, Vector3(1.0, 0.88, 0.95), 16, 9)
	sphere(body, 0.26, Vector3(0, 0.3, 0.14), Color("c9d9a0"), Vector3(1.0, 0.8, 0.7), 14, 8)
	# Leaf ears.
	for side in [-1.0, 1.0]:
		var ear := sphere(body, 0.16, Vector3(side * 0.2, 0.68, -0.02), Palette.FOLIAGE,
			Vector3(0.55, 1.5, 0.35), 10, 6)
		ear.rotation_degrees = Vector3(0, 0, side * -22.0)
	# Eyes.
	for side in [-1.0, 1.0]:
		sphere(body, 0.055, Vector3(side * 0.12, 0.44, 0.29), Color("152019"), Vector3.ONE, 10, 6)
		sphere(body, 0.018, Vector3(side * 0.12 + 0.015, 0.46, 0.335), Color("ffe6a8"), Vector3.ONE, 6, 4)
	# Glowing core.
	var core := sphere(body, 0.085, Vector3(0, 0.33, 0.28), Palette.AMBER,
		Vector3.ONE, 12, 7)
	core.material_override = mat(Palette.AMBER, 0.4, 0.0, Palette.AMBER, 2.2)
	var light := OmniLight3D.new()
	light.name = "CoreLight"
	light.position = Vector3(0, 0.34, 0.3)
	light.light_color = Color("ffc978")
	light.light_energy = 0.7
	light.omni_range = 2.6
	light.shadow_enabled = false
	body.add_child(light)
	# Feet.
	for side in [-1.0, 1.0]:
		capsule(body, 0.07, 0.16, Vector3(side * 0.16, 0.07, 0.02), Palette.WOOD_LIGHT,
			Vector3(0, 0, 90))
	# Tail.
	sphere(body, 0.1, Vector3(0, 0.3, -0.32), Palette.FOLIAGE, Vector3(1, 0.9, 1), 8, 5)

	return {"root": root, "body": body, "core": core, "light": light}
