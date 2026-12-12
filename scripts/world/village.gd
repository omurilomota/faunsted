class_name VillageWorld
extends Node3D
## Builds the village: terrain, houses, props, nature, villagers, the creature
## and every interactable. The layout is authored in VillageLayout; this node
## turns that data into a place.

var terrain: Terrain
var player: Player3D
var creature: Farfalho
var villagers: Array[Villager] = []
var houses: Array[Node3D] = []
var barricade: Node3D
var closed_sign: Node3D
var crisis_props: Array[Node3D] = []
var day_night: DayNight

var _rng := RandomNumberGenerator.new()
var _inside_house := ""
var _generated: Node3D


func _add_generated(node: Node) -> void:
	# Terrain/buildings/nature are generated at runtime; they live under the
	# authored `Generated` container when village.tscn provides one.
	(_generated if _generated != null else self).add_child(node)


func _ready() -> void:
	_generated = get_node_or_null("Generated") as Node3D
	_rng.seed = 8821
	_build_terrain()
	_build_buildings()
	_build_plaza()
	_build_props()
	_build_nature()
	_build_interactables()
	_build_villagers()
	_build_creature()
	_build_crisis_props()
	Village.state_changed.connect(_on_state_changed)
	Bus.player_spawned.connect(_on_player_spawned)


func _on_player_spawned(node: Node3D) -> void:
	player = node as Player3D


func _build_terrain() -> void:
	# Prefer the authored Terrain node in village.tscn; generate as fallback.
	terrain = get_node_or_null("Generated/Terrain") as Terrain
	if terrain == null:
		terrain = Terrain.new()
		terrain.name = "Terrain"
		_add_generated(terrain)


func _build_buildings() -> void:
	for entry in VillageLayout.BUILDINGS:
		var pos: Vector3 = entry["pos"]
		var kind := str(entry["kind"])
		var house: Node3D
		if kind == "home":
			house = _build_cabin(entry)
		else:
			house = ModelKit.house({
				"width": entry["width"],
				"depth": entry["depth"],
				"kind": entry["kind"],
				"wall_color": Color(str(entry["wall"])),
				"roof_color": Color(str(entry["roof"])),
				"porch": kind != "simple",
			})
		house.name = str(entry["id"])
		house.position = Vector3(pos.x, terrain.height_at(pos.x, pos.z), pos.z)
		house.rotation_degrees.y = float(entry["rot"])
		_add_generated(house)
		houses.append(house)


## The player's cabin is authored in Blender and exported as two nodes
## (CabinShell, CabinRoof) so the cutaway still hides only the roof. The
## interior uses the same furniture kit as the other buildings.
func _build_cabin(entry: Dictionary) -> Node3D:
	var width: float = entry["width"]
	var depth: float = entry["depth"]
	var height := 2.7
	var root := AssetLibrary.cabin()

	var furniture := Node3D.new()
	furniture.name = "Furniture"
	root.add_child(furniture)
	ModelKit._furnish(furniture, width, depth)

	var door_width := 1.25
	var side_width := (width - door_width) * 0.5
	ModelKit.add_box_collider(root, Vector3(width, height, 0.18),
		Vector3(0, height * 0.5, -depth * 0.5))
	ModelKit.add_box_collider(root, Vector3(0.18, height, depth),
		Vector3(-width * 0.5, height * 0.5, 0))
	ModelKit.add_box_collider(root, Vector3(0.18, height, depth),
		Vector3(width * 0.5, height * 0.5, 0))
	ModelKit.add_box_collider(root, Vector3(side_width, height, 0.18),
		Vector3(-(door_width * 0.5 + side_width * 0.5), height * 0.5, depth * 0.5))
	ModelKit.add_box_collider(root, Vector3(side_width, height, 0.18),
		Vector3(door_width * 0.5 + side_width * 0.5, height * 0.5, depth * 0.5))

	# The first tool from the Blender set, leaning by the porch.
	var axe := AssetLibrary.axe()
	axe.position = Vector3(2.35, 0.14, depth * 0.5 + 0.14)
	axe.rotation_degrees = Vector3(0, 18, 0)
	root.add_child(axe)

	root.set_meta("roof", root.find_child("CabinRoof", true, false))
	root.set_meta("interior", Rect2(-width * 0.5 + 0.35, -depth * 0.5 + 0.35,
		width - 0.7, depth - 0.7))
	root.set_meta("door_local", Vector3(0, 0, depth * 0.5))
	return root


