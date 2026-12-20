extends RefCounted
## 지역 좌표는 카메라에 맞춘 지형 축의 미터 단위다 (v0.6.0: 512x448m 확장 + 곡선 수계 + O(1) LUT).

const BOUNDS := Rect2(-256, -224, 512, 448)
const DISTRICT_COUNT := 7
const ENTRY := Vector2(0, 176)
const FORK := Vector2(0, 144)
const ARENAS := [
	Vector2(-6, -170),
	Vector2(18, -172),
	Vector2(-18, -168),
	Vector2(10, -172),
	Vector2(20, -168),
	Vector2(-12, -170),
]
const WEST := [
	[Vector2(-26, 118), Vector2(-46, 72), Vector2(-58, 18), Vector2(-62, -40), Vector2(-52, -96), Vector2(-34, -142)],
	[Vector2(-30, 122), Vector2(-50, 82), Vector2(-62, 26), Vector2(-54, -28), Vector2(-46, -86), Vector2(-28, -144)],
	[Vector2(-22, 116), Vector2(-44, 76), Vector2(-56, 20), Vector2(-64, -36), Vector2(-54, -94), Vector2(-38, -140)],
	[Vector2(-28, 114), Vector2(-52, 74), Vector2(-60, 16), Vector2(-48, -38), Vector2(-56, -98), Vector2(-40, -142)],
	[Vector2(-24, 116), Vector2(-48, 78), Vector2(-62, 22), Vector2(-50, -34), Vector2(-48, -92), Vector2(-30, -140)],
	[Vector2(-28, 120), Vector2(-46, 70), Vector2(-64, 12), Vector2(-58, -42), Vector2(-46, -94), Vector2(-26, -138)],
]
const EAST := [
	[Vector2(26, 116), Vector2(54, 72), Vector2(74, 16), Vector2(68, -42), Vector2(52, -98), Vector2(28, -142)],
	[Vector2(28, 112), Vector2(58, 66), Vector2(78, 10), Vector2(82, -46), Vector2(64, -100), Vector2(40, -144)],
	[Vector2(30, 118), Vector2(52, 68), Vector2(74, 14), Vector2(66, -48), Vector2(46, -96), Vector2(20, -140)],
	[Vector2(32, 122), Vector2(62, 74), Vector2(70, 18), Vector2(80, -40), Vector2(58, -98), Vector2(30, -142)],
	[Vector2(30, 124), Vector2(56, 72), Vector2(76, 20), Vector2(64, -34), Vector2(72, -92), Vector2(44, -138)],
	[Vector2(28, 114), Vector2(54, 74), Vector2(72, 10), Vector2(62, -44), Vector2(50, -98), Vector2(24, -142)],
]
const CROSSROADS := [
	Vector2(-4, -10),
	Vector2(10, 26),
	Vector2(-6, -14),
	Vector2(-12, 20),
	Vector2(14, -8),
	Vector2(-6, 18),
]
# 기존 0~3 슬러그와 "grotto"는 구형 저장 호환을 위해 그대로 유지하고 외곽 2종을 끝에 추가한다.
const TITLES := [
	["mill", "mushrooms", "woodcutters", "old_oak", "lumber_camp", "moss_watch"],
	["aqueduct", "glass_vein", "caravan", "sundial", "mirage_well", "dune_arch"],
	["belfry", "epitaphs", "vigil", "mausoleum", "chapel_wreck", "ossuary_gate"],
	["sluice", "willow", "ferry", "lotus_pool", "sunken_dock", "root_altar"],
	["arch", "icefall", "trail_camp", "summit_cairn", "frozen_cabin", "glacier_span"],
	["furnace", "basalt", "ore_cart", "bellows", "derailed_yard", "ash_forge"],
]
const CACHE_SLUGS := ["grotto", "ruin", "lookout", "outpost", "shrine"]
const WAYPOINT_SLUGS := ["wp_entry", "wp_west", "wp_north"]
const CROSSING_ZS := [-182.0, -112.0, -8.0, 108.0]
const CROSSING_KINDS := ["ford", "bridge", "bridge", "ford"]

# 지역별 사행 강 해석 파라미터 — 충돌·높이·렌더·지도가 동일 곡선을 공유한다.
const RIVER_BASE_X := [-134.0, -140.0, -128.0, -136.0, -142.0, -130.0]
const RIVER_AMP1 := [20.0, 22.0, 16.0, 24.0, 18.0, 20.0]
const RIVER_AMP2 := [8.0, 9.0, 7.0, 10.0, 8.0, 8.0]
const RIVER_PHASE := [0.25, 1.15, 2.05, 0.70, 1.65, 2.55]

