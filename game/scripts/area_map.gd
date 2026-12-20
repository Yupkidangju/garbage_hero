extends Control

signal waypoint_clicked(waypoint_id: String)
signal view_changed

const S = preload("res://scripts/hud_style.gd")
const Text = preload("res://data/map_ko.tres")
const Height = preload("res://scripts/world/height.gd")
const VillageLayout = preload("res://scripts/world/village_layout.gd")
const FogOfWar = preload("res://scripts/world/fog_of_war.gd")
const Monsters = preload("res://data/monsters.gd")
const PALETTES := ["8fa27e","839e74","c6aa74","8e9792","7a988b","adc1c6","9c7f6f"]
const CANOPY_PALETTES := [
	["496d49", "638a57", "86a868"],
	["658a6c", "7ba07c", "a6c297"],
	["6c5947", "8f7455", "b49567"],
	["46695a", "5d8571", "85a684"],
	["557882", "7298a1", "c7dde0"],
	["5e4b45", "7a5f56", "a3755d"],
]
const PAPER := Color("#ebdab0")
const ROAD := Color("#f4e3b8")
const INK := Color("#233635")
const SEPIA := Color("#544634")
const WATER := Color("#63949c")
const MIN_ZOOM := 1.0
const MAX_ZOOM := 3.0
const FIELD_CHART_SIZE := Vector2i(1024, 896)
const TOWN_CHART_SIZE := Vector2i(768, 604)
const INTERIOR_CHART_SIZE := Vector2i(512, 448)
const DOOR_ICONS := {"door_shop": "shop", "door_inn": "inn", "door_elder": "elder", "door_chest": "chest"}
static var use_prebaked := true
static var _charts: Dictionary = {}

var map_data: Dictionary = {}
var text_scale := 1.0
var zoom := 1.0
var pan_norm := Vector2(0.5, 0.5)
var filters := {"waypoints": true, "caches": true, "landmarks": true, "services": true}
var hovered_waypoint := ""
var _map_texture: Texture2D
var _fog_texture: Texture2D
var _fog_version := -1
var _font: Font
var _dragging := false
var _drag_moved := false
var _drag_start := Vector2.ZERO
var _drag_last := Vector2.ZERO
var _last_chart := Rect2()


static func snapshot(world, player, director) -> Dictionary:
	if not is_instance_valid(world) or not is_instance_valid(player):
		return {}
	var data: Dictionary = world.map_data().duplicate()
	if data.is_empty():
		return {}
	var inverse: Transform3D = data.transform.affine_inverse()
	data["region"] = world.region
	if world.region >= 0:
		data["arena"] = _flat(inverse * world.boss_point())
	data["footprints"] = _footprints(world, data, inverse)
	data["player"] = _flat(inverse * player.global_position)
	data["facing"] = _flat(inverse.basis * player.facing).normalized()
	var points := {}
	var services: Dictionary = world.service_points()
	for key in services:
		if key == "traveler" and not world.traveler_visible:
			continue
		if key == "field_merchant" and not world.merchant_discovered:
			continue
		points[key] = _flat(inverse * services[key])
	data["points"] = points
	data["opened_caches"] = director.state.get("opened_caches", []) if is_instance_valid(director) else []
	if world.region >= 0 and world.has_method("waypoint_points"):
		var wps := []
		for wp: Dictionary in world.waypoint_points():
			wps.append({"id": wp.id, "name": wp.name, "pos": _flat(inverse * wp.pos), "active": bool(wp.active)})
		data["waypoints"] = wps
	if world.region >= 0 and world.has_method("fog_bytes"):
		data["fog_bytes"] = world.fog_bytes()
		data["fog_progress"] = world.fog_progress()
		data["fog_version"] = world.fog_version()
	if is_instance_valid(director) and not str(director.boss_key).is_empty():
		var alive := is_instance_valid(director.boss)
		var pos: Vector3 = director.boss.global_position if alive else world.boss_point()
		var phase: String = director.state.get("phase", "boss")
		var minis: int = int(director.state.get("minis", 0))
		var title := ""
		if phase in ["mini", "boss"]:
			title = str(Monsters.NAMES.get_message(Monsters.display_key(world.region, phase, minis)))
			if title.is_empty():
				title = S.t(phase + str(world.region))
		data["guardian"] = {"pos": _flat(inverse * pos), "phase": phase, "pending": not alive, "title": title}
	elif is_instance_valid(director) and is_instance_valid(director.get("named_boss")):
		var nb: Node3D = director.named_boss
		data["guardian"] = {"pos": _flat(inverse * nb.global_position), "phase": "named", "pending": false, "title": str(nb.get("display_name")), "is_named": true}
	return data


static func chart_texture(data: Dictionary) -> Texture2D:
	return _chart(data)


static func _flat(pos: Vector3) -> Vector2:
	return Vector2(pos.x, pos.z)


static func _footprints(world, data: Dictionary, inverse: Transform3D) -> Array:
	var key := "%s:%d:%d" % [str(data.get("chart_id", data.get("region", -1))), data.roads.get_instance_id(), int(world.traveler_visible)]
	if str(world.get_meta("map_footprint_key", "")) == key:
		return world.get_meta("map_footprints")
	var shapes := []
	var bounds: Rect2 = data.bounds
	var border := PackedVector2Array([bounds.position, Vector2(bounds.end.x, bounds.position.y),
		bounds.end, Vector2(bounds.position.x, bounds.end.y)])
	for node: CollisionShape3D in world.axes.find_children("*", "CollisionShape3D", true, false):
		var parent_body: Node = node.get_parent()
		if parent_body != null and parent_body.get_meta("boundary_wall", false):
			continue
		var box := node.shape as BoxShape3D
		if box == null or node.disabled or not node.is_visible_in_tree():
			continue
		if box.size.y < 0.4 or maxf(box.size.x, box.size.z) > 10.0:
			continue
		var half := Vector2(box.size.x, box.size.z) * 0.5
		var xform: Transform3D = inverse * node.global_transform
		var polygon := PackedVector2Array()
		for corner in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
			var p: Vector2 = corner * half
			polygon.append(_flat(xform * Vector3(p.x, 0, p.y)))
		for part in Geometry2D.intersect_polygons(polygon, border):
			shapes.append({"polygon": part, "small": maxf(box.size.x, box.size.z) < 0.72})
	world.set_meta("map_footprint_key", key)
	world.set_meta("map_footprints", shapes)
	return shapes


func _ready() -> void:
	name = "AreaMap"
	mouse_filter = Control.MOUSE_FILTER_STOP
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_font = S.font_weight(get_theme_default_font(), 550)
	if not map_data.is_empty():
		_map_texture = _chart(map_data)
		_refresh_fog_texture()
	resized.connect(_fit)
	_fit()


func _fit() -> void:
	var narrow := size.x > 0 and size.x < 490.0
	custom_minimum_size.y = 430.0 if narrow else clampf(310.0 * text_scale, 310.0, 370.0)
	queue_redraw()


func chart_texture_size() -> Vector2i:
	if _map_texture == null:
		return Vector2i.ZERO
	return Vector2i(_map_texture.get_size())


func _refresh_fog_texture() -> void:
	if int(map_data.get("region", -1)) < 0:
		_fog_texture = null
		_fog_version = -1
		return
	var raw: PackedByteArray = map_data.get("fog_bytes", PackedByteArray())
	if raw.size() != FogOfWar.BYTE_COUNT:
		_fog_texture = null
		_fog_version = -1
		return
	var ver := int(map_data.get("fog_version", 0))
	if _fog_texture != null and ver == _fog_version:
		return
	var fog := FogOfWar.new(raw)
	var img := fog.build_image(Color("#cbb98f"), 0.72)
	if _fog_texture is ImageTexture and _fog_texture.get_size() == Vector2(img.get_size()):
		(_fog_texture as ImageTexture).update(img)
	else:
		_fog_texture = ImageTexture.create_from_image(img)
	_fog_version = ver


func set_zoom(next_zoom: float, anchor_screen := Vector2(-1, -1)) -> void:
	var clamped := clampf(next_zoom, MIN_ZOOM, MAX_ZOOM)
	if is_equal_approx(clamped, zoom):
		return
	var chart := _last_chart if _last_chart.has_area() else _chart_rect()
	if anchor_screen.x >= 0.0 and chart.has_area():
		var src_before := _src_norm_rect()
		var uv_in_chart := ((anchor_screen - chart.position) / chart.size).clamp(Vector2.ZERO, Vector2.ONE)
		var focus_norm := src_before.position + uv_in_chart * src_before.size
		zoom = clamped
		var half := Vector2.ONE * (0.5 / zoom)
		var next_origin := focus_norm - uv_in_chart / zoom
		pan_norm = next_origin + half
	else:
		zoom = clamped
	_clamp_pan()
	view_changed.emit()
	queue_redraw()


func zoom_by(factor: float, anchor_screen := Vector2(-1, -1)) -> void:
	set_zoom(zoom * factor, anchor_screen)


func pan_by_screen(delta_px: Vector2) -> void:
	var chart := _last_chart if _last_chart.has_area() else _chart_rect()
	if not chart.has_area() or zoom <= 1.001:
		return
	var delta_norm := -(delta_px / chart.size) / zoom
	pan_norm += delta_norm
	_clamp_pan()
	view_changed.emit()
	queue_redraw()


func reset_view() -> void:
	zoom = 1.0
	pan_norm = Vector2(0.5, 0.5)
	view_changed.emit()
	queue_redraw()


func set_filter(category: String, enabled: bool) -> void:
	if not filters.has(category):
		return
	if bool(filters[category]) == enabled:
		return
	filters[category] = enabled
	view_changed.emit()
	queue_redraw()


func get_filter(category: String) -> bool:
	return bool(filters.get(category, true))


func _clamp_pan() -> void:
	var half := 0.5 / maxf(MIN_ZOOM, zoom)
	pan_norm = Vector2(clampf(pan_norm.x, half, 1.0 - half), clampf(pan_norm.y, half, 1.0 - half))


