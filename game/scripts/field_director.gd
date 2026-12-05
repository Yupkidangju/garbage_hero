extends Node3D

signal cue(kind: String)
signal announcement(message: String)
signal save_failed(retry: Callable)

const Book=preload("res://data/monsters.gd")
const Loot=preload("res://data/loot_rules.gd")
const Potions=preload("res://data/potions.gd")
const SPAWN_RADIUS := 39.0
const RETIRE_RADIUS := 48.0
const REST_BATCH_SECONDS := 5
# 지역마다 앞줄의 방어·근접형과 뒤에서 지원하는 원거리·회복형을 짝짓는다.
const PARTNERS := [Vector2i(3,1),Vector2i(8,1),Vector2i(2,6),Vector2i(4,6),Vector2i(8,6),Vector2i(2,3)]
const QUALITY_COLORS := ["beb4a1", "fae7b6", "99dd92", "86dce5", "b59ef3", "ffc06a", "ff92b0"]

var session
var world
var hero
var region: int
var difficulty: int
var enemies: Array = []
var vacant_at: Array[float] = []
var spawn_counter := 0
var field_id := ""
var elapsed := 0.0
var spawn_clock := 0.0
var rest_clock := 0.0
var candidates: Array[Vector3] = []
var marker: Node3D
var boss
var boss_key := ""
var boss_due := 0.0
var loot_nodes := {}
var loot_retry_at := {}
var state := {}
var halted := false
var pending_rest_ticks := 0
var pending_kills: Array[Dictionary] = []
var bag_full_toast_at := -10.0
var last_bag_size := -1
var last_potion_count := -1
var potion_full_toast_at := -10.0
var loot_mesh := PrismMesh.new()
var loot_materials: Array[StandardMaterial3D] = []
var bottle_mesh := CylinderMesh.new()
var bottle_cap := CylinderMesh.new()
var enemy_script: Script

func initialize(store, landscape, player, theme: int, rank: int) -> void:
	session = store
	world = landscape
	hero = player
	region = theme
	difficulty = rank
	field_id = Crypto.new().generate_random_bytes(12).hex_encode()
	candidates = world.spawn_points()
	enemy_script = load("res://scripts/enemy.gd")
	loot_mesh.size = Vector3(0.22, 0.42, 0.14)
	bottle_mesh.bottom_radius = 0.13
	bottle_mesh.top_radius = 0.09
	bottle_mesh.height = 0.24
	bottle_mesh.radial_segments = 10
	bottle_mesh.material = _potion_material(Color("#db5268"))
	bottle_cap.bottom_radius = 0.065
	bottle_cap.top_radius = 0.071
	bottle_cap.height = 0.09
	bottle_cap.radial_segments = 10
	bottle_cap.material = _potion_material(Color("#edcea1"))
	for color in QUALITY_COLORS:
		var material := StandardMaterial3D.new()
		material.albedo_color = Color(color)
		material.emission_enabled = true
		material.emission = Color(color)
		material.emission_energy_multiplier = 0.45
		loot_materials.append(material)
	enemies.resize(Book.normal_cap(rank))
	vacant_at.resize(enemies.size())
	session.changed.connect(sync)
	sync()
	_fill_slots()

func sync() -> void:
	if not is_inside_tree():
		return
	state = session.world_state(region, difficulty)
	var key := str(state.get("spawn_id", ""))
	if key != boss_key:
		boss_key = key
		if is_instance_valid(marker):
			marker.queue_free()
			marker = null
		if not key.is_empty():
			boss_due = elapsed + 2.0
			marker = _summon_marker()
			announcement.emit(tr("FIELD_MINI") if state.phase == "mini" else tr("FIELD_BOSS"))
			cue.emit("warning")
	_sync_loot()
	var current_bag := int(session._data.get("bag", []).size()) if session != null and session._data is Dictionary else -1
	if current_bag != last_bag_size:
		last_bag_size = current_bag
		bag_full_toast_at = -10.0
	var count: int = session._data.get("potions", {}).get("count", 0)
	if count < last_potion_count:
		potion_full_toast_at = -10.0
		for id in loot_nodes:
			if loot_nodes[id].has_meta("potion"):
				loot_retry_at.erase(id)
	last_potion_count = count

func display_state() -> Dictionary:
	if state.is_empty():
		return {}
	if str(state.get("phase", "")) != "rest":
		return state
	var view := state.duplicate()
	view.rest = maxi(0, int(state.get("rest", 0)) - int(floor(rest_clock)))
	return view

