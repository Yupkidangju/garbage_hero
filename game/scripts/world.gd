extends Node3D

const Painter = preload("res://scripts/world/scenery_mesh.gd")
const Terrain = preload("res://scripts/world/terrain.gd")
const Village = preload("res://scripts/world/village.gd")
const VillageLayout = preload("res://scripts/world/village_layout.gd")
const VillageInterior = preload("res://scripts/world/village_interior.gd")
const Fields = preload("res://scripts/world/fields.gd")
const Height = preload("res://scripts/world/height.gd")
const Layout = preload("res://scripts/world/field_layout.gd")
const FogOfWar = preload("res://scripts/world/fog_of_war.gd")
const TOWN_POINTS = VillageLayout.OUTDOOR_SERVICES
const RADII = {"coach":2.25,"elder":2.35,"shop":2.25,"chest":2.05,"inn":2.35,"traveler":2.15,"return":2.50,"healer":2.5,"field_merchant":2.5,"waypoint":2.6,"exit":2.0}
const SKY = ["bed9cd","b6d5c5","e8d2ad","a9bfbb","b1cabe","c9dde5","cfb3a3"]
const WARM_LIGHT = ["fff5db","fff2d8","ffe7cb","f5eddd","fff1da","ffedda","ffe0ca"]
var region := -1
var interior_id := ""
var _door_returns: Dictionary = {}
var axes:Node3D
var traveler:Node3D
var traveler_visible:=false
var merchant_discovered := false
var materials:Array[ShaderMaterial]=[]
var hero_cache:Node3D
var anchors:Dictionary={}
var sites:Array[Vector3]=[]
var _site_anchors:Array[Vector2]=[]
var _map:Dictionary={}
var _obstacles:Dictionary={}
var _layout:Layout
var _cache_lids:Dictionary={}
var _waypoint_rings:Dictionary={}
var active_waypoints:Dictionary={}
var fog:FogOfWar=null
var _inv_transform := Transform3D.IDENTITY
var _inv_basis := Basis.IDENTITY
var _last_hero_pos := Vector3(1e9, 1e9, 1e9)
var _cached_waypoints: Array[Dictionary] = []
var _waypoints_dirty := true

func _ready() -> void:
	add_to_group("world")

func ground_at(world_pos:Vector3) -> float:
	var local: Vector3 = _inv_transform * world_pos
	local.y = Height.walking_surface(local, region, is_interior())
	return (axes.global_transform * local).y if is_instance_valid(axes) else local.y

func ground_normal_at(world_pos:Vector3) -> Vector3:
	var dx:=ground_at(world_pos+Vector3.RIGHT*.025)-ground_at(world_pos-Vector3.RIGHT*.025)
	var dz:=ground_at(world_pos+Vector3.BACK*.025)-ground_at(world_pos-Vector3.BACK*.025)
	return Vector3(-dx,.05,-dz).normalized()

func surface_at(world_pos:Vector3) -> Dictionary:
	var result:=movement_surface_at(world_pos)
	result.height=ground_at(world_pos)
	result.normal=ground_normal_at(world_pos)
	return result

func movement_surface_at(world_pos:Vector3) -> Dictionary:
	var local: Vector3 = _inv_transform * world_pos
	var result:Dictionary={"kind":"ground","speed":1.0,"walkable":true}
	if region>=0: result=_layout.surface_at(Vector2(local.x,local.z))
	elif interior_id.is_empty(): result=VillageLayout.surface_at(Vector2(local.x,local.z))
	else: result.walkable=_map.bounds.has_point(Vector2(local.x,local.z))
	return result

func movement_speed_at(world_pos:Vector3) -> float:
	var local: Vector3 = _inv_transform * world_pos
	if region >= 0:
		return _layout.speed_at(Vector2(local.x, local.z))
	if interior_id.is_empty():
		return float(VillageLayout.surface_at(Vector2(local.x, local.z)).speed)
	return 1.0 if _map.bounds.has_point(Vector2(local.x, local.z)) else 0.0

