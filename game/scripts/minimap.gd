extends Control
## 실시간 코너 미니맵 — 비차단(MOUSE_FILTER_IGNORE) 오버레이로 AreaMap 캐시 텍스처를 재사용한다.

const S = preload("res://scripts/hud_style.gd")
const AreaMap = preload("res://scripts/area_map.gd")
const FogOfWar = preload("res://scripts/world/fog_of_war.gd")
const MapText = preload("res://data/map_ko.tres")
const FIELD_WINDOW_M := 112.0
const TOWN_WINDOW_M := 44.0

var text_scale := 1.0
var _region := -2
var _chart_id := ""
var _is_interior := false
var _world_id := 0
var _bounds := Rect2()
var _map_texture: Texture2D
var _fog_texture: Texture2D
var _fog_version := -1
var _fog_progress := 0.0
var _player_local := Vector2.ZERO
var _facing := Vector2.UP
var _waypoints: Array = []
var _caches: Array = []
var _services: Array = []
var _guardian := Vector2.ZERO
var _has_guardian := false
var _guardian_is_named := false
var _font: Font
var _raw_fog := PackedByteArray()
var _draw_sig := 0


func _ready() -> void:
	name = "CornerMinimap"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_font = S.font_weight(get_theme_default_font(), 600)


func update_state(world, player, director) -> void:
	if not is_instance_valid(world) or not is_instance_valid(player):
		return
	var data: Dictionary = world.map_data()
	if data.is_empty():
		return
	var inverse: Transform3D = data.transform.affine_inverse()
	var reg := int(world.region)
	var cid := str(data.get("chart_id", reg))
	_is_interior = bool(data.get("interior", false))
	_bounds = data.bounds
	if cid != _chart_id or reg != _region or _map_texture == null:
		_region = reg
		_chart_id = cid
		var tex_data := data.duplicate()
		tex_data["region"] = reg
		_map_texture = AreaMap.chart_texture(tex_data)
		_fog_version = -1
		_fog_texture = null
		_draw_sig = 0
	var p3: Vector3 = inverse * player.global_position
	_player_local = Vector2(p3.x, p3.z)
	var f3: Vector3 = inverse.basis * player.facing
	var f2 := Vector2(f3.x, f3.z)
	_facing = f2.normalized() if f2.length_squared() > 0.0001 else Vector2.UP
	_services.clear()
	var svc: Dictionary = world.service_points()
	for key in svc:
		if key == "traveler" and not world.traveler_visible:
			continue
		if key == "field_merchant" and not world.merchant_discovered:
			continue
		var s3: Vector3 = inverse * svc[key]
		_services.append({"key": key, "pos": Vector2(s3.x, s3.z)})
	_waypoints.clear()
	_caches.clear()
	var wp_active_mask := 0
	var cache_open_mask := 0
	if reg >= 0:
		var wp_i := 0
		for wp: Dictionary in world.waypoint_points():
			var w3: Vector3 = inverse * wp.pos
			var active := bool(wp.active)
			if active and wp_i < 62:
				wp_active_mask |= (1 << wp_i)
			wp_i += 1
			_waypoints.append({"pos": Vector2(w3.x, w3.z), "active": active})
		var opened: Array = director.state.get("opened_caches", []) if is_instance_valid(director) else []
		var cache_i := 0
		for cache: Dictionary in data.get("caches", []):
			var is_open: bool = cache.id in opened
			if is_open and cache_i < 62:
				cache_open_mask |= (1 << cache_i)
			cache_i += 1
			if is_open or world.is_fog_revealed(world._floor_point(cache.pos)):
				_caches.append({"pos": cache.pos, "opened": is_open})
		if is_instance_valid(director) and not str(director.boss_key).is_empty():
			var g3: Vector3 = inverse * (director.boss.global_position if is_instance_valid(director.boss) else world.boss_point())
			_guardian = Vector2(g3.x, g3.z)
			_has_guardian = true
			_guardian_is_named = false
		elif is_instance_valid(director) and is_instance_valid(director.get("named_boss")):
			var g3n: Vector3 = inverse * (director.named_boss as Node3D).global_position
			_guardian = Vector2(g3n.x, g3n.z)
			_has_guardian = true
			_guardian_is_named = true
		else:
			_has_guardian = false
			_guardian_is_named = false
		_fog_progress = world.fog_progress()
		var ver: int = world.fog_version()
		var wid: int = world.get_instance_id()
		if ver != _fog_version or wid != _world_id or _fog_texture == null:
			var img: Image = world.fog_image(Color("#cbb98f"), 0.72) if world.has_method("fog_image") else null
			if img != null:
				if _fog_texture is ImageTexture and _fog_texture.get_size() == Vector2(img.get_size()):
					(_fog_texture as ImageTexture).update(img)
				else:
					_fog_texture = ImageTexture.create_from_image(img)
				_fog_version = ver
				_world_id = wid
			else:
				_raw_fog = world.fog_bytes()
				if _raw_fog.size() == FogOfWar.BYTE_COUNT:
					var fog := FogOfWar.new(_raw_fog)
					var fallback_img := fog.build_image(Color("#cbb98f"), 0.72)
					if _fog_texture is ImageTexture and _fog_texture.get_size() == Vector2(fallback_img.get_size()):
						(_fog_texture as ImageTexture).update(fallback_img)
					else:
						_fog_texture = ImageTexture.create_from_image(fallback_img)
					_fog_version = ver
					_world_id = wid
	else:
		_has_guardian = false
		_guardian_is_named = false
		_fog_texture = null
		_fog_progress = 1.0
	var sig := hash([
		_chart_id, _region, _is_interior, _fog_version, _world_id,
		roundi(_player_local.x * 10.0), roundi(_player_local.y * 10.0),
		roundi(_facing.x * 20.0), roundi(_facing.y * 20.0),
		_has_guardian, _guardian_is_named,
		roundi(_guardian.x * 5.0), roundi(_guardian.y * 5.0),
		_waypoints.size(), _caches.size(), _services.size(),
		wp_active_mask, cache_open_mask,
		roundi(text_scale * 100.0), S.binding("minimap"),
		roundi(_fog_progress * 100.0),
	])
	if sig != _draw_sig:
		_draw_sig = sig
		queue_redraw()