func _physics_process(delta: float) -> void:
	if halted or state.is_empty() or not is_instance_valid(hero) or hero.hp <= 0:
		return
	elapsed += delta
	spawn_clock -= delta
	if spawn_clock <= 0.0:
		spawn_clock = 0.25
		_fill_slots()
		_collect_nearby()
	if is_instance_valid(marker):
		marker.rotate_y(delta * 1.5)
		if elapsed >= boss_due:
			marker.queue_free()
			marker = null
			boss = _spawn(str(state.phase), int(state.minis) if state.phase=="mini" else 0, boss_key, world.boss_point(), -1)
	if state.phase == "rest":
		rest_clock += delta
		var remaining := int(state.get("rest", 0))
		var batch := mini(REST_BATCH_SECONDS, maxi(1, remaining))
		if rest_clock >= float(batch):
			var ticks := mini(remaining, int(rest_clock))
			rest_clock -= float(ticks)
			pending_rest_ticks += ticks
			if not session.tick_rest(region, difficulty, pending_rest_ticks):
				if session.last_error == Loot.caption("SAVE_FAILED"):
					halted = true
					save_failed.emit(_retry_rest)
				else:
					pending_rest_ticks = 0
			else:
				pending_rest_ticks = 0
	else:
		rest_clock = 0.0
		pending_rest_ticks = 0

func flush_rest() -> void:
	if state.get("phase", "") == "rest" and rest_clock >= 1.0:
		var ticks := mini(int(state.get("rest", 0)), int(rest_clock))
		if ticks > 0 and session.tick_rest(region, difficulty, ticks):
			rest_clock -= float(ticks)

func _retry_rest() -> bool:
	if pending_rest_ticks > 0:
		if not session.tick_rest(region, difficulty, pending_rest_ticks):
			halted = true
			return false
		pending_rest_ticks = 0
	return _drain_kills()

func _fill_slots() -> void:
	if candidates.is_empty():
		return
	# 멀어진 일반 개체는 슬롯만 반납한다. 처치 거래와 보스의 고유 출현 번호는 건드리지 않는다.
	for slot in enemies.size():
		var actor = enemies[slot]
		if is_instance_valid(actor) and actor.global_position.distance_squared_to(hero.global_position)>RETIRE_RADIUS*RETIRE_RADIUS:
			remove_child(actor)
			actor.queue_free()
			enemies[slot]=null
	var nearby:Array[Vector3]=[]
	for pos in candidates:
		var distance_sq:float=pos.distance_squared_to(hero.global_position)
		if distance_sq>=64. and distance_sq<=SPAWN_RADIUS*SPAWN_RADIUS:
			nearby.append(pos)
	if nearby.is_empty():
		return
	for slot in enemies.size():
		if is_instance_valid(enemies[slot]) or elapsed < vacant_at[slot]:
			continue
		var chosen := Vector3.INF
		var distance := INF
		var partner
		if difficulty >= 1 and slot%7 in [1,2]:
			partner=enemies[slot-slot%7]
		for offset in nearby.size():
			var pos := nearby[(slot * 7 + spawn_counter * 3 + offset) % nearby.size()]
			var from_hero:=pos.distance_to(hero.global_position)
			var score:=absf(from_hero-(10.0+slot%6*3.0))
			if is_instance_valid(partner):
				score=pos.distance_to(partner.position)+maxf(from_hero-32,0)
			if score>=distance: continue
			var clear := true
			var min_sep_sq := 9.0 if difficulty == 0 else 2.25
			for other in enemies:
				if is_instance_valid(other) and pos.distance_squared_to(other.position) < min_sep_sq:
					clear = false
					break
			if clear:
				distance = score
				chosen = pos
		if chosen.is_finite():
			var district_id:String=world.district_at(chosen)
			var district:=int(district_id.get_slice("_",1))
			var index:int
			if difficulty == 0:
				index = (district * 2 + slot) % 10
			else:
				var roles:Vector3i=Book.GROUPS[region]
				index = roles[slot%7] if slot%7<3 else (district*2+slot%7-3)%10
			spawn_counter += 1
			enemies[slot] = _spawn("normal", index, field_id + "-" + str(spawn_counter), chosen, slot)

func _spawn(kind: String, index: int, id: String, pos: Vector3, slot: int):
	var enemy = enemy_script.new()
	enemy.name = "Monster_" + str(spawn_counter) if slot >= 0 else "Guardian"
	enemy.position = pos
	enemy.set_meta("safe_point", world.entry_point())
	var elite:=slot>=0 and slot%11==6
	var district:String=world.district_at(pos)
	enemy.set_meta("is_elite",elite)
	enemy.set_meta("district_id",district)
	enemy.setup(region, difficulty, kind, index, id)
	enemy.defeated.connect(_defeated.bind(slot,elite,district,index))
	enemy.cue.connect(func(sound: String): cue.emit(sound))
	add_child(enemy, true)
	return enemy