func _build_plaza() -> void:
	var well := AssetLibrary.well()
	well.position = VillageLayout.WELL
	_add_generated(well)

	# Paved ring around the well: the plaza needs a built centre, not just dirt.
	for i in range(14):
		var angle := float(i) / 14.0 * TAU
		var slab := ModelKit.box(null, Vector3(1.55, 0.1, 0.95), Vector3.ZERO, Palette.PAVE)
		slab.position = Vector3(cos(angle) * 3.3, 0.05, sin(angle) * 3.3)
		slab.rotation_degrees.y = -rad_to_deg(angle) + 90.0
		slab.position.y = 0.06 + (0.02 if i % 2 == 0 else 0.0)
		_add_generated(slab)
	var rim := ModelKit.cyl(null, 1.5, 0.16, Vector3.ZERO, Palette.STONE_DARK, Vector3.ZERO, 16)
	rim.name = "WellRim"
	_add_generated(rim)
	var well_use := WellInteractable.new()
	well_use.name = "WellUse"
	well_use.position = Vector3(0, 1.0, 0)
	well.add_child(well_use)

	var notice := AssetLibrary.notice_board()
	notice.position = VillageLayout.NOTICE
	notice.rotation_degrees.y = -35.0
	_add_generated(notice)
	var notice_use := NoticeInteractable.new()
	notice_use.name = "NoticeUse"
	notice_use.position = Vector3(0, 1.5, 0.4)
	notice.add_child(notice_use)

	# Radio on a small table, where the village hears the outside world.
	var table := Node3D.new()
	table.position = Vector3(3.4, 0, 6.4)
	_add_generated(table)
	ModelKit.box(table, Vector3(1.0, 0.08, 0.7), Vector3(0, 0.8, 0), Palette.PLANK)
	for corner in [Vector3(-0.4, 0, -0.25), Vector3(0.4, 0, -0.25), Vector3(-0.4, 0, 0.25), Vector3(0.4, 0, 0.25)]:
		ModelKit.box(table, Vector3(0.07, 0.8, 0.07), Vector3(corner.x, 0.4, corner.z), Palette.WOOD_DARK)
	var radio := ModelKit.radio()
	radio.position = Vector3(0, 0.84, 0)
	table.add_child(radio)
	var radio_use := RadioInteractable.new()
	radio_use.name = "RadioUse"
	radio_use.position = Vector3(0, 1.1, 0)
	radio.add_child(radio_use)

	# Benches around the plaza.
	for spot in [Vector3(-4.5, 0, 3.5), Vector3(4.2, 0, -3.2), Vector3(-3.6, 0, -4.4)]:
		var bench := AssetLibrary.bench()
		bench.position = spot
		bench.rotation_degrees.y = rad_to_deg(atan2(-spot.x, -spot.z))
		_add_generated(bench)

	# Lamps: the plaza and the forest path.
	for spot in [Vector3(-6.5, 0, 4.5), Vector3(6.5, 0, 4.5), Vector3(-6.5, 0, -4.5), Vector3(6.5, 0, -4.5),
			Vector3(2.6, 0, -14.0), Vector3(-2.6, 0, -24.0)]:
		var lamp := AssetLibrary.lamp_post()
		lamp.position = Vector3(spot.x, terrain.height_at(spot.x, spot.z), spot.z)
		_add_generated(lamp)
		for child in lamp.get_children():
			if child is OmniLight3D:
				child.add_to_group("lamp_light")

	# A few crates and barrels give the plaza a working, lived-in feel.
	for spot in [Vector3(7.5, 0, 6.0), Vector3(8.2, 0, 6.6), Vector3(-7.0, 0, 6.2)]:
		var crate := ModelKit.crate(0.7)
		crate.position = Vector3(spot.x, terrain.height_at(spot.x, spot.z), spot.z)
		crate.rotation_degrees.y = _rng.randf_range(0, 40)
		_add_generated(crate)