const PONDS := [
	[{"id": "0:pond_east", "kind": "shallow", "center": Vector2(168, 48), "rx": 14.0, "ry": 11.0, "phase": 0.4}],
	[{"id": "1:oasis_east", "kind": "shallow", "center": Vector2(170, 32), "rx": 15.0, "ry": 12.0, "phase": 1.1}],
	[{"id": "2:tarn_east", "kind": "shallow", "center": Vector2(166, 52), "rx": 14.0, "ry": 10.0, "phase": 2.0}],
	[
		{"id": "3:reed_marsh", "kind": "swamp", "center": Vector2(150, 44), "rx": 21.0, "ry": 15.0, "phase": 0.6},
		{"id": "3:temple_marsh", "kind": "swamp", "center": Vector2(172, -184), "rx": 19.0, "ry": 13.0, "phase": 1.8},
		{"id": "3:south_marsh", "kind": "swamp", "center": Vector2(88, 134), "rx": 16.0, "ry": 11.0, "phase": 2.7},
	],
	[{"id": "4:ice_pool", "kind": "shallow", "center": Vector2(166, 56), "rx": 15.0, "ry": 11.0, "phase": 0.9}],
	[{"id": "5:ash_pool", "kind": "shallow", "center": Vector2(168, 46), "rx": 13.0, "ry": 10.0, "phase": 2.3}],
]

const MapText = preload("res://data/map_ko.tres")

# 1m 정적 공간 LUT 캐시 (512x448) — 수계에서 떨어진 85%+ 영역을 O(1)로 즉시 반환한다.
const LUT_W := 512
const LUT_H := 448
const LUT_OX := -256
const LUT_OZ := -224
static var _lut_cache: Dictionary = {}
static var _river_rect_cache: Dictionary = {}

var routes: Array[PackedVector2Array] = []
var route_tiers := PackedInt32Array()
var landmarks: Array[Dictionary] = []
var pockets := PackedVector2Array()
var stream := PackedVector2Array()
var _stream_bounds := Rect2()
var river_spine := PackedVector2Array()
var river_widths := PackedFloat32Array()
var districts: Array[Dictionary] = []
var caches: Array[Dictionary] = []
var waters: Array[Dictionary] = []
var crossings: Array[Dictionary] = []
var sideareas: Array[Dictionary] = []
var waypoints: Array[Dictionary] = []
var area: int
var _near_water := PackedByteArray()
var _deep_prefix := PackedInt32Array()
var _river_outer_bounds := Rect2()


