extends RefCounted
## 야외 수레마을(96×80m) 및 독립 실내 8곳의 단일 원천 좌표 계약.

const BOUNDS := Rect2(-48.0, -40.0, 96.0, 80.0)
const TEXTURE_BOUNDS := Rect2(-56.0, -48.0, 112.0, 96.0)
const ENTRY := Vector2(0.0, 5.2)
const FOUNTAIN_POS := Vector2(0.0, -1.5)
const FOUNTAIN_RADIUS := 2.0
const SIGNBOARD_POS := Vector2(4.6, 3.6)
const WELL_POS := Vector2(-14.5, 12.2)
const BROOK_HALF_W := 2.1

const OUTDOOR_SERVICES := {
	"coach": Vector2(14.5, 6.2),
	"traveler": Vector2(-10.5, 5.6),
}

const DISTRICTS := [
	{"id": "town_plaza", "pos": Vector2(0.0, 2.5), "label": "town_district_plaza"},
	{"id": "town_market", "pos": Vector2(-15.5, -3.5), "label": "town_district_market"},
	{"id": "town_hall", "pos": Vector2(0.0, -12.0), "label": "town_district_hall"},
	{"id": "town_inn", "pos": Vector2(15.5, -4.5), "label": "town_district_inn"},
	{"id": "town_depot", "pos": Vector2(17.5, 9.0), "label": "town_district_depot"},
	{"id": "town_homes", "pos": Vector2(-7.5, 18.0), "label": "town_district_homes"},
]

const BUILDINGS := [
	{
		"id": "shop", "model": "wheel", "pos": Vector2(-15.5, -11.5), "yaw": 0.15,
		"size": Vector3(5.4, 3.4, 4.4), "door_pos": Vector2(-14.9, -7.8), "return_pos": Vector2(-14.7, -6.7),
		"wall": "e6c691", "roof_kind": "red", "title_key": "interior_shop",
	},
	{
		"id": "elder", "model": "hall", "pos": Vector2(0.0, -18.5), "yaw": 0.0,
		"size": Vector3(8.2, 4.8, 6.0), "door_pos": Vector2(0.0, -13.9), "return_pos": Vector2(0.0, -12.8),
		"wall": "efddb4", "roof_kind": "teal", "title_key": "interior_elder",
	},
	{
		"id": "inn", "model": "inn", "pos": Vector2(15.5, -11.5), "yaw": -0.15,
		"size": Vector3(7.6, 5.2, 5.6), "door_pos": Vector2(15.0, -7.2), "return_pos": Vector2(14.8, -6.1),
		"wall": "efddb4", "roof_kind": "amber", "title_key": "interior_inn",
	},
	{
		"id": "chest", "model": "teal", "pos": Vector2(-22.0, 2.5), "yaw": PI * 0.5,
		"size": Vector3(5.0, 3.2, 4.0), "door_pos": Vector2(-18.4, 2.5), "return_pos": Vector2(-17.3, 2.5),
		"wall": "efddb4", "roof_kind": "teal", "title_key": "interior_chest",
	},
	{
		"id": "house_1", "model": "red", "pos": Vector2(-22.0, 18.0), "yaw": PI,
		"size": Vector3(4.8, 3.1, 4.0), "door_pos": Vector2(-22.0, 14.5), "return_pos": Vector2(-22.0, 13.4),
		"wall": "e4c79c", "roof_kind": "red", "title_key": "interior_house_1",
	},
	{
		"id": "house_2", "model": "blue", "pos": Vector2(-7.5, 23.0), "yaw": PI,
		"size": Vector3(4.8, 3.1, 4.0), "door_pos": Vector2(-7.5, 19.5), "return_pos": Vector2(-7.5, 18.4),
		"wall": "e7d0a3", "roof_kind": "blue", "title_key": "interior_house_2",
	},
	{
		"id": "house_3", "model": "teal_plain", "pos": Vector2(9.5, 23.0), "yaw": PI,
		"size": Vector3(4.8, 3.1, 4.0), "door_pos": Vector2(9.5, 19.5), "return_pos": Vector2(9.5, 18.4),
		"wall": "dbba91", "roof_kind": "teal", "title_key": "interior_house_3",
	},
	{
		"id": "house_4", "model": "red", "pos": Vector2(39.5, 3.5), "yaw": -PI * 0.5,
		"size": Vector3(4.8, 3.1, 4.0), "door_pos": Vector2(35.9, 3.5), "return_pos": Vector2(34.8, 3.5),
		"wall": "edc69b", "roof_kind": "red", "title_key": "interior_house_4",
	},
]

