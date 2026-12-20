extends SceneTree

const World = preload("res://scripts/world.gd")
var failures := 0
var checks := 0


func _initialize() -> void:
	call_deferred("run")


func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(message)


func ray(state: PhysicsDirectSpaceState3D, p: Vector3) -> Dictionary:
	var probe := PhysicsRayQueryParameters3D.create(p + Vector3.UP * 2.1, p - Vector3.UP)
	probe.collision_mask = 1
	return state.intersect_ray(probe)


func check_height_grid(region: int) -> void:
	var hill := World.Height.ridge_center(region)
	check(World.Height.is_flat(Rect2(World.Layout.ENTRY - Vector2(2.0, 2.0), Vector2(4.0, 4.0)), region), "입구 평지 양성 판정 %d" % region)
	for wp: Vector2 in World.Layout.waypoint_positions(region):
		check(World.Height.is_flat(Rect2(wp - Vector2(1.5, 1.5), Vector2(3.0, 3.0)), region), "웨이포인트 평지 양성 판정 %d %s" % [region, wp])
	check(not World.Height.is_flat(Rect2(hill, Vector2.ONE), region), "능선의 실제 높이 표본 보존")
	if region in World.Height.BRIDGE_REGIONS:
		check(not World.Height.is_flat(Rect2(World.Layout.bridge_at(region), Vector2.ONE), region), "평지 위 다리 상판 보존")
	var step := float(World.Height.CELL_SIZE)
	var error := 0.0
	var unsafe := 0
	for z in range(-World.Height.HALF_Z + 4, World.Height.HALF_Z - 4, 16):
		for x in range(-World.Height.HALF_X + 4, World.Height.HALF_X - 4, 16):
			var gx := floorf(float(x) / step) * step
			var gz := floorf(float(z) / step) * step
			for uv: Vector2 in [Vector2(0.13, 0.74), Vector2(0.68, 0.65)]:
				var base := Vector2(gx, gz)
				var weights := Vector3(1.0 - uv.x - uv.y, uv.x, uv.y)
				var a := World.Height.sample_height(base, region)
				var b := World.Height.sample_height(base + Vector2(step, 0.0), region)
				var c := World.Height.sample_height(base + Vector2(0.0, step), region)
				if weights.x < 0.0:
					a = World.Height.sample_height(base + Vector2(step, step), region)
					weights = Vector3(-weights.x, 1.0 - uv.y, 1.0 - uv.x)
				var expected := weights.dot(Vector3(a, b, c))
				error = maxf(error, absf(World.Height.altitude(base + uv * step, region) - expected))
			var bounds := Rect2(x + 0.22, z + 0.57, 11.0, 9.24)
			if World.Height.is_flat(bounds, region):
				var ix := floori(bounds.position.x / step)
				var ix_end := ceili(bounds.end.x / step)
				var iz := floori(bounds.position.y / step)
				var iz_end := ceili(bounds.end.y / step)
				for rz in range(iz, iz_end + 1):
					for rx in range(ix, ix_end + 1):
						if World.Height.sample_height(Vector2(rx * step, rz * step), region) > 0.0:
							unsafe += 1
	check(error < 0.00001 and unsafe == 0, "격자 표본 비교와 평면 판정 %d: %f, %d" % [region, error, unsafe])