func _init(region: int) -> void:
	area = region
	var west := PackedVector2Array(WEST[region])
	var east := PackedVector2Array(EAST[region])
	var center: Vector2 = CROSSROADS[region]
	var arena: Vector2 = ARENAS[region]

	# 사행 강 중심선과 폭 샘플 (북→남 경계 밖까지 연결해 가장자리 끊김을 없앤다)
	river_spine = PackedVector2Array()
	river_widths = PackedFloat32Array()
	var deep_left := PackedVector2Array()
	var deep_right := PackedVector2Array()
	var shallow_left := PackedVector2Array()
	var shallow_right := PackedVector2Array()
	var z_step := 8.0
	var z := -232.0
	while z <= 232.001:
		var cx := river_center_x(region, z)
		var hw := river_half_width(region, z)
		var shw := hw + 3.0
		river_spine.append(Vector2(cx, z))
		river_widths.append(hw)
		deep_left.append(Vector2(cx - hw, z))
		deep_right.append(Vector2(cx + hw, z))
		shallow_left.append(Vector2(cx - shw, z))
		shallow_right.append(Vector2(cx + shw, z))
		z += z_step
	deep_right.reverse()
	shallow_right.reverse()
	var deep_poly := deep_left
	deep_poly.append_array(deep_right)
	var shallow_poly := shallow_left
	shallow_poly.append_array(shallow_right)
	var river_aabb := deep_rect(region)

	# 횡단 지점 4곳 (북부 여울, 북부 교량, 중앙 교량, 남부 여울) — 정적 헬퍼를 단일 원천으로 사용한다.
	crossings = crossing_specs(region)

	# 수계 목록 (렌더/지도/질의 공통 곡선 폴리곤)
	waters = [
		{"id": "%d:river_bank" % region, "kind": "shallow", "rect": river_aabb.grow(3.0), "polygon": shallow_poly, "is_river": true},
		{"id": "%d:river" % region, "kind": "deep", "rect": river_aabb, "polygon": deep_poly, "is_river": true},
	]
	_river_outer_bounds = river_aabb.grow(5.5)
	for pond: Dictionary in PONDS[region]:
		var poly := _organic_polygon(pond.center, float(pond.rx), float(pond.ry), float(pond.phase), 28)
		var p_rect := _poly_bounds(poly).grow(0.35)
		waters.append({
			"id": pond.id, "kind": pond.kind, "rect": p_rect, "polygon": poly,
			"center": pond.center, "rx": float(pond.rx), "ry": float(pond.ry),
			"phase": float(pond.phase), "is_river": false,
		})

	# 7개 소지역 (0~4는 기존 역할 유지, 5~6은 외곽 중부 확장)
	var centers := district_centers(region)
	for i in DISTRICT_COUNT:
		var pos: Vector2 = centers[i]
		districts.append({
			"id": "%d:district_%d" % [region, i],
			"pos": pos,
			"label": "district_%d_%d" % [region, i],
			"name": MapText.get_message("district_%d_%d" % [region, i]),
			"bounds": Rect2(pos - Vector2(46, 38), Vector2(92, 76)).intersection(BOUNDS),
		})

	var grotto: Vector2 = districts[2].pos + Vector2(-8, -4)
	var ruin: Vector2 = districts[3].pos
	var lookout: Vector2 = districts[1].pos
	var outpost: Vector2 = districts[5].pos + Vector2(-10, -8)
	var shrine: Vector2 = districts[6].pos + Vector2(8, -10)

	# 2계층 도로망 (tier 0: 주도로 4.2m, 1: 보조로 3.0m, 2: 오솔길 2.1m)
	var bridge := bridge_at(region)
	var north_ford: Dictionary = crossings[0]
	var north_br: Dictionary = crossings[1]
	var mid_br: Dictionary = crossings[2]
	var ford: Dictionary = crossings[3]
	routes.clear()
	route_tiers = PackedInt32Array()

	# 0, 1: 서/동 주도로 본선
	for branch in [west, east]:
		var road := PackedVector2Array([ENTRY, FORK])
		road.append_array(branch)
		road.append(arena)
		_add_route(road, 0)
	# 2: 작은 개울 다리 → 중앙 교차로 → 동부 본선 (다리 전후 수평 구간으로 스플라인 Z 이탈 차단)
	_add_route(PackedVector2Array([west[2], bridge - Vector2(4, 0), bridge, bridge + Vector2(4, 0), bridge + Vector2(10, 0), center, east[2]]), 1)
	# 3: 서부→중앙→동부 대각 보조로
	_add_route(PackedVector2Array([west[0], center + Vector2(-12, 24), center, center + Vector2(14, -28), east[5]]), 1)
	# 4: 남부 여울 통과 외곽 주도로 (world.gd 치유사/상인 후보 0)
	_add_route(PackedVector2Array([
		ENTRY, Vector2(-34, 152), Vector2(-68, 126),
		ford.pos + Vector2(ford.half_size.x + 12.0, 0),
		ford.pos + Vector2(ford.half_size.x + 2.0, 0),
		ford.pos - Vector2(ford.half_size.x + 2.0, 0),
		ford.pos - Vector2(ford.half_size.x + 12.0, 0),
		districts[0].pos, Vector2(-214, 52), districts[5].pos,
	]), 0)
	# 5: 동부 외곽 순환 주도로 (world.gd 상인 후보 1)
	_add_route(PackedVector2Array([
		ENTRY, Vector2(68, 158), lookout,
		Vector2(204, 58), districts[6].pos,
		Vector2(204, -68), ruin, Vector2(114, -162), arena,
	]), 0)
	# 6: 북부 교량 → 숨은 동굴길
	_add_route(PackedVector2Array([
		west[4],
		north_br.pos + Vector2(north_br.half_size.x + 12.0, 0),
		north_br.pos + Vector2(north_br.half_size.x + 2.0, 0),
		north_br.pos - Vector2(north_br.half_size.x + 2.0, 0),
		north_br.pos - Vector2(north_br.half_size.x + 12.0, 0),
		grotto + Vector2(0, 6), grotto,
	]), 1)
	# 7: 서부 외곽 북부 순환 → 북부 여울 직선 통과 → 보스 공터
	_add_route(PackedVector2Array([
		districts[5].pos, Vector2(-226, -62), Vector2(-232, -116), Vector2(-196, -172),
		north_ford.pos - Vector2(north_ford.half_size.x + 10.0, 0),
		north_ford.pos - Vector2(north_ford.half_size.x + 2.0, 0),
		north_ford.pos + Vector2(north_ford.half_size.x + 2.0, 0),
		north_ford.pos + Vector2(north_ford.half_size.x + 10.0, 0),
		Vector2(-50, -180), arena,
	]), 1)
	# 8: 중앙 교량 → 서부 중부 (world.gd 상인 후보 2)
	_add_route(PackedVector2Array([
		west[2],
		mid_br.pos + Vector2(mid_br.half_size.x + 12.0, 0),
		mid_br.pos + Vector2(mid_br.half_size.x + 2.0, 0),
		mid_br.pos - Vector2(mid_br.half_size.x + 2.0, 0),
		mid_br.pos - Vector2(mid_br.half_size.x + 12.0, 0),
		districts[5].pos,
	]), 1)
	# 9~11: 동부 외곽 연결 오솔길
	_add_route(PackedVector2Array([east[1], Vector2(124, 96), lookout]), 2)
	_add_route(PackedVector2Array([east[3], Vector2(138, -2), districts[6].pos]), 2)
	_add_route(PackedVector2Array([east[4], Vector2(132, -110), ruin]), 2)

	# 7개 랜드마크 (기존 4 + grotto + 신규 외곽 2)
	var lm_west_mid: Vector2 = districts[5].pos + Vector2(6, 6)
	var lm_east_mid: Vector2 = districts[6].pos + Vector2(-6, 6)
	var anchors := [west[2], east[2], center, west[5], grotto, lm_west_mid, lm_east_mid]
	var labels := [TITLES[region][0], TITLES[region][1], TITLES[region][2], TITLES[region][3], "grotto", TITLES[region][4], TITLES[region][5]]
	for i in anchors.size():
		var key: String = labels[i]
		landmarks.append({"id": "%d:%s" % [region, key], "label": "landmark_" + key, "pos": anchors[i]})

	# 5개 보물함 (기존 3 + outpost + shrine)
	var cache_hubs := [grotto, ruin, lookout, outpost, shrine]
	for i in CACHE_SLUGS.size():
		var p: Vector2 = cache_hubs[i]
		var kind: String = CACHE_SLUGS[i]
		var title := MapText.get_message("cache_%d_%s" % [region, kind])
		sideareas.append({"id": "%d:%s" % [region, kind], "kind": kind, "pos": p, "name": title})
		if i > 0:
			var cache_pos := p + Vector2(4, 2)
			var base_hub: Vector2 = districts[5].pos if i == 3 else (districts[6].pos if i == 4 else p)
			if i >= 3:
				_add_route(PackedVector2Array([base_hub, p, cache_pos]), 2)
			else:
				_add_route(PackedVector2Array([p, cache_pos]), 2)
			p = cache_pos
		caches.append({"id": "%d:cache_%s" % [region, kind], "pos": p, "name": title, "label": "cache_%d_%s" % [region, kind]})

	# 3개 중계 웨이포인트 (입구, 서부 강 건너 중부, 동북부 전초지)
	var wp_positions := waypoint_positions(region)
	for i in WAYPOINT_SLUGS.size():
		var slug: String = WAYPOINT_SLUGS[i]
		var wp_name := MapText.get_message("wp_%d_%s" % [region, slug])
		if wp_name.is_empty() or wp_name == "wp_%d_%s" % [region, slug]:
			wp_name = MapText.get_message(slug)
		waypoints.append({
			"id": "%d:%s" % [region, slug],
			"slug": slug,
			"name": wp_name,
			"pos": wp_positions[i],
			"default_active": i == 0,
		})
	_add_route(PackedVector2Array([districts[5].pos, districts[5].pos + Vector2(8.0, 14.0), wp_positions[1]]), 2)
	_add_route(PackedVector2Array([districts[3].pos, districts[3].pos + Vector2(-8.0, 16.0), wp_positions[2]]), 2)

	# 스폰 포켓 수집 (도로 변 + 중간점 — 넓은 필드 전반에 고루 분포)
	for road_idx in routes.size():
		var road := routes[road_idx]
		for i in road.size() - 1:
			var point := road[i]
			if point.distance_to(ENTRY) > 7.5 and not pockets.has(point):
				pockets.append(point)
			var seg_len := road[i].distance_to(road[i + 1])
			var mids := clampi(int(seg_len / 12.0), 1, 6)
			for m in mids:
				var t := float(m + 1) / float(mids + 1)
				pockets.append(road_at(road, i, t))

	# 동부 주도로와 보스 공터 서쪽 사이 작은 개울 (Catmull-Rom 3m 리샘플링 단일 원천)
	var raw_stream := PackedVector2Array([
		Vector2(-72, 134),
		west[1] + Vector2(-14, 10),
		Vector2(bridge.x - 10.0, bridge.y + 30.0),
		bridge + Vector2(-2.0, 12.0),
		bridge,
		bridge + Vector2(-2.0, -14.0),
		west[3] + Vector2(-10, -4),
		west[4] + Vector2(-10, -8),
		west[5] + Vector2(-12, -10),
		arena + Vector2(-22, -18),
	])
	stream = _resample_catmull_rom(raw_stream, 3.0)
	_stream_bounds = Rect2(stream[0], Vector2.ZERO)
	for point in stream:
		_stream_bounds = _stream_bounds.expand(point)
	_stream_bounds = _stream_bounds.grow(0.90)

	_ensure_lut()

	# D0 밀도 및 오프로드 무인 공백 보강용 결정론적 보조 스폰 포켓 (LUT 준비 후 필터)
	for d: Dictionary in districts:
		var dc: Vector2 = d.pos
		for rad: float in [18.0, 28.0]:
			for k in 6:
				var sp := dc + Vector2.from_angle(TAU * float(k) / 6.0 + rad * 0.05) * rad
				if not BOUNDS.grow(-22.0).has_point(sp):
					continue
				if not clear_for_body(sp, 2.0) or surface_at(sp).kind == "deep":
					continue
				var too_close := false
				for existing: Vector2 in pockets:
					if existing.distance_squared_to(sp) < 10.0 * 10.0:
						too_close = true
						break
				if not too_close:
					pockets.append(sp)
	var gx := -234.0
	while gx <= 234.0:
		var gz := -202.0
		while gz <= 202.0:
			var gp := Vector2(gx, gz)
			if BOUNDS.grow(-22.0).has_point(gp) and clear_for_body(gp, 2.0) and surface_at(gp).kind != "deep":
				var too_close := false
				for existing: Vector2 in pockets:
					if existing.distance_squared_to(gp) < 16.0 * 16.0:
						too_close = true
						break
				if not too_close:
					pockets.append(gp)
			gz += 36.0
		gx += 36.0