func _src_norm_rect() -> Rect2:
	var span := 1.0 / maxf(MIN_ZOOM, zoom)
	var half := span * 0.5
	var clamped_pan := Vector2(clampf(pan_norm.x, half, 1.0 - half), clampf(pan_norm.y, half, 1.0 - half))
	return Rect2(clamped_pan - Vector2(half, half), Vector2(span, span))


func _fog_revealed_local(local_pos: Vector2) -> bool:
	if not local_pos.is_finite():
		return false
	var raw: PackedByteArray = map_data.get("fog_bytes", PackedByteArray())
	if int(map_data.get("region", -1)) < 0 or raw.size() != FogOfWar.BYTE_COUNT:
		return true
	var cx := floori((local_pos.x - FogOfWar.BOUNDS.position.x) / FogOfWar.CELL_SIZE)
	var cz := floori((local_pos.y - FogOfWar.BOUNDS.position.y) / FogOfWar.CELL_SIZE)
	if cx < 0 or cx >= FogOfWar.GRID_W or cz < 0 or cz >= FogOfWar.GRID_H:
		return false
	var idx := cz * FogOfWar.GRID_W + cx
	return (raw[idx >> 3] & (1 << (idx & 7))) != 0


func _gui_input(event: InputEvent) -> void:
	var chart := _last_chart if _last_chart.has_area() else _chart_rect()
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_WHEEL_UP and mb.pressed and chart.has_point(mb.position):
			zoom_by(1.25, mb.position)
			accept_event()
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN and mb.pressed and chart.has_point(mb.position):
			zoom_by(0.8, mb.position)
			accept_event()
		elif mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed and mb.double_click and chart.has_point(mb.position):
				reset_view()
				accept_event()
			elif mb.pressed and chart.has_point(mb.position):
				_dragging = true
				_drag_moved = false
				_drag_start = mb.position
				_drag_last = mb.position
				accept_event()
			elif not mb.pressed and _dragging:
				_dragging = false
				if not _drag_moved:
					var wp_id := waypoint_at(mb.position)
					if not wp_id.is_empty():
						waypoint_clicked.emit(wp_id)
				accept_event()
	elif event is InputEventMouseMotion:
		var mm := event as InputEventMouseMotion
		if _dragging:
			if mm.position.distance_to(_drag_start) > 5.0:
				_drag_moved = true
			if _drag_moved:
				pan_by_screen(mm.position - _drag_last)
			_drag_last = mm.position
			accept_event()
		else:
			var next_hover := waypoint_at(mm.position)
			if next_hover != hovered_waypoint:
				hovered_waypoint = next_hover
				mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if not hovered_waypoint.is_empty() else Control.CURSOR_ARROW
				queue_redraw()


func waypoint_at(screen_pos: Vector2) -> String:
	if int(map_data.get("region", -1)) < 0 or not bool(filters.get("waypoints", true)):
		return ""
	var chart := _last_chart if _last_chart.has_area() else _chart_rect()
	if not chart.has_point(screen_pos):
		return ""
	var layout := _compute_overlay_layout(chart)
	var best_id := ""
	var best_d := 16.0
	for wp: Dictionary in layout.waypoints:
		if not chart.has_point(wp.raw_pos):
			continue
		var d := screen_pos.distance_to(wp.draw_pos)
		if d <= best_d:
			best_d = d
			best_id = str(wp.id)
	return best_id


func waypoint_screen_pos(wp_id: String) -> Vector2:
	var chart := _last_chart if _last_chart.has_area() else _chart_rect()
	if not chart.has_area():
		return Vector2(-1, -1)
	var layout := _compute_overlay_layout(chart)
	for wp: Dictionary in layout.waypoints:
		if str(wp.id) == wp_id:
			return wp.draw_pos
	return Vector2(-1, -1)


static func _put_px(buf: PackedByteArray, w: int, h: int, x: int, y: int, c: Color, alpha := 1.0) -> void:
	if x < 0 or x >= w or y < 0 or y >= h:
		return
	var idx := (y * w + x) * 3
	if alpha >= 0.999:
		buf[idx] = clampi(int(round(c.r * 255.0)), 0, 255)
		buf[idx + 1] = clampi(int(round(c.g * 255.0)), 0, 255)
		buf[idx + 2] = clampi(int(round(c.b * 255.0)), 0, 255)
	else:
		var inv := 1.0 - alpha
		buf[idx] = clampi(int(round(float(buf[idx]) * inv + c.r * 255.0 * alpha)), 0, 255)
		buf[idx + 1] = clampi(int(round(float(buf[idx + 1]) * inv + c.g * 255.0 * alpha)), 0, 255)
		buf[idx + 2] = clampi(int(round(float(buf[idx + 2]) * inv + c.b * 255.0 * alpha)), 0, 255)


static func _plot_disc(buf: PackedByteArray, w: int, h: int, cx: float, cy: float, r: float, c: Color, alpha := 1.0) -> void:
	var ri := ceili(r)
	var ix := roundi(cx)
	var iy := roundi(cy)
	var r2 := r * r
	for dy in range(-ri, ri + 1):
		var py := iy + dy
		if py < 0 or py >= h:
			continue
		for dx in range(-ri, ri + 1):
			var px := ix + dx
			if px < 0 or px >= w:
				continue
			var d2 := float(dx * dx + dy * dy)
			if d2 <= r2:
				_put_px(buf, w, h, px, py, c, alpha)


static func _plot_line(buf: PackedByteArray, w: int, h: int, a: Vector2, b: Vector2, radius: float, c: Color, alpha := 1.0) -> void:
	var dist := a.distance_to(b)
	var steps := maxi(1, ceili(dist / maxf(0.8, radius * 0.65)))
	for i in steps + 1:
		var p := a.lerp(b, float(i) / float(steps))
		if radius <= 0.75:
			_put_px(buf, w, h, roundi(p.x), roundi(p.y), c, alpha)
		else:
			_plot_disc(buf, w, h, p.x, p.y, radius, c, alpha)


static func _plot_rect(buf: PackedByteArray, w: int, h: int, rect: Rect2, c: Color, alpha := 1.0) -> void:
	var x0 := clampi(floori(rect.position.x), 0, w - 1)
	var y0 := clampi(floori(rect.position.y), 0, h - 1)
	var x1 := clampi(ceili(rect.end.x), 0, w - 1)
	var y1 := clampi(ceili(rect.end.y), 0, h - 1)
	for y in range(y0, y1 + 1):
		for x in range(x0, x1 + 1):
			_put_px(buf, w, h, x, y, c, alpha)


static func _plot_poly(buf: PackedByteArray, w: int, h: int, poly: PackedVector2Array, c: Color, alpha := 1.0) -> void:
	var n := poly.size()
	if n < 3:
		return
	var min_x := float(w)
	var max_x := 0.0
	var min_y := float(h)
	var max_y := 0.0
	for p in poly:
		min_x = minf(min_x, p.x)
		max_x = maxf(max_x, p.x)
		min_y = minf(min_y, p.y)
		max_y = maxf(max_y, p.y)
	var x0 := clampi(floori(min_x), 0, w - 1)
	var x1 := clampi(ceili(max_x), 0, w - 1)
	var y0 := clampi(floori(min_y), 0, h - 1)
	var y1 := clampi(ceili(max_y), 0, h - 1)
	# 스캔라인 교차 기반 채우기로 픽셀당 C++ Variant 마샬링을 제거한다.
	var xs := PackedFloat32Array()
	for y in range(y0, y1 + 1):
		var py := float(y) + 0.5
		xs.clear()
		var j := n - 1
		for i in n:
			var yi := poly[i].y
			var yj := poly[j].y
			if (yi > py) != (yj > py):
				xs.append(poly[i].x + (py - yi) * (poly[j].x - poly[i].x) / (yj - yi))
			j = i
		xs.sort()
		var pairs := xs.size() - 1
		var k := 0
		while k < pairs:
			var sx := clampi(floori(xs[k]), x0, x1)
			var ex := clampi(ceili(xs[k + 1]), x0, x1)
			for x in range(sx, ex + 1):
				_put_px(buf, w, h, x, y, c, alpha)
			k += 2


static func _sample_grid_h(heights: PackedFloat32Array, p: Vector2) -> float:
	var scaled := p / Height.CELL_SIZE
	var cx := floori(scaled.x)
	var cz := floori(scaled.y)
	var fx := scaled.x - float(cx)
	var fz := scaled.y - float(cz)
	var gx := clampi(cx + Height.GRID_HALF_X, 0, Height.WIDTH - 2)
	var gz := clampi(cz + Height.GRID_HALF_Z, 0, Height.DEPTH - 2)
	var idx := gz * Height.WIDTH + gx
	var h00 := heights[idx]
	var h10 := heights[idx + 1]
	var h01 := heights[idx + Height.WIDTH]
	if fx + fz <= 1.0:
		return h00 + (h10 - h00) * fx + (h01 - h00) * fz
	var h11 := heights[idx + Height.WIDTH + 1]
	return h11 + (h01 - h11) * (1.0 - fx) + (h10 - h11) * (1.0 - fz)


static func _world_to_px(p: Vector2, bounds: Rect2, dims: Vector2i) -> Vector2:
	return ((p - bounds.position) / bounds.size) * Vector2(dims)


static func prebaked_path_for(chart_key: String, region: int, is_interior: bool) -> String:
	if region >= 0 and region <= 5 and chart_key == str(region):
		return "res://assets/maps/field_%d.png" % region
	if not is_interior and chart_key == "town":
		return "res://assets/maps/town.png"
	if is_interior and chart_key.begins_with("interior:"):
		var id := chart_key.trim_prefix("interior:")
		if VillageLayout.INTERIORS.has(id):
			return "res://assets/maps/interior_%s.png" % id
	return ""