func walkable_at(world_pos:Vector3) -> bool:
	var local: Vector3 = _inv_transform * world_pos
	if region>=0: return _layout.walkable_at(Vector2(local.x,local.z))
	if interior_id.is_empty(): return VillageLayout.surface_at(Vector2(local.x,local.z)).walkable
	return _map.bounds.has_point(Vector2(local.x,local.z))

func constrain_motion(origin:Vector3,displacement:Vector3,radius:float) -> Vector3:
	if displacement.x * displacement.x + displacement.z * displacement.z < 1e-8:
		return displacement
	var from: Vector3 = _inv_transform * origin
	var delta: Vector3 = _inv_basis * displacement
	var start:=Vector2(from.x,from.z)
	var step:=Vector2(delta.x,delta.z)
	var count:=maxi(1,ceili(step.length()/.20))
	step/=count
	var point:=start
	for i in count:
		if _body_surface_clear(point+step,radius):
			point+=step
		elif not _body_surface_clear(point,radius):
			# 경계나 깊은물 마진 안에 이미 들어와 있는 경우 안전 지형 쪽으로 탈출 이동을 허용한다.
			var best := point
			var best_score := _escape_clearance(point, radius)
			for candidate: Vector2 in [point + step, point + Vector2(step.x, 0), point + Vector2(0, step.y)]:
				if candidate.is_equal_approx(point):
					continue
				if _body_surface_clear(candidate, radius):
					best = candidate
					break
				var sc := _escape_clearance(candidate, radius)
				if sc > best_score:
					best_score = sc
					best = candidate
			point = best
		else:
			if _body_surface_clear(point+Vector2(step.x,0),radius): point.x+=step.x
			if _body_surface_clear(point+Vector2(0,step.y),radius): point.y+=step.y
	var adjusted:=axes.global_basis*Vector3(point.x-start.x,delta.y,point.y-start.y)
	return adjusted

func _escape_clearance(point:Vector2, radius:float) -> float:
	var score := 0.0
	if region >= 0:
		var inner: Rect2 = (_map.bounds as Rect2).grow(-radius)
		var dx := maxf(0.0, maxf(inner.position.x - point.x, point.x - inner.end.x))
		var dz := maxf(0.0, maxf(inner.position.y - point.y, point.y - inner.end.y))
		score -= Vector2(dx, dz).length() * 10.0
		var on_crossing := false
		var crossing_pen_z := 0.0
		for crossing in _layout.crossings:
			var cr_pos: Vector2 = crossing.pos
			var cr_half: Vector2 = crossing.half_size
			if Rect2(cr_pos - cr_half, cr_half * 2.0).has_point(point):
				on_crossing = true
				crossing_pen_z = maxf(0.0, absf(point.y - cr_pos.y) - maxf(0.0, cr_half.y - radius))
				break
		if on_crossing:
			# 여울/교량 Z경계 마진에서는 횡단 중심 Z 방향으로 연속 탈출 기울기를 제공한다.
			score -= crossing_pen_z * 10.0
			if crossing_pen_z > 0.0:
				var river_pen := maxf(0.0, Layout.river_half_width(region, point.y) + radius - absf(point.x - Layout.river_center_x(region, point.y)))
				score -= river_pen * 0.25
		else:
			score -= _layout.deep_escape_score(point, radius) * 10.0
		if _layout.walkable_at(point):
			score += 2.0
		var ring_clear := 0
		for angle_i in 8:
			var probe := point + Vector2.from_angle(angle_i * TAU / 8.0) * radius
			if _layout.walkable_at(probe):
				ring_clear += 1
		score += float(ring_clear) * 0.25
	else:
		var inner: Rect2 = (_map.bounds as Rect2).grow(-radius)
		var dx := maxf(0.0, maxf(inner.position.x - point.x, point.x - inner.end.x))
		var dz := maxf(0.0, maxf(inner.position.y - point.y, point.y - inner.end.y))
		score -= Vector2(dx, dz).length() * 10.0
	return score

