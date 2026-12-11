class_name VillageLayout
extends RefCounted
## Hand-authored layout. The village is small on purpose: every path, house and
## prop is placed so the walk from the house to the plaza, the shop, the
## workshop and the forest reads as one continuous, lived-in place.

const PLAZA := Vector3(0, 0, 0)
const PLAYER_HOUSE := Vector3(-12, 0, 10)
const SHOP := Vector3(14, 0, 2)
const WORKSHOP := Vector3(-16, 0, -2)
const HOUSE_NARA := Vector3(18, 0, 14)
const HOUSE_IVO := Vector3(-22, 0, 16)
const HOUSE_TALA := Vector3(12, 0, 26)
const FARM := Vector3(2, 0, 24)
const FOREST := Vector3(0, 0, -50)
const DEN := Vector3(7, 0, -42)
const BARRICADE := Vector3(0, 0, -28)
const CAR_WRECK := Vector3(27, 0, 8)
const WELL := Vector3(0, 0, 0)
const NOTICE := Vector3(4.5, 0, 5.5)

## Path polylines in XZ. The terrain paints dirt along these and the grass
## scatter avoids them.
const PATHS := [
	[Vector2(-12, 10), Vector2(-8.5, 6.5), Vector2(-3.5, 2.5), Vector2(0, 0)],
	[Vector2(0, 0), Vector2(6, 1), Vector2(10.5, 2)],
	[Vector2(0, 0), Vector2(-7, -1), Vector2(-12.5, -2)],
	[Vector2(0, 0), Vector2(1.5, 8), Vector2(2, 17), Vector2(2, 23)],
	[Vector2(0, 0), Vector2(0, -8), Vector2(0, -18), Vector2(0, -28), Vector2(0, -40), Vector2(0, -46)],
	[Vector2(0, 0), Vector2(8, 6), Vector2(14, 10), Vector2(17.5, 12.5)],
	[Vector2(0, 0), Vector2(-10, 8), Vector2(-18, 13), Vector2(-21.5, 14.5)],
	[Vector2(12, 26), Vector2(8, 25), Vector2(4, 24)],
]

## Buildings: position, Y rotation (door faces local +Z), footprint.
const BUILDINGS := [
	{"id": "player_house", "pos": PLAYER_HOUSE, "rot": 180.0, "width": 7.0, "depth": 6.0,
		"kind": "home", "wall": "d9cdb8", "roof": "8c4a3a"},
	{"id": "shop", "pos": SHOP, "rot": -90.0, "width": 8.0, "depth": 6.0,
		"kind": "shop", "wall": "c9b89a", "roof": "6d3a2e"},
	{"id": "workshop", "pos": WORKSHOP, "rot": 90.0, "width": 8.0, "depth": 7.0,
		"kind": "workshop", "wall": "b9ab93", "roof": "6f7a7a"},
	{"id": "nara_house", "pos": HOUSE_NARA, "rot": 180.0, "width": 6.0, "depth": 5.0,
		"kind": "simple", "wall": "d9cdb8", "roof": "8c4a3a"},
	{"id": "ivo_house", "pos": HOUSE_IVO, "rot": 180.0, "width": 6.0, "depth": 5.0,
		"kind": "simple", "wall": "c9b89a", "roof": "6d3a2e"},
	{"id": "tala_house", "pos": HOUSE_TALA, "rot": 180.0, "width": 6.0, "depth": 5.0,
		"kind": "simple", "wall": "b9ab93", "roof": "8c4a3a"},
]

const WAYPOINTS := {
	"plaza": Vector3(0, 0, 2.5),
	"well": Vector3(0, 0, -2.6),
	"shop_counter": Vector3(10.6, 0, 2.0),
	"workshop_bench": Vector3(-11.2, 0, -2.0),
	"farm": Vector3(2, 0, 19.2),
	"forest_edge": Vector3(0, 0, -34),
	"den": Vector3(7, 0, -42),
	"nara_home": Vector3(18, 0, 10.6),
	"ivo_home": Vector3(-22, 0, 12.6),
	"tala_home": Vector3(12, 0, 22.6),
	"notice": Vector3(4.5, 0, 4.6),
	"bench_plaza": Vector3(-4.5, 0, 3.5),
	"start": Vector3(-12, 0, 8.6),
}

const FARM_RECT := Rect2(2.0 - 5.0, 24.0 - 4.0, 10.0, 8.0)


static func path_distance(point: Vector2) -> float:
	var best := 9999.0
	for path in PATHS:
		for i in range(path.size() - 1):
			var a: Vector2 = path[i]
			var b: Vector2 = path[i + 1]
			var closest := Geometry2D.get_closest_point_to_segment(point, a, b)
			best = minf(best, point.distance_to(closest))
	return best


static func plaza_distance(point: Vector2) -> float:
	return point.distance_to(Vector2(PLAZA.x, PLAZA.z))


static func building_rects() -> Array:
	var rects: Array = []
	for b in BUILDINGS:
		var pos: Vector3 = b["pos"]
		var w: float = b["width"]
		var d: float = b["depth"]
		var rotated: bool = absf(fmod(float(b["rot"]), 180.0)) > 45.0
		var size := Vector2(d, w) if rotated else Vector2(w, d)
		rects.append(Rect2(pos.x - size.x * 0.5, pos.z - size.y * 0.5, size.x, size.y))
	return rects


static func is_inside_building(x: float, z: float, margin := 0.0) -> bool:
	for rect in building_rects():
		var r: Rect2 = rect
		if r.grow(margin).has_point(Vector2(x, z)):
			return true
	return false


static func is_clear(x: float, z: float, margin := 0.0) -> bool:
	var p := Vector2(x, z)
	if path_distance(p) < 2.6 + margin:
		return false
	if plaza_distance(p) < 8.0 + margin:
		return false
	if is_inside_building(x, z, 1.2 + margin):
		return false
	if FARM_RECT.grow(margin).has_point(p):
		return false
	return true


static func waypoint(name: String) -> Vector3:
	return WAYPOINTS.get(name, Vector3.ZERO)