static func _matches_prebaked_bounds(bounds: Rect2, region: int, is_interior: bool, chart_key: String) -> bool:
	if region >= 0 and region <= 5 and chart_key == str(region):
		return bounds.size.is_equal_approx(Vector2(512.0, 448.0))
	if not is_interior and chart_key == "town":
		return bounds.size.is_equal_approx(VillageLayout.BOUNDS.size)
	if is_interior and chart_key.begins_with("interior:"):
		var id := chart_key.trim_prefix("interior:")
		if VillageLayout.INTERIORS.has(id):
			return bounds.size.is_equal_approx(VillageLayout.INTERIORS[id].size)
	return false


static func _chart(data: Dictionary) -> Texture2D:
	var region := int(data.get("region", -1))
	var is_interior := bool(data.get("interior", false))
	var chart_key := str(data.get("chart_id", region))
	var bounds: Rect2 = data.bounds
	var target_size := INTERIOR_CHART_SIZE if is_interior else (TOWN_CHART_SIZE if region < 0 else FIELD_CHART_SIZE)
	if _charts.has(chart_key) and _charts[chart_key].bounds == bounds.size and _charts[chart_key].size == target_size:
		return _charts[chart_key].texture
	if use_prebaked and _matches_prebaked_bounds(bounds, region, is_interior, chart_key):
		var pre_path := prebaked_path_for(chart_key, region, is_interior)
		if not pre_path.is_empty() and ResourceLoader.exists(pre_path):
			var pre_tex := load(pre_path) as Texture2D
			if pre_tex != null and Vector2i(pre_tex.get_size()) == target_size:
				_charts[chart_key] = {"texture": pre_tex, "bounds": bounds.size, "size": target_size}
				return pre_tex
	var sheet := bake_chart_image(data)
	if sheet == null:
		return null
	var chart := ImageTexture.create_from_image(sheet)
	_charts[chart_key] = {"texture": chart, "bounds": bounds.size, "size": target_size}
	return chart