func _body_surface_clear(point:Vector2,radius:float) -> bool:
	if region>=0: return _layout.clear_for_body(point,radius)
	return _map.bounds.grow(-radius).has_point(point)

func _ground_footprint(mark: Transform3D, bounds: Rect2) -> Rect2:
	var transform_to_ground := _inv_transform * mark
	var corners := [bounds.position, Vector2(bounds.end.x,bounds.position.y), bounds.end, Vector2(bounds.position.x,bounds.end.y)]
	var first: Vector3 = transform_to_ground * Vector3(corners[0].x,0,corners[0].y)
	var footprint := Rect2(Vector2(first.x,first.z),Vector2.ZERO)
	for corner: Vector2 in corners:
		var p := transform_to_ground * Vector3(corner.x,0,corner.y)
		footprint = footprint.expand(Vector2(p.x,p.z))
	return footprint

func flat_below(mark: Transform3D, bounds: Rect2) -> bool:
	return Height.is_flat(_ground_footprint(mark,bounds),region)

func mark_surface_info(mark: Transform3D, bounds: Rect2) -> Dictionary:
	var footprint := _ground_footprint(mark,bounds)
	var walkable := _layout.entirely_walkable(footprint) if region >= 0 else (_map.bounds as Rect2).encloses(footprint.grow(.01))
	return {"flat":Height.is_flat(footprint,region),"walkable":walkable}

func _location(uv:Vector2) -> Vector3:
	return Vector3(uv.x,0,uv.y).rotated(Vector3.UP,PI*.25)

