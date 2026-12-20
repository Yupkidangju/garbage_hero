extends RefCounted
## v0.6.0 다층 지형 높이맵 — 2.0m 격자로 512x448m 확장하면서도 정점 수를 59,769개로 유지한다.

const Layout = preload("res://scripts/world/field_layout.gd")
const VillageLayout = preload("res://scripts/world/village_layout.gd")
const SUMMITS = [3.2, 4.1, 2.8, 2.2, 5.4, 4.3]
const BRIDGE_YAW := 0.0
const BRIDGE_REGIONS := [0, 3, 4]
const BRIDGE_HALF_LENGTH := 1.76
const BRIDGE_HALF_WIDTH := 0.75
const BRIDGE_RAMP_END := 2.14
const BRIDGE_DECK := 0.125
const CELL_SIZE := 2.0
const GRID_HALF_X := 130
const GRID_HALF_Z := 114
const HALF_X := 260
const HALF_Z := 228
const WIDTH := GRID_HALF_X * 2 + 1
const DEPTH := GRID_HALF_Z * 2 + 1


class Samples:
	var heights := PackedFloat32Array()
	var prefix := PackedInt32Array()


static var grids: Dictionary[int, Samples] = {}
static var hill_shapes := {}
static var _bridge_rects := {}
static var _crossing_specs := {}


static func _region_crossings(region: int) -> Array:
	if _crossing_specs.has(region):
		return _crossing_specs[region]
	var specs: Array = Layout.crossing_specs(region)
	_crossing_specs[region] = specs
	return specs


static func samples(region: int) -> Samples:
	if grids.has(region):
		return grids[region]
	var grid := Samples.new()
	grid.heights.resize(WIDTH * DEPTH)
	grid.prefix.resize((WIDTH + 1) * (DEPTH + 1))
	for row in DEPTH:
		var count := 0
		var wz := float((row - GRID_HALF_Z) * CELL_SIZE)
		for col in WIDTH:
			var wx := float((col - GRID_HALF_X) * CELL_SIZE)
			var h := sample_height(Vector2(wx, wz), region)
			grid.heights[row * WIDTH + col] = h
			count += int(h > 0.0)
			grid.prefix[(row + 1) * (WIDTH + 1) + col + 1] = grid.prefix[row * (WIDTH + 1) + col + 1] + count
	grids[region] = grid
	return grid


static func _region_bridges(region: int) -> Array:
	if _bridge_rects.has(region):
		return _bridge_rects[region]
	var rects := []
	for cr: Dictionary in _region_crossings(region):
		if cr.kind != "bridge":
			continue
		rects.append({"center": cr.pos, "half_size": cr.half_size})
	_bridge_rects[region] = rects
	return rects


static func walking_surface(p: Vector3, region: int, indoor := false) -> float:
	if region < 0:
		return 0.0 if indoor else VillageLayout.bridge_height_at(Vector2(p.x, p.z))
	var ground := altitude(Vector2(p.x, p.z), region)
	if region >= 0:
		for br: Dictionary in _region_bridges(region):
			var c: Vector2 = br.center
			var hs: Vector2 = br.half_size
			var dx := absf(p.x - c.x)
			var dz := absf(p.z - c.y)
			if dz <= hs.y + 0.002 and dx < hs.x:
				return maxf(ground, 0.22 * (1.0 - smoothstep(hs.x - 2.2, hs.x, dx)))
	if region not in BRIDGE_REGIONS:
		return ground
	var bridge := Layout.bridge_at(region)
	var deck := (p - Vector3(bridge.x, 0, bridge.y)).rotated(Vector3.UP, -BRIDGE_YAW)
	if absf(deck.z) > BRIDGE_HALF_WIDTH or absf(deck.x) >= BRIDGE_RAMP_END:
		return ground
	if absf(deck.x) <= BRIDGE_HALF_LENGTH:
		return BRIDGE_DECK
	var slope := inverse_lerp(BRIDGE_HALF_LENGTH - 0.01, BRIDGE_RAMP_END, absf(deck.x))
	return maxf(ground, lerpf(BRIDGE_DECK, -0.03, slope))


static func altitude(p: Vector2, region: int) -> float:
	if region < 0:
		return 0.0
	var scaled := p / CELL_SIZE
	var cell := scaled.floor()
	var fraction := scaled - cell
	var x := int(cell.x) + GRID_HALF_X
	var z := int(cell.y) + GRID_HALF_Z
	if x >= 0 and x < WIDTH - 1 and z >= 0 and z < DEPTH - 1:
		var grid := samples(region)
		var i := z * WIDTH + x
		var right := grid.heights[i + 1]
		var down := grid.heights[i + WIDTH]
		if fraction.x + fraction.y <= 1.0:
			var corner := grid.heights[i]
			return corner + (right - corner) * fraction.x + (down - corner) * fraction.y
		var far := grid.heights[i + WIDTH + 1]
		return far + (down - far) * (1.0 - fraction.x) + (right - far) * (1.0 - fraction.y)
	var base := cell * CELL_SIZE
	var b := sample_height(base + Vector2(CELL_SIZE, 0.0), region)
	var c := sample_height(base + Vector2(0.0, CELL_SIZE), region)
	if fraction.x + fraction.y <= 1.0:
		var a := sample_height(base, region)
		return a + (b - a) * fraction.x + (c - a) * fraction.y
	var d := sample_height(base + Vector2(CELL_SIZE, CELL_SIZE), region)
	return d + (c - d) * (1.0 - fraction.x) + (b - d) * (1.0 - fraction.y)