func _build_props() -> void:
	# Player house: clothesline, planters, log pile in the yard.
	var house := _house("player_house")
	if house != null:
		var clothes := ModelKit.clothesline(3.4)
		clothes.position = house.to_global(Vector3(4.6, 0, 1.2))
		clothes.rotation_degrees.y = 90.0
		_add_generated(clothes)
		for offset in [Vector3(-4.2, 0, 2.6), Vector3(-4.2, 0, 3.4)]:
			var planter := ModelKit.planter()
			planter.position = house.to_global(offset)
			_add_generated(planter)

	# Shop: crates, barrels, a sign. The sign stands in the front yard, 2.0 m
	# clear of the front wall (porch edge is at depth/2 + 1.7), facing the plaza.
	var shop := _house("shop")
	if shop != null:
		var sign := ModelKit.sign("MERCEARIA")
		sign.position = shop.to_global(Vector3(2.2, 0, 5.6))
		sign.rotation_degrees.y = shop.rotation_degrees.y
		_add_generated(sign)
		for offset in [Vector3(-4.2, 0, -1.4), Vector3(-4.4, 0, -2.0)]:
			var crate := ModelKit.crate(0.8)
			crate.position = shop.to_global(offset)
			_add_generated(crate)
		var barrel := ModelKit.barrel()
		barrel.position = shop.to_global(Vector3(-4.3, 0, 0.6))
		_add_generated(barrel)
		closed_sign = _make_closed_sign(shop)
		_add_generated(closed_sign)

	# Workshop: sign in the front yard, log pile, scrap, and an outdoor forge
	# (stone hood, chimney and glowing coals) so it is easy to find.
	var workshop := _house("workshop")
	if workshop != null:
		var sign2 := ModelKit.sign("OFICINA")
		sign2.position = workshop.to_global(Vector3(-2.2, 0, 6.3))
		sign2.rotation_degrees.y = workshop.rotation_degrees.y
		_add_generated(sign2)
		var forge := _make_outdoor_forge(workshop)
		_add_generated(forge)
		var logs := ModelKit.log_pile()
		logs.position = workshop.to_global(Vector3(4.4, 0, -1.6))
		_add_generated(logs)
		for i in range(4):
			var scrap := ModelKit.box(null, Vector3(0.4, 0.08, 0.5), Vector3.ZERO, Palette.RUST)
			scrap.position = workshop.to_global(Vector3(4.0 + i * 0.3, 0.1, -2.6))
			scrap.rotation_degrees.y = i * 33.0
			_add_generated(scrap)

	# Farm: fence with a gate, rows, scarecrow.
	_build_farm()

	# The old road east of the village.
	var wreck := ModelKit.car_wreck()
	wreck.position = VillageLayout.CAR_WRECK
	wreck.rotation_degrees.y = -18.0
	_add_generated(wreck)
	for i in range(5):
		var debris := ModelKit.box(null, Vector3(0.5, 0.06, 0.3), Vector3.ZERO, Palette.RUST)
		debris.position = VillageLayout.CAR_WRECK + Vector3(_rng.randf_range(-4, 4), 0.05, _rng.randf_range(-3, 3))
		debris.rotation_degrees.y = _rng.randf_range(0, 180)
		_add_generated(debris)