func run() -> void:
	var world := World.new()
	root.add_child(world)
	var capsule := CapsuleShape3D.new()
	capsule.height = 1.52
	capsule.radius = 0.34
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = capsule
	query.collision_mask = 1
	for region in range(-1, 6):
		world.build(region)
		await physics_frame
		await physics_frame
		var state := world.get_world_3d().direct_space_state
		var locations := world.spawn_points()
		var services := world.service_points()
		var data := world.map_data()
		var expected_tex := Vector2(1024, 1024)
		var height_tol := 0.025
		check(data.roads is ImageTexture and data.roads.get_size() == expected_tex, "지형 지도 텍스처 %s (%s)" % [region, data.roads.get_size()])
		check(data.texture_bounds.encloses(data.bounds) and data.transform == world.axes.global_transform, "지도 경계와 좌표계 %s" % region)
		locations.append(world.entry_point())
		if region == -1:
			check(world.service_near(services.traveler) == "", "방문하지 않은 이동상인")
			check(data.bounds.size == Vector2(96, 80), "확장 수레마을 크기 96x80: %s" % str(data.bounds.size))
			check(services.has("coach") and services.has("traveler"), "야외 마차 및 이동상인 유지")
			check(data.get("waters", []).size() >= 1 and data.get("crossings", []).size() == 2, "마을 동쪽 개울 및 교량 2곳")
			for b_id: String in ["shop", "inn", "elder", "chest", "house_1", "house_2", "house_3", "house_4"]:
				check(services.has("door_" + b_id), "마을 출입구 앵커 " + b_id)
			# DBG-F066: 아치 교량 2개 보행 고도·상판 레이캐스트·좌우 난간 충돌 검증
			const VL = preload("res://scripts/world/village_layout.gd")
			for br: Dictionary in VL.bridges():
				var bp: Vector2 = br.pos
				for dx: float in [-3.2, -1.6, 0.0, 1.6, 3.2]:
					var lp := Vector3(bp.x + dx, 0.0, bp.y)
					var wp := world.axes.to_global(lp)
					var expected_y := 0.17 + 0.42 * (1.0 - pow(absf(dx) / 3.2, 2.0))
					var gy := world.ground_at(wp)
					var bhit := ray(state, wp + Vector3.UP * 0.5)
					check(absf(gy - expected_y) < 0.01, "DBG-F066 교량 ground_at %s dx=%.1f: %.3f vs %.3f" % [br.id, dx, gy, expected_y])
					check(not bhit.is_empty() and absf(bhit.position.y - gy) < 0.03, "DBG-F066 교량 상판 레이 %s dx=%.1f: hit=%s gy=%.3f" % [br.id, dx, str(bhit.get("position", Vector3.ZERO)), gy])
				var center_w := world.axes.to_global(Vector3(bp.x, 0.9, bp.y))
				for side: float in [-1.0, 1.0]:
					var end_w := world.axes.to_global(Vector3(bp.x, 0.9, bp.y + side * 2.3))
					var rq := PhysicsRayQueryParameters3D.create(center_w, end_w, 1)
					var rhit := state.intersect_ray(rq)
					var rcol: Node = rhit.get("collider") if not rhit.is_empty() else null
					check(rcol != null and str(rcol.get_meta("village_prop", "")) == "bridge_rail", "DBG-F066 교량 난간 차단 %s side=%.0f" % [br.id, side])
			# IMP-F038: 6개 도로 중심선 0.5m 3D 캡슐 스윕(분수대 로터리 외 차단 0건) 및 우물-R3 이격 >= 2.5m
			var road_cap := CapsuleShape3D.new()
			road_cap.radius = 0.5
			road_cap.height = 1.5
			var road_q := PhysicsShapeQueryParameters3D.new()
			road_q.shape = road_cap
			road_q.collision_mask = 1
			var all_roads := VL.roads()
			var blocked_non_rotary := 0
			for ri in all_roads.size():
				var pts: PackedVector2Array = all_roads[ri]
				for i in pts.size() - 1:
					var a := pts[i]
					var b := pts[i + 1]
					var pa := pts[maxi(0, i - 1)]
					var pd := pts[mini(pts.size() - 1, i + 2)]
					var seg_steps := maxi(2, ceili(a.distance_to(b) / 0.5))
					for s in seg_steps + 1:
						var t := float(s) / float(seg_steps)
						for sample_p: Vector2 in [a.lerp(b, t), a.cubic_interpolate(b, pa, pd, t)]:
							if sample_p.distance_to(VL.FOUNTAIN_POS) <= 2.8:
								continue
							var wp := world._floor_point(sample_p)
							road_q.transform = Transform3D(Basis.IDENTITY, wp + Vector3.UP * 0.96)
							for hit: Dictionary in state.intersect_shape(road_q, 8):
								var col: Node = hit.get("collider")
								if col == null:
									continue
								var vprop := str(col.get_meta("village_prop", ""))
								if vprop == "bridge_deck":
									continue
								if col is StaticBody3D and col.get_child_count() > 0 and col.get_child(0) is CollisionShape3D:
									var cs: CollisionShape3D = col.get_child(0)
									if cs.shape is BoxShape3D and (cs.shape as BoxShape3D).size.x > 100.0:
										continue
								blocked_non_rotary += 1
								push_error("IMP-F038 road R%d blocked at %s by %s (%s)" % [ri, str(sample_p), col.name, vprop])
								break
			check(blocked_non_rotary == 0, "IMP-F038 6개 도로 0.5m 캡슐 스윕 비중첩: blocked=%d" % blocked_non_rotary)
			var r3 := all_roads[3]
			var well_dist := INF
			for i in r3.size() - 1:
				var closest := Geometry2D.get_closest_point_to_segment(VL.WELL_POS, r3[i], r3[i + 1])
				well_dist = minf(well_dist, VL.WELL_POS.distance_to(closest))
			check(well_dist >= 2.5, "IMP-F038 우물-R3 이격 >= 2.5m: %.2f" % well_dist)
			# DBG-F069: 개울 침엽수 배제 및 침엽수·울타리·가로등 충돌체 존재 검증
			var conifers: Array = world.axes.get_meta("village_conifers", [])
			var brook_conifers := 0
			for cp: Vector2 in conifers:
				if absf(cp.x - VL.brook_center_x(cp.y)) < VL.BROOK_HALF_W + 1.8:
					brook_conifers += 1
			check(conifers.size() >= 36 and brook_conifers == 0, "DBG-F069 개울 수면 침엽수 0건: total=%d bad=%d" % [conifers.size(), brook_conifers])
			var cnt_conifer := 0
			var cnt_fence := 0
			var cnt_lantern := 0
			for node in world.axes.get_children():
				if node is StaticBody3D:
					match str(node.get_meta("village_prop", "")):
						"conifer": cnt_conifer += 1
						"fence": cnt_fence += 1
						"lantern": cnt_lantern += 1
			check(cnt_conifer >= 36 and cnt_fence == 4 and cnt_lantern == 8, "DBG-F069 마을 프롭 충돌체 수: conifer=%d fence=%d lantern=%d" % [cnt_conifer, cnt_fence, cnt_lantern])
			world.set_traveler_visible(true)
		else:
			check(locations.size() >= 60, "고난도 등장 후보 %d: %d" % [region, locations.size()])
			var merchant_sites := []
			for site in 3:
				var point := world._merchant_position(site)
				var on_ground := world._floor_point(point)
				query.transform = Transform3D(Basis.IDENTITY, on_ground + Vector3.UP * 0.8)
				check(world._clear(point) and state.intersect_shape(query, 1).is_empty(),
					"지역 %d 떠돌이 상인 후보 %d 보행 캡슐" % [region, site])
				check(on_ground.distance_to(world.entry_point()) > 6 and on_ground.distance_to(world.boss_point()) > 8,
					"지역 %d 떠돌이 상인 후보 %d 귀환·보스 동선" % [region, site])
				check(point not in merchant_sites, "지역별 서로 다른 상인 위치")
				merchant_sites.append(point)
			for i in world.sites.size():
				var anchor: Vector2 = world._site_anchors[i]
				var local := world.axes.to_local(world.sites[i])
				var start := Vector2(local.x, local.z)
				for j in 9:
					var approach := world._floor_point(start.lerp(anchor, float(j) / 8))
					query.transform = Transform3D(Basis.IDENTITY, approach + Vector3.UP * 0.82)
					check(state.intersect_shape(query, 1).is_empty(), "모든 출현점의 길 연결 %s %s %s" % [region, i, approach])
			locations.append(world.boss_point())
		for service: String in services:
			check(world.service_near(services[service]) == service, "시설 상호작용 %s" % service)
			locations.append(services[service])
		for p: Vector3 in locations:
			var hit := ray(state, p)
			check(not hit.is_empty() and absf(hit.position.y - p.y) < height_tol, "지면 높이 %s %s" % [region, p])
			query.transform = Transform3D(Basis.IDENTITY, p + Vector3.UP * 0.80)
			check(state.intersect_shape(query, 1).is_empty(), "진입 지점 충돌 %s %s" % [region, p])
		if region == -1:
			var AreaMap := preload("res://scripts/area_map.gd")
			var seen_charts := {}
			var town_data := data.duplicate()
			town_data["region"] = -1
			var town_tex := AreaMap.chart_texture(town_data)
			check(town_tex != null, "마을 차트 텍스처 생성")
			if town_tex != null:
				seen_charts[town_tex.get_instance_id()] = "town"
			for int_id: String in ["shop", "inn", "elder", "chest", "house_1", "house_2", "house_3", "house_4"]:
				check(world.build_interior(int_id), "실내 생성 " + int_id)
				await physics_frame
				await physics_frame
				var i_data := world.map_data().duplicate()
				i_data["region"] = -1
				check(bool(i_data.get("interior", false)) and str(i_data.get("chart_id", "")) == "interior:" + int_id, "실내 chart_id " + int_id)
				check(i_data.road_image is Image and i_data.road_image.get_format() == Image.FORMAT_L8, "실내 L8 마스크 " + int_id)
				var i_tex := AreaMap.chart_texture(i_data)
				check(i_tex != null and not seen_charts.has(i_tex.get_instance_id()), "DBG-F064 고유 실내 차트 캐시 " + int_id)
				if i_tex != null:
					seen_charts[i_tex.get_instance_id()] = int_id
				var i_pts := world.service_points()
				check(i_pts.has("exit"), "실내 출구 앵커 " + int_id)
				var i_state := world.get_world_3d().direct_space_state
				var check_pts: Array[Vector3] = [world.entry_point()]
				for k: String in i_pts:
					check_pts.append(i_pts[k])
				for ip: Vector3 in check_pts:
					var ihit := ray(i_state, ip)
					check(not ihit.is_empty() and absf(ihit.position.y - ip.y) < 0.05, "실내 지면 %s %s" % [int_id, ip])
					query.transform = Transform3D(Basis.IDENTITY, ip + Vector3.UP * 0.80)
					check(i_state.intersect_shape(query, 1).is_empty(), "실내 캡슐 클리어 %s %s" % [int_id, ip])
			check(seen_charts.size() == 9, "DBG-F064 마을+실내 8곳 고유 차트 9종: %d" % seen_charts.size())
			# DBG-F066: 실내 스테이지에서는 교량 좌표에서도 ground_at() == 0.0 유지
			check(is_zero_approx(world.ground_at(world.axes.to_global(Vector3(29.32, 0.0, 3.5)))), "DBG-F066 실내 ground_at == 0.0")
		if region >= 0:
			check_height_grid(region)
			check(data.bounds.size == Vector2(512, 448) and data.landmarks.size() == 7, "필드 크기와 랜드마크 %s" % region)
			check(data.districts.size() == 7 and data.caches.size() == 5, "일곱 소지역과 보물함 5개 %s" % region)
			check(data.waypoints.size() == 3, "웨이포인트 3개 %s" % region)
			for district in world.district_points():
				check(world.district_at(district.pos) == district.id, "소지역 중심 일치 %s" % district.id)
				check(world.surface_at(district.pos).walkable, "소지역 중심 통행 %s" % district.id)
			for cache in world.cache_points():
				check(World.Layout.valid_cache(region, cache.id) and world.cache_near(cache.pos) == cache.id, "보물 ID와 접근 %s" % cache.id)
				check(world.surface_at(cache.pos).walkable, "보물함의 보행면 %s" % cache.id)
				query.transform = Transform3D(Basis.IDENTITY, cache.pos + Vector3.UP * 0.8)
				check(state.intersect_shape(query, 1).is_empty(), "보물함 접근 충돌 %s" % cache.id)
				var chest: Vector3 = cache.pos + world.axes.global_basis * Vector3(0, 0, -1.4)
				chest.y = world.ground_at(chest)
				query.transform = Transform3D(Basis.IDENTITY, chest + Vector3.UP * 0.8)
				check(not state.intersect_shape(query, 1).is_empty(), "보물함 실물과 충돌 높이 %s" % cache.id)
			for wp in world.waypoint_points():
				check(world.waypoint_near(wp.pos) == wp.id, "웨이포인트 접근 %s" % wp.id)
				check(world.surface_at(wp.pos).walkable, "웨이포인트 보행면 %s" % wp.id)
				query.transform = Transform3D(Basis.IDENTITY, wp.pos + Vector3.UP * 0.8)
				check(state.intersect_shape(query, 1).is_empty(), "웨이포인트 접근 충돌 %s" % wp.id)
				var pillar: Vector3 = wp.pos + world.axes.global_basis * Vector3(0, 0, -1.55)
				pillar.y = world.ground_at(pillar)
				query.transform = Transform3D(Basis.IDENTITY, pillar + Vector3.UP * 0.8)
				check(not state.intersect_shape(query, 1).is_empty(), "웨이포인트 표석 실물 충돌 %s" % wp.id)
				# IMP-F023: 18개 웨이포인트 표석 및 링 외곽(±1.24m) 고도차 < 0.02m
				var wp_local := world.axes.to_local(wp.pos)
				var wp_h := World.Height.altitude(Vector2(wp_local.x, wp_local.z), region)
				var max_dh := 0.0
				for off: Vector2 in [Vector2(1.24, 0), Vector2(-1.24, 0), Vector2(0, 1.24), Vector2(0, -1.24), Vector2(0, -1.55), Vector2(1.24, 1.24), Vector2(-1.24, -1.24)]:
					max_dh = maxf(max_dh, absf(World.Height.altitude(Vector2(wp_local.x, wp_local.z) + off, region) - wp_h))
				check(max_dh < 0.02, "IMP-F023 웨이포인트 평탄화 %s dh=%.4f" % [wp.id, max_dh])
				# DBG-F050: 스폰 후보가 웨이포인트와 최소 12.0m 이격
				var min_sp := INF
				for sp: Vector3 in world.sites:
					min_sp = minf(min_sp, sp.distance_to(wp.pos))
				check(min_sp >= 12.0 - 0.01, "DBG-F050 웨이포인트 스폰 배제 %s min=%.2f" % [wp.id, min_sp])
			# DBG-F050: 7개 소지역 모두 39m 내 충분한 스폰 후보 확보
			for d: Dictionary in world.district_points():
				var count_39 := 0
				for sp: Vector3 in world.sites:
					if sp.distance_to(d.pos) <= 39.0:
						count_39 += 1
				check(count_39 >= 40, "DBG-F050 소지역 스폰 밀도 %s: %d" % [d.id, count_39])
			check_water(world, state, region)
			check_props_and_colliders(world, state, region)
			check(world.entry_point().distance_to(world.boss_point()) > 300.0, "보스까지 실제 거리 %s" % world.entry_point().distance_to(world.boss_point()))
			for spot in data.landmarks:
				var anchor := world.axes.to_global(Vector3(spot.pos.x, 0, spot.pos.y))
				check(world.landmark_near(anchor) == spot.id, "랜드마크 발견 %s" % spot.id)
			check(world.landmark_near(world.entry_point()).is_empty(), "입구는 탐험 실적에서 제외한다")
			var summit := World.Height.ridge_center(region)
			var crest := world._floor_point(summit)
			check(crest.y > 1.5 and not ray(state, crest).is_empty(), "능선 높이 %s: %f" % [region, crest.y])
			for x: float in [0.0, 1.90, -1.90, 2.50]:
				var center := World.Layout.bridge_at(region)
				var position := world.axes.to_global(Vector3(center.x + x, 0, center.y))
				var bridge_hit := ray(state, position)
				check(not bridge_hit.is_empty() and absf(bridge_hit.position.y - world.ground_at(position)) < 0.015, "다리 보행면 %s" % region)
			for branch: PackedVector2Array in data.routes:
				for index in branch.size() - 1:
					var steps := ceili(branch[index].distance_to(branch[index + 1]))
					for j in steps:
						var uv := World.Layout.road_at(branch, index, float(j) / steps)
						var point := world._floor_point(uv)
						var floor_hit := ray(state, point)
						check(not floor_hit.is_empty() and floor_hit.normal.y > 0.91, "갈림길 경사 %s %s hit=%s" % [region, uv, floor_hit])
						if floor_hit.is_empty():
							continue
						query.transform = Transform3D(Basis.IDENTITY, floor_hit.position + Vector3.UP * 0.82)
						check(state.intersect_shape(query, 1).is_empty(), "갈림길 충돌 %s %s" % [region, uv])
			# IMP-F029: tier 0 주도로는 비-강 수면과 겹치지 않음
			var road_water_overlap := 0
			for r_idx in data.routes.size():
				if int(data.route_tiers[r_idx]) != 0:
					continue
				var branch: PackedVector2Array = data.routes[r_idx]
				for index in branch.size() - 1:
					var steps := ceili(branch[index].distance_to(branch[index + 1]))
					for j in steps:
						var uv := World.Layout.road_at(branch, index, float(j) / steps)
						for w_item: Dictionary in data.waters:
							if w_item.is_river:
								continue
							if (w_item.rect as Rect2).has_point(uv) and world._layout._point_in_organic(w_item, uv):
								road_water_overlap += 1
			check(road_water_overlap == 0, "IMP-F029 주도로 비-강 수면 비침수 %d: %d" % [region, road_water_overlap])
			for direction: Vector2 in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]:
				var edge: Vector2 = direction * data.bounds.size * 0.5
				var inside := world._floor_point(edge - direction * 1.5) + Vector3.UP
				var outside := world._floor_point(edge + direction * 1.5) + Vector3.UP
				var wall := PhysicsRayQueryParameters3D.create(inside, outside, 1)
				check(not state.intersect_ray(wall).is_empty(), "필드 물리 경계 %s" % direction)
			var previous := world.axes.to_global(Vector3(10, 0, 8))
			var recovered := world.drop_point(previous)
			check(previous.distance_to(recovered) < 6 and absf(recovered.y - world.ground_at(recovered)) < 0.025, "기존 아이템 지면 복원")
			var blocked := world._floor_point(World.Layout.ENTRY + Vector2(-1.25, 0.85))
			query.transform = Transform3D(Basis.IDENTITY, blocked + Vector3.UP * 0.8)
			check(not state.intersect_shape(query, 1).is_empty(), "보정 전 표석 충돌")
			var rescued := world.drop_point(blocked)
			query.transform = Transform3D(Basis.IDENTITY, rescued + Vector3.UP * 0.8)
			check(state.intersect_shape(query, 1).is_empty() and blocked.distance_to(rescued) < 4, "장애물 옆으로 전리품 복원")
	world.queue_free()
	await process_frame
	print("world: %s checks, %s failures" % [checks, failures])
	quit(1 if failures else 0)


