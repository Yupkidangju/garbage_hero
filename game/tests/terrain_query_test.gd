extends SceneTree
## 최적화 LUT 기반 공개 지형 질의와 해석 판정의 동치성을 경계에서 검증한다 (v0.6.0: 512x448 곡선 수계).
const Layout = preload("res://scripts/world/field_layout.gd")
var checks := 0
var failures := 0


func _initialize() -> void:
	call_deferred("run")


func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		if failures <= 12:
			push_error(label)


func original_body_clear(layout: Layout, point: Vector2, radius: float) -> bool:
	if not layout._surface_analytic(point).walkable:
		return false
	for i in 8:
		if not layout._surface_analytic(point + Vector2.from_angle(TAU * i / 8.0) * radius).walkable:
			return false
	return true


func run() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 309241
	for region in 6:
		var layout := Layout.new(region)
		var surface_points := PackedVector2Array()
		for i in range(layout.stream.size() - 1):
			var direction := (layout.stream[i + 1] - layout.stream[i]).normalized().orthogonal()
			for t: float in [0.0, 0.25, 0.5, 0.75, 1.0]:
				var center := layout.stream[i].lerp(layout.stream[i + 1], t)
				for distance: float in [-0.84, -0.82001, -0.82, -0.81999, 0.0, 0.81999, 0.82, 0.82001, 0.84]:
					surface_points.append(center + direction * distance)
		# 사행 강 수변 표본
		for z in range(-210, 211, 20):
			var cx := Layout.river_center_x(region, z)
			var hw := Layout.river_half_width(region, z)
			for side: float in [-1.0, 1.0]:
				for delta: float in [-0.2, 0.0, 0.2, 2.9, 3.1]:
					surface_points.append(Vector2(cx + side * (hw + delta), z))
		for i in 512:
			surface_points.append(Vector2(rng.randf_range(-255, 255), rng.randf_range(-223, 223)))
		for point in surface_points:
			check(layout.surface_at(point) == layout._surface_analytic(point), "개울/강 경계·분류·속도 동치 %d %s" % [region, point])
		# DBG-F041: 6지역 x 4횡단(24곳) 0.5m 격자 전폭 surface_at == _surface_analytic
		var crossing_mismatch := 0
		for cr: Dictionary in layout.crossings:
			var cp: Vector2 = cr.pos
			var chs: Vector2 = cr.half_size
			var sx := cp.x - chs.x - 1.0
			while sx <= cp.x + chs.x + 1.001:
				var sz := cp.y - chs.y - 1.0
				while sz <= cp.y + chs.y + 1.001:
					var sp := Vector2(sx, sz)
					if layout.surface_at(sp) != layout._surface_analytic(sp):
						crossing_mismatch += 1
					sz += 0.5
				sx += 0.5
		check(crossing_mismatch == 0, "DBG-F041 횡단 전폭 LUT 동치 %d: %d" % [region, crossing_mismatch])
		# DBG-F052: 유기적 연못/늪 3,600각도 AABB 포함 검증
		for w_item: Dictionary in layout.waters:
			if w_item.is_river:
				continue
			var wr: Rect2 = w_item.rect
			var wc: Vector2 = w_item.center
			var rx := float(w_item.rx)
			var ry := float(w_item.ry)
			var ph := float(w_item.phase)
			var outside := 0
			for a_idx in 3600:
				var theta := TAU * float(a_idx) / 3600.0
				var mod := 1.0 + 0.14 * cos(2.0 * theta + ph) + 0.09 * sin(3.0 * theta - ph * 0.7)
				var bp := wc + Vector2(cos(theta) * rx * mod, sin(theta) * ry * mod)
				if not wr.has_point(bp):
					outside += 1
			check(outside == 0, "DBG-F052 연못 AABB 3600각도 포함 %s: %d" % [w_item.id, outside])
		# DBG-F049 & DBG-F053: r=1.7, 1.75, 1.8, 20.0 및 BOUNDS/강/floori 경계 epsilon 스위프
		for radius: float in [0.0, 0.34, 0.75, 1.35, 1.7, 1.75, 1.8, 3.0, 20.0]:
			var points := PackedVector2Array()
			for i in 180:
				points.append(Vector2(rng.randf_range(-258, 258), rng.randf_range(-226, 226)))
			var river := Layout.deep_rect(region)
			for rect: Rect2 in [Layout.BOUNDS, river]:
				for x: float in [rect.position.x - radius, rect.position.x + radius, rect.end.x - radius, rect.end.x + radius]:
					for y: float in [rect.position.y - radius, rect.position.y + radius, rect.end.y - radius, rect.end.y + radius, rect.get_center().y]:
						for epsilon: float in [-0.00001, 0.0, 0.00001]:
							points.append(Vector2(x + epsilon, y + epsilon))
			# 서안 floori() 좌측 오프셋 경계 스위프
			for z in range(-210, 211, 15):
				var west_x := Layout.river_center_x(region, float(z)) - Layout.river_half_width(region, float(z))
				for dx: float in [-(radius + 0.01), -radius, -(radius - 0.01), -(floorf(radius) + 1.01)]:
					points.append(Vector2(floorf(west_x + dx) - 0.01, float(z) - 0.01))
			for crossing in layout.crossings:
				for x: float in [-8.0, -5.0, 0.0, 5.0, 8.0]:
					for side: float in [-1.0, 1.0]:
						for epsilon: float in [-0.00001, 0.0, 0.00001]:
							points.append(crossing.pos + Vector2(x, (crossing.half_size.y - radius) * side + epsilon))
			for point in points:
				check(layout.walkable_at(point) == bool(layout._surface_analytic(point).walkable), "통행 boolean 동치 %d %s" % [region, point])
				check(layout.clear_for_body(point, radius) == original_body_clear(layout, point, radius), "반경9표본 동치 %d %s r%s" % [region, point, radius])
	var sample := Layout.new(5)
	var point := Layout.ARENAS[5] + Vector2(0.33, 0.22)
	var start := Time.get_ticks_usec()
	for i in 5000:
		original_body_clear(sample, point, 1.0)
	var original_us := Time.get_ticks_usec() - start
	start = Time.get_ticks_usec()
	for i in 5000:
		sample.clear_for_body(point, 1.0)
	var optimized_us := Time.get_ticks_usec() - start
	print("terrain body query 5000: analytic_us=%d lut_us=%d" % [original_us, optimized_us])
	print("terrain queries: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)