static func bake_chart_image(data: Dictionary) -> Image:
	var region := int(data.get("region", -1))
	var is_interior := bool(data.get("interior", false))
	var bounds: Rect2 = data.bounds
	var target_size := INTERIOR_CHART_SIZE if is_interior else (TOWN_CHART_SIZE if region < 0 else FIELD_CHART_SIZE)
	var roads: Texture2D = data.roads
	var mask: Image = data.get("road_image")
	if mask == null:
		mask = roads.get_image()
	if mask == null:
		return null
	if mask.get_format() != Image.FORMAT_L8:
		mask = mask.duplicate()
		mask.convert(Image.FORMAT_L8)
	var mask_size := mask.get_size()
	var extent: Rect2 = data.texture_bounds
	var land := Color(PALETTES[region + 1])
	var sun_dir := Vector3(-0.66, 0.56, -0.50).normalized()
	var sheet: Image
	if region >= 0:
		# 256×224(높이 격자 261×229와 동등 해상도) 법선 힐셰이드·등고선·암석 해칭을 패킹 버퍼에 베이크 후 1024×896으로 큐빅 업스케일한다.
		var bw := 256
		var bh := 224
		var buf := PackedByteArray()
		buf.resize(bw * bh * 3)
		var heights: PackedFloat32Array = Height.samples(region).heights
		var mask_buf: PackedByteArray = mask.get_data()
		var mask_w := mask_size.x
		var slope_ink := land.darkened(0.36)
		var rock_ink := SEPIA.darkened(0.15)
		var warm_lit := Color("#f5e8c2")
		var cool_shade := land.lerp(Color("#385152"), 0.52)
		var inv_bw := 1.0 / float(bw)
		var inv_bh := 1.0 / float(bh)
		var ms_x := float(mask_size.x)
		var ms_y := float(mask_size.y)
		var max_mx := mask_size.x - 1
		var max_my := mask_size.y - 1
		var track_border := land.lerp(Color("#947f59"), 0.78)
		var inv_255 := 1.0 / 255.0
		for y in bh:
			var wy := bounds.position.y + (float(y) + 0.5) * inv_bh * bounds.size.y
			var v := (wy - extent.position.y) / extent.size.y
			var my := clampi(int(v * ms_y), 0, max_my)
			var mask_row := my * mask_w
			var row_idx := y * bw * 3
			for x in bw:
				var wx := bounds.position.x + (float(x) + 0.5) * inv_bw * bounds.size.x
				var h := _sample_grid_h(heights, Vector2(wx, wy))
				var hx := _sample_grid_h(heights, Vector2(wx + 2.0, wy)) - _sample_grid_h(heights, Vector2(wx - 2.0, wy))
				var hz := _sample_grid_h(heights, Vector2(wx, wy + 2.0)) - _sample_grid_h(heights, Vector2(wx, wy - 2.0))
				var nrm := Vector3(-hx, 4.0, -hz).normalized()
				var light_dot := clampf(nrm.dot(sun_dir), 0.0, 1.0)
				var paper_noise := 0.015 * sin(float(x) * 0.86 + float(y) * 3.82) + 0.013 * cos(float(x) * 2.74 - float(y) * 1.22)
				var tint := land.lerp(cool_shade, clampf((0.58 - light_dot) * 0.95, 0.0, 0.55))
				tint = tint.lerp(warm_lit, clampf((light_dot - 0.56) * 0.65 + h * 0.045, 0.0, 0.34))
				tint = tint.lightened(clampf(paper_noise, 0.0, 0.03))
				if paper_noise < 0.0:
					tint = tint.darkened(clampf(-paper_noise, 0.0, 0.03))
				if h > 0.06:
					var minor_c := absf(fposmod(h + 0.25, 0.5) - 0.25)
					var major_c := absf(fposmod(h + 0.5, 1.0) - 0.5)
					tint = tint.lerp(slope_ink, (1.0 - smoothstep(0.012, 0.042, minor_c)) * 0.30)
					tint = tint.lerp(rock_ink, (1.0 - smoothstep(0.016, 0.055, major_c)) * 0.54)
					var slope := sqrt(hx * hx + hz * hz) * 0.25
					if slope > 0.13:
						var hatch := absf(fposmod((float(x) * 1.44 + float(y) * 1.36), 4.0) - 2.0)
						if hatch < 0.58:
							tint = tint.lerp(rock_ink, clampf((slope - 0.13) * 3.0, 0.16, 0.42))
				var u := (wx - extent.position.x) / extent.size.x
				var mx := clampi(int(u * ms_x), 0, max_mx)
				var road := float(mask_buf[mask_row + mx]) * inv_255
				if road > 0.08:
					tint = tint.lerp(track_border, smoothstep(0.08, 0.28, road))
					tint = tint.lerp(ROAD, smoothstep(0.28, 0.52, road))
				var p_off := row_idx + x * 3
				buf[p_off] = clampi(int(round(tint.r * 255.0)), 0, 255)
				buf[p_off + 1] = clampi(int(round(tint.g * 255.0)), 0, 255)
				buf[p_off + 2] = clampi(int(round(tint.b * 255.0)), 0, 255)
		sheet = Image.create_from_data(bw, bh, false, Image.FORMAT_RGB8, buf)
		sheet.resize(target_size.x, target_size.y, Image.INTERPOLATE_CUBIC)
		var hi_buf := sheet.get_data()
		var tw := target_size.x
		var th := target_size.y
		# 곡선 수면(강 볼록 띠·연못·개울) 및 파문
		for kind in ["swamp", "shallow", "deep"]:
			var w_col := Color("#2a5160") if kind == "deep" else (Color("#89b8b3") if kind == "shallow" else Color("#587a62"))
			var bank_col := w_col.darkened(0.32)
			for water in data.get("waters", []):
				if water.kind != kind:
					continue
				var src_poly: PackedVector2Array = water.get("polygon", PackedVector2Array())
				if src_poly.size() >= 4 and water.get("is_river", false) and src_poly.size() % 2 == 0:
					var half_n := src_poly.size() / 2
					for i in half_n - 1:
						var p_l0 := _world_to_px(src_poly[i].clamp(bounds.position, bounds.end), bounds, target_size)
						var p_l1 := _world_to_px(src_poly[i + 1].clamp(bounds.position, bounds.end), bounds, target_size)
						if absf(p_l0.y - p_l1.y) < 0.05:
							continue
						var p_r0 := _world_to_px(src_poly[src_poly.size() - 1 - i].clamp(bounds.position, bounds.end), bounds, target_size)
						var p_r1 := _world_to_px(src_poly[src_poly.size() - 2 - i].clamp(bounds.position, bounds.end), bounds, target_size)
						_plot_poly(hi_buf, tw, th, PackedVector2Array([p_l0, p_r0, p_r1, p_l1]), w_col, 0.96)
						if kind == "shallow":
							_plot_line(hi_buf, tw, th, p_l0, p_l1, 1.1, bank_col, 0.65)
							_plot_line(hi_buf, tw, th, p_r0, p_r1, 1.1, bank_col, 0.65)
						elif i % 3 == 0:
							var mid0 := p_l0.lerp(p_r0, 0.25)
							var mid1 := p_l0.lerp(p_r0, 0.72)
							_plot_line(hi_buf, tw, th, mid0, mid1, 0.7, Color("#98ccd0"), 0.28)
				elif src_poly.size() >= 3:
					var poly_px := PackedVector2Array()
					for vp: Vector2 in src_poly:
						poly_px.append(_world_to_px(vp.clamp(bounds.position, bounds.end), bounds, target_size))
					_plot_poly(hi_buf, tw, th, poly_px, w_col, 0.94)
					for i in poly_px.size():
						_plot_line(hi_buf, tw, th, poly_px[i], poly_px[(i + 1) % poly_px.size()], 1.0, bank_col, 0.65)
					if water.has("center"):
						var cp := _world_to_px(water.center, bounds, target_size)
						_plot_line(hi_buf, tw, th, cp + Vector2(-9, -4), cp + Vector2(6, -4), 0.7, PAPER, 0.22)
						_plot_line(hi_buf, tw, th, cp + Vector2(-4, 5), cp + Vector2(10, 5), 0.7, PAPER, 0.20)
		var stream: PackedVector2Array = data.get("stream", PackedVector2Array())
		if stream.size() > 1:
			var s_ink := WATER if region in Height.BRIDGE_REGIONS else Color("#a79776")
			var s_edge := s_ink.darkened(0.32)
			for i in stream.size() - 1:
				var a := _world_to_px(stream[i], bounds, target_size)
				var b := _world_to_px(stream[i + 1], bounds, target_size)
				_plot_line(hi_buf, tw, th, a, b, 2.7, s_edge, 0.9)
			for i in stream.size() - 1:
				var a := _world_to_px(stream[i], bounds, target_size)
				var b := _world_to_px(stream[i + 1], bounds, target_size)
				_plot_line(hi_buf, tw, th, a, b, 1.7, s_ink, 0.98)
		# 교량/여울 실루엣
		for crossing in data.get("crossings", []):
			var center: Vector2 = crossing.pos
			var half: Vector2 = crossing.half_size
			var tl := _world_to_px(center - half, bounds, target_size)
			var br := _world_to_px(center + half, bounds, target_size)
			var cr_rect := Rect2(tl, br - tl)
			if crossing.kind == "bridge":
				_plot_rect(hi_buf, tw, th, cr_rect.grow(1.8), INK, 0.95)
				_plot_rect(hi_buf, tw, th, cr_rect, PAPER, 0.98)
				var plank_n := 5
				for pn in range(1, plank_n):
					var px := lerpf(cr_rect.position.x, cr_rect.end.x, float(pn) / float(plank_n))
					_plot_line(hi_buf, tw, th, Vector2(px, cr_rect.position.y), Vector2(px, cr_rect.end.y), 0.7, SEPIA, 0.55)
			else:
				_plot_rect(hi_buf, tw, th, cr_rect.grow(1.2), INK, 0.65)
				_plot_rect(hi_buf, tw, th, cr_rect, Color("#b0cfc2"), 0.92)
				for sn in 5:
					var sx := lerpf(cr_rect.position.x + 3.0, cr_rect.end.x - 3.0, float(sn) / 4.0)
					var sy := cr_rect.get_center().y + sin(float(sn) * 1.4) * 2.0
					_plot_disc(hi_buf, tw, th, sx, sy, 2.0, Color("#dfd4b6"), 0.9)
		if region in Height.BRIDGE_REGIONS:
			var bm := _world_to_px(Height.Layout.bridge_at(region), bounds, target_size)
			var ba := Vector2(Height.BRIDGE_HALF_LENGTH * float(tw) / bounds.size.x, 0.0)
			_plot_line(hi_buf, tw, th, bm - ba, bm + ba, 3.2, INK, 0.95)
			_plot_line(hi_buf, tw, th, bm - ba, bm + ba, 2.0, PAPER, 0.98)
		# 실제 그로브 수관 군락 & 암석 마크
		var pal: Array = CANOPY_PALETTES[clampi(region, 0, 5)]
		var c_dark := Color(pal[0])
		var c_mid := Color(pal[1])
		var c_hi := Color(pal[2])
		var canopies: PackedVector3Array = data.get("canopies", PackedVector3Array())
		for item: Vector3 in canopies:
			var pt := _world_to_px(Vector2(item.x, item.y), bounds, target_size)
			var vari := int(item.z)
			if vari == 8:
				_plot_disc(hi_buf, tw, th, pt.x + 1.0, pt.y + 1.0, 2.3, SEPIA, 0.45)
				_plot_disc(hi_buf, tw, th, pt.x, pt.y, 2.0, Color("#888c82"), 0.85)
			elif vari == 9:
				_plot_disc(hi_buf, tw, th, pt.x, pt.y, 1.5, c_mid, 0.55)
			else:
				var rad := 3.6 if vari in [0, 1, 2, 3] else 2.7
				_plot_disc(hi_buf, tw, th, pt.x + 1.3, pt.y + 1.4, rad, c_dark, 0.42)
				_plot_disc(hi_buf, tw, th, pt.x, pt.y, rad, c_mid, 0.78)
				_plot_disc(hi_buf, tw, th, pt.x - rad * 0.28, pt.y - rad * 0.28, rad * 0.48, c_hi, 0.65)
		# 세트피스 유적/마차 실루엣
		for sp: Dictionary in data.get("setpieces", []):
			var pt := _world_to_px(sp.pos, bounds, target_size)
			_plot_rect(hi_buf, tw, th, Rect2(pt - Vector2(3.5, 2.5), Vector2(7.0, 5.0)), INK, 0.55)
			_plot_rect(hi_buf, tw, th, Rect2(pt - Vector2(2.5, 1.5), Vector2(5.0, 3.0)), Color("#b89c72"), 0.82)
		# 양피지 테두리 비네팅 (외곽 34px 띠만 처리해 내부 88% 픽셀 순회 생략)
		var edge_col := Color("#3d3326")
		var v_border := 34
		for y in th:
			var ny := minf(float(y), float(th - 1 - y)) / 34.0
			var row_off := y * tw * 3
			if ny >= 1.0:
				for x in v_border:
					var vig := (1.0 - float(x) / 34.0)
					vig = vig * vig * 0.34
					var inv := 1.0 - vig
					var idx_l := row_off + x * 3
					hi_buf[idx_l] = clampi(int(round(float(hi_buf[idx_l]) * inv + edge_col.r * 255.0 * vig)), 0, 255)
					hi_buf[idx_l + 1] = clampi(int(round(float(hi_buf[idx_l + 1]) * inv + edge_col.g * 255.0 * vig)), 0, 255)
					hi_buf[idx_l + 2] = clampi(int(round(float(hi_buf[idx_l + 2]) * inv + edge_col.b * 255.0 * vig)), 0, 255)
					var rx := tw - 1 - x
					var idx_r := row_off + rx * 3
					hi_buf[idx_r] = clampi(int(round(float(hi_buf[idx_r]) * inv + edge_col.r * 255.0 * vig)), 0, 255)
					hi_buf[idx_r + 1] = clampi(int(round(float(hi_buf[idx_r + 1]) * inv + edge_col.g * 255.0 * vig)), 0, 255)
					hi_buf[idx_r + 2] = clampi(int(round(float(hi_buf[idx_r + 2]) * inv + edge_col.b * 255.0 * vig)), 0, 255)
			else:
				for x in tw:
					var nx := minf(float(x), float(tw - 1 - x)) / 34.0
					var edge := minf(nx, ny)
					var vig := (1.0 - edge) * (1.0 - edge) * 0.34
					var idx := row_off + x * 3
					var inv := 1.0 - vig
					hi_buf[idx] = clampi(int(round(float(hi_buf[idx]) * inv + edge_col.r * 255.0 * vig)), 0, 255)
					hi_buf[idx + 1] = clampi(int(round(float(hi_buf[idx + 1]) * inv + edge_col.g * 255.0 * vig)), 0, 255)
					hi_buf[idx + 2] = clampi(int(round(float(hi_buf[idx + 2]) * inv + edge_col.b * 255.0 * vig)), 0, 255)
		sheet = Image.create_from_data(tw, th, false, Image.FORMAT_RGB8, hi_buf)
	elif is_interior:
		# 실내 건축 평면도 (512×448) — 목재 널빤지·벽체·문턱
		var tw := target_size.x
		var th := target_size.y
		var buf := PackedByteArray()
		buf.resize(tw * th * 3)
		var mask_buf: PackedByteArray = mask.get_data()
		var mask_w := mask_size.x
		var wall_col := Color("#3b2a20")
		var trim_col := Color("#b08c54")
		var plank_a := Color("#a87f54")
		var plank_b := Color("#966f47")
		var seam_col := Color("#694a2f")
		for y in th:
			var v := (float(y) + 0.5) / float(th)
			var my := clampi(int(v * float(mask_size.y)), 0, mask_size.y - 1)
			var mask_row := my * mask_w
			var plank_pos := fposmod(v * 11.0, 1.0)
			var is_plank_seam := plank_pos < 0.045
			var base_floor := plank_a if int(v * 11.0) % 2 == 0 else plank_b
			if is_plank_seam:
				base_floor = base_floor.lerp(seam_col, 0.55)
			var row_off := y * tw * 3
			for x in tw:
				var u := (float(x) + 0.5) / float(tw)
				var mx := clampi(int(u * float(mask_size.x)), 0, mask_size.x - 1)
				var mv := int(mask_buf[mask_row + mx])
				var tint := wall_col
				if mv > 127:
					var grain := 0.015 * sin(float(x) * 0.25 + float(y) * 0.9)
					tint = base_floor.lightened(maxf(0.0, grain))
					if grain < 0.0:
						tint = tint.darkened(-grain)
					if y > th - 32 and absf(u - 0.5) < 0.09:
						tint = tint.lerp(Color("#e8c37a"), 0.55)
				elif mv > 30:
					tint = wall_col.lerp(trim_col, 0.14)
				var idx := row_off + x * 3
				buf[idx] = clampi(int(round(tint.r * 255.0)), 0, 255)
				buf[idx + 1] = clampi(int(round(tint.g * 255.0)), 0, 255)
				buf[idx + 2] = clampi(int(round(tint.b * 255.0)), 0, 255)
		_plot_rect(buf, tw, th, Rect2(20, 22, tw - 40, 2), trim_col, 0.65)
		_plot_rect(buf, tw, th, Rect2(20, 22, 2, th - 44), trim_col, 0.65)
		_plot_rect(buf, tw, th, Rect2(tw - 22, 22, 2, th - 44), trim_col, 0.65)
		sheet = Image.create_from_data(tw, th, false, Image.FORMAT_RGB8, buf)
	else:
		# 마을 고해상도 양피지 평면도 (768×604) + 수레 개울 & 교량
		var tw := target_size.x
		var th := target_size.y
		var buf := PackedByteArray()
		buf.resize(tw * th * 3)
		var mask_buf: PackedByteArray = mask.get_data()
		var mask_w := mask_size.x
		var inv_255 := 1.0 / 255.0
		var track_border := land.lerp(Color("#947f59"), 0.78)
		for y in th:
			var wy := bounds.position.y + (float(y) + 0.5) / float(th) * bounds.size.y
			var my := clampi(int(((wy - extent.position.y) / extent.size.y) * float(mask_size.y)), 0, mask_size.y - 1)
			var mask_row := my * mask_w
			var row_off := y * tw * 3
			for x in tw:
				var wx := bounds.position.x + (float(x) + 0.5) / float(tw) * bounds.size.x
				var mx := clampi(int(((wx - extent.position.x) / extent.size.x) * float(mask_size.x)), 0, mask_size.x - 1)
				var road := float(mask_buf[mask_row + mx]) * inv_255
				var paper_noise := 0.014 * sin(float(x) * 0.37 + float(y) * 1.13) + 0.012 * cos(float(x) * 0.91 - float(y) * 0.49)
				var tint := land.lightened(maxf(0.0, paper_noise))
				if paper_noise < 0.0:
					tint = tint.darkened(-paper_noise)
				tint = tint.lerp(track_border, smoothstep(0.08, 0.28, road))
				tint = tint.lerp(ROAD, smoothstep(0.28, 0.52, road))
				var idx := row_off + x * 3
				buf[idx] = clampi(int(round(tint.r * 255.0)), 0, 255)
				buf[idx + 1] = clampi(int(round(tint.g * 255.0)), 0, 255)
				buf[idx + 2] = clampi(int(round(tint.b * 255.0)), 0, 255)
		for water in data.get("waters", []):
			var src_poly: PackedVector2Array = water.get("polygon", PackedVector2Array())
			if src_poly.size() >= 3:
				var poly_px := PackedVector2Array()
				for vp: Vector2 in src_poly:
					poly_px.append(_world_to_px(vp.clamp(bounds.position, bounds.end), bounds, target_size))
				_plot_poly(buf, tw, th, poly_px, Color("#81b4b5"), 0.94)
				for i in poly_px.size():
					_plot_line(buf, tw, th, poly_px[i], poly_px[(i + 1) % poly_px.size()], 1.0, Color("#466e73"), 0.72)
		for crossing in data.get("crossings", []):
			var center: Vector2 = crossing.pos
			var half: Vector2 = crossing.half_size
			var tl := _world_to_px(center - half, bounds, target_size)
			var br := _world_to_px(center + half, bounds, target_size)
			var cr_rect := Rect2(tl, br - tl)
			_plot_rect(buf, tw, th, cr_rect.grow(1.6), INK, 0.95)
			_plot_rect(buf, tw, th, cr_rect, PAPER, 0.98)
			for pn in range(1, 5):
				var px := lerpf(cr_rect.position.x, cr_rect.end.x, float(pn) / 5.0)
				_plot_line(buf, tw, th, Vector2(px, cr_rect.position.y), Vector2(px, cr_rect.end.y), 0.7, SEPIA, 0.55)
		sheet = Image.create_from_data(tw, th, false, Image.FORMAT_RGB8, buf)
	return sheet