func check_water(world: World, state: PhysicsDirectSpaceState3D, region: int) -> void:
	var water_color := Color(["376f79", "507f81", "376f79", "376f79", "548caa", "466965"][region])
	var rendered := world.axes.get_node("Water_%d_river/Paint_0_0_0" % region) as MeshInstance3D
	var arrays := rendered.mesh.surface_get_arrays(0)
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var colors: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
	var error := 0.0
	var count := 0
	for i in vertices.size():
		if not colors[i].is_equal_approx(water_color):
			continue
		count += 1
		var v := vertices[i]
		error = maxf(error, absf(v.y - World.Height.altitude(Vector2(v.x, v.z), region) - 0.052))
	check(count > 200 and error < 0.00001, "렌더 수면과 지형 원점 일치 %s %s" % [region, error])
	var test_z := 42.0
	var cx := World.Layout.river_center_x(region, test_z)
	var hw := World.Layout.river_half_width(region, test_z)
	var deep := world._floor_point(Vector2(cx, test_z))
	var shallow := world._floor_point(Vector2(cx + hw + 1.5, test_z))
	check(world.surface_at(deep).kind == "deep" and not world.surface_at(deep).walkable, "깊은물 통행 금지 %s" % region)
	check(world.surface_at(shallow).kind == "shallow" and is_equal_approx(world.surface_at(shallow).speed, 0.7), "얕은물 70퍼센트 %s" % region)
	var rail_names := {}
	for rail: StaticBody3D in world.axes.find_children("BridgeRail_*", "StaticBody3D", true, false):
		rail_names[rail.name] = true
	check(rail_names.size() == 4, "DBG-F051 전 4개 교량 난간 고유 이름 %d: %d" % [region, rail_names.size()])
	for cr: Dictionary in world._layout.crossings:
		var cp: Vector2 = cr.pos
		var chs: Vector2 = cr.half_size
		var start := world._floor_point(Vector2(cp.x + chs.x + 2.0, cp.y))
		var span := (chs.x + 2.0) * 2.0
		var delta := world.axes.global_basis * Vector3(-span, 0, 0)
		var actual: Vector3 = world.constrain_motion(start, delta, 0.34)
		check(actual.distance_to(delta) < 0.01, "다리와 여울 통행 %s %s" % [region, cr.id])
		# 중앙 + 양단(±(half.y - 0.15)) 레이캐스트 및 지면 높이 검증 (DBG-F051)
		for dz: float in [-(chs.y - 0.15), 0.0, chs.y - 0.15]:
			var probe_pt := world._floor_point(cp + Vector2(0.0, dz))
			var hit := ray(state, probe_pt)
			check(not hit.is_empty() and absf(hit.position.y - world.ground_at(probe_pt)) < 0.025, "새 다리와 여울 높이 %s %s dz=%.2f" % [region, cr.id, dz])
			if cr.kind == "bridge":
				for dx: float in [-(chs.x - 1.0), chs.x - 1.0]:
					var edge_pt := world._floor_point(cp + Vector2(dx, dz))
					var edge_hit := ray(state, edge_pt)
					check(not edge_hit.is_empty() and absf(edge_hit.position.y - world.ground_at(edge_pt)) < 0.025, "DBG-F051 교량 양단 높이 %s %s (%.1f,%.2f)" % [region, cr.id, dx, dz])
			else:
				for dx: float in [-(chs.x - 0.2), 0.0, chs.x - 0.2]:
					check(World.Height.altitude(cp + Vector2(dx, dz), region) < 0.02, "DBG-F051 여울 전폭 평탄 %s %s" % [region, cr.id])
	var origin := world._floor_point(Vector2(cx + hw + 4.0, test_z))
	var movement := world.axes.global_basis * Vector3(-(hw + 12.0), 0, 0)
	var clipped: Vector3 = world.constrain_motion(origin, movement, 0.34)
	check(clipped.length() < 6.0 and world.surface_at(origin + clipped).walkable, "큰 돌진과 넉백의 수변 차단 %s" % region)
	var across := PhysicsRayQueryParameters3D.create(origin + Vector3.UP * 0.8, origin + movement + Vector3.UP * 0.8, 1)
	check(not state.intersect_ray(across).is_empty(), "깊은물 실제 정적 충돌 %s" % region)
	var recovery := world.drop_point(deep)
	check(world.surface_at(recovery).walkable and recovery.distance_to(deep) < 12.0, "물속 구형 전리품 복원 %s" % region)
	# 전 8개 연못/늪 중심 표면 속도 확인
	for pond: Dictionary in World.Layout.PONDS[region]:
		var pw := world._floor_point(pond.center)
		var expected_spd := 0.6 if pond.kind == "swamp" else 0.7
		check(world.surface_at(pw).kind == pond.kind and is_equal_approx(world.surface_at(pw).speed, expected_spd), "연못/늪 표면 %s" % pond.id)
	# DBG-F043: 개울 중심선 샘플 전원 shallow/bridge 일치
	var stream := world._layout.stream
	var stream_miss := 0
	for i in stream.size() - 1:
		var mid := stream[i].lerp(stream[i + 1], 0.5)
		if World.Layout.BOUNDS.has_point(mid):
			var sk := str(world._layout.surface_at(mid).kind)
			if sk not in ["shallow", "bridge"]:
				stream_miss += 1
	check(stream_miss == 0, "DBG-F043 개울 중심선 수계 일치 %d: miss=%d" % [region, stream_miss])


