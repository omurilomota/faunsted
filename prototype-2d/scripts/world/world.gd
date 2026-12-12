class_name World
extends Node2D
## Hand-authored region: camp, berry meadow, slate quarry and the moss grove.
## Everything is placed intentionally rather than procedurally.

const PLAYER_SCENE := preload("res://scenes/player/player.tscn")
const CREATURE_SCENE := preload("res://scenes/creatures/farfalho.tscn")

const BOUNDS := Rect2(0, 0, 2240, 1440)
const CAMP := Vector2(620, 900)
const GROVE := Vector2(1600, 560)
const QUARRY := Vector2(430, 330)
const MEADOW := Vector2(1120, 1180)
const START := Vector2(648, 946)

const TREES := [
	Vector2(792, 806), Vector2(742, 984), Vector2(468, 988),
	Vector2(906, 1184), Vector2(1120, 1292), Vector2(766, 1248),
	Vector2(296, 1116), Vector2(1188, 700), Vector2(1002, 622),
	Vector2(1498, 782), Vector2(1318, 1078), Vector2(1460, 1220),
	Vector2(1880, 1000), Vector2(2040, 560),
]

const ROCKS := [
	Vector2(420, 300), Vector2(520, 362), Vector2(330, 420),
	Vector2(478, 218), Vector2(648, 332), Vector2(286, 262),
	Vector2(700, 1014), Vector2(524, 786), Vector2(1064, 962),
	Vector2(860, 300), Vector2(214, 470),
]

const BUSHES := [
	Vector2(886, 902), Vector2(548, 1030), Vector2(1006, 1140),
	Vector2(1232, 1184), Vector2(1088, 1052), Vector2(1700, 700),
	Vector2(1452, 642), Vector2(252, 962), Vector2(1884, 902),
	Vector2(812, 1120),
]

const FERNS := [
	Vector2(1502, 480), Vector2(1562, 402), Vector2(1722, 592),
	Vector2(1802, 478), Vector2(1420, 560), Vector2(1764, 700),
	Vector2(1642, 762), Vector2(1350, 420), Vector2(1902, 622),
	Vector2(1540, 646), Vector2(1300, 520), Vector2(1850, 330),
]

const MOSS_STONES := [
	Vector2(1660, 380), Vector2(1480, 320), Vector2(1820, 760),
	Vector2(380, 386), Vector2(566, 258), Vector2(1120, 900),
]

const SAPLINGS := [
	Vector2(706, 760), Vector2(948, 1006), Vector2(398, 872),
	Vector2(1360, 900), Vector2(1520, 300), Vector2(1900, 720),
	Vector2(880, 1320), Vector2(300, 1240), Vector2(1080, 420),
]

const QUARRY_DEBRIS := [
	Vector2(360, 210), Vector2(600, 250), Vector2(240, 350),
	Vector2(720, 400), Vector2(520, 460), Vector2(300, 500),
	Vector2(1120, 880), Vector2(1180, 1030),
]

const GLOWSHROOMS := [
	Vector2(1700, 450), Vector2(1580, 520), Vector2(1762, 520),
	Vector2(1622, 330), Vector2(1462, 440), Vector2(1862, 642),
	Vector2(1522, 720), Vector2(1692, 640),
]

@onready var actors: Node2D = $Actors
@onready var fx: Node2D = $Fx
@onready var nav_region: NavigationRegion2D = $NavRegion
@onready var ground: GroundRenderer = $Ground

var player: Player
var creature: Creature
var campfire_flame: Sprite2D
var fire_light: PointLight2D
var _flame_base := 0.8

var _region := ""
var _region_timer := 0.0
var _rng := RandomNumberGenerator.new()
var _time := 0.0


func _ready() -> void:
	_rng.seed = 7717
	ground.world_size = BOUNDS.size
	ground.queue_redraw()
	_build_boundaries()
	_build_camp()
	_build_props()
	_bake_navigation()
	_spawn_player()
	_spawn_creature()
	Bus.region_changed.emit(region_at(player.global_position))
	_region = region_at(player.global_position)


func _process(delta: float) -> void:
	_time += delta
	if campfire_flame:
		var flicker := 1.0 + 0.08 * sin(_time * 11.0) + 0.05 * sin(_time * 23.0)
		campfire_flame.scale = Vector2(_flame_base * flicker, _flame_base * (1.0 + (flicker - 1.0) * 1.6))
		campfire_flame.rotation = sin(_time * 7.0) * 0.05
	if fire_light:
		fire_light.energy = 0.78 + 0.1 * sin(_time * 9.0) + 0.05 * sin(_time * 19.0)

	_region_timer += delta
	if _region_timer < 0.35 or player == null:
		return
	_region_timer = 0.0
	var current := region_at(player.global_position)
	if current != _region:
		_region = current
		Bus.region_changed.emit(current)


