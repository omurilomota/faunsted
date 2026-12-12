class_name Terrain
extends Node3D
## Procedural terrain: a flat clearing for the village, gentle hills and a
## forest ridge to the north. Vertex colours paint grass, dirt paths, the stone
## plaza and rocky slopes; a MultiMesh scatter adds grass and flowers.

const SIZE := 180.0
## Invisible perimeter walls sit just inside the mesh edge (half = 90 m),
## well outside the playable scatter (\u00b162 m), so the player can never
## walk off the end of the heightmap.
const PERIMETER := 88.0
const KILL_Y := -8.0
## One metre per cell: HeightMapShape3D has no cell size, so the collision grid
## must match the visual grid exactly or the player floats or sinks.
const CELLS := 180

var noise := FastNoiseLite.new()
var detail := FastNoiseLite.new()
var _grass_mesh: ArrayMesh
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	noise.seed = 7412
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX
	noise.frequency = 0.018
	noise.fractal_octaves = 3
	detail.seed = 991
	detail.noise_type = FastNoiseLite.TYPE_SIMPLEX
	detail.frequency = 0.06
	detail.fractal_octaves = 2
	_rng.seed = 3311
	_build_mesh()
	_scatter_grass()
	_scatter_flowers()


func height_at(x: float, z: float) -> float:
	var d := Vector2(x, z).length()
	var flat := smoothstep(24.0, 46.0, d)
	var h := (noise.get_noise_2d(x, z) * 2.6 + detail.get_noise_2d(x, z) * 0.7) * flat
	# Forest ridge to the north, so the tree line reads as a wall of hills.
	var ridge := smoothstep(26.0, 62.0, -z)
	h += ridge * (2.2 + noise.get_noise_2d(x * 1.7, z * 1.7) * 1.4)
	# A shallow dip where the creature den sits.
	var den := Vector2(x - VillageLayout.DEN.x, z - VillageLayout.DEN.z).length()
	h -= (1.0 - smoothstep(3.0, 9.0, den)) * 0.6
	return h


func normal_at(x: float, z: float) -> Vector3:
	var e := 0.6
	var hl := height_at(x - e, z)
	var hr := height_at(x + e, z)
	var hd := height_at(x, z - e)
	var hu := height_at(x, z + e)
	return Vector3(hl - hr, 2.0 * e, hd - hu).normalized()


func color_at(x: float, z: float, y: float) -> Color:
	var p := Vector2(x, z)
	# Quantized variation (2 m patches) reads as faceted low-poly instead of
	# one smooth plastic sheet; the second octave adds fine speckle.
	var qx := floorf(x / 2.0) * 2.0
	var qz := floorf(z / 2.0) * 2.0
	var variation := noise.get_noise_2d(qx * 2.5, qz * 2.5) * 0.5 + 0.5
	var color := Palette.GRASS.lerp(Palette.GRASS_DARK, variation)
	color = color.lerp(Palette.GRASS_DRY, clampf(detail.get_noise_2d(x * 3.0, z * 3.0) * 0.5 + 0.25, 0.0, 0.45))
	var speckle := detail.get_noise_2d(x * 9.0, z * 9.0) * 0.07
	color = color.lerp(Color(color.r + speckle, color.g + speckle, color.b + speckle), 0.55)
	var path_d := VillageLayout.path_distance(p)
	if path_d < 2.6:
		var blend := 1.0 - smoothstep(1.5, 2.6, path_d)
		color = color.lerp(Palette.DIRT, blend * 0.92)
	var plaza_d := VillageLayout.plaza_distance(p)
	if plaza_d < 8.5:
		var blend := 1.0 - smoothstep(6.5, 8.5, plaza_d)
		color = color.lerp(Palette.DIRT_DARK, blend * 0.85)
	if y > 2.0:
		color = color.lerp(Palette.STONE, clampf((y - 2.0) * 0.18, 0.0, 0.5))
	if VillageLayout.FARM_RECT.grow(0.5).has_point(p):
		color = color.lerp(Palette.DIRT_DARK, 0.75)
	return color


func _build_mesh() -> void:
	var step := SIZE / float(CELLS)
	var verts := PackedVector3Array()
	var normals := PackedVector3Array()
	var colors := PackedColorArray()
	var indices := PackedInt32Array()
	verts.resize((CELLS + 1) * (CELLS + 1))
	normals.resize(verts.size())
	colors.resize(verts.size())
	for iz in range(CELLS + 1):
		for ix in range(CELLS + 1):
			var x := -SIZE * 0.5 + float(ix) * step
			var z := -SIZE * 0.5 + float(iz) * step
			var y := height_at(x, z)
			var index := iz * (CELLS + 1) + ix
			verts[index] = Vector3(x, y, z)
			normals[index] = normal_at(x, z)
			colors[index] = color_at(x, z, y)
	for iz in range(CELLS):
		for ix in range(CELLS):
			var i := iz * (CELLS + 1) + ix
			indices.append(i)
			indices.append(i + CELLS + 1)
			indices.append(i + 1)
			indices.append(i + 1)
			indices.append(i + CELLS + 1)
			indices.append(i + CELLS + 2)

	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_COLOR] = colors
	arrays[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)

	var material := StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	material.vertex_color_is_srgb = true
	material.roughness = 0.95
	material.metallic = 0.0
	material.metallic_specular = 0.18
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	var instance := MeshInstance3D.new()
	instance.name = "Ground"
	instance.mesh = mesh
	instance.material_override = material
	# The ground receives shadows but must not cast them: a 100x100 m terrain
	# casting into its own shadow map is pure acne.
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(instance)

	var body := StaticBody3D.new()
	body.name = "GroundBody"
	body.collision_layer = 1
	body.collision_mask = 0
	var shape := CollisionShape3D.new()
	var heightmap := HeightMapShape3D.new()
	heightmap.map_width = CELLS + 1
	heightmap.map_depth = CELLS + 1
	var data := PackedFloat32Array()
	data.resize((CELLS + 1) * (CELLS + 1))
	for iz in range(CELLS + 1):
		for ix in range(CELLS + 1):
			data[iz * (CELLS + 1) + ix] = height_at(-SIZE * 0.5 + float(ix) * step, -SIZE * 0.5 + float(iz) * step)
	heightmap.map_data = data
	shape.shape = heightmap
	shape.position = Vector3(0, 0, 0)
	body.add_child(shape)
	add_child(body)
	_build_perimeter(body)