const INTERIORS := {
	"shop": {
		"id": "shop", "size": Vector2(12.0, 9.6), "entry": Vector2(0.0, 3.0), "exit": Vector2(0.0, 3.9),
		"service_id": "shop", "service_pos": Vector2(0.0, -1.1), "title_key": "interior_shop",
		"floor_hex": "8f6743", "floor_alt": "7d5839",
	},
	"inn": {
		"id": "inn", "size": Vector2(14.0, 10.6), "entry": Vector2(0.0, 3.5), "exit": Vector2(0.0, 4.4),
		"service_id": "inn", "service_pos": Vector2(-1.6, -1.4), "title_key": "interior_inn",
		"floor_hex": "8a5e3c", "floor_alt": "754e31",
	},
	"elder": {
		"id": "elder", "size": Vector2(13.6, 10.2), "entry": Vector2(0.0, 3.3), "exit": Vector2(0.0, 4.2),
		"service_id": "elder", "service_pos": Vector2(0.0, -1.4), "title_key": "interior_elder",
		"floor_hex": "857662", "floor_alt": "756756",
	},
	"chest": {
		"id": "chest", "size": Vector2(11.0, 9.0), "entry": Vector2(0.0, 2.7), "exit": Vector2(0.0, 3.6),
		"service_id": "chest", "service_pos": Vector2(0.0, -1.1), "title_key": "interior_chest",
		"floor_hex": "7e6246", "floor_alt": "6d543b",
	},
	"house_1": {
		"id": "house_1", "size": Vector2(10.0, 8.6), "entry": Vector2(0.0, 2.5), "exit": Vector2(0.0, 3.4),
		"service_id": "villager_1", "service_pos": Vector2(-1.4, -0.5), "title_key": "interior_house_1",
		"floor_hex": "936d48", "floor_alt": "805e3d",
	},
	"house_2": {
		"id": "house_2", "size": Vector2(10.0, 8.6), "entry": Vector2(0.0, 2.5), "exit": Vector2(0.0, 3.4),
		"service_id": "villager_2", "service_pos": Vector2(1.4, -0.5), "title_key": "interior_house_2",
		"floor_hex": "8d6b4c", "floor_alt": "7b5c40",
	},
	"house_3": {
		"id": "house_3", "size": Vector2(10.0, 8.6), "entry": Vector2(0.0, 2.5), "exit": Vector2(0.0, 3.4),
		"service_id": "villager_3", "service_pos": Vector2(-1.2, -0.7), "title_key": "interior_house_3",
		"floor_hex": "8c6745", "floor_alt": "79583a",
	},
	"house_4": {
		"id": "house_4", "size": Vector2(10.4, 8.8), "entry": Vector2(0.0, 2.6), "exit": Vector2(0.0, 3.5),
		"service_id": "villager_4", "service_pos": Vector2(1.3, -0.6), "title_key": "interior_house_4",
		"floor_hex": "8f6c4a", "floor_alt": "7d5d3f",
	},
}


static func brook_center_x(z: float) -> float:
	return 28.5 + 2.8 * sin(z * 0.085)


static func bridges() -> Array[Dictionary]:
	return [
		{"id": "bridge_main", "kind": "bridge", "pos": Vector2(brook_center_x(3.5), 3.5), "half_size": Vector2(3.2, 1.9)},
		{"id": "bridge_north", "kind": "bridge", "pos": Vector2(brook_center_x(-14.0), -14.0), "half_size": Vector2(3.2, 1.9)},
	]


static func brook_polygon() -> PackedVector2Array:
	var left := PackedVector2Array()
	var right := PackedVector2Array()
	var steps := 32
	for i in steps + 1:
		var z := lerpf(-40.0, 40.0, float(i) / float(steps))
		var cx := brook_center_x(z)
		var hw := BROOK_HALF_W + 0.25 * cos(z * 0.14)
		left.append(Vector2(cx - hw, z))
		right.append(Vector2(cx + hw, z))
	var poly := PackedVector2Array()
	for p in left:
		poly.append(p)
	for i in range(right.size() - 1, -1, -1):
		poly.append(right[i])
	return poly