func _draw() -> void:
	if _map_texture == null or map_data.is_empty() or size.x < 1.0:
		return
	_refresh_fog_texture()
	var region := int(map_data.region)
	var narrow := size.x < 490.0
	var inset := 8.0
	var chart := _chart_rect()
	_last_chart = chart
	var tex_sz := _map_texture.get_size()
	var src_norm := _src_norm_rect()
	var src_px := Rect2(src_norm.position * tex_sz, src_norm.size * tex_sz)
	draw_rect(chart.grow(3), Color("#1d2c2e"))
	draw_rect(chart.grow(1), S.BRASS)
	draw_texture_rect_region(_map_texture, chart, src_px)
	if region < 0:
		_draw_footprints(chart)
	if _fog_texture != null:
		var fog_sz := _fog_texture.get_size()
		var fog_px := Rect2(src_norm.position * fog_sz, src_norm.size * fog_sz)
		draw_texture_rect_region(_fog_texture, chart, fog_px)
	_draw_grid(chart)
	var layout := _compute_overlay_layout(chart)
	if _filter_on("landmarks"):
		_draw_exploration(layout, chart)
	if map_data.has("arena") and not map_data.has("guardian"):
		var ap := _at(map_data.arena, chart)
		if chart.has_point(ap):
			_mark(ap, "guardian", 9.0)
	if _filter_on("landmarks"):
		for lm: Dictionary in layout.landmarks:
			if chart.has_point(lm.draw_pos):
				_number(lm.draw_pos, int(lm.index), float(lm.radius))
	if _filter_on("caches"):
		for cache: Dictionary in layout.caches:
			if not chart.has_point(cache.draw_pos):
				continue
			var c_raw: Vector2 = cache.raw_pos
			var c_pos: Vector2 = cache.draw_pos
			if c_pos.distance_squared_to(c_raw) > 4.0 and chart.has_point(c_raw):
				draw_line(c_raw, c_pos, Color(INK, 0.78), 1.3, true)
				draw_circle(c_raw, 2.2, S.GOLD if not cache.opened else S.MUTED, true, -1, true)
			draw_circle(c_pos, float(cache.radius), INK, true, -1, true)
			S.icon(self, "chest", c_pos - Vector2(6, 6), 12, S.MUTED if cache.opened else S.GOLD)
	if _filter_on("waypoints"):
		for wp: Dictionary in layout.waypoints:
			if not chart.has_point(wp.draw_pos):
				continue
			var w_raw: Vector2 = wp.raw_pos
			var w_pos: Vector2 = wp.draw_pos
			if w_pos.distance_squared_to(w_raw) > 4.0 and chart.has_point(w_raw):
				draw_line(w_raw, w_pos, Color(INK, 0.78), 1.3, true)
				draw_circle(w_raw, 2.2, S.MINT if wp.active else S.MUTED, true, -1, true)
			if str(wp.id) == hovered_waypoint:
				draw_arc(w_pos, float(wp.radius) + 3.0, 0.0, TAU, 28, S.GOLD if wp.active else S.MUTED, 2.0, true)
			_mark(w_pos, "waypoint" if wp.active else "waypoint_off", float(wp.radius) - 1.5)
	if _filter_on("services"):
		for pt: Dictionary in layout.points:
			if not chart.has_point(pt.draw_pos):
				continue
			var p_raw: Vector2 = pt.raw_pos
			var p_pos: Vector2 = pt.draw_pos
			if p_pos.distance_squared_to(p_raw) > 4.0 and chart.has_point(p_raw):
				draw_line(p_raw, p_pos, Color(INK, 0.78), 1.3, true)
				draw_circle(p_raw, 2.2, S.GOLD, true, -1, true)
			_mark(p_pos, pt.key, float(pt.mark_r))
	if map_data.has("guardian"):
		var gp := _at(map_data.guardian.pos, chart)
		if chart.has_point(gp):
			_mark(gp, "named" if bool(map_data.guardian.get("is_named", false)) else "guardian", 13.5)
	var player_pt := _at(map_data.player, chart)
	if chart.has_point(player_pt):
		_mark(player_pt, "you", 9.0)
	_draw_compass(chart)
	_draw_scale_bar(chart)
	_draw_hover_tooltip(chart, layout)
	var available_x := size.x - 2 * inset - minf(size.x * 0.34, 210.0 * text_scale) - 22.0
	var right := Vector2(inset, chart.end.y + 15) if narrow else Vector2(available_x + 23, inset + 4)
	_legend(right, region)


func _at(local: Vector2, chart: Rect2) -> Vector2:
	var bounds: Rect2 = map_data.bounds
	var norm := (local - bounds.position) / bounds.size
	var src := _src_norm_rect()
	return chart.position + ((norm - src.position) / src.size) * chart.size


func _chart_rect() -> Rect2:
	var narrow := size.x < 490.0
	var inset := 8.0
	var legend_width := minf(size.x * 0.34, 210.0 * text_scale)
	var bounds: Rect2 = map_data.bounds
	var available := Vector2(size.x - 2 * inset, size.y - 2 * inset)
	if narrow:
		available.y = size.y * 0.5
	else:
		available.x -= legend_width + 22.0
	var ratio := minf(available.x / bounds.size.x, available.y / bounds.size.y)
	return Rect2(Vector2(inset, inset) + (available - bounds.size * ratio) * 0.5, bounds.size * ratio)


func _place_non_overlapping(raw: Vector2, radius: float, placed: Array[Dictionary], chart: Rect2, fixed_only := false) -> Vector2:
	var inner := chart.grow(-(radius + 3.0))
	var clamped := raw.clamp(inner.position, inner.end)
	if fixed_only:
		return clamped
	var clear := func(cand: Vector2) -> bool:
		for item: Dictionary in placed:
			var min_d := radius + float(item.radius) + 2.0
			if cand.distance_squared_to(item.pos) < min_d * min_d:
				return false
		return true
	if clear.call(clamped):
		return clamped
	for dist: float in [16.0, 22.0, 28.0, 34.0, 40.0, 48.0, 56.0]:
		for k in 16:
			var angle := float(k) * (TAU / 16.0) + 0.39
			var cand := (raw + Vector2.from_angle(angle) * dist).clamp(inner.position, inner.end)
			if clear.call(cand):
				return cand
	return clamped