func _add_route(road: PackedVector2Array, tier: int) -> void:
	routes.append(road)
	route_tiers.append(tier)


static func river_center_x(region: int, z: float) -> float:
	var r := clampi(region, 0, 5)
	var ph: float = RIVER_PHASE[r]
	return RIVER_BASE_X[r] + RIVER_AMP1[r] * sin(z * 0.022 + ph) + RIVER_AMP2[r] * sin(z * 0.047 - ph * 0.6)


static func river_half_width(region: int, z: float) -> float:
	var r := clampi(region, 0, 5)
	return 6.2 + 1.6 * sin(z * 0.031 + RIVER_PHASE[r] * 1.4)


static func deep_rect(region: int) -> Rect2:
	if _river_rect_cache.has(region):
		return _river_rect_cache[region]
	var min_x := INF
	var max_x := -INF
	var z := -232.0
	while z <= 232.001:
		var cx := river_center_x(region, z)
		var hw := river_half_width(region, z)
		min_x = minf(min_x, cx - hw)
		max_x = maxf(max_x, cx + hw)
		z += 4.0
	var rect := Rect2(min_x, -232.0, max_x - min_x, 464.0)
	_river_rect_cache[region] = rect
	return rect


static func _organic_polygon(center: Vector2, rx: float, ry: float, phase: float, count: int) -> PackedVector2Array:
	var poly := PackedVector2Array()
	for i in count:
		var theta := TAU * float(i) / float(count)
		var mod := 1.0 + 0.14 * cos(2.0 * theta + phase) + 0.09 * sin(3.0 * theta - phase * 0.7)
		poly.append(center + Vector2(cos(theta) * rx * mod, sin(theta) * ry * mod))
	return poly