const BRIDGE_DECK_HALF_Z := 1.70


static func bridge_height_at(p: Vector2) -> float:
	for br: Dictionary in bridges():
		var bp: Vector2 = br.pos
		var bh: Vector2 = br.half_size
		var adx := absf(p.x - bp.x)
		var adz := absf(p.y - bp.y)
		if adz <= BRIDGE_DECK_HALF_Z:
			if adx <= bh.x:
				var t := adx / bh.x
				return 0.17 + 0.42 * (1.0 - t * t)
			elif adx <= bh.x + 0.65:
				return lerpf(0.17, 0.0, (adx - bh.x) / 0.65)
	return 0.0


static func roads() -> Array[PackedVector2Array]:
	var b_main := brook_center_x(3.5)
	var b_north := brook_center_x(-14.0)
	return [
		# R0 남북 주도로: 마을 회관 ~ 중앙 광장(분수대 로터리) ~ 주거 지구
		PackedVector2Array([Vector2(0.0, -14.0), Vector2(0.0, -4.5), Vector2(0.0, 5.2), Vector2(0.0, 14.0), Vector2(0.0, 39.0)]),
		# R1 동서 주도로: 서쪽 창고 문 ~ 중앙 광장 남측 ~ 마차 정거장 남측 ~ 중앙 교량 ~ 동쪽 가정집 문
		PackedVector2Array([Vector2(-18.4, 2.5), Vector2(-10.5, 3.5), Vector2(0.0, 5.2), Vector2(14.5, 6.2), Vector2(22.0, 5.6), Vector2(b_main - 4.0, 3.5), Vector2(b_main - 3.2, 3.5), Vector2(b_main + 3.2, 3.5), Vector2(35.9, 3.5)]),
		# R2 북쪽 상업·회관·여관 회랑 ~ 북쪽 교량 ~ 동쪽 개울가 연결로
		PackedVector2Array([Vector2(-15.0, -7.8), Vector2(-7.5, -9.8), Vector2(0.0, -12.6), Vector2(7.5, -9.8), Vector2(15.0, -7.0), Vector2(21.4, -7.0), Vector2(21.4, -10.5), Vector2(21.4, -14.0), Vector2(b_north - 3.2, -14.0), Vector2(b_north + 3.2, -14.0), Vector2(34.5, -13.0), Vector2(35.5, -4.5), Vector2(35.9, 3.5)]),
		# R3 남쪽 주거 지구 진입로 (우물(-14.5, 12.2)과 >= 2.5m 이격)
		PackedVector2Array([Vector2(-22.0, 14.5), Vector2(-15.5, 15.4), Vector2(-7.5, 18.4), Vector2(0.0, 16.5), Vector2(9.5, 18.4)]),
		# R4 서쪽 상점 ↔ 창고 연결 골목
		PackedVector2Array([Vector2(-15.0, -7.8), Vector2(-15.5, -2.5), Vector2(-17.3, 2.5)]),
		# R5 동쪽 여관 ↔ 마차 정거장 연결
		PackedVector2Array([Vector2(15.0, -7.0), Vector2(14.5, -0.5), Vector2(14.5, 6.2)]),
	]


static func surface_at(p: Vector2) -> Dictionary:
	if not BOUNDS.has_point(p):
		return {"kind": "ground", "speed": 1.0, "walkable": false}
	for br: Dictionary in bridges():
		var bp: Vector2 = br.pos
		var bh: Vector2 = br.half_size
		if absf(p.x - bp.x) <= bh.x and absf(p.y - bp.y) <= bh.y:
			return {"kind": "bridge", "speed": 1.0, "walkable": true}
	var cx := brook_center_x(p.y)
	var hw := BROOK_HALF_W + 0.25 * cos(p.y * 0.14)
	if absf(p.x - cx) <= hw:
		return {"kind": "shallow", "speed": 0.70, "walkable": true}
	return {"kind": "ground", "speed": 1.0, "walkable": true}


static func building_by_id(id: String) -> Dictionary:
	for b: Dictionary in BUILDINGS:
		if str(b.id) == id:
			return b
	return {}