func audit_grove_samples(world: World, region: int, samples: Array, sp_props: Array) -> Dictionary:
	var bad_water := 0
	var bad_ford := 0
	var bad_sp := 0
	var has_slot9 := false
	var has_slot10 := false
	var min_x := INF
	var max_x := -INF
	var min_z := INF
	var max_z := -INF
	for sample in samples:
		var p: Vector2 = sample.pos
		var vari := int(sample.variation)
		min_x = minf(min_x, p.x)
		max_x = maxf(max_x, p.x)
		min_z = minf(min_z, p.y)
		max_z = maxf(max_z, p.y)
		if vari == 9:
			has_slot9 = true
		elif vari == 10:
			has_slot10 = true
		var surf: Dictionary = world._layout.surface_at(p)
		if surf.kind != "ground" and not (region == 3 and vari == 9 and surf.kind == "swamp"):
			bad_water += 1
		for cr: Dictionary in world._layout.crossings:
			var cpos: Vector2 = cr.pos
			var chs: Vector2 = cr.half_size
			if absf(p.x - cpos.x) < chs.x + 1.5 and absf(p.y - cpos.y) < chs.y + 1.0:
				bad_ford += 1
				break
		for sp: Dictionary in sp_props:
			if p.distance_squared_to(sp.pos) < 4.5 * 4.5:
				bad_sp += 1
				break
	return {
		"bad_water": bad_water,
		"bad_ford": bad_ford,
		"bad_sp": bad_sp,
		"has_slot9": has_slot9,
		"has_slot10": has_slot10,
		"span_x": max_x - min_x if not samples.is_empty() else 0.0,
		"span_z": max_z - min_z if not samples.is_empty() else 0.0,
	}