func region_at(point: Vector2) -> String:
	if point.x > 1280.0:
		return "Bosque de Musgo"
	if point.y < 540.0 and point.x < 900.0:
		return "Pedreira de Ardósia"
	if point.distance_to(CAMP) < 240.0:
		return "Acampamento de Orvalho"
	return "Campina das Bagas"


# ---------------------------------------------------------------------------
# Construction of the world
# ---------------------------------------------------------------------------

func _build_boundaries() -> void:
	var body := StaticBody2D.new()
	body.collision_layer = 1
	body.collision_mask = 0
	var thickness := 96.0
	var rects := [
		Rect2(-thickness, -thickness, BOUNDS.size.x + thickness * 2.0, thickness),
		Rect2(-thickness, BOUNDS.size.y, BOUNDS.size.x + thickness * 2.0, thickness),
		Rect2(-thickness, -thickness, thickness, BOUNDS.size.y + thickness * 2.0),
		Rect2(BOUNDS.size.x, -thickness, thickness, BOUNDS.size.y + thickness * 2.0),
	]
	for rect in rects:
		var shape := CollisionShape2D.new()
		var box := RectangleShape2D.new()
		box.size = rect.size
		shape.shape = box
		shape.position = rect.position + rect.size * 0.5
		body.add_child(shape)
	add_child(body)


func _build_camp() -> void:
	_add_decor(_prop_texture("tent"), CAMP + Vector2(-130, -56), _prop_scale("tent"), preload("res://assets/sprites/tent.svg"))
	_add_decor(_prop_texture("logs"), CAMP + Vector2(-104, 6), _prop_scale("logs"), preload("res://assets/sprites/logs.svg"))
	_add_decor(_prop_texture("fern"), CAMP + Vector2(-168, 42), 0.9 * _prop_scale("fern"), preload("res://assets/sprites/fern.svg"))

	_add_decor(_prop_texture("campfire"), CAMP + Vector2(-6, 10), _prop_scale("campfire"), preload("res://assets/sprites/campfire.svg"))
	_flame_base = _prop_scale("flame") * 0.8 if _prop_texture("flame") != null else 0.8
	campfire_flame = _add_decor(_prop_texture("flame"), CAMP + Vector2(-6, 6), _flame_base, preload("res://assets/sprites/flame.svg"))

	fire_light = Juice.make_light(Color(1.0, 0.72, 0.38, 1.0), 0.8, 170.0)
	fire_light.position = CAMP + Vector2(-6, -6)
	add_child(fire_light)

	var embers := CPUParticles2D.new()
	embers.texture = Juice.radial_texture(16)
	embers.amount = 12
	embers.lifetime = 1.8
	embers.direction = Vector2.UP
	embers.spread = 24.0
	embers.gravity = Vector2(0, -18)
	embers.initial_velocity_min = 12.0
	embers.initial_velocity_max = 30.0
	embers.scale_amount_min = 0.1
	embers.scale_amount_max = 0.26
	embers.color = Color(1.0, 0.72, 0.4, 0.8)
	embers.position = CAMP + Vector2(-6, -8)
	embers.z_index = 7
	add_child(embers)

	# A small camp marker made of stones.
	for i in range(5):
		var angle := TAU * float(i) / 5.0
		_add_decor(_prop_texture("moss_stone"),
			CAMP + Vector2(cos(angle) * 30.0, sin(angle) * 20.0 + 12.0),
			0.7 * _prop_scale("moss_stone"), preload("res://assets/sprites/moss_stone.svg"))


func _build_props() -> void:
	for pos in TREES:
		_add_gather("arvore", pos, _rng.randf_range(0.94, 1.08))
	for pos in ROCKS:
		_add_gather("rocha", pos, _rng.randf_range(0.9, 1.1))
	for pos in BUSHES:
		_add_gather("arbusto", pos, _rng.randf_range(0.95, 1.06))
	for pos in FERNS:
		_add_decor(_prop_texture("fern"), pos, _rng.randf_range(0.8, 1.15) * _prop_scale("fern"), preload("res://assets/sprites/fern.svg"))
	for pos in MOSS_STONES:
		_add_decor(_prop_texture("moss_stone"), pos, _rng.randf_range(0.75, 1.0) * _prop_scale("moss_stone"), preload("res://assets/sprites/moss_stone.svg"))
	for pos in SAPLINGS:
		_add_decor(_prop_texture("sapling"), pos, _rng.randf_range(0.5, 0.62) * _prop_scale("sapling") * 1.6, preload("res://assets/sprites/tree.svg"))
	for pos in QUARRY_DEBRIS:
		_add_decor(_prop_texture("rock"), pos, _rng.randf_range(0.5, 0.7) * _prop_scale("rock") * 1.6, preload("res://assets/sprites/rock.svg"))
	for pos in GLOWSHROOMS:
		_add_decor(_prop_texture("glowshroom"), pos, _rng.randf_range(0.85, 1.15) * _prop_scale("glowshroom"), preload("res://assets/sprites/glowshroom.svg"))
		var light := Juice.make_light(Color(0.55, 0.95, 0.85, 1.0), 0.5, 84.0)
		light.position = pos + Vector2(0, -12)
		add_child(light)