func _make_outdoor_forge(house: Node3D) -> Node3D:
	var root := Node3D.new()
	root.name = "OutdoorForge"
	var pos := house.to_global(Vector3(2.6, 0, 6.4))
	root.position = Vector3(pos.x, terrain.height_at(pos.x, pos.z), pos.z)
	root.rotation_degrees.y = house.rotation_degrees.y
	# Stone base and side walls.
	ModelKit.box(root, Vector3(1.7, 0.82, 1.1), Vector3(0, 0.41, 0), Palette.STONE_DARK)
	ModelKit.box(root, Vector3(0.28, 1.25, 1.1), Vector3(-0.71, 0.62, 0), Palette.STONE)
	ModelKit.box(root, Vector3(0.28, 1.25, 1.1), Vector3(0.71, 0.62, 0), Palette.STONE)
	# Hood, chimney and a small tree cover.
	ModelKit.cyl(root, 0.42, 0.55, Vector3(0, 1.85, -0.35), Palette.STONE_DARK, Vector3.ZERO, 4, 0.22, 0.9)
	ModelKit.cyl(root, 0.17, 1.55, Vector3(0, 2.45, -0.35), Palette.STONE, Vector3.ZERO, 8)
	ModelKit.cyl(root, 0.21, 0.18, Vector3(0, 3.25, -0.35), Palette.STONE_DARK, Vector3.ZERO, 8)
	ModelKit.box(root, Vector3(2.4, 0.09, 1.9), Vector3(0, 2.05, 0.25), Palette.METAL_DARK, Vector3(0, 0, 5))
	# Glowing coals at the front.
	ModelKit.box(root, Vector3(0.95, 0.25, 0.65), Vector3(0, 0.8, 0.32), Palette.METAL_DARK)
	var glow := MeshInstance3D.new()
	var glow_mesh := BoxMesh.new()
	glow_mesh.size = Vector3(0.78, 0.12, 0.5)
	glow.mesh = glow_mesh
	glow.material_override = ModelKit.mat(Palette.AMBER_DEEP, 0.6, 0.0, Palette.AMBER, 2.4)
	glow.position = Vector3(0, 0.95, 0.34)
	root.add_child(glow)
	for i in range(5):
		ModelKit.sphere(root, 0.09, Vector3(-0.28 + i * 0.14, 1.06, 0.34), Palette.AMBER_DEEP, Vector3.ONE, 8, 5, 0.6)
	var light := OmniLight3D.new()
	light.name = "ForgeLight"
	light.position = Vector3(0, 1.15, 0.75)
	light.light_color = Color("ffb45a")
	light.light_energy = 1.2
	light.omni_range = 5.0
	light.shadow_enabled = false
	root.add_child(light)
	# Support poles, log pile and anvil.
	for side in [-1.0, 1.0]:
		ModelKit.cyl(root, 0.07, 1.95, Vector3(side * 1.05, 0.98, 0.95), Palette.WOOD_DARK, Vector3.ZERO, 8)
	var logs := ModelKit.log_pile()
	logs.position = Vector3(1.45, 0.0, 0.35)
	logs.rotation_degrees.y = 20.0
	root.add_child(logs)
	ModelKit.box(root, Vector3(0.22, 0.5, 0.22), Vector3(-1.15, 0.25, 0.65), Palette.WOOD_DARK)
	ModelKit.box(root, Vector3(0.75, 0.22, 0.28), Vector3(-1.15, 0.62, 0.65), Palette.METAL_DARK)
	ModelKit.box(root, Vector3(0.3, 0.22, 0.28), Vector3(-0.72, 0.62, 0.65), Palette.METAL)
	ModelKit.add_box_collider(root, Vector3(1.8, 1.1, 1.15), Vector3(0, 0.55, 0))
	return root


func _make_closed_sign(house: Node3D) -> Node3D:
	var root := Node3D.new()
	root.name = "ClosedSign"
	root.position = house.to_global(Vector3(0, 1.5, 3.2))
	root.rotation_degrees.y = house.rotation_degrees.y
	var board := ModelKit.box(root, Vector3(1.2, 0.5, 0.06), Vector3.ZERO, Palette.WOOD_DARK)
	board.name = "Board"
	var label := Label3D.new()
	label.text = "FECHADO"
	label.font_size = 48
	label.pixel_size = 0.005
	label.modulate = Color("e8a06a")
	label.outline_size = 6
	label.outline_modulate = Color(0.05, 0.06, 0.06, 0.9)
	label.position = Vector3(0, 0, 0.05)
	root.add_child(label)
	root.visible = false
	return root