## Four invisible walls on the terrain body (layer 1, mask 0), from
## y=-2 to y=10 m: tall enough for the northern ridge, and the corners
## overlap so there is no diagonal gap at +/-88 m.
func _build_perimeter(world_body: StaticBody3D) -> void:
	var span := PERIMETER * 2.0 + 2.0
	for side in [-1.0, 1.0]:
		var north_south := CollisionShape3D.new()
		var ns_box := BoxShape3D.new()
		ns_box.size = Vector3(span, 12.0, 1.0)
		north_south.shape = ns_box
		north_south.position = Vector3(0, 4.0, side * PERIMETER)
		north_south.name = "PerimeterNS"
		world_body.add_child(north_south)
		var east_west := CollisionShape3D.new()
		var ew_box := BoxShape3D.new()
		ew_box.size = Vector3(1.0, 12.0, span)
		east_west.shape = ew_box
		east_west.position = Vector3(side * PERIMETER, 4.0, 0)
		east_west.name = "PerimeterEW"
		world_body.add_child(east_west)


func _tuft_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var blade := BoxMesh.new()
	blade.size = Vector3(0.032, 0.22, 0.032)
	for i in range(4):
		var basis := Basis(Vector3.UP, float(i) * TAU / 4.0 + 0.3)
		basis = basis * Basis(Vector3.RIGHT, deg_to_rad(14.0 + float(i) * 3.0))
		st.append_from(blade, 0, Transform3D(basis, Vector3(0, 0.13, 0)))
	return st.commit()


func _scatter_grass() -> void:
	var mesh := _tuft_mesh()
	var multimesh := MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_colors = true
	multimesh.mesh = mesh
	var transforms: Array[Transform3D] = []
	var colors: Array[Color] = []
	var attempts := 0
	while transforms.size() < 7200 and attempts < 42000:
		attempts += 1
		var x := _rng.randf_range(-58.0, 58.0)
		var z := _rng.randf_range(-58.0, 58.0)
		if not VillageLayout.is_clear(x, z, 0.4):
			continue
		if _rng.randf() < 0.35:
			continue
		var y := height_at(x, z)
		var scale := _rng.randf_range(0.75, 1.35)
		var basis := Basis(Vector3.UP, _rng.randf() * TAU).scaled(Vector3(scale, scale, scale))
		transforms.append(Transform3D(basis, Vector3(x, y, z)))
		var tone := Palette.GRASS.lerp(Palette.GRASS_DRY, _rng.randf())
		colors.append(tone.lightened(_rng.randf_range(0.0, 0.08)))
	multimesh.instance_count = transforms.size()
	for i in range(transforms.size()):
		multimesh.set_instance_transform(i, transforms[i])
		multimesh.set_instance_color(i, colors[i])
	var material := StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	material.vertex_color_is_srgb = true
	material.roughness = 1.0
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	var instance := MultiMeshInstance3D.new()
	instance.name = "Grass"
	instance.multimesh = multimesh
	instance.material_override = material
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	instance.visibility_range_end = 80.0
	add_child(instance)


func _scatter_flowers() -> void:
	var mesh := SphereMesh.new()
	mesh.radius = 0.055
	mesh.height = 0.11
	mesh.radial_segments = 6
	mesh.rings = 3
	var multimesh := MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_colors = true
	multimesh.mesh = mesh
	var palette := [Color("e2d6bd"), Color("c9a04a"), Color("b5533f"), Color("8a7ab5")]
	var transforms: Array[Transform3D] = []
	var colors: Array[Color] = []
	var attempts := 0
	while transforms.size() < 420 and attempts < 6000:
		attempts += 1
		var x := _rng.randf_range(-40.0, 40.0)
		var z := _rng.randf_range(-40.0, 40.0)
		if not VillageLayout.is_clear(x, z, 0.2):
			continue
		transforms.append(Transform3D(Basis(), Vector3(x, height_at(x, z) + 0.18, z)))
		colors.append(palette[_rng.randi() % palette.size()])
	multimesh.instance_count = transforms.size()
	for i in range(transforms.size()):
		multimesh.set_instance_transform(i, transforms[i])
		multimesh.set_instance_color(i, colors[i])
	var material := StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	material.vertex_color_is_srgb = true
	material.roughness = 0.8
	var instance := MultiMeshInstance3D.new()
	instance.name = "Flowers"
	instance.multimesh = multimesh
	instance.material_override = material
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(instance)