func _defeated(kind: String, id: String, pos: Vector3, slot: int, elite:=false, district:="", species:=-1) -> void:
	if slot >= 0:
		enemies[slot] = null
		vacant_at[slot] = elapsed + 10.0
	else:
		boss = null
	var kill_district: String = world.district_at(pos) if is_instance_valid(world) else ""
	pending_kills.append({"kind": kind, "id": id, "pos": pos,"elite":elite,"district":district,
		"species":species, "kill_district":kill_district})
	if not halted and not _drain_kills():
		if session.last_error == Loot.caption("SAVE_FAILED"):
			save_failed.emit(_drain_kills)
		else:
			pending_kills.clear()
			halted = false

func _drain_kills() -> bool:
	while not pending_kills.is_empty():
		var event := pending_kills[0]
		if not session.record_kill(region, difficulty, event.kind, event.id, event.pos,event):
			halted = session.last_error == Loot.caption("SAVE_FAILED")
			return false
		pending_kills.pop_front()
	halted = false
	return true

func _summon_marker() -> Node3D:
	var ring := MeshInstance3D.new()
	var shape := TorusMesh.new()
	shape.inner_radius = 1.25
	shape.outer_radius = 1.55
	shape.rings = 40
	shape.ring_segments = 6
	ring.mesh = shape
	ring.scale.y = 0.15
	var material := StandardMaterial3D.new()
	material.albedo_color = Color("#ffb34c")
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	ring.material_override = material
	ring.position = world.boss_point() + Vector3.UP * 0.08
	add_child(ring)
	return ring

func _sync_loot() -> void:
	var live := {}
	_sync_loot_kind(state.get("drops", []), live, false)
	_sync_loot_kind(state.get("potion_drops", []), live, true)
	for id in loot_nodes.keys():
		if not live.has(id):
			loot_nodes[id].queue_free()
			loot_nodes.erase(id)
			loot_retry_at.erase(id)

func _potion_material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.emission_enabled = true
	material.emission = color
	material.emission_energy_multiplier = 0.25
	return material

func _sync_loot_kind(items: Array, live: Dictionary, potion: bool) -> void:
	for item in items:
		var id := int(item.id)
		live[id] = true
		if loot_nodes.has(id):
			continue
		var grade := clampi(int(item.get("grade", 0)), 0, 6)
		var shard := MeshInstance3D.new()
		if potion:
			shard.set_meta("potion", true)
			shard.mesh = bottle_mesh
			var lid := MeshInstance3D.new()
			lid.mesh = bottle_cap
			lid.position.y = 0.15
			shard.add_child(lid)
		else:
			shard.mesh = loot_mesh
			shard.material_override = loot_materials[grade]
			shard.rotation.z = 0.3
		shard.position = world.drop_point(item.pos) + Vector3.UP * 0.35
		var label := Label3D.new()
		label.font = preload("res://assets/fonts/NotoSansKR.ttf")
		label.text = Potions.caption("NAME") if potion else "%s · %s" % [item.grade_name, item.get("name", tr("FIELD_LOOT"))]
		label.font_size = 22
		label.pixel_size = 0.004
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		label.modulate = Color("#ff9ead") if potion else Color(QUALITY_COLORS[grade])
		label.position.y = 0.37
		shard.add_child(label)
		add_child(shard)
		loot_nodes[id] = shard

func _collect_nearby() -> void:
	if not is_instance_valid(hero) or hero.hp <= 0:
		return
	for id in loot_nodes.keys():
		var shard = loot_nodes[id]
		if elapsed < float(loot_retry_at.get(id, 0)):
			continue
		var gap: Vector3 = shard.position - hero.position
		if Vector2(gap.x, gap.z).length_squared() <= 2.25:
			var potion: bool = shard.has_meta("potion")
			var blocked_until := potion_full_toast_at if potion else bag_full_toast_at
			if elapsed < blocked_until:
				loot_retry_at[id] = blocked_until
				continue
			if session.pickup(id):
				cue.emit("pickup")
			else:
				if potion and session.last_error == Potions.caption("FULL"):
					potion_full_toast_at = elapsed + 6.0
					loot_retry_at[id] = potion_full_toast_at
				elif session.last_error == Loot.caption("BAG_FULL"):
					bag_full_toast_at = elapsed + 6.0
					loot_retry_at[id] = bag_full_toast_at
				else:
					loot_retry_at[id] = elapsed + 4.0

func guardian_info() -> Dictionary:
	if is_instance_valid(boss):
		return {"name": boss.display_name, "hp": boss.hp, "max_hp": boss.max_hp}
	return {}