static func _point_in_organic(water: Dictionary, p: Vector2) -> bool:
	var d: Vector2 = p - (water.center as Vector2)
	var nx := d.x / float(water.rx)
	var ny := d.y / float(water.ry)
	var r := sqrt(nx * nx + ny * ny)
	if r > 1.24:
		return false
	if r < 0.76:
		return true
	var theta := atan2(ny, nx)
	var ph := float(water.phase)
	var mod := 1.0 + 0.14 * cos(2.0 * theta + ph) + 0.09 * sin(3.0 * theta - ph * 0.7)
	return r <= mod


static func _poly_bounds(poly: PackedVector2Array) -> Rect2:
	if poly.is_empty():
		return Rect2()
	var b := Rect2(poly[0], Vector2.ZERO)
	for p in poly:
		b = b.expand(p)
	return b


static func valid_cache(region: int, id: String) -> bool:
	if region < 0 or region > 5:
		return false
	for slug: String in CACHE_SLUGS:
		if id == "%d:cache_%s" % [region, slug]:
			return true
	return false


static func waypoint_ids(region: int) -> Array[String]:
	var result: Array[String] = []
	if region < 0 or region > 5:
		return result
	for slug: String in WAYPOINT_SLUGS:
		result.append("%d:%s" % [region, slug])
	return result