func _build_farm() -> void:
	var center := VillageLayout.FARM
	var base_y := terrain.height_at(center.x, center.z)
	# Fence: north side split around a gate, then south, west and east.
	for x in [-1.0, 5.0]:
		var fence := ModelKit.fence(4.0)
		fence.position = Vector3(center.x + x, base_y, center.z - 4.0)
		_add_generated(fence)
	var south := ModelKit.fence(10.0)
	south.position = Vector3(center.x, base_y, center.z + 4.0)
	_add_generated(south)
	for x in [-5.0, 5.0]:
		var side := ModelKit.fence(8.0)
		side.position = Vector3(center.x + x, base_y, center.z)
		side.rotation_degrees.y = 90.0
		_add_generated(side)
	# Crop rows.
	for row in range(4):
		for col in range(6):
			var x := center.x - 3.6 + col * 1.4
			var z := center.z - 2.2 + row * 1.5
			var plant := Node3D.new()
			plant.position = Vector3(x, terrain.height_at(x, z), z)
			_add_generated(plant)
			ModelKit.sphere(plant, 0.22, Vector3(0, 0.22, 0), Palette.FOLIAGE_LIGHT, Vector3(1.0, 0.8, 1.0), 8, 5)
			ModelKit.sphere(plant, 0.1, Vector3(0.1, 0.36, 0.05), Palette.BERRY, Vector3.ONE, 6, 4)
	var scarecrow := ModelKit.scarecrow()
	scarecrow.position = Vector3(center.x + 3.4, base_y, center.z + 2.4)
	_add_generated(scarecrow)
	var plot := FarmPlotInteractable.new()
	plot.name = "FarmPlot"
	plot.position = Vector3(center.x, base_y + 0.6, center.z)
	_add_generated(plot)