func _compute_overlay_layout(chart: Rect2) -> Dictionary:
	var placed: Array[Dictionary] = []
	var add_fixed := func(pos: Vector2, r: float) -> void:
		placed.append({"pos": pos, "radius": r})
	# 나침반 장미(우상단)와 축척 막대(좌하단) 예약 영역 — 마커·라벨과 겹침 방지
	var reserved: Array[Dictionary] = [
		{"pos": Vector2(chart.end.x - 28.0, chart.position.y + 28.0), "radius": 24.0},
		{"pos": Vector2(chart.position.x + 42.0, chart.end.y - 16.0), "radius": 24.0},
	]
	if map_data.has("player"):
		var pp := _at(map_data.player, chart)
		if chart.has_point(pp):
			add_fixed.call(pp, 11.0)
	if map_data.has("guardian"):
		var gp := _at(map_data.guardian.pos, chart)
		if chart.has_point(gp):
			add_fixed.call(gp, 15.5)
	elif map_data.has("arena"):
		var ap := _at(map_data.arena, chart)
		if chart.has_point(ap):
			add_fixed.call(ap, 11.0)
	var avoid: Array[Dictionary] = placed.duplicate()
	avoid.append_array(reserved)
	var mark_r := 10.0 if int(map_data.region) >= 0 else (9.5 if not bool(map_data.get("interior", false)) else 11.0)
	var pt_list: Array[Dictionary] = []
	if _filter_on("services"):
		for key in map_data.get("points", {}):
			var raw := _at(map_data.points[key], chart)
			if not chart.has_point(raw):
				continue
			var r := mark_r + 2.0
			var draw_pos := _place_non_overlapping(raw, r, avoid, chart, false)
			var rec := {"pos": draw_pos, "radius": r}
			placed.append(rec)
			avoid.append(rec)
			pt_list.append({"key": key, "raw_pos": raw, "draw_pos": draw_pos, "mark_r": mark_r, "radius": r})
	var lm_list: Array[Dictionary] = []
	if _filter_on("landmarks"):
		var landmarks_src: Array = map_data.get("landmarks", [])
		for i in landmarks_src.size():
			var raw := _at(landmarks_src[i].pos, chart)
			if not chart.has_point(raw):
				continue
			var r := 10.3
			var draw_pos := _place_non_overlapping(raw, r, avoid, chart, false)
			var rec := {"pos": draw_pos, "radius": r}
			placed.append(rec)
			avoid.append(rec)
			lm_list.append({"index": i + 1, "raw_pos": raw, "draw_pos": draw_pos, "radius": 9.0, "hit_radius": r})
	var cache_list: Array[Dictionary] = []
	if _filter_on("caches"):
		var opened: Array = map_data.get("opened_caches", [])
		for cache in map_data.get("caches", []):
			var is_opened: bool = cache.id in opened
			if not is_opened and not _fog_revealed_local(cache.pos):
				continue
			var raw := _at(cache.pos, chart)
			if not chart.has_point(raw):
				continue
			var r := 8.0
			var draw_pos := _place_non_overlapping(raw, r, avoid, chart, false)
			var rec := {"pos": draw_pos, "radius": r}
			placed.append(rec)
			avoid.append(rec)
			cache_list.append({"id": cache.id, "raw_pos": raw, "draw_pos": draw_pos, "radius": r, "opened": is_opened})
	var wp_list: Array[Dictionary] = []
	if _filter_on("waypoints"):
		for wp in map_data.get("waypoints", []):
			var raw := _at(wp.pos, chart)
			if not chart.has_point(raw):
				continue
			var r := 8.5
			var draw_pos := _place_non_overlapping(raw, r, avoid, chart, false)
			var rec := {"pos": draw_pos, "radius": r}
			placed.append(rec)
			avoid.append(rec)
			wp_list.append({"id": wp.id, "name": str(wp.get("name", "")), "raw_pos": raw, "draw_pos": draw_pos, "radius": r, "active": bool(wp.get("active", false))})
	# 소지역 라벨은 모든 마커 원과 예약 영역(나침반·축척), 타 라벨 사각형을 회피해 배치한다.
	var fs := roundi(11 * minf(text_scale, 1.2))
	var label_rects: Array[Rect2] = []
	var labels_out: Array[Dictionary] = []
	var offsets := [
		Vector2(0, 18), Vector2(0, -18),
		Vector2(0, 32), Vector2(0, -32),
		Vector2(0, 46), Vector2(0, -46),
		Vector2(-1, 18), Vector2(1, 18),
		Vector2(-1, -18), Vector2(1, -18),
	]
	if _filter_on("landmarks"):
		for district in map_data.get("districts", []):
			var at := _at(district.pos, chart)
			if not chart.grow(-6.0).has_point(at):
				continue
			var label_name := str(district.get("name", ""))
			var w := _font.get_string_size(label_name, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x + 10.0
			var h := float(fs + 5)
			var best_rect := Rect2()
			var best_score := INF
			for off_v: Vector2 in offsets:
				var cx := at.x
				if off_v.x < 0.0:
					cx = at.x - w * 0.5 - 14.0
				elif off_v.x > 0.0:
					cx = at.x + w * 0.5 + 14.0
				var top_y := at.y + off_v.y - (h if off_v.y < 0.0 else 0.0)
				var left := clampf(cx - w * 0.5, chart.position.x + 2.0, chart.end.x - w - 2.0)
				var y := clampf(top_y, chart.position.y + 2.0, chart.end.y - h - 2.0)
				var rect := Rect2(left, y, w, h)
				var score := 0.0
				for item: Dictionary in avoid:
					var c: Vector2 = item.pos
					var rr := float(item.radius) + 2.0
					var nearest := c.clamp(rect.position, rect.end)
					var d := c.distance_to(nearest)
					if d < rr:
						score += (rr - d) * (rr - d) * 100.0
				for prev: Rect2 in label_rects:
					var inter := rect.intersection(prev.grow(1.0))
					if inter.has_area():
						score += inter.get_area() * 2.0
				score += at.distance_to(rect.get_center()) * 0.02
				if score < best_score:
					best_score = score
					best_rect = rect
				if score < 1.5:
					break
			label_rects.append(best_rect)
			labels_out.append({"name": label_name, "rect": best_rect, "fs": fs})
	return {"points": pt_list, "landmarks": lm_list, "caches": cache_list, "waypoints": wp_list, "labels": labels_out, "placed": placed, "label_rects": label_rects, "reserved": reserved}


func _draw_exploration(layout: Dictionary, chart: Rect2) -> void:
	for lbl: Dictionary in layout.labels:
		var r: Rect2 = lbl.rect
		if not chart.encloses(r.grow(-1.0)):
			continue
		var fs: int = lbl.fs
		draw_rect(r, Color(INK, 0.84))
		draw_string(_font, Vector2(r.position.x + 5.0, r.position.y + fs + 2.0), str(lbl.name), HORIZONTAL_ALIGNMENT_LEFT, r.size.x - 10.0, fs, S.PAPER)


func overlay_metrics() -> Dictionary:
	if map_data.is_empty() or _font == null or size.x < 1.0:
		return {"marker_overlaps": 0, "label_marker_overlaps": 0, "label_overlaps": 0, "reserved_overlaps": 0}
	var chart := _chart_rect()
	var layout := _compute_overlay_layout(chart)
	var placed: Array = layout.placed
	var reserved: Array = layout.reserved
	var marker_overlaps := 0
	for i in placed.size():
		for j in range(i + 1, placed.size()):
			var a: Dictionary = placed[i]
			var b: Dictionary = placed[j]
			if (a.pos as Vector2).distance_to(b.pos) < float(a.radius) + float(b.radius) + 0.5:
				marker_overlaps += 1
	var reserved_overlaps := 0
	for a: Dictionary in placed:
		for res: Dictionary in reserved:
			if (a.pos as Vector2).distance_to(res.pos) < float(a.radius) + float(res.radius) - 1.0:
				reserved_overlaps += 1
	var label_rects: Array = layout.label_rects
	var label_marker_overlaps := 0
	var label_overlaps := 0
	for i in label_rects.size():
		var rect: Rect2 = label_rects[i]
		for item: Dictionary in placed:
			var c: Vector2 = item.pos
			var nearest := c.clamp(rect.position, rect.end)
			if c.distance_to(nearest) < float(item.radius):
				label_marker_overlaps += 1
		for res: Dictionary in reserved:
			var rc: Vector2 = res.pos
			var rn := rc.clamp(rect.position, rect.end)
			if rc.distance_to(rn) < float(res.radius) - 1.0:
				reserved_overlaps += 1
		for j in range(i + 1, label_rects.size()):
			if rect.intersection(label_rects[j]).has_area():
				label_overlaps += 1
	return {
		"marker_overlaps": marker_overlaps,
		"label_marker_overlaps": label_marker_overlaps,
		"label_overlaps": label_overlaps,
		"reserved_overlaps": reserved_overlaps,
		"landmarks": layout.landmarks.size(),
		"caches": layout.caches.size(),
		"waypoints": layout.waypoints.size(),
		"points": layout.points.size(),
		"labels": layout.labels.size(),
		"zoom": zoom,
		"tex_w": _map_texture.get_width() if _map_texture != null else 0,
		"tex_h": _map_texture.get_height() if _map_texture != null else 0,
	}


func _draw_grid(chart: Rect2) -> void:
	var bounds: Rect2 = map_data.bounds
	var src := _src_norm_rect()
	var vis_min := bounds.position + src.position * bounds.size
	var vis_max := vis_min + src.size * bounds.size
	var grid := Color(INK, 0.14)
	var step := (40.0 if zoom < 1.8 else 20.0) if int(map_data.region) >= 0 else (2.0 if bool(map_data.get("interior", false)) else 5.0)
	for x in range(ceili(vis_min.x / step), floori(vis_max.x / step) + 1):
		var px := _at(Vector2(float(x) * step, 0.0), chart).x
		if px > chart.position.x + 1.0 and px < chart.end.x - 1.0:
			draw_line(Vector2(px, chart.position.y), Vector2(px, chart.end.y), grid, 1.0)
	for y in range(ceili(vis_min.y / step), floori(vis_max.y / step) + 1):
		var py := _at(Vector2(0.0, float(y) * step), chart).y
		if py > chart.position.y + 1.0 and py < chart.end.y - 1.0:
			draw_line(Vector2(chart.position.x, py), Vector2(chart.end.x, py), grid, 1.0)


func _draw_compass(chart: Rect2) -> void:
	var c := Vector2(chart.end.x - 28.0, chart.position.y + 28.0)
	draw_circle(c, 20.0, Color(INK, 0.72), true, -1, true)
	draw_arc(c, 20.0, 0.0, TAU, 32, S.BRASS, 1.5, true)
	draw_arc(c, 16.0, 0.0, TAU, 32, Color(PAPER, 0.25), 0.9, true)
	# 8방위 보조 대각 침(45°)
	for k in 4:
		var ang := PI * 0.25 + float(k) * (PI * 0.5)
		var dir := Vector2.from_angle(ang)
		var perp := dir.orthogonal() * 2.2
		draw_colored_polygon(PackedVector2Array([c + dir * 10.5, c + perp, c - perp]), Color(S.PAPER, 0.34))
	for k in 4:
		var ang := float(k) * (PI * 0.5)
		var dir := Vector2.from_angle(ang)
		var perp := dir.orthogonal() * 3.2
		draw_colored_polygon(PackedVector2Array([c + dir * 13.0, c + perp, c - perp]), Color(S.PAPER, 0.45))
	draw_colored_polygon(PackedVector2Array([c + Vector2(0, -14), c + Vector2(4.2, 0), c + Vector2(-4.2, 0)]), S.GOLD)
	draw_colored_polygon(PackedVector2Array([c + Vector2(0, 14), c + Vector2(4.2, 0), c + Vector2(-4.2, 0)]), Color(S.PAPER, 0.55))
	draw_string(_font, c + Vector2(-10, -2.5), Text.get_message("compass_n"), HORIZONTAL_ALIGNMENT_CENTER, 20.0, 10, S.PAPER)


func _filter_on(category: String) -> bool:
	if int(map_data.get("region", -1)) < 0:
		return true
	return bool(filters.get(category, true))


func _scale_bar_spec(chart: Rect2) -> Dictionary:
	var bounds: Rect2 = map_data.bounds
	var px_per_meter := (chart.size.x / bounds.size.x) * zoom
	var cands: Array = [10.0, 20.0, 40.0, 80.0, 100.0] if int(map_data.region) >= 0 else ([1.0, 2.0, 5.0] if bool(map_data.get("interior", false)) else [2.0, 5.0, 10.0, 20.0])
	var step := float(cands[cands.size() - 1])
	var picked := false
	for cand in cands:
		var w := float(cand) * px_per_meter
		if w >= 42.0 and w <= 96.0:
			step = float(cand)
			picked = true
			break
	if not picked:
		var best_diff := INF
		for cand in cands:
			var w := float(cand) * px_per_meter
			if w <= chart.size.x * 0.45:
				var diff := absf(w - 69.0)
				if diff < best_diff:
					best_diff = diff
					step = float(cand)
	var bar_w := step * px_per_meter
	var max_w := maxf(24.0, chart.size.x * 0.45)
	if bar_w > max_w:
		bar_w = max_w
	return {"step": step, "bar_w": bar_w, "px_per_meter": px_per_meter}


func _draw_scale_bar(chart: Rect2) -> void:
	var spec := _scale_bar_spec(chart)
	var step: float = spec.step
	var bar_w: float = spec.bar_w
	var start := Vector2(chart.position.x + 10.0, chart.end.y - 11.0)
	var end := start + Vector2(bar_w, 0.0)
	draw_rect(Rect2(start + Vector2(-4, -18), Vector2(bar_w + 10, 23)), Color(INK, 0.70))
	draw_line(start, end, S.PAPER, 2.3)
	draw_line(start, start - Vector2(0, 5), S.PAPER, 2.0)
	draw_line(end, end - Vector2(0, 5), S.PAPER, 2.0)
	draw_string(_font, start + Vector2(0, -6), Text.get_message("scale") % int(step), HORIZONTAL_ALIGNMENT_LEFT, -1, 11, S.PAPER)


func _draw_hover_tooltip(chart: Rect2, layout: Dictionary) -> void:
	if hovered_waypoint.is_empty():
		return
	for wp: Dictionary in layout.waypoints:
		if str(wp.id) != hovered_waypoint:
			continue
		var note := Text.get_message("map_wp_click_hint" if wp.active else "map_wp_locked_hint")
		var label := "%s · %s" % [str(wp.name), note]
		var tw := _font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x + 14.0
		var pos: Vector2 = wp.draw_pos + Vector2(-tw * 0.5, -28.0)
		pos.x = clampf(pos.x, chart.position.x + 4.0, chart.end.x - tw - 4.0)
		pos.y = clampf(pos.y, chart.position.y + 4.0, chart.end.y - 24.0)
		var rect := Rect2(pos, Vector2(tw, 20.0))
		draw_rect(rect, Color(INK, 0.92))
		draw_rect(rect, S.MINT if wp.active else S.LINE, false, 1.0)
		draw_string(_font, rect.position + Vector2(7.0, 14.0), label, HORIZONTAL_ALIGNMENT_LEFT, tw - 10.0, 12, S.PAPER)
		break


func _clipped_footprints(chart: Rect2) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var chart_poly := PackedVector2Array([
		chart.position,
		Vector2(chart.end.x, chart.position.y),
		chart.end,
		Vector2(chart.position.x, chart.end.y),
	])
	for item in map_data.get("footprints", []):
		if int(map_data.region) >= 0 and item.small:
			continue
		var points := PackedVector2Array()
		for p in item.polygon:
			points.append(_at(p, chart))
		if points.size() < 3:
			continue
		for part: PackedVector2Array in Geometry2D.intersect_polygons(points, chart_poly):
			if part.size() >= 3:
				out.append({"polygon": part, "small": bool(item.small)})
	return out


func _draw_footprints(chart: Rect2) -> void:
	var is_interior := bool(map_data.get("interior", false))
	for item: Dictionary in _clipped_footprints(chart):
		var points: PackedVector2Array = item.polygon
		var fill := Color("#745238") if is_interior else (Color("#516e60") if item.small else Color("#a68e69"))
		draw_colored_polygon(points, fill)
		var ring := points.duplicate()
		ring.append(points[0])
		draw_polyline(ring, Color(INK, 0.72), 1.3, true)


func _mark(at: Vector2, kind: String, radius: float) -> void:
	var is_facility_door := DOOR_ICONS.has(kind)
	var tint := S.MINT if kind in ["you", "waypoint", "exit"] else (Color("#e2a8ff") if kind == "named" else (S.HOT if kind == "guardian" else (S.MUTED if kind == "waypoint_off" else (Color("#d8b074") if kind.begins_with("door_") and not is_facility_door else S.GOLD))))
	draw_circle(at, radius + 2, S.DEEP, true, -1, true)
	draw_circle(at, radius, tint, true, -1, true)
	if kind == "you":
		var f: Vector2 = map_data.facing
		var side := f.orthogonal()
		draw_colored_polygon(PackedVector2Array([at + f * radius * 0.83, at - f * radius * 0.56 + side * radius * 0.63, at - f * radius * 0.26, at - f * radius * 0.56 - side * radius * 0.63]), S.DEEP)
	elif kind in ["guardian", "named"]:
		var s := radius * 0.68
		draw_polyline(PackedVector2Array([at + Vector2(-s, -s * 0.5), at + Vector2(-s * 0.55, s * 0.6), at + Vector2(s * 0.55, s * 0.6), at + Vector2(s, -s * 0.5), at + Vector2(s * 0.31, 0), at + Vector2(0, -s * 0.78), at + Vector2(-s * 0.31, 0), at + Vector2(-s, -s * 0.5)]), S.DEEP, 1.8, true)
	elif kind in ["waypoint", "waypoint_off"]:
		S.icon(self, "pin", at - Vector2.ONE * radius * 0.77, radius * 1.54, S.DEEP)
	else:
		var icon_id: String = DOOR_ICONS.get(kind, "door" if kind.begins_with("door_") else ("exit" if kind == "exit" else ("elder" if kind.begins_with("villager_") else kind)))
		S.icon(self, icon_id, at - Vector2.ONE * radius * 0.77, radius * 1.54, S.DEEP)


func _number(at: Vector2, index: int, radius: float) -> void:
	draw_circle(at, radius + 1.3, S.DEEP, true, -1, true)
	draw_circle(at, radius, S.PAPER, true, -1, true)
	var fs := roundi(radius * 1.55)
	draw_string(_font, at + Vector2(-radius, fs * 0.35), str(index), HORIZONTAL_ALIGNMENT_CENTER, 2 * radius, fs, S.DEEP)


func _clip_label(value: String, width: float, fs: int) -> String:
	if width <= 0.0 or _font == null:
		return value
	if _font.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x <= width:
		return value
	var out := value
	while out.length() > 1 and _font.get_string_size(out + "…", HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > width:
		out = out.left(-1)
	return out + "…"


func _point_label(key: String) -> String:
	var door_labels: Dictionary = map_data.get("door_labels", {})
	if key.begins_with("door_") and door_labels.has(key):
		return str(door_labels[key])
	if key == "exit":
		return Text.get_message("exit_legend")
	if key.begins_with("villager_"):
		return S.t("service_" + key)
	return S.t(key)


func _legend_layout(pos: Vector2, region: int) -> Dictionary:
	var is_interior := bool(map_data.get("interior", false))
	var title := str(map_data.get("interior_name", S.t("town"))) if is_interior else S.t("town" if region < 0 else "region%d" % region)
	var has_wp: bool = region >= 0 and not map_data.get("waypoints", []).is_empty()
	var has_caches: bool = region >= 0 and not map_data.get("caches", []).is_empty()
	var has_fog: bool = region >= 0 and map_data.has("fog_progress")
	var has_brook: bool = region < 0 and not is_interior and not map_data.get("waters", []).is_empty()
	var has_way: bool = not is_interior
	var total_rows: int = 2 + (1 if has_way else 0) + int(map_data.points.size()) + int(map_data.landmarks.size()) + (1 if has_wp else 0) + (1 if has_caches else 0) + (1 if has_fog else 0) + (1 if has_brook else 0)
	if map_data.has("guardian"):
		total_rows += 2 if map_data.guardian.pending else 1
	elif map_data.has("arena"):
		total_rows += 1
	var avail_h := maxf(140.0, size.y - pos.y - 10.0)
	var base_fs := roundi(16 * text_scale)
	var row := minf(maxf(24.0, float(base_fs) + 8.0), avail_h / maxf(1.0, float(total_rows) + 1.2))
	var fs := mini(base_fs, maxi(11, floori(row - 6.0)))
	var icon_r := clampf(row * 0.28, 5.5, 8.3 * text_scale)
	var max_w := maxf(80.0, size.x - pos.x - 10.0)
	var painting := S.region_art(region) if region >= 0 else null
	var title_w := maxf(60.0, max_w - (64.0 * text_scale if painting else 0.0))
	var text_w := maxf(40.0, max_w - icon_r * 3.0)
	var road_end_x := minf(16.0, maxf(8.0, icon_r * 2.4))
	var lines: Array[String] = [Text.get_message("you")]
	if has_way:
		lines.append(Text.get_message("way"))
	if has_brook:
		lines.append(Text.get_message("brook_legend"))
	if has_wp:
		lines.append(Text.get_message("waypoint_legend"))
	if has_caches:
		lines.append(Text.get_message("cache_legend"))
	if has_fog:
		lines.append(Text.get_message("map_fog_progress") % roundi(float(map_data.get("fog_progress", 0.0)) * 100.0))
	for key in map_data.points:
		var local: Vector2 = map_data.points[key]
		var meters := roundi(local.distance_to(map_data.player))
		lines.append("%s  ·  %s" % [_point_label(str(key)), Text.get_message("distance") % meters])
	if map_data.has("guardian"):
		lines.append(str(map_data.guardian.title))
		if map_data.guardian.pending:
			lines.append(Text.get_message("pending"))
	elif map_data.has("arena"):
		lines.append(Text.get_message("arena"))
	for lm in map_data.landmarks:
		lines.append(Text.get_message(lm.label))
	while fs > 11:
		var fits := _font.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, roundi(fs * 1.12)).x <= title_w
		if fits:
			for line: String in lines:
				if _font.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > text_w:
					fits = false
					break
		if fits:
			break
		fs -= 1
	var max_line_w := 0.0
	for line: String in lines:
		max_line_w = maxf(max_line_w, _font.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x)
	return {"title": title, "has_wp": has_wp, "has_caches": has_caches, "has_fog": has_fog, "has_brook": has_brook, "has_way": has_way, "row": row, "fs": fs, "icon_r": icon_r, "max_w": max_w,
		"title_w": title_w, "text_w": text_w, "road_end_x": road_end_x, "max_line_w": max_line_w, "painting": painting, "lines": lines}


func legend_metrics() -> Dictionary:
	if map_data.is_empty() or _font == null or size.x < 1.0:
		return {"fs": 0, "max_line_w": 0.0, "text_w": 0.0, "has_wp": false, "has_caches": false, "has_way": false, "road_end_x": 0.0, "text_x": 0.0}
	var narrow := size.x < 490.0
	var inset := 8.0
	var chart := _chart_rect()
	var available_x := size.x - 2 * inset - minf(size.x * 0.34, 210.0 * text_scale) - 22.0
	var right := Vector2(inset, chart.end.y + 15.0) if narrow else Vector2(available_x + 23.0, inset + 4.0)
	var m := _legend_layout(right, int(map_data.region))
	return {"fs": int(m.fs), "max_line_w": float(m.max_line_w), "text_w": float(m.text_w), "has_wp": bool(m.has_wp), "has_caches": bool(m.has_caches), "has_way": bool(m.has_way),
		"road_end_x": float(m.road_end_x), "text_x": float(m.icon_r) * 3.0}


func _legend(pos: Vector2, region: int) -> void:
	var m := _legend_layout(pos, region)
	var title: String = m.title
	var row: float = m.row
	var fs: int = m.fs
	var icon_r: float = m.icon_r
	var max_w: float = m.max_w
	var title_w: float = m.title_w
	var text_w: float = m.text_w
	var road_end_x: float = m.road_end_x
	var painting = m.painting
	var has_wp: bool = m.has_wp
	var has_caches: bool = m.has_caches
	var has_fog: bool = m.has_fog
	var svc_on := _filter_on("services")
	var wp_on := _filter_on("waypoints")
	var cache_on := _filter_on("caches")
	var lm_on := _filter_on("landmarks")
	draw_string(_font, pos + Vector2(1, fs + 4), _clip_label(title, title_w, roundi(fs * 1.12)), HORIZONTAL_ALIGNMENT_LEFT, title_w, roundi(fs * 1.12), S.PAPER)
	if painting:
		var width := minf(56.0 * text_scale, max_w * 0.32)
		var height := width * 0.48
		var stamp := Rect2(size.x - width - 12, pos.y + 2, width, height)
		var source := Vector2(painting.get_size())
		var crop_height := source.x * height / width
		draw_texture_rect_region(painting, stamp, Rect2(0, (source.y - crop_height) * 0.5, source.x, crop_height))
		draw_rect(stamp, S.BRASS, false, 1)
	pos.y += maxf(row + 4.0, (56.0 * text_scale * 0.48 + 6.0) if painting else (row + 4.0))
	draw_line(pos, pos + Vector2(minf(size.x - pos.x - 8, 182 * text_scale), 0), S.LINE, 1)
	pos.y += row
	_legend_row(pos, "you", Text.get_message("you"), fs, icon_r, max_w, true)
	for key in map_data.points:
		pos.y += row
		var local: Vector2 = map_data.points[key]
		var meters := roundi(local.distance_to(map_data.player))
		_legend_row(pos, str(key), "%s  ·  %s" % [_point_label(str(key)), Text.get_message("distance") % meters], fs, icon_r, max_w, svc_on)
	if has_wp:
		pos.y += row
		_legend_row(pos, "waypoint" if wp_on else "waypoint_off", Text.get_message("waypoint_legend"), fs, icon_r, max_w, wp_on)
	if has_caches:
		pos.y += row
		var cc := pos + Vector2(icon_r + 2.0, -fs * 0.34)
		draw_circle(cc, icon_r + 1.0, S.DEEP, true, -1, true)
		var c_sz := icon_r * 1.65
		S.icon(self, "chest", cc - Vector2(c_sz, c_sz) * 0.5, c_sz, S.GOLD if cache_on else S.MUTED)
		draw_string(_font, pos + Vector2(icon_r * 3.0, 0), _clip_label(Text.get_message("cache_legend"), text_w, fs), HORIZONTAL_ALIGNMENT_LEFT, text_w, fs, S.PAPER if cache_on else S.MUTED)
	if has_fog:
		pos.y += row
		var fog_pct := roundi(float(map_data.get("fog_progress", 0.0)) * 100.0)
		draw_string(_font, pos + Vector2(icon_r * 3.0, 0), _clip_label(Text.get_message("map_fog_progress") % fog_pct, text_w, fs), HORIZONTAL_ALIGNMENT_LEFT, text_w, fs, S.MINT)
	if map_data.has("guardian"):
		pos.y += row
		_legend_row(pos, "named" if bool(map_data.guardian.get("is_named", false)) else "guardian", map_data.guardian.title, fs, icon_r, max_w, true)
		if map_data.guardian.pending:
			pos.y += row * 0.85
			draw_string(_font, pos + Vector2(icon_r * 3.0, 0), _clip_label(Text.get_message("pending"), text_w, fs), HORIZONTAL_ALIGNMENT_LEFT, text_w, fs, S.HOT)
	elif map_data.has("arena"):
		pos.y += row
		_legend_row(pos, "guardian", Text.get_message("arena"), fs, icon_r, max_w, true)
	for i in map_data.landmarks.size():
		pos.y += row
		var lm_center := pos + Vector2(icon_r + 2.0, -fs * 0.34)
		if lm_on:
			_number(lm_center, i + 1, icon_r)
		else:
			draw_circle(lm_center, icon_r + 1.3, S.DEEP, true, -1, true)
			draw_circle(lm_center, icon_r, Color(S.PAPER, 0.38), true, -1, true)
			var nfs := roundi(icon_r * 1.55)
			draw_string(_font, lm_center + Vector2(-icon_r, nfs * 0.35), str(i + 1), HORIZONTAL_ALIGNMENT_CENTER, 2 * icon_r, nfs, Color(S.DEEP, 0.65))
		draw_string(_font, pos + Vector2(icon_r * 3.0, 0), _clip_label(Text.get_message(map_data.landmarks[i].label), text_w, fs), HORIZONTAL_ALIGNMENT_LEFT, text_w, fs, S.PAPER if lm_on else S.MUTED)
	if bool(m.get("has_brook", false)):
		pos.y += row
		draw_line(pos + Vector2(1, -5), pos + Vector2(road_end_x, -5), Color("#81b4b5"), 4, true)
		draw_string(_font, pos + Vector2(icon_r * 3.0, 0), _clip_label(Text.get_message("brook_legend"), text_w, fs), HORIZONTAL_ALIGNMENT_LEFT, text_w, fs, S.MUTED)
	if bool(m.get("has_way", true)):
		pos.y += row + 2.0
		draw_line(pos + Vector2(1, -5), pos + Vector2(road_end_x, -5), ROAD, 4, true)
		draw_string(_font, pos + Vector2(icon_r * 3.0, 0), _clip_label(Text.get_message("way"), text_w, fs), HORIZONTAL_ALIGNMENT_LEFT, text_w, fs, S.MUTED)


func _legend_row(pos: Vector2, kind: String, label: String, fs: int, icon_r: float = 8.3, max_w: float = -1.0, enabled: bool = true) -> void:
	var draw_kind := "waypoint_off" if (not enabled and kind == "waypoint") else kind
	_mark(pos + Vector2(icon_r + 2.0, -fs * 0.34), draw_kind, icon_r)
	if not enabled and draw_kind != "waypoint_off":
		draw_circle(pos + Vector2(icon_r + 2.0, -fs * 0.34), icon_r + 1.0, Color(S.DEEP, 0.55), true, -1, true)
	var text_x := icon_r * 3.0
	var width := maxf(40.0, max_w - text_x) if max_w > 0.0 else -1.0
	draw_string(_font, pos + Vector2(text_x, 0), _clip_label(label, width, fs), HORIZONTAL_ALIGNMENT_LEFT, width, fs, S.PAPER if enabled else S.MUTED)