static func valid_waypoint(region: int, id: String) -> bool:
	if region < 0 or region > 5:
		return false
	for slug: String in WAYPOINT_SLUGS:
		if id == "%d:%s" % [region, slug]:
			return true
	return false


func district_at(point: Vector2) -> String:
	var nearest := INF
	var found := ""
	for district in districts:
		var distance := point.distance_squared_to(district.pos)
		if distance < nearest:
			nearest = distance
			found = district.id
	return found


static func district_centers(region: int) -> Array[Vector2]:
	var r := clampi(region, 0, 5)
	var shift := Vector2(float(r - 2) * 1.4, float(r % 3 - 1) * 2.2)
	var base := [
		Vector2(-196, 108),
		Vector2(178, 124),
		Vector2(-202, -112),
		Vector2(182, -124),
		CROSSROADS[r],
		Vector2(-206, -4),
		Vector2(198, -10),
	]
	var result: Array[Vector2] = []
	for i in DISTRICT_COUNT:
		result.append(base[i] + (shift if i != 4 else Vector2.ZERO))
	return result


static func waypoint_positions(region: int) -> Array[Vector2]:
	var dc := district_centers(region)
	return [
		ENTRY + Vector2(7.0, -5.0),
		dc[5] + Vector2(12.0, 10.0),
		dc[3] + Vector2(-12.0, 12.0),
	]


static func crossing_specs(region: int) -> Array[Dictionary]:
	var r := clampi(region, 0, 5)
	var specs: Array[Dictionary] = []
	var crossing_ids := ["north_ford", "north_bridge", "mid_bridge", "river_ford"]
	for i in CROSSING_ZS.size():
		var cz: float = CROSSING_ZS[i]
		var kind: String = CROSSING_KINDS[i]
		var half_y := 2.4 if kind == "bridge" else 3.0
		var rx_min := INF
		var rx_max := -INF
		for k in 9:
			var sz := cz - half_y + float(k) * (half_y * 2.0) / 8.0
			var scx := river_center_x(r, sz)
			var shw := river_half_width(r, sz)
			rx_min = minf(rx_min, scx - shw)
			rx_max = maxf(rx_max, scx + shw)
		var bank_pad := 5.5
		var mid_x := (rx_min + rx_max) * 0.5
		var half_x := (rx_max - rx_min) * 0.5 + bank_pad
		specs.append({
			"id": "%d:%s" % [r, crossing_ids[i]],
			"kind": kind,
			"pos": Vector2(mid_x, cz),
			"half_size": Vector2(half_x, half_y),
		})
	return specs