func build(area:int, merchant_site := 0) -> void:
	region=clampi(area,-1,5)
	interior_id=""
	_door_returns.clear()
	merchant_discovered = false
	for child in get_children():
		remove_child(child)
		child.queue_free()
	materials.clear()
	hero_cache=null
	traveler=null
	anchors.clear()
	sites.clear()
	_site_anchors.clear()
	_obstacles.clear()
	_cache_lids.clear()
	_waypoint_rings.clear()
	active_waypoints.clear()
	_waypoints_dirty = true
	fog=null
	_layout=null
	axes=Node3D.new()
	axes.name="Landscape"
	axes.rotation.y=PI*.25
	add_child(axes)
	_inv_transform = axes.global_transform.affine_inverse()
	_inv_basis = axes.global_basis.inverse()
	_last_hero_pos = Vector3(1e9, 1e9, 1e9)
	_waypoints_dirty = true
	lighting()
	var painter:=Painter.new(axes,62403+(region+1)*451,region)
	var landscape:=Terrain.new(painter,region)
	landscape.generate()
	_map={"roads":landscape.road_texture,"road_image":landscape.tracks,"bounds":landscape.bounds,
		"texture_bounds":landscape.texture_bounds,"transform":axes.global_transform,"landmarks":[]}
	if region==-1:
		Village.new(painter).build()
		for key:String in TOWN_POINTS:
			anchors[key]=_location(TOWN_POINTS[key])
		var map_text: Translation = preload("res://data/map_ko.tres")
		var door_labels := {}
		for b: Dictionary in VillageLayout.BUILDINGS:
			var dkey := "door_" + str(b.id)
			anchors[dkey] = _location(b.door_pos)
			_door_returns[dkey] = _location(b.return_pos)
			door_labels[dkey] = map_text.get_message(str(b.title_key))
		var town_districts := []
		for d: Dictionary in VillageLayout.DISTRICTS:
			town_districts.append({"id": d.id, "pos": d.pos, "name": map_text.get_message(str(d.label))})
		_map.merge({
			"chart_id": "town",
			"interior": false,
			"waters": [{"kind": "shallow", "is_river": false, "polygon": VillageLayout.brook_polygon()}],
			"crossings": VillageLayout.bridges(),
			"districts": town_districts,
			"door_labels": door_labels,
		}, true)
		traveler=Node3D.new()
		traveler.name="TravelingMerchant"
		axes.add_child(traveler)
		var shopkeeper:=Painter.new(traveler,732)
		Village.new(shopkeeper).build_traveler()
		shopkeeper.finish()
		materials.append(shopkeeper.fade)
		for fm in shopkeeper.extra_fade:
			if not materials.has(fm): materials.append(fm)
		traveler.visible=traveler_visible
	else:
		var fields:=Fields.new(painter,region,landscape)
		fields.generate()
		_cache_lids=fields.cache_lids
		_waypoint_rings=fields.waypoint_rings
		set_meta("setpiece_props", fields.setpiece_props)
		set_meta("grove_samples", fields.grove_samples)
		var layout:=landscape.layout
		_layout=layout
		for wp: Dictionary in layout.waypoints:
			if bool(wp.default_active):
				active_waypoints[wp.id] = true
		fog = FogOfWar.new()
		fog.reveal_circle(Layout.ENTRY, 36.0)
		for wp: Dictionary in layout.waypoints:
			if bool(wp.default_active):
				fog.reveal_circle(wp.pos, 24.0)
		var canopies := PackedVector3Array()
		for gs: Dictionary in fields.grove_samples:
			var vari := int(gs.variation)
			if vari in [0, 1, 2, 3, 4, 8, 9, 10]:
				var gp: Vector2 = gs.pos
				canopies.append(Vector3(gp.x, gp.y, float(vari)))
		_map.merge({"stream":layout.stream,"routes":layout.routes,"route_tiers":layout.route_tiers,
			"river_spine":layout.river_spine,"landmarks":layout.landmarks,
			"districts":layout.districts,"caches":layout.caches,"waters":layout.waters,
			"crossings":layout.crossings,"sideareas":layout.sideareas,"waypoints":layout.waypoints,
			"canopies":canopies,"setpieces":fields.setpiece_props},true)
		anchors["return"]=entry_point()
		_index_obstacles()
		_build_field_services(painter, merchant_site)
		for pocket in layout.pockets:
			for offset:Vector2 in [Vector2.ZERO,Vector2(2.1,.7),Vector2(-2.2,.6),Vector2(.4,-2.4),Vector2(-.5,2.6),Vector2(2.4,2.65),Vector2(-2.1,-2.35)]:
				var p:=pocket+offset
				var site_pos := _floor_point(p)
				if site_pos.distance_squared_to(anchors.healer) < 256 or site_pos.distance_squared_to(anchors.field_merchant) < 256: continue
				if p.distance_to(Layout.ENTRY)<10.0 or p.distance_to(Layout.ARENAS[region])<10.0 or not _clear(p): continue
				var near_wp := false
				for wp: Dictionary in layout.waypoints:
					if p.distance_squared_to(wp.pos) < 12.0 * 12.0:
						near_wp = true
						break
				if near_wp: continue
				if region in Height.BRIDGE_REGIONS and p.distance_squared_to(Layout.bridge_at(region))<16: continue
				var near_crossing := false
				for cr: Dictionary in layout.crossings:
					if Rect2((cr.pos as Vector2) - (cr.half_size as Vector2) - Vector2(3.0, 2.5), (cr.half_size as Vector2) * 2.0 + Vector2(6.0, 5.0)).has_point(p):
						near_crossing = true
						break
				if near_crossing: continue
				if not _approach_clear(p,pocket): continue
				sites.append(site_pos)
				_site_anchors.append(pocket)
		# 혼합 무리(min_sep=1.5m, 최대 파트너 거리 5.0m) 붕괴를 막기 위해 고립 단일 후보를 제외한다 (5m 공간 해시 O(N)).
		var site_grid: Dictionary = {}
		for i in sites.size():
			var sa := sites[i]
			var skey := Vector2i(floori(sa.x / 5.0), floori(sa.z / 5.0))
			if not site_grid.has(skey):
				site_grid[skey] = []
			site_grid[skey].append(i)
		var clustered_sites: Array[Vector3] = []
		var clustered_anchors: Array[Vector2] = []
		for i in sites.size():
			var a := sites[i]
			var gkey := Vector2i(floori(a.x / 5.0), floori(a.z / 5.0))
			var has_partner := false
			for gz in range(gkey.y - 1, gkey.y + 2):
				for gx in range(gkey.x - 1, gkey.x + 2):
					var bucket: Array = site_grid.get(Vector2i(gx, gz), [])
					for j_var in bucket:
						var j: int = j_var
						if i == j:
							continue
						var dx := a.x - sites[j].x
						var dz := a.z - sites[j].z
						var dsq := dx * dx + dz * dz
						if dsq >= 1.55 * 1.55 and dsq <= 4.5 * 4.5:
							has_partner = true
							break
					if has_partner:
						break
				if has_partner:
					break
			if has_partner:
				clustered_sites.append(a)
				clustered_anchors.append(_site_anchors[i])
		sites = clustered_sites
		_site_anchors = clustered_anchors
	painter.finish()
	materials.append(painter.fade)
	for fm in painter.extra_fade:
		if not materials.has(fm): materials.append(fm)