func _build_nature() -> void:
	# Forest to the north: dense, with a clearing around the den.
	var placed := 0
	var attempts := 0
	while placed < 120 and attempts < 900:
		attempts += 1
		var x := _rng.randf_range(-52.0, 52.0)
		var z := _rng.randf_range(-62.0, -30.0)
		if VillageLayout.path_distance(Vector2(x, z)) < 3.4:
			continue
		if Vector2(x - VillageLayout.DEN.x, z - VillageLayout.DEN.z).length() < 9.0:
			continue
		var y := terrain.height_at(x, z)
		var node := AssetLibrary.tree(_rng.randf_range(0.85, 1.25))
		node.position = Vector3(x, y, z)
		node.rotation_degrees = Vector3(_rng.randf_range(-3.0, 3.0), _rng.randf_range(0, 360), _rng.randf_range(-3.0, 3.0))
		node.scale.y *= _rng.randf_range(0.9, 1.15)
		_add_generated(node)
		placed += 1

	# Scattered trees inside the village, never on a path or a building.
	placed = 0
	attempts = 0
	while placed < 12 and attempts < 400:
		attempts += 1
		var x := _rng.randf_range(-36.0, 36.0)
		var z := _rng.randf_range(-30.0, 34.0)
		if not VillageLayout.is_clear(x, z, 3.5):
			continue
		var node := AssetLibrary.tree(_rng.randf_range(0.8, 1.1))
		node.position = Vector3(x, terrain.height_at(x, z), z)
		node.rotation_degrees = Vector3(_rng.randf_range(-3.0, 3.0), _rng.randf_range(0, 360), _rng.randf_range(-3.0, 3.0))
		node.scale.y *= _rng.randf_range(0.9, 1.15)
		_add_generated(node)
		placed += 1

	# Bushes and rocks.
	for i in range(46):
		var x := _rng.randf_range(-46.0, 46.0)
		var z := _rng.randf_range(-56.0, 34.0)
		if not VillageLayout.is_clear(x, z, 0.6):
			continue
		var bush := AssetLibrary.bush(_rng.randf_range(0.8, 1.2))
		bush.position = Vector3(x, terrain.height_at(x, z), z)
		bush.rotation_degrees.y = _rng.randf_range(0, 360)
		_add_generated(bush)
	for i in range(34):
		var x := _rng.randf_range(-50.0, 50.0)
		var z := _rng.randf_range(-58.0, 36.0)
		if not VillageLayout.is_clear(x, z, 0.4):
			continue
		var rock := AssetLibrary.rock(_rng.randf_range(0.7, 1.3))
		rock.position = Vector3(x, terrain.height_at(x, z), z)
		rock.rotation_degrees.y = _rng.randf_range(0, 360)
		_add_generated(rock)

	# Ferns give the forest floor a second layer of detail under the canopy.
	for i in range(90):
		var x := _rng.randf_range(-50.0, 50.0)
		var z := _rng.randf_range(-60.0, -24.0)
		if not VillageLayout.is_clear(x, z, 0.4):
			continue
		var fern := AssetLibrary.fern(_rng.randf_range(0.8, 1.35))
		fern.position = Vector3(x, terrain.height_at(x, z), z)
		fern.rotation_degrees.y = _rng.randf_range(0, 360)
		_add_generated(fern)

	# Gatherable nodes along the forest path and around the village.
	var wood_spots := [Vector3(-3.4, 0, -12), Vector3(3.6, 0, -16), Vector3(-4.2, 0, -22),
		Vector3(4.4, 0, -26), Vector3(-3.8, 0, -33), Vector3(3.2, 0, -38),
		Vector3(-6.0, 0, 4.0), Vector3(8.0, 0, -8.0)]
	for spot in wood_spots:
		var tree := AssetLibrary.tree(1.05)
		tree.position = Vector3(spot.x, terrain.height_at(spot.x, spot.z), spot.z)
		_add_generated(tree)
		_attach_resource(tree, "wood", 2, 3, Vector3(0, 1.2, 0))
	var berry_spots := [Vector3(-5.0, 0, -18), Vector3(5.5, 0, -20), Vector3(-6.5, 0, -30),
		Vector3(6.0, 0, -34), Vector3(-8.0, 0, 8.0), Vector3(9.0, 0, 12.0)]
	for spot in berry_spots:
		var bush := AssetLibrary.bush(1.0)
		bush.position = Vector3(spot.x, terrain.height_at(spot.x, spot.z), spot.z)
		_add_generated(bush)
		_attach_resource(bush, "berry", 2, 2, Vector3(0, 0.5, 0))
	var stone_spots := [Vector3(-9.0, 0, -6.0), Vector3(10.0, 0, -12.0), Vector3(-11.0, 0, 14.0),
		Vector3(12.0, 0, 18.0), Vector3(0.0, 0, -36.0)]
	for spot in stone_spots:
		var rock := AssetLibrary.rock(1.1)
		rock.position = Vector3(spot.x, terrain.height_at(spot.x, spot.z), spot.z)
		_add_generated(rock)
		_attach_resource(rock, "stone", 2, 3, Vector3(0, 0.8, 0))


func _attach_resource(visual: Node3D, id: String, amount: int, uses: int, offset: Vector3) -> void:
	var node := ResourceNode.new()
	node.name = "Resource_%s" % id
	node.resource_id = id
	node.amount = amount
	node.uses = uses
	node.position = offset
	node.set_visual(visual)
	visual.add_child(node)


func _build_interactables() -> void:
	var house := _house("player_house")
	if house != null:
		var bed := BedInteractable.new()
		bed.name = "BedUse"
		bed.position = Vector3(-2.2, 0.6, -1.8)
		house.add_child(bed)
		var chest := ChestInteractable.new()
		chest.name = "ChestUse"
		chest.position = Vector3(2.4, 0.6, -2.2)
		house.add_child(chest)
	var workshop := _house("workshop")
	if workshop != null:
		var bench := WorkbenchInteractable.new()
		bench.name = "BenchUse"
		bench.position = Vector3(-0.4, 1.0, -2.4)
		workshop.add_child(bench)