func check_props_and_colliders(world: World, state: PhysicsDirectSpaceState3D, region: int) -> void:
	const FieldsScript = preload("res://scripts/world/fields.gd")
	var sp_props: Array = world.get_meta("setpiece_props", [])
	check(sp_props.size() >= 18, "세트피스 최소 배치 수 %d: %d" % [region, sp_props.size()])
	var bad_sp_water := 0
	for sp: Dictionary in sp_props:
		var pos2: Vector2 = sp.pos
		if world._layout.surface_at(pos2).kind != "ground":
			bad_sp_water += 1
	check(bad_sp_water == 0, "DBG-F046 세트피스 비-지면 0건 %d: %d" % [region, bad_sp_water])
	# DBG-F055: 헤드리스 MultiMesh.get_instance_transform() 원점 반환을 피해 grove_samples 메타를 검증한다.
	var grove_samples: Array = world.get_meta("grove_samples", [])
	check(grove_samples.size() > 6000, "DBG-F055 그로브 샘플 메타 비공백 %d: %d" % [region, grove_samples.size()])
	var res := audit_grove_samples(world, region, grove_samples, sp_props)
	check(float(res.span_x) > 200.0 and float(res.span_z) > 200.0, "DBG-F055 그로브 좌표 분산 >200m %d: %.1fx%.1f" % [region, float(res.span_x), float(res.span_z)])
	check(int(res.bad_water) == 0, "DBG-F046 그로브 육상 프롭 비-지면 0건 %d: %d" % [region, int(res.bad_water)])
	check(int(res.bad_ford) == 0, "DBG-F046 그로브 횡단/여울 침범 0건 %d: %d" % [region, int(res.bad_ford)])
	check(int(res.bad_sp) == 0, "DBG-F045 그로브↔세트피스 4.5m 간섭 0건 %d: %d" % [region, int(res.bad_sp)])
	check(bool(res.has_slot9) and bool(res.has_slot10), "DBG-F047 슬롯 9·10 샘플 존재 %d" % region)
	var mm_slot9 := false
	var mm_slot10 := false
	for child in world.axes.get_children():
		if child is MultiMeshInstance3D and child.multimesh != null and child.multimesh.instance_count > 0:
			var vari := int(child.get_meta("grove_variation", -1))
			if vari == 9:
				mm_slot9 = true
			elif vari == 10:
				mm_slot10 = true
	check(mm_slot9 and mm_slot10, "DBG-F047 슬롯 9·10 MultiMesh 인스턴스 생성 %d" % region)
	if region == 0 and not sp_props.is_empty():
		var neg := audit_grove_samples(world, region, [
			{"pos": Vector2(World.Layout.river_center_x(0, 42.0), 42.0), "variation": 0},
			{"pos": sp_props[0].pos, "variation": 0},
		], sp_props)
		check(int(neg.bad_water) == 1 and int(neg.bad_sp) == 1, "DBG-F055 그로브 검증기 결함 탐지 자기검사: %s" % str(neg))
	# DBG-F056 / DBG-F063: _theme_setpieces() 슬롯 2 보조 바이옴 프롭 물리 충돌체 엄격 검증(prop_slug·박스 수·크기)
	var slot2_slug: String = FieldsScript.BIOME_PROPS[region][2]
	var slot2_boxes: Array = FieldsScript.BIOME_COLLIDERS[slot2_slug]
	var slot2_checked := 0
	var slot2_missing := 0
	var box := BoxShape3D.new()
	box.size = Vector3(5.2, 3.0, 5.2)
	var bq := PhysicsShapeQueryParameters3D.new()
	bq.shape = box
	bq.collision_mask = 1
	for sp: Dictionary in sp_props:
		if str(sp.slug) != slot2_slug:
			continue
		slot2_checked += 1
		bq.transform = Transform3D(Basis.IDENTITY, world._floor_point(sp.pos) + Vector3.UP * 1.3)
		var matched_ids := {}
		for hit: Dictionary in state.intersect_shape(bq, 24):
			var col = hit.get("collider")
			if col == null or str(col.get_meta("prop_slug", "")) != slot2_slug:
				continue
			var cid: int = col.get_instance_id()
			if matched_ids.has(cid):
				continue
			var local_p := world.axes.to_local(col.global_position)
			if Vector2(local_p.x, local_p.z).distance_to(sp.pos) > 3.6:
				continue
			var shape_ok := false
			for child in col.get_children():
				if child is CollisionShape3D and not child.disabled and child.shape is BoxShape3D:
					var bsz: Vector3 = (child.shape as BoxShape3D).size
					for ref_b: Array in slot2_boxes:
						if bsz.distance_to((ref_b[1] as Vector3) * 1.05) <= 0.08:
							shape_ok = true
							break
			if shape_ok:
				matched_ids[cid] = true
		if matched_ids.size() < slot2_boxes.size():
			slot2_missing += 1
	check(slot2_checked > 0 and slot2_missing == 0, "DBG-F056/F063 세트피스 슬롯 2 보조 프롭 충돌체 %d: %d/%d" % [region, slot2_checked - slot2_missing, slot2_checked])
	# DBG-F071: 비산림 세트피스 이끼/그루터기 제거 & R2 슬롯 5 고사목 충돌체 복구 검증
	if region in [1, 2, 4, 5]:
		var wrong_forest_sp := 0
		for sp: Dictionary in sp_props:
			if str(sp.slug) in ["prop_tree_stump", "prop_boulder_moss"]:
				wrong_forest_sp += 1
		check(wrong_forest_sp == 0, "DBG-F071 비산림 세트피스 산림 소품 0건 %d: %d" % [region, wrong_forest_sp])
	if region == 2:
		var dt_hits := 0
		var dt_checked := 0
		var trunk_q := PhysicsShapeQueryParameters3D.new()
		var trunk_box := BoxShape3D.new()
		trunk_box.size = Vector3(0.65, 1.2, 0.65)
		trunk_q.shape = trunk_box
		trunk_q.collision_mask = 1
		for sample in grove_samples:
			if int(sample.variation) != 5:
				continue
			var sp2: Vector2 = sample.pos
			if not World.Layout.BOUNDS.has_point(sp2):
				continue
			dt_checked += 1
			trunk_q.transform = Transform3D(Basis.IDENTITY, world._floor_point(sp2) + Vector3.UP * 0.7)
			if not state.intersect_shape(trunk_q, 1).is_empty():
				dt_hits += 1
			if dt_checked >= 20:
				break
		check(dt_checked >= 10 and dt_hits == dt_checked, "DBG-F071 R2 슬롯 5 고사목 충돌체 복구: %d/%d" % [dt_hits, dt_checked])
	# DBG-F047: BIOME_COLLIDERS 보트 축 및 아치 2-기둥 중앙 개방 검증
	var boat_box: Vector3 = FieldsScript.BIOME_COLLIDERS["prop_swamp_sunken_boat"][0][1]
	check(boat_box.z > boat_box.x, "DBG-F047 늪 보트 Z장축 충돌체 정합")
	for arch_slug: String in ["prop_snow_ice_arch", "prop_grave_chapel_ruin"]:
		var boxes: Array = FieldsScript.BIOME_COLLIDERS[arch_slug]
		check(boxes.size() == 2, "DBG-F047 아치 2-기둥 충돌체 " + arch_slug)
		var gap_left := float((boxes[0][0] as Vector3).x) + float((boxes[0][1] as Vector3).x) * 0.5
		var gap_right := float((boxes[1][0] as Vector3).x) - float((boxes[1][1] as Vector3).x) * 0.5
		check(gap_right - gap_left >= 1.2, "DBG-F047 아치 중앙 통로 개방 " + arch_slug)