func _add_gather(gather_id: String, pos: Vector2, scale_mul: float = 1.0) -> HarvestNode:
	var node := HarvestNode.new()
	node.configure(Registry.gather(gather_id))
	node.position = pos
	actors.add_child(node)
	node.apply_variation(scale_mul)
	return node


## Blender-rendered prop (Fase 2) by name, or null when absent so the
## caller falls back to the legacy SVG (see _add_decor's third argument).
func _prop_texture(prop: String) -> Texture2D:
	var path := "res://assets/sprites/%s.png" % prop
	if ResourceLoader.exists(path):
		return load(path) as Texture2D
	return null


## On-screen scale for a rendered prop: its canvas divided into the legacy
## SVG display size it replaces (see GatherData.prop_scale). 1.0 when the
## PNG is missing, so the SVG fallback keeps its exact old size.
func _prop_scale(prop: String) -> float:
	if _prop_texture(prop) == null:
		return 1.0
	match prop:
		"fern":
			return 44.0 / 128.0
		"tent":
			return 68.0 / 128.0
		"logs":
			return 42.0 / 128.0
		"campfire":
			return 34.0 / 128.0
		"flame":
			return 20.0 / 64.0
		"moss_stone":
			return 34.0 / 128.0
		"glowshroom":
			return 26.0 / 128.0
		"sapling":
			return 80.0 / 128.0
		"rock":
			return 48.0 / 128.0
	return 1.0


func _add_decor(texture: Texture2D, pos: Vector2, scale_mul: float = 1.0, fallback: Texture2D = null) -> Sprite2D:
	if texture == null:
		texture = fallback
	if texture == null:
		return null
	var sprite := Sprite2D.new()
	sprite.texture = texture
	sprite.centered = false
	sprite.offset = Vector2(-texture.get_width() / 2.0, -texture.get_height())
	sprite.position = pos
	sprite.scale = Vector2.ONE * scale_mul
	var shadow := Juice.make_shadow(texture.get_width() * 0.75 * scale_mul, texture.get_height() * 0.18 * scale_mul)
	shadow.position = Vector2(0, -2)
	sprite.add_child(shadow)
	actors.add_child(sprite)
	return sprite


func _bake_navigation() -> void:
	var polygon := NavigationPolygon.new()
	polygon.agent_radius = 12.0
	polygon.cell_size = 4.0
	polygon.parsed_geometry_type = NavigationPolygon.PARSED_GEOMETRY_STATIC_COLLIDERS
	polygon.source_geometry_mode = NavigationPolygon.SOURCE_GEOMETRY_ROOT_NODE_CHILDREN
	var margin := 26.0
	polygon.add_outline(PackedVector2Array([
		Vector2(margin, margin),
		Vector2(BOUNDS.size.x - margin, margin),
		Vector2(BOUNDS.size.x - margin, BOUNDS.size.y - margin),
		Vector2(margin, BOUNDS.size.y - margin),
	]))
	var source := NavigationMeshSourceGeometryData2D.new()
	NavigationServer2D.parse_source_geometry_data(polygon, source, self)
	NavigationServer2D.bake_from_source_geometry_data(polygon, source)
	nav_region.navigation_polygon = polygon
	var map := get_world_2d().navigation_map
	if NavigationServer2D.has_method("map_force_update"):
		NavigationServer2D.map_force_update(map)
	print("[World] navmesh polygons=%d" % polygon.get_polygon_count())


func _spawn_player() -> void:
	player = PLAYER_SCENE.instantiate()
	actors.add_child(player)
	player.global_position = START
	player.set_bounds(BOUNDS)


func _spawn_creature() -> void:
	var species := Registry.creature_species("farfalho")
	creature = CREATURE_SCENE.instantiate()
	creature.species = species
	creature.home = GROVE + Vector2(-20, 30)
	creature.creature_name = species.individual_names[0] if species.individual_names.size() > 0 else "Farfalho"
	creature.global_position = GROVE + Vector2(-30, 110)
	actors.add_child(creature)