func _build_field_services(painter: Painter, merchant_site: int) -> void:
	var camp := _roadside_position(_layout.routes[4],0)
	var merchant := _merchant_position(merchant_site)
	anchors.healer = _floor_point(camp)
	anchors.field_merchant = _floor_point(merchant)
	var props := Village.new(painter)
	var healer_pos := Vector3(camp.x,0,camp.y)
	props.npc(healer_pos,0)
	props.bench(healer_pos + Vector3(1.55,0,-.8),.12)
	# 낡은 표지판에 십자를 그려 숲에서도 치료소를 식별할 수 있게 한다.
	painter.at(healer_pos + Vector3(-1.15,0,0))
	painter.block(Vector3(0,.75,0),Vector3(.12,1.5,.12),"674933")
	painter.block(Vector3(0,1.4,0),Vector3(.82,.74,.16),"206055")
	painter.block(Vector3(0,1.4,.10),Vector3(.17,.52,.05),"e9dbc0")
	painter.block(Vector3(0,1.4,.11),Vector3(.52,.17,.05),"e9dbc0")
	var trader_pos := Vector3(merchant.x,0,merchant.y)
	props.npc(trader_pos,2)
	props.village_crate(trader_pos + Vector3(-1,0,-.35))
	props.village_barrel(trader_pos + Vector3(1.0,0,-.5),.16,.7)

func _merchant_position(site: int) -> Vector2:
	var road: int = [4,5,8][clampi(site,0,2)]
	return _roadside_position(_layout.routes[road], 1 if road != 8 else 0)

func _roadside_position(road: PackedVector2Array, segment: int) -> Vector2:
	var start := road[segment]
	var end := road[segment+1]
	var normal := (end-start).normalized().orthogonal()
	for t in [.5,.4,.6,.3,.7,.2,.8]:
		var center := Layout.road_at(road,segment,t)
		for offset in [2.0,-2.0,1.0,-1.0,0.0]:
			var point: Vector2 = center + normal * float(offset)
			if _approach_clear(point,center) and _clear(point+Vector2(0,1.25)):
				return point
	return start

func build_interior(id:String) -> bool:
	if not VillageLayout.INTERIORS.has(id):
		return false
	region = -1
	interior_id = id
	merchant_discovered = false
	for child in get_children():
		remove_child(child)
		child.queue_free()
	materials.clear()
	hero_cache = null
	traveler = null
	anchors.clear()
	sites.clear()
	_site_anchors.clear()
	_obstacles.clear()
	_cache_lids.clear()
	_waypoint_rings.clear()
	active_waypoints.clear()
	_waypoints_dirty = true
	fog = null
	_layout = null
	axes = Node3D.new()
	axes.name = "Landscape"
	axes.rotation.y = PI * 0.25
	add_child(axes)
	_inv_transform = axes.global_transform.affine_inverse()
	_inv_basis = axes.global_basis.inverse()
	_last_hero_pos = Vector3(1e9, 1e9, 1e9)
	_waypoints_dirty = true
	lighting(true)
	var painter := Painter.new(axes, 81100 + id.hash() % 997, -1)
	var built := VillageInterior.build(painter, id)
	if built.is_empty():
		return false
	anchors = built.anchors
	for lt: Dictionary in built.lights:
		var omni := OmniLight3D.new()
		omni.light_color = lt.color
		omni.light_energy = float(lt.energy)
		omni.omni_range = float(lt.range)
		omni.position = lt.pos
		axes.add_child(omni)
	painter.finish()
	materials.append(painter.fade)
	for fm in painter.extra_fade:
		if not materials.has(fm): materials.append(fm)
	_map = {
		"chart_id": "interior:" + id,
		"interior": true,
		"interior_id": id,
		"interior_name": interior_title(),
		"roads": built.roads,
		"road_image": built.road_image,
		"bounds": built.bounds,
		"texture_bounds": built.texture_bounds,
		"transform": axes.global_transform,
		"landmarks": [],
		"districts": [],
	}
	return true