func label_font_size() -> int:
	return clampi(roundi(10.0 * text_scale), 10, 14)


func _view_rect_local() -> Rect2:
	if _region < 0 and _is_interior:
		return _bounds
	var win_m := TOWN_WINDOW_M if _region < 0 else FIELD_WINDOW_M
	var span := Vector2(minf(win_m, _bounds.size.x), minf(win_m, _bounds.size.y))
	var half := span * 0.5
	var center := Vector2(
		clampf(_player_local.x, _bounds.position.x + half.x, _bounds.end.x - half.x),
		clampf(_player_local.y, _bounds.position.y + half.y, _bounds.end.y - half.y)
	)
	return Rect2(center - half, span)


func _draw() -> void:
	if _map_texture == null or _bounds.size.x <= 0.0 or size.x < 32.0:
		return
	if _font == null:
		_font = S.font_weight(get_theme_default_font(), 600)
	var outer := Rect2(Vector2.ZERO, size)
	var cut := 6.0
	var a := outer.position
	var b := outer.end
	var frame_poly := PackedVector2Array([a + Vector2(cut, 0), Vector2(b.x, a.y), b - Vector2(0, cut), b - Vector2(cut, 0), Vector2(a.x, b.y), a + Vector2(0, cut)])
	draw_colored_polygon(frame_poly, Color("#112026e8"))
	frame_poly.append(frame_poly[0])
	draw_polyline(frame_poly, S.BRASS, 1.5, true)
	var chart := outer.grow(-5.0)
	var vis := _view_rect_local()
	var dst := chart
	if _region < 0 and _is_interior:
		var fit_scale := minf(chart.size.x / vis.size.x, chart.size.y / vis.size.y)
		var dst_sz := vis.size * fit_scale
		dst = Rect2(chart.get_center() - dst_sz * 0.5, dst_sz)
		draw_rect(chart, Color("#17282e"))
	var src_norm := Rect2((vis.position - _bounds.position) / _bounds.size, vis.size / _bounds.size)
	var tex_sz := _map_texture.get_size()
	draw_texture_rect_region(_map_texture, dst, Rect2(src_norm.position * tex_sz, src_norm.size * tex_sz))
	if _fog_texture != null:
		var fsz := _fog_texture.get_size()
		draw_texture_rect_region(_fog_texture, dst, Rect2(src_norm.position * fsz, src_norm.size * fsz))
	var map_pt := func(local: Vector2) -> Vector2:
		return dst.position + ((local - vis.position) / vis.size) * dst.size
	for svc: Dictionary in _services:
		var pt: Vector2 = map_pt.call(svc.pos)
		if dst.grow(-3.0).has_point(pt):
			var sk := str(svc.key)
			var dot_col: Color = S.MINT if sk == "exit" else (Color("#f0c47a") if sk.begins_with("door_") else S.GOLD)
			draw_circle(pt, 4.0, S.DEEP, true, -1, true)
			draw_circle(pt, 2.7, dot_col, true, -1, true)
	for c: Dictionary in _caches:
		var pt: Vector2 = map_pt.call(c.pos)
		if dst.grow(-3.0).has_point(pt):
			draw_rect(Rect2(pt - Vector2(2.6, 2.6), Vector2(5.2, 5.2)), S.DEEP)
			draw_rect(Rect2(pt - Vector2(1.7, 1.7), Vector2(3.4, 3.4)), S.MUTED if c.opened else S.GOLD)
	for wp: Dictionary in _waypoints:
		var pt: Vector2 = map_pt.call(wp.pos)
		if dst.grow(-3.0).has_point(pt):
			draw_circle(pt, 4.2, S.DEEP, true, -1, true)
			draw_circle(pt, 2.8, S.MINT if wp.active else S.MUTED, true, -1, true)
	if _has_guardian:
		var gp: Vector2 = map_pt.call(_guardian)
		var clamped := gp.clamp(dst.position + Vector2(6, 6), dst.end - Vector2(6, 6))
		draw_circle(clamped, 5.0, S.DEEP, true, -1, true)
		draw_circle(clamped, 3.5, Color("#e2a8ff") if _guardian_is_named else S.HOT, true, -1, true)
	# 플레이어 화살표
	var pp: Vector2 = map_pt.call(_player_local).clamp(dst.position + Vector2(5, 5), dst.end - Vector2(5, 5))
	var perp := _facing.orthogonal()
	draw_colored_polygon(PackedVector2Array([pp + _facing * 6.5, pp - _facing * 4.5 + perp * 4.5, pp - _facing * 2.0, pp - _facing * 4.5 - perp * 4.5]), S.DEEP)
	draw_colored_polygon(PackedVector2Array([pp + _facing * 5.0, pp - _facing * 3.2 + perp * 3.2, pp - _facing * 1.4, pp - _facing * 3.2 - perp * 3.2]), S.MINT)
	var label_fs := label_font_size()
	var n_h := float(label_fs + 3)
	var n_w := maxf(18.0, float(label_fs + 8))
	# 상단 북쪽 표식
	var n_rect := Rect2(chart.get_center().x - n_w * 0.5, chart.position.y + 1.0, n_w, n_h)
	draw_rect(n_rect, Color("#112026c8"))
	draw_string(_font, n_rect.position + Vector2(0, float(label_fs) + 1.0), MapText.get_message("compass_n"), HORIZONTAL_ALIGNMENT_CENTER, n_w, label_fs, S.GOLD)
	# 하단 우측 단축키 & 탐험% 배지
	var badge := "[%s]" % S.binding("minimap") if _region < 0 else "%d%% [%s]" % [roundi(_fog_progress * 100.0), S.binding("minimap")]
	var max_bw := maxf(32.0, chart.size.x - 4.0)
	var bw := minf(_font.get_string_size(badge, HORIZONTAL_ALIGNMENT_LEFT, -1, label_fs).x + 8.0, max_bw)
	var b_h := float(label_fs + 4)
	var b_rect := Rect2(chart.end.x - bw - 2.0, chart.end.y - b_h - 1.0, bw, b_h)
	draw_rect(b_rect, Color("#112026d0"))
	draw_string(_font, b_rect.position + Vector2(4.0, float(label_fs) + 1.0), badge, HORIZONTAL_ALIGNMENT_LEFT, maxf(12.0, bw - 6.0), label_fs, S.PAPER)