static func _resample_catmull_rom(points: PackedVector2Array, step_dist: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	if points.size() < 2:
		return points.duplicate()
	for i in points.size() - 1:
		var a := points[maxi(0, i - 1)]
		var b := points[i]
		var c := points[i + 1]
		var d := points[mini(points.size() - 1, i + 2)]
		var seg_len := b.distance_to(c)
		var steps := maxi(2, ceili(seg_len / maxf(0.5, step_dist)))
		for k in steps:
			out.append(b.cubic_interpolate(c, a, d, float(k) / float(steps)))
	out.append(points[points.size() - 1])
	return out


func _ensure_lut() -> void:
	if _lut_cache.has(area):
		var cached: Dictionary = _lut_cache[area]
		_near_water = cached.near
		_deep_prefix = cached.deep_prefix
		return
	var near := PackedByteArray()
	near.resize(LUT_W * LUT_H)
	var prefix := PackedInt32Array()
	prefix.resize((LUT_W + 1) * (LUT_H + 1))

	var river_box := _river_outer_bounds.grow(2.5)
	var stream_box := _stream_bounds.grow(2.5)
	var pond_boxes: Array[Rect2] = []
	for water in waters:
		if not water.is_river:
			pond_boxes.append((water.rect as Rect2).grow(2.5))
	var crossing_boxes: Array[Rect2] = []
	for cr: Dictionary in crossings:
		var cp: Vector2 = cr.pos
		var chs: Vector2 = cr.half_size
		crossing_boxes.append(Rect2(cp - chs, chs * 2.0).grow(1.5))
	if area in [0, 3, 4]:
		crossing_boxes.append(Rect2(bridge_at(area) - Vector2(2.14, 0.75), Vector2(4.28, 1.50)).grow(1.5))

	for row in LUT_H:
		var z := float(LUT_OZ + row)
		var r_cx := river_center_x(area, z)
		var r_hw := river_half_width(area, z)
		# 인접 z ±3m의 최대 강 반폭/중심 드리프트 및 floori() 1m 좌측 오프셋을 보수적으로 포함한다.
		var r_min_x := r_cx - r_hw
		var r_max_x := r_cx + r_hw
		for dz: float in [-3.0, -2.0, -1.0, 0.0, 1.0, 2.0, 3.0]:
			var nc := river_center_x(area, z + dz)
			var nh := river_half_width(area, z + dz)
			r_min_x = minf(r_min_x, nc - nh)
			r_max_x = maxf(r_max_x, nc + nh)
		var row_deep_sum := 0
		var row_off := row * LUT_W
		var prow := (row + 1) * (LUT_W + 1)
		var prev_prow := row * (LUT_W + 1)
		var in_river_z := z >= river_box.position.y - 1.0 and z <= river_box.end.y
		var in_stream_z := z >= stream_box.position.y - 1.0 and z <= stream_box.end.y
		var z_ponds := false
		for pb in pond_boxes:
			if z >= pb.position.y - 1.0 and z <= pb.end.y:
				z_ponds = true
				break
		var z_crossings: Array[Rect2] = []
		for cb in crossing_boxes:
			if z >= cb.position.y - 1.0 and z <= cb.end.y:
				z_crossings.append(cb)
		for col in LUT_W:
			var x := float(LUT_OX + col)
			var flags := 0
			var is_deep_cell := 0
			# 깊은물(강) 3.6m 근접 여부 & 1x1m 셀 겹침 여부(보수적 — 거짓 양성 차단)
			if in_river_z and x >= r_min_x - 6.5 and x <= r_max_x + 6.5:
				flags |= 1
				if x >= r_min_x - 3.6 and x <= r_max_x + 3.6:
					flags |= 2
					if _cell_hits_river_deep(x, z):
						is_deep_cell = 1
			if in_stream_z and x >= stream_box.position.x - 1.0 and x <= stream_box.end.x:
				flags |= 1
			if z_ponds:
				for pb in pond_boxes:
					if x >= pb.position.x - 1.0 and x <= pb.end.x:
						flags |= 1
						break
			for cb in z_crossings:
				if x >= cb.position.x - 1.0 and x <= cb.end.x:
					flags |= 1
					break
			near[row_off + col] = flags
			row_deep_sum += is_deep_cell
			prefix[prow + col + 1] = prefix[prev_prow + col + 1] + row_deep_sum
	_near_water = near
	_deep_prefix = prefix
	_lut_cache[area] = {"near": near, "deep_prefix": prefix}


func _cell_hits_river_deep(x: float, z: float) -> bool:
	# [x, x+1] x [z, z+1] 셀이 교량/여울로 완전히 덮이지 않고 깊은 강과 닿는지 보수적 검사.
	var covered := false
	for crossing in crossings:
		var cr := Rect2(crossing.pos - crossing.half_size, crossing.half_size * 2.0)
		if cr.encloses(Rect2(x, z, 1.0, 1.0)):
			covered = true
			break
	if covered:
		return false
	for sz: float in [z, z + 0.5, z + 1.0]:
		var cx := river_center_x(area, sz)
		var hw := river_half_width(area, sz)
		if x + 1.0 >= cx - hw and x <= cx + hw:
			return true
	return false


func _surface_analytic(point: Vector2) -> Dictionary:
	if not BOUNDS.has_point(point):
		return {"kind": "boundary", "speed": 0.0, "walkable": false}
	if area in [0, 3, 4]:
		var small_bridge := point - bridge_at(area)
		if absf(small_bridge.x) < 2.14 and absf(small_bridge.y) <= 0.75:
			return {"kind": "bridge", "speed": 1.0, "walkable": true}
	for crossing in crossings:
		if Rect2(crossing.pos - crossing.half_size, crossing.half_size * 2.0).has_point(point):
			return {
				"kind": "bridge" if crossing.kind == "bridge" else "shallow",
				"speed": 1.0 if crossing.kind == "bridge" else 0.7,
				"walkable": true,
			}
	var kind := "ground"
	if _river_outer_bounds.has_point(point):
		var d := absf(point.x - river_center_x(area, point.y))
		var hw := river_half_width(area, point.y)
		if d <= hw:
			kind = "deep"
		elif d <= hw + 3.0:
			kind = "shallow"
	if kind == "ground":
		for water in waters:
			if water.is_river:
				continue
			if (water.rect as Rect2).has_point(point) and _point_in_organic(water, point):
				kind = water.kind
				break
	if kind == "ground" and _stream_bounds.has_point(point):
		for i in stream.size() - 1:
			if Geometry2D.get_closest_point_to_segment(point, stream[i], stream[i + 1]).distance_squared_to(point) < 0.82 * 0.82:
				kind = "shallow"
				break
	return {
		"kind": kind,
		"speed": 0.6 if kind == "swamp" else (0.7 if kind == "shallow" else (0.0 if kind == "deep" else 1.0)),
		"walkable": kind != "deep",
	}


func surface_at(point: Vector2) -> Dictionary:
	if not BOUNDS.has_point(point):
		return {"kind": "boundary", "speed": 0.0, "walkable": false}
	var cx := clampi(floori(point.x) - LUT_OX, 0, LUT_W - 1)
	var cz := clampi(floori(point.y) - LUT_OZ, 0, LUT_H - 1)
	if (_near_water[cz * LUT_W + cx] & 1) == 0:
		return {"kind": "ground", "speed": 1.0, "walkable": true}
	return _surface_analytic(point)


func speed_at(point: Vector2) -> float:
	if not BOUNDS.has_point(point):
		return 0.0
	var cx := clampi(floori(point.x) - LUT_OX, 0, LUT_W - 1)
	var cz := clampi(floori(point.y) - LUT_OZ, 0, LUT_H - 1)
	if (_near_water[cz * LUT_W + cx] & 1) == 0:
		return 1.0
	return float(_surface_analytic(point).speed)


func _walkable_analytic(point: Vector2) -> bool:
	if not BOUNDS.has_point(point):
		return false
	for crossing in crossings:
		if Rect2(crossing.pos - crossing.half_size, crossing.half_size * 2.0).has_point(point):
			return true
	if _river_outer_bounds.has_point(point):
		if absf(point.x - river_center_x(area, point.y)) <= river_half_width(area, point.y):
			return false
	return true


func walkable_at(point: Vector2) -> bool:
	if not BOUNDS.has_point(point):
		return false
	var cx := clampi(floori(point.x) - LUT_OX, 0, LUT_W - 1)
	var cz := clampi(floori(point.y) - LUT_OZ, 0, LUT_H - 1)
	if (_near_water[cz * LUT_W + cx] & 2) == 0:
		return true
	return _walkable_analytic(point)


func clear_for_body(point: Vector2, radius: float) -> bool:
	if not BOUNDS.grow(-radius - 0.01).has_point(point):
		if not walkable_at(point):
			return false
		for i in 8:
			if not walkable_at(point + Vector2.from_angle(TAU * i / 8.0) * radius):
				return false
		return true
	if radius <= 1.8:
		var cx := clampi(floori(point.x) - LUT_OX, 0, LUT_W - 1)
		var cz := clampi(floori(point.y) - LUT_OZ, 0, LUT_H - 1)
		if (_near_water[cz * LUT_W + cx] & 2) == 0:
			return true
	if not walkable_at(point):
		return false
	for i in 8:
		if not walkable_at(point + Vector2.from_angle(TAU * i / 8.0) * radius):
			return false
	return true


func entirely_walkable(footprint: Rect2) -> bool:
	var envelope := footprint.grow(0.01)
	if not BOUNDS.encloses(envelope):
		return false
	var x0 := clampi(floori(envelope.position.x) - LUT_OX, 0, LUT_W)
	var z0 := clampi(floori(envelope.position.y) - LUT_OZ, 0, LUT_H)
	var x1 := clampi(ceili(envelope.end.x) - LUT_OX, 0, LUT_W)
	var z1 := clampi(ceili(envelope.end.y) - LUT_OZ, 0, LUT_H)
	var stride := LUT_W + 1
	var count := _deep_prefix[z1 * stride + x1] - _deep_prefix[z0 * stride + x1] - _deep_prefix[z1 * stride + x0] + _deep_prefix[z0 * stride + x0]
	return count == 0


func deep_escape_score(point: Vector2, radius := 0.0) -> float:
	if not _river_outer_bounds.grow(radius).has_point(point):
		return 0.0
	for crossing in crossings:
		if Rect2(crossing.pos - crossing.half_size, crossing.half_size * 2.0).has_point(point):
			return 0.0
	var d := absf(point.x - river_center_x(area, point.y))
	var hw := river_half_width(area, point.y)
	return maxf(0.0, hw + radius - d)


func river_distance(point: Vector2) -> float:
	var d := absf(point.x - river_center_x(area, point.y))
	return maxf(0.0, d - river_half_width(area, point.y))


func bank_distance(point: Vector2) -> float:
	var best := river_distance(point)
	for water in waters:
		if water.is_river:
			continue
		var c: Vector2 = water.center
		var dd := maxf(0.0, point.distance_to(c) - maxf(float(water.rx), float(water.ry)) * 1.15)
		best = minf(best, dd)
	return best


static func bridge_at(region: int) -> Vector2:
	return WEST[region][2] + Vector2(12, 0)


static func road_at(road: PackedVector2Array, index: int, t: float) -> Vector2:
	return road[index].cubic_interpolate(road[index + 1], road[maxi(0, index - 1)], road[mini(road.size() - 1, index + 2)], t)