func is_interior() -> bool:
	return not interior_id.is_empty()


func interior_title() -> String:
	if interior_id.is_empty() or not VillageLayout.INTERIORS.has(interior_id):
		return ""
	var map_text: Translation = preload("res://data/map_ko.tres")
	return map_text.get_message(str(VillageLayout.INTERIORS[interior_id].title_key))


func door_return_point(door_key:String) -> Vector3:
	return _door_returns.get(door_key, _location(VillageLayout.ENTRY))


func lighting(indoor := false) -> void:
	var env:=Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color("191417") if indoor else Color(SKY[region+1])
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("c8a98a") if indoor else Color("d8e5e6" if region!=5 else "e0d6d1")
	env.ambient_light_energy=.52 if indoor else .70
	env.reflected_light_source=Environment.REFLECTION_SOURCE_DISABLED
	env.tonemap_mode=Environment.TONE_MAPPER_LINEAR
	var sky:=WorldEnvironment.new()
	sky.environment=env
	add_child(sky)
	var sun:=DirectionalLight3D.new()
	sun.name="AfternoonSun"
	sun.light_color=Color("ffe1b8") if indoor else Color(WARM_LIGHT[region+1])
	sun.light_energy=.68 if indoor else 1.16
	sun.shadow_enabled=true
	sun.shadow_opacity=.65 if indoor else .83
	sun.directional_shadow_mode=DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.directional_shadow_max_distance=28 if indoor else 40
	sun.shadow_bias=.045
	sun.shadow_normal_bias=.72
	add_child(sun)
	sun.position=_location(Vector2(-10,-8))+Vector3.UP*17
	sun.look_at_from_position(sun.position,Vector3.ZERO,Vector3.UP)

func entry_point() -> Vector3:
	if region == -1:
		if not interior_id.is_empty() and VillageLayout.INTERIORS.has(interior_id):
			return _location(VillageLayout.INTERIORS[interior_id].entry)
		return _location(VillageLayout.ENTRY)
	return _floor_point(Layout.ENTRY)

func boss_point() -> Vector3:
	return Vector3.ZERO if region<0 else _floor_point(Layout.ARENAS[region])

func spawn_points() -> Array[Vector3]:
	return sites.duplicate()

func service_points() -> Dictionary:
	return anchors.duplicate()

func map_data() -> Dictionary:
	return _map

func district_at(pos:Vector3) -> String:
	if region<0: return ""
	var local:=axes.to_local(pos)
	return _layout.district_at(Vector2(local.x,local.z))

func district_points() -> Array[Dictionary]:
	var result:Array[Dictionary]=[]
	if region<0: return result
	for district in _layout.districts:
		var point:=district.duplicate()
		point.pos=_floor_point(district.pos)
		result.append(point)
	return result

func cache_points() -> Array[Dictionary]:
	var result:Array[Dictionary]=[]
	if region<0: return result
	for cache in _layout.caches:
		var point:=cache.duplicate()
		point.pos=_floor_point(cache.pos)
		point.district=_layout.district_at(cache.pos)
		result.append(point)
	return result