static func ridge_center(region: int) -> Vector2:
	return Layout.EAST[region][2]


static func is_flat(bounds: Rect2, region: int) -> bool:
	if region < 0:
		return true
	var bridge_bounds := Rect2(Layout.bridge_at(region) - Vector2(2.4, 1.2), Vector2(4.8, 2.4))
	if region in BRIDGE_REGIONS and bounds.intersects(bridge_bounds, true):
		return false
	for br: Dictionary in _region_bridges(region):
		var c: Vector2 = br.center
		var hs: Vector2 = br.half_size
		if bounds.intersects(Rect2(c - hs, hs * 2.0), true):
			return false
	var lo := Vector2i((bounds.position / CELL_SIZE).floor()) + Vector2i(GRID_HALF_X, GRID_HALF_Z)
	var hi := Vector2i((bounds.end / CELL_SIZE).ceil()) + Vector2i(GRID_HALF_X + 1, GRID_HALF_Z + 1)
	if lo.x < 0 or lo.y < 0 or hi.x > WIDTH or hi.y > DEPTH:
		return false
	var prefix := samples(region).prefix
	var top := lo.y * (WIDTH + 1)
	var bottom := hi.y * (WIDTH + 1)
	return prefix[bottom + hi.x] - prefix[top + hi.x] - prefix[bottom + lo.x] + prefix[top + lo.x] == 0


static func _hills(region: int) -> Array:
	if not hill_shapes.has(region):
		var shift := Vector2(float(region - 2) * 1.4, float(region % 3 - 1) * 2.2)
		hill_shapes[region] = [
			Rect2(ridge_center(region), Vector2(36, 42)),
			Rect2(Layout.WEST[region][4], Vector2(34, 30)),
			Rect2(Layout.CROSSROADS[region] + Vector2(10, 8), Vector2(28, 32)),
			Rect2(Vector2(-202, -112) + shift, Vector2(46, 44)),
			Rect2(Vector2(178, 124) + shift, Vector2(44, 42)),
			Rect2(Vector2(182, -124) + shift, Vector2(46, 44)),
			Rect2(Vector2(-196, 108) + shift, Vector2(44, 40)),
			Rect2(Vector2(-206, -4) + shift, Vector2(42, 42)),
			Rect2(Vector2(198, -10) + shift, Vector2(42, 40)),
		]
	return hill_shapes[region]


static func sample_height(p: Vector2, region: int) -> float:
	if region < 0:
		return 0.0
	var h := 0.0
	var summit := float(SUMMITS[region])
	var hills: Array = _hills(region)
	for i in hills.size():
		var hill: Rect2 = hills[i]
		var offset := (p - hill.position) / hill.size
		var roll := maxf(0.0, 1.0 - offset.length_squared())
		var weight := 1.0 if i == 0 else (0.72 if i < 3 else 0.58)
		h += summit * weight * roll * roll
	# 평탄 안전 구역: 입구, 보스 공터, 웨이포인트 18곳, 교량/여울 24곳 외곽, 사행 강 수변, 동부 연못/늪 수변에서는 0.0으로 눌러준다.
	var river_dist := maxf(0.0, absf(p.x - Layout.river_center_x(region, p.y)) - Layout.river_half_width(region, p.y))
	h *= smoothstep(3.0, 16.0, river_dist)
	h *= smoothstep(14.0, 28.0, p.distance_to(Layout.ENTRY))
	h *= smoothstep(18.0, 32.0, p.distance_to(Layout.ARENAS[region]))
	for wp: Vector2 in Layout.waypoint_positions(region):
		h *= smoothstep(5.5, 16.5, p.distance_to(wp))
	for cr: Dictionary in _region_crossings(region):
		var c: Vector2 = cr.pos
		var hs: Vector2 = cr.half_size
		var cdx := maxf(0.0, absf(p.x - c.x) - (hs.x + 2.5))
		var cdz := maxf(0.0, absf(p.y - c.y) - (hs.y + 2.5))
		h *= smoothstep(0.0, 12.0, Vector2(cdx, cdz).length())
	for pond: Dictionary in Layout.PONDS[region]:
		var pr := maxf(float(pond.rx), float(pond.ry)) * 1.25
		h *= smoothstep(pr, pr + 14.0, p.distance_to(pond.center))
	return maxf(0.0, h)