func _build_villagers() -> void:
	var actors := get_node_or_null("Actors")
	if actors != null:
		for child in actors.get_children():
			var villager := child as Villager
			if villager != null and not villagers.has(villager):
				villagers.append(villager)
		return
	for id in Registry.npc_ids():
		var villager := Villager.new()
		_add_generated(villager)
		villager.setup(str(id))
		villagers.append(villager)


func _build_creature() -> void:
	var placed := get_node_or_null("Actors/Farfalho") as Farfalho
	if placed != null:
		creature = placed
		return
	creature = Farfalho.new()
	creature.name = "Farfalho"
	_add_generated(creature)


func _build_crisis_props() -> void:
	barricade = ModelKit.barricade()
	barricade.name = "Barricade"
	barricade.position = Vector3(VillageLayout.BARRICADE.x, terrain.height_at(VillageLayout.BARRICADE.x, VillageLayout.BARRICADE.z), VillageLayout.BARRICADE.z)
	barricade.rotation_degrees.y = 8.0
	barricade.visible = false
	_set_collision(barricade, false)
	_add_generated(barricade)

	# Overturned crates and sandbags appear when the shortage turns into unrest.
	for spot in [Vector3(9.0, 0, 4.0), Vector3(-9.5, 0, 2.0)]:
		var crate := ModelKit.crate(0.8)
		crate.position = Vector3(spot.x, terrain.height_at(spot.x, spot.z) + 0.4, spot.z)
		crate.rotation_degrees = Vector3(0, _rng.randf_range(0, 90), 78.0)
		crate.visible = false
		_add_generated(crate)
		crisis_props.append(crate)
	var bags := ModelKit.sandbags()
	bags.position = Vector3(11.0, terrain.height_at(11.0, 3.0), 3.0)
	bags.rotation_degrees.y = -90.0
	bags.visible = false
	_add_generated(bags)
	crisis_props.append(bags)


func _set_collision(node: Node3D, enabled: bool) -> void:
	for child in node.get_children():
		if child is StaticBody3D:
			(child as StaticBody3D).collision_layer = 1 if enabled else 0
		_set_collision(child, enabled)


func _house(id: String) -> Node3D:
	for house in houses:
		if house.name == id:
			return house
	return null


func _on_state_changed(state: int, _label: String) -> void:
	var crisis := state == Village.State.CRISIS
	if barricade != null:
		barricade.visible = crisis
		_set_collision(barricade, crisis)
	if closed_sign != null:
		closed_sign.visible = crisis
	for prop in crisis_props:
		if is_instance_valid(prop):
			prop.visible = crisis
	if day_night != null:
		day_night.set_crisis(1.0 if crisis else (0.5 if state == Village.State.TENSION else 0.0))


func _process(_delta: float) -> void:
	if player == null or not is_instance_valid(player):
		return
	var inside := ""
	var camera := get_viewport().get_camera_3d()
	var probe := camera.global_position if camera != null else player.global_position
	for house in houses:
		var roof := house.get_meta("roof", null) as Node3D
		if roof == null:
			continue
		var rect: Rect2 = house.get_meta("interior", Rect2())
		var camera_local := house.to_local(probe)
		var player_local := house.to_local(player.global_position)
		var camera_inside := rect.has_point(Vector2(camera_local.x, camera_local.z))
		var player_inside := rect.has_point(Vector2(player_local.x, player_local.z))
		# A3: hide the roof (and ceiling) whenever the player is inside,
		# regardless of the camera. The spring arm (margin 0.1, mask layer 1)
		# keeps the camera out of walls; hiding the roof avoids showing the
		# underside of the ceiling when the camera is pulled inside.
		roof.visible = not player_inside
		if player_inside:
			inside = house.name
	if inside != _inside_house:
		_inside_house = inside
		if inside != "":
			Audio.play("door", -20.0)