func cache_near(pos:Vector3) -> String:
	if region<0: return ""
	var local:=axes.to_local(pos)
	var p2 := Vector2(local.x, local.z)
	for cache in _layout.caches:
		var chest_center: Vector2 = cache.pos + Vector2(0.0, -1.4)
		if p2.distance_squared_to(chest_center) <= 2.2 * 2.2:
			return cache.id
	return ""

func set_open_caches(ids:Array) -> void:
	for id:String in _cache_lids:
		var lid:Node3D=_cache_lids[id]
		if is_instance_valid(lid): lid.rotation.x=-1.05 if ids.has(id) else 0.0

func waypoint_points() -> Array[Dictionary]:
	if region<0 or _layout==null: return []
	if not _waypoints_dirty:
		return _cached_waypoints
	var result:Array[Dictionary]=[]
	for wp in _layout.waypoints:
		var point:=wp.duplicate()
		point.pos=_floor_point(wp.pos)
		point.active=bool(active_waypoints.get(wp.id,false))
		result.append(point)
	_cached_waypoints = result
	_waypoints_dirty = false
	return _cached_waypoints

func waypoint_near(pos:Vector3, radius := 2.6) -> String:
	if region<0 or _layout==null: return ""
	var local:=axes.to_local(pos)
	var p2 := Vector2(local.x, local.z)
	for wp in _layout.waypoints:
		if p2.distance_squared_to(wp.pos) <= radius * radius:
			return wp.id
	return ""

func set_active_waypoints(ids:Array) -> void:
	# Save Schema v5 waypoints 복원: 활성 표석 주변 24m 탐험 안개를 함께 개방한다 (IMP-F037).
	active_waypoints.clear()
	_waypoints_dirty = true
	if _layout != null:
		var allowed := {}
		for wp: Dictionary in _layout.waypoints:
			allowed[wp.id] = true
			if bool(wp.default_active):
				active_waypoints[wp.id] = true
		for raw_id in ids:
			if raw_id is String and allowed.has(raw_id):
				active_waypoints[raw_id] = true
		if fog != null:
			for wp: Dictionary in _layout.waypoints:
				if active_waypoints.has(wp.id):
					fog.reveal_circle(wp.pos, 24.0)
	for id: String in _waypoint_rings:
		var ring: MeshInstance3D = _waypoint_rings[id]
		if is_instance_valid(ring) and ring.material_override is StandardMaterial3D:
			(ring.material_override as StandardMaterial3D).albedo_color = Color("#5ae0c8") if active_waypoints.has(id) else Color("#6e7e82")

func activate_waypoint(id:String) -> bool:
	if active_waypoints.has(id):
		return false
	if region<0 or _layout==null:
		return false
	var found := false
	for wp in _layout.waypoints:
		if wp.id == id:
			found = true
			break
	if not found:
		return false
	active_waypoints[id] = true
	_waypoints_dirty = true
	if fog != null:
		for wp in _layout.waypoints:
			if wp.id == id:
				fog.reveal_circle(wp.pos, 24.0)
				break
	var ring: MeshInstance3D = _waypoint_rings.get(id)
	if is_instance_valid(ring) and ring.material_override is StandardMaterial3D:
		(ring.material_override as StandardMaterial3D).albedo_color = Color("#5ae0c8")
	return true


func reveal_fog_at(world_pos:Vector3, radius := FogOfWar.REVEAL_RADIUS) -> int:
	if region < 0 or fog == null or not is_instance_valid(axes):
		return 0
	var local := axes.to_local(world_pos)
	return fog.reveal_circle(Vector2(local.x, local.z), radius)


func is_fog_revealed(world_pos:Vector3) -> bool:
	if region < 0 or fog == null or not is_instance_valid(axes):
		return true
	var local := axes.to_local(world_pos)
	return fog.is_revealed(Vector2(local.x, local.z))


func fog_bytes() -> PackedByteArray:
	return fog.to_bytes() if fog != null else PackedByteArray()


func set_fog_bytes(raw:PackedByteArray) -> bool:
	return fog.load_bytes(raw) if fog != null else false


func fog_progress() -> float:
	return fog.progress() if fog != null else 1.0


func fog_version() -> int:
	return fog.version if fog != null else 0


func fog_image(fog_color := Color("#cbb98f"), max_alpha := 0.72) -> Image:
	return fog.update_image(fog_color, max_alpha) if fog != null else null

func landmark_near(pos:Vector3) -> String:
	if region<0: return ""
	var local:=axes.to_local(pos)
	for spot in _map.landmarks:
		if Vector2(local.x,local.z).distance_squared_to(spot.pos)<=4.0*4.0:
			return spot.id
	return ""

func _floor_point(p:Vector2) -> Vector3:
	var local:=Vector3(p.x,0,p.y)
	local.y=Height.walking_surface(local,region,is_interior())
	return axes.to_global(local)

func _index_obstacles() -> void:
	var inverse:=axes.global_transform.affine_inverse()
	for collider:CollisionShape3D in axes.find_children("*","CollisionShape3D",true,false):
		var parent_body := collider.get_parent()
		if parent_body != null and parent_body.get_meta("boundary_wall", false):
			continue
		var box:=collider.shape as BoxShape3D
		if box==null or box.size.y<.45: continue
		var pose:=inverse*collider.global_transform
		var half:=box.size*.5
		var a:=pose.basis.x*half.x
		var b:=pose.basis.z*half.z
		var extent:=Vector2(absf(a.x)+absf(b.x),absf(a.z)+absf(b.z))+Vector2.ONE*.72
		var bounds:=Rect2(Vector2(pose.origin.x,pose.origin.z)-extent,extent*2)
		var lo:=Vector2i((bounds.position/8).floor())
		var hi:=Vector2i((bounds.end/8).floor())
		for z in range(lo.y,hi.y+1):
			for x in range(lo.x,hi.x+1):
				var cell:=Vector2i(x,z)
				if not _obstacles.has(cell): _obstacles[cell]=[]
				_obstacles[cell].append(bounds)

func _clear(pos:Vector2) -> bool:
	if region>=0 and not _layout.clear_for_body(pos,.74): return false
	for bounds:Rect2 in _obstacles.get(Vector2i((pos/8).floor()),[]):
		if bounds.has_point(pos): return false
	return true

func _approach_clear(point:Vector2,anchor:Vector2) -> bool:
	var steps:=maxi(1,ceili(point.distance_to(anchor)/.35))
	for i in steps+1:
		var p:=point.lerp(anchor,float(i)/steps)
		if not _clear(p): return false
		if region in Height.BRIDGE_REGIONS and p.distance_squared_to(Layout.bridge_at(region))<9: return false
	return true

func drop_point(old_position:Vector3) -> Vector3:
	var local:=axes.to_local(old_position)
	var inner:Rect2=_map.bounds.grow(-1)
	var point:=Vector2(local.x,local.z).clamp(inner.position,inner.end)
	if _clear(point): return _floor_point(point)
	for step in range(1,32):
		for i in 12:
			var p:=point+Vector2.from_angle(i*TAU/12)*(.75*step)
			if inner.has_point(p) and _clear(p): return _floor_point(p)
	return entry_point()

func service_near(pos:Vector3) -> String:
	var best:=""
	var nearest:=INF
	for service:String in anchors:
		if service=="traveler" and not traveler_visible: continue
		var anchor:Vector3=anchors[service]
		var d:=Vector2(pos.x-anchor.x,pos.z-anchor.z).length()
		var rad := float(RADII.get(service, 2.15))
		if d<=rad and d<nearest:
			best=service
			nearest=d
	return best

func set_traveler_visible(value:bool) -> void:
	traveler_visible=value
	if is_instance_valid(traveler): traveler.visible=value

func _process(_delta:float) -> void:
	if not is_instance_valid(hero_cache):
		hero_cache=get_tree().get_first_node_in_group("player") as Node3D
	if is_instance_valid(hero_cache):
		var pos := hero_cache.global_position
		if pos.distance_squared_to(_last_hero_pos) > 0.0004:
			_last_hero_pos = pos
			for mat in materials:
				mat.set_shader_parameter("hero", pos)
