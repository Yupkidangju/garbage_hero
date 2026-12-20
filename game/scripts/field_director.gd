extends Node3D

signal cue(kind: String)
signal announcement(message: String)
signal save_failed(retry: Callable)

const Book=preload("res://data/monsters.gd")
const Encounters=preload("res://data/encounters.gd")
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
var benchmark_mode := false
var encounter_rng := RandomNumberGenerator.new()
var event_enemies: Array = []
var named_boss = null
var boss_escorts: Array = []
var next_wave_at := 18.0
var next_named_at := 24.0
var last_named_slot := -1
var wave_state: Dictionary = {}
var wave_markers: Array[Node3D] = []
var pending_wave_clears: Array[Dictionary] = []

func set_encounter_seed(seed_value: int) -> void:
	encounter_rng.seed = seed_value

func initialize(store, landscape, player, theme: int, rank: int) -> void:
	session = store
	world = landscape
	hero = player
	region = theme
	difficulty = rank
	field_id = Crypto.new().generate_random_bytes(12).hex_encode()
	encounter_rng.randomize()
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
		_prune_events()
	if not wave_state.is_empty():
		_tick_wave(delta)
	if is_instance_valid(marker):
		marker.rotate_y(delta * 1.5)
		if elapsed >= boss_due:
			marker.queue_free()
			marker = null
			boss = _spawn(str(state.phase), int(state.minis) if state.phase=="mini" else 0, boss_key, world.boss_point(), -1)
			if str(state.phase) == "boss" and not benchmark_mode and encounter_rng.randf() < Encounters.rate(difficulty, "boss_escort"):
				spawn_boss_escorts()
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

func pending_rest_flush_ticks() -> int:
	if state.get("phase", "") != "rest":
		return 0
	var extra := mini(int(state.get("rest", 0)), int(rest_clock)) if rest_clock >= 1.0 else 0
	return maxi(0, mini(int(state.get("rest", 0)), pending_rest_ticks + extra))

func consume_flushed_rest(ticks: int) -> void:
	var rem := maxi(0, ticks)
	if rem <= 0:
		return
	var from_pending := mini(pending_rest_ticks, rem)
	pending_rest_ticks -= from_pending
	rem -= from_pending
	if rem > 0:
		rest_clock = maxf(0.0, rest_clock - float(rem))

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
		var pack_id := ""
		if difficulty >= 1 and slot%7 in [1,2]:
			partner=enemies[slot-slot%7]
		elif slot%7 in [4,5]:
			var pack_leader = enemies[slot-(slot%7-3)]
			if is_instance_valid(pack_leader) and not str(pack_leader.pack_id).is_empty():
				partner = pack_leader
				pack_id = str(pack_leader.pack_id)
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
			if pack_id.is_empty() and slot % 7 == 3 and not benchmark_mode and encounter_rng.randf() < Encounters.rate(difficulty, "mixed_pack"):
				pack_id = "%s-pack-%d" % [field_id, spawn_counter]
			var spawned = _spawn("normal", index, field_id + "-" + str(spawn_counter), chosen, slot)
			if not pack_id.is_empty():
				spawned.pack_id = pack_id
			enemies[slot] = spawned

func _spawn(kind: String, index: int, id: String, pos: Vector3, slot: int):
	var enemy = enemy_script.new()
	enemy.name = "Monster_" + str(spawn_counter) if slot >= 0 else "Guardian"
	enemy.position = pos
	enemy.set_meta("safe_point", world.entry_point())
	var elite:=slot>=0 and slot%11==6
	var district:String=world.district_at(pos)
	enemy.set_meta("is_elite",elite)
	if elite:
		var affix_id: String = Encounters.AFFIX_IDS[(region + slot + spawn_counter) % Encounters.AFFIX_IDS.size()]
		enemy.set_meta("elite_affix", affix_id)
	enemy.set_meta("district_id",district)
	enemy.setup(region, difficulty, kind, index, id)
	enemy.defeated.connect(_defeated.bind(slot,elite,district,index,false,false,"",false))
	enemy.cue.connect(func(sound: String): cue.emit(sound))
	if slot < 0:
		if str(enemy.pack_id).is_empty():
			enemy.pack_id = "%s-boss-%d" % [field_id, spawn_counter + 1]
		enemy.phase_changed.connect(_on_boss_phase_changed)
		enemy.summon_requested.connect(_on_summon_requested)
	add_child(enemy, true)
	return enemy

func _spawn_event_enemy(index: int, pos: Vector3, elite: bool, affix_id: String, pack_id: String, is_escort: bool, wave_tag: String, is_summon: bool = false, custom_id: String = ""):
	spawn_counter += 1
	var id := custom_id if not custom_id.is_empty() else ("%s-ev-%d" % [field_id, spawn_counter])
	var enemy = enemy_script.new()
	enemy.name = "Event_" + str(spawn_counter)
	enemy.position = pos
	enemy.set_meta("safe_point", world.entry_point())
	var district: String = world.district_at(pos)
	enemy.set_meta("is_elite", elite)
	if elite and not affix_id.is_empty():
		enemy.set_meta("elite_affix", affix_id)
	enemy.set_meta("district_id", district)
	enemy.setup(region, difficulty, "normal", index, id)
	enemy.pack_id = pack_id
	enemy.is_boss_escort = is_escort
	enemy.is_summon = is_summon
	enemy.wave_id = wave_tag
	enemy.defeated.connect(_defeated.bind(-2, elite, district, index, false, is_escort, wave_tag, is_summon))
	enemy.cue.connect(func(sound: String): cue.emit(sound))
	add_child(enemy, true)
	event_enemies.append(enemy)
	return enemy

func _spawn_named_enemy(spec: Dictionary, pos: Vector3, pack_id: String):
	spawn_counter += 1
	var id := "%s-named-%d" % [field_id, spawn_counter]
	var enemy = enemy_script.new()
	enemy.name = "Named_" + str(spawn_counter)
	enemy.position = pos
	enemy.set_meta("safe_point", world.entry_point())
	var district: String = world.district_at(pos)
	enemy.set_meta("is_elite", true)
	enemy.set_meta("elite_affix", str(spec.get("affix", "aegis")))
	enemy.set_meta("district_id", district)
	enemy.setup_named(region, difficulty, spec, id)
	enemy.pack_id = pack_id
	enemy.defeated.connect(_defeated.bind(-2, true, district, enemy.index, true, false, "", false))
	enemy.cue.connect(func(sound: String): cue.emit(sound))
	enemy.summon_requested.connect(_on_summon_requested)
	add_child(enemy, true)
	return enemy

func _flat_dist(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()

func is_encounter_safe(pos: Vector3) -> bool:
	if not pos.is_finite() or not is_instance_valid(world):
		return false
	if world.has_method("walkable_at") and not world.walkable_at(pos):
		return false
	if _flat_dist(pos, world.entry_point()) < Encounters.SAFE_ENTRY_DIST:
		return false
	for svc_key in ["healer", "field_merchant"]:
		if world.anchors.has(svc_key):
			var sp: Vector3 = world.anchors[svc_key]
			if _flat_dist(pos, sp) < Encounters.SAFE_SERVICE_DIST:
				return false
	if world.has_method("waypoint_points"):
		for wp: Dictionary in world.waypoint_points():
			if _flat_dist(pos, wp.pos) < Encounters.SAFE_WAYPOINT_DIST:
				return false
	return true

func _ground_pos(pos: Vector3) -> Vector3:
	if is_instance_valid(world) and world.has_method("ground_at"):
		pos.y = world.ground_at(pos)
	return pos

func _find_safe_spots(anchor: Vector3, count: int, min_r: float, max_r: float, require_safe := true, min_entry_dist: float = 0.0) -> Array[Vector3]:
	var result: Array[Vector3] = []
	for ring_step in 4:
		var rad := lerpf(min_r, max_r, float(ring_step) / 3.0)
		var samples := 12 + ring_step * 4
		for s in samples:
			if result.size() >= count:
				return result
			var ang := (float(s) / float(samples)) * TAU + float(ring_step) * 0.41
			var cand := _ground_pos(anchor + Vector3(cos(ang) * rad, 0.0, sin(ang) * rad))
			if min_entry_dist > 0.0 and _flat_dist(cand, world.entry_point()) < min_entry_dist:
				continue
			var ok: bool = is_encounter_safe(cand) if require_safe else (cand.is_finite() and (not world.has_method("walkable_at") or world.walkable_at(cand)))
			if not ok:
				continue
			var clear := true
			for existing: Vector3 in result:
				if _flat_dist(existing, cand) < 2.0:
					clear = false
					break
			if clear:
				result.append(cand)
	for cand: Vector3 in candidates:
		if result.size() >= count:
			break
		var dist := _flat_dist(cand, anchor)
		if dist < min_r or dist > max_r * 1.4:
			continue
		if min_entry_dist > 0.0 and _flat_dist(cand, world.entry_point()) < min_entry_dist:
			continue
		var ok: bool = is_encounter_safe(cand) if require_safe else (not world.has_method("walkable_at") or world.walkable_at(cand))
		if not ok:
			continue
		var clear := true
		for existing: Vector3 in result:
			if _flat_dist(existing, cand) < 2.0:
				clear = false
				break
		if clear:
			result.append(cand)
	return result

func _live_event_count() -> int:
	var n := 0
	for actor in event_enemies:
		if is_instance_valid(actor) and not actor.is_queued_for_deletion() and actor.hp > 0:
			n += 1
	if is_instance_valid(named_boss) and not named_boss.is_queued_for_deletion() and named_boss.hp > 0:
		n += 1
	return n

func _prune_events() -> void:
	if is_instance_valid(named_boss) and is_instance_valid(hero) and not named_boss.pursuing_hero and named_boss.global_position.distance_to(hero.global_position) > 56.0:
		var old_pack: String = str(named_boss.pack_id)
		named_boss.queue_free()
		named_boss = null
		next_named_at = elapsed + Encounters.NAMED_COOLDOWN * 0.5
		for actor in event_enemies:
			if is_instance_valid(actor) and not actor.is_queued_for_deletion() and str(actor.pack_id) == old_pack:
				actor.queue_free()
	var active_named_pack: String = str(named_boss.pack_id) if is_instance_valid(named_boss) and not named_boss.is_queued_for_deletion() and named_boss.hp > 0 else ""
	var boss_alive: bool = is_instance_valid(boss) and not boss.is_queued_for_deletion() and boss.hp > 0
	var active_boss_pack: String = str(boss.pack_id) if boss_alive else ""
	var kept: Array = []
	for actor in event_enemies:
		if not is_instance_valid(actor) or actor.is_queued_for_deletion():
			continue
		if bool(actor.is_boss_escort) and not boss_alive:
			actor.is_boss_escort = false
		var is_wave_actor := not str(actor.wave_id).is_empty()
		var bound_to_named := not active_named_pack.is_empty() and str(actor.pack_id) == active_named_pack
		var bound_to_boss := boss_alive and (bool(actor.is_boss_escort) or (not active_boss_pack.is_empty() and str(actor.pack_id) == active_boss_pack))
		if not is_wave_actor and not bound_to_named and not bound_to_boss and is_instance_valid(hero) and not actor.pursuing_hero and actor.global_position.distance_to(hero.global_position) > 56.0:
			actor.queue_free()
			continue
		kept.append(actor)
	event_enemies = kept
	if not boss_alive:
		boss_escorts.clear()
	else:
		var kept_escorts: Array = []
		for actor in boss_escorts:
			if is_instance_valid(actor) and not actor.is_queued_for_deletion() and actor.hp > 0:
				kept_escorts.append(actor)
		boss_escorts = kept_escorts

func _on_boss_phase_changed(enemy_node, _phase_num: int) -> void:
	announcement.emit(tr("FIELD_BOSS_PHASE2") % str(enemy_node.display_name))

func _on_summon_requested(enemy_node, at: Vector3) -> void:
	if benchmark_mode or halted or not is_instance_valid(enemy_node):
		return
	_prune_events()
	if _live_event_count() >= Encounters.MAX_EVENT_OVERFLOW:
		return
	var spot := _ground_pos(at)
	if not is_encounter_safe(spot):
		spot = _ground_pos(enemy_node.global_position)
		if not is_encounter_safe(spot):
			return
	var idx: int = (spawn_counter + region) % Book.NORMAL[region].size()
	if str(enemy_node.pack_id).is_empty():
		enemy_node.pack_id = "%s-boss-%d" % [field_id, spawn_counter + 1]
	_spawn_event_enemy(idx, spot, false, "", str(enemy_node.pack_id), false, "", true)

func spawn_boss_escorts() -> int:
	if benchmark_mode or not is_instance_valid(boss) or not boss_escorts.is_empty():
		return 0
	_prune_events()
	var headroom := Encounters.MAX_EVENT_OVERFLOW - _live_event_count()
	if headroom <= 0:
		return 0
	if str(boss.pack_id).is_empty():
		boss.pack_id = "%s-boss-%d" % [field_id, spawn_counter + 1]
	var want := mini(Encounters.boss_escort_count(difficulty), headroom)
	var spots := _find_safe_spots(boss.global_position, want, 2.6, 5.2, true)
	if spots.size() < want:
		spots = _find_safe_spots(boss.global_position, want, 2.4, 5.2, false)
	var bk := boss_key if not boss_key.is_empty() else ("%d/%d/boss/1" % [region + 6 * difficulty, int(state.get("cycle", 1))])
	var spawned := 0
	for i in mini(want, spots.size()):
		var idx: int = (region * 2 + i * 3 + 1) % Book.NORMAL[region].size()
		var esc_id := "%s-esc-%d" % [bk, i]
		var actor = _spawn_event_enemy(idx, spots[i], false, "", str(boss.pack_id), true, "", false, esc_id)
		boss_escorts.append(actor)
		spawned += 1
	if spawned > 0:
		announcement.emit(tr("FIELD_BOSS_ESCORT"))
	return spawned

func _clear_wave_markers() -> void:
	for node: Node3D in wave_markers:
		if is_instance_valid(node):
			node.queue_free()
	wave_markers.clear()

func _place_wave_markers(center: Vector3) -> void:
	_clear_wave_markers()
	var spots := _find_safe_spots(center, 3 if difficulty <= 1 else 4, 2.5, 7.0, true)
	if spots.is_empty():
		spots.append(_ground_pos(center))
	for pt: Vector3 in spots:
		var ring := MeshInstance3D.new()
		var shape := TorusMesh.new()
		shape.inner_radius = 0.9
		shape.outer_radius = 1.15
		shape.rings = 28
		shape.ring_segments = 6
		ring.mesh = shape
		ring.scale.y = 0.14
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color("#a86ef5")
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		ring.material_override = mat
		ring.position = pt + Vector3.UP * 0.08
		add_child(ring)
		wave_markers.append(ring)

func trigger_wave(center_override := Vector3.INF) -> bool:
	if benchmark_mode or not wave_state.is_empty() or not is_instance_valid(world) or not is_instance_valid(hero):
		return false
	_prune_events()
	if _live_event_count() >= Encounters.MAX_EVENT_OVERFLOW:
		return false
	var center := Vector3.INF
	if center_override.is_finite() and is_encounter_safe(center_override):
		center = _ground_pos(center_override)
	elif is_encounter_safe(hero.global_position):
		center = _ground_pos(hero.global_position)
	else:
		var best := INF
		for cand: Vector3 in candidates:
			var d := _flat_dist(cand, hero.global_position)
			if d <= 24.0 and d < best and is_encounter_safe(cand):
				best = d
				center = cand
	if not center.is_finite():
		return false
	var total := Encounters.wave_count(difficulty)
	var wid := "%s-wave-%d" % [field_id, spawn_counter + 1]
	wave_state = {
		"id": wid,
		"current": 0,
		"total": total,
		"pending_spawn_at": elapsed + 1.8,
		"center": center,
		"active_ids": {},
		"away_timer": 0.0,
		"district": world.district_at(center),
	}
	_place_wave_markers(center)
	announcement.emit(tr("FIELD_WAVE_WARN") % [1, total])
	cue.emit("warning")
	return true

func _retire_wave() -> void:
	_clear_wave_markers()
	var wid := str(wave_state.get("id", ""))
	var kept: Array = []
	for actor in event_enemies:
		if is_instance_valid(actor) and str(actor.wave_id) == wid:
			actor.queue_free()
		elif is_instance_valid(actor):
			kept.append(actor)
	event_enemies = kept
	wave_state = {}
	next_wave_at = elapsed + Encounters.WAVE_COOLDOWN * 0.5

func _tick_wave(delta: float) -> void:
	for node: Node3D in wave_markers:
		if is_instance_valid(node):
			node.rotate_y(delta * 2.1)
	if is_instance_valid(hero) and hero.global_position.distance_to(wave_state.center) > RETIRE_RADIUS:
		wave_state.away_timer = float(wave_state.away_timer) + delta
		if float(wave_state.away_timer) >= 10.0:
			_retire_wave()
			return
	else:
		wave_state.away_timer = 0.0
	var due := float(wave_state.get("pending_spawn_at", -1.0))
	if due > 0.0 and elapsed >= due:
		_prune_events()
		var headroom := Encounters.MAX_EVENT_OVERFLOW - _live_event_count()
		if headroom <= 0:
			wave_state.pending_spawn_at = elapsed + 1.5
			return
		_clear_wave_markers()
		var want := mini(3 if difficulty <= 1 else 4, headroom)
		var spots := _find_safe_spots(wave_state.center, want, 2.5, 7.5, true)
		if spots.is_empty():
			spots.append(_ground_pos(wave_state.center))
		wave_state.pending_spawn_at = -1.0
		wave_state.current = int(wave_state.current) + 1
		var is_last := int(wave_state.current) >= int(wave_state.total)
		var wid := str(wave_state.id)
		var spawned := 0
		for i in mini(want, spots.size()):
			var idx: int = (int(wave_state.current) * 3 + i * 2 + region) % Book.NORMAL[region].size()
			var mk_elite := is_last and i == 0
			var aff: String = Encounters.AFFIX_IDS[(region + int(wave_state.current) + spawn_counter) % Encounters.AFFIX_IDS.size()] if mk_elite else ""
			var actor = _spawn_event_enemy(idx, spots[i], mk_elite, aff, wid, false, wid)
			wave_state.active_ids[actor.spawn_id] = true
			spawned += 1
		if spawned == 0:
			wave_state.pending_spawn_at = elapsed + 1.5

func trigger_named(slot_override := -1, anchor_override := Vector3.INF) -> bool:
	if benchmark_mode or is_instance_valid(named_boss) or not is_instance_valid(world) or not is_instance_valid(hero):
		return false
	_prune_events()
	var headroom := Encounters.MAX_EVENT_OVERFLOW - _live_event_count()
	if headroom < 1:
		return false
	var list := Encounters.named_for_region(region)
	if list.is_empty():
		return false
	var slot_idx := posmod(slot_override, list.size()) if slot_override >= 0 else posmod(last_named_slot + 1 + encounter_rng.randi_range(0, 1), list.size())
	var spec: Dictionary = list[slot_idx]
	var anchor := Vector3.INF
	if anchor_override.is_finite():
		if not is_encounter_safe(anchor_override) or _flat_dist(anchor_override, world.entry_point()) < Encounters.NAMED_MIN_ENTRY_DIST:
			return false
		anchor = _ground_pos(anchor_override)
	else:
		if _flat_dist(hero.global_position, world.entry_point()) < Encounters.NAMED_MIN_ENTRY_DIST:
			return false
		var spots := _find_safe_spots(hero.global_position, 1, 10.0, 24.0, true, Encounters.NAMED_MIN_ENTRY_DIST)
		if not spots.is_empty():
			anchor = spots[0]
	if not anchor.is_finite():
		return false
	last_named_slot = slot_idx
	var pack_id := "%s-named-%d" % [field_id, spawn_counter + 1]
	named_boss = _spawn_named_enemy(spec, anchor, pack_id)
	var escort_count := mini(Encounters.named_escort_count(difficulty), maxi(0, headroom - 1))
	if escort_count > 0:
		var escort_spots := _find_safe_spots(anchor, escort_count, 2.4, 5.2, true)
		var escort_pool: Array = spec.get("escorts", [0, 1, 2])
		for i in mini(escort_count, escort_spots.size()):
			var esc_idx := int(escort_pool[i % escort_pool.size()])
			_spawn_event_enemy(esc_idx, escort_spots[i], false, "", pack_id, false, "")
	announcement.emit(tr("FIELD_NAMED_APPEAR") % str(named_boss.display_name))
	cue.emit("warning")
	return true

func _free_pack_summons(dead_pack: String) -> void:
	if dead_pack.is_empty():
		return
	var remain: Array = []
	for actor in event_enemies:
		if not is_instance_valid(actor) or actor.is_queued_for_deletion():
			continue
		if bool(actor.is_summon) and str(actor.pack_id) == dead_pack:
			actor.queue_free()
			continue
		remain.append(actor)
	event_enemies = remain

func _defeated(kind: String, id: String, pos: Vector3, slot: int, elite:=false, district:="", species:=-1, is_named:=false, is_escort:=false, wave_tag:="", is_summon:=false) -> void:
	if is_summon:
		var remain: Array = []
		for actor in event_enemies:
			if not is_instance_valid(actor) or actor.is_queued_for_deletion():
				continue
			if str(actor.spawn_id) == id:
				continue
			remain.append(actor)
		event_enemies = remain
		return
	if slot >= 0:
		enemies[slot] = null
		vacant_at[slot] = elapsed + 10.0
	elif slot == -1:
		var dead_boss_pack: String = str(boss.pack_id) if is_instance_valid(boss) else ""
		boss = null
		_free_pack_summons(dead_boss_pack)
		for actor in event_enemies:
			if is_instance_valid(actor) and not actor.is_queued_for_deletion() and bool(actor.is_boss_escort):
				actor.is_boss_escort = false
		boss_escorts.clear()
	elif is_named:
		var dead_named_pack: String = str(named_boss.pack_id) if is_instance_valid(named_boss) else ""
		named_boss = null
		next_named_at = elapsed + Encounters.NAMED_COOLDOWN
		_free_pack_summons(dead_named_pack)
	var kill_district: String = world.district_at(pos) if is_instance_valid(world) else ""
	pending_kills.append({"kind": kind, "id": id, "pos": pos,"elite":elite,"district":district,
		"species":species, "kill_district":kill_district, "named":is_named, "boss_escort":is_escort})
	if not wave_tag.is_empty() and not wave_state.is_empty() and str(wave_state.get("id", "")) == wave_tag:
		var active_ids: Dictionary = wave_state.active_ids
		active_ids.erase(id)
		if active_ids.is_empty() and float(wave_state.get("pending_spawn_at", -1.0)) < 0.0:
			if int(wave_state.current) < int(wave_state.total):
				wave_state.pending_spawn_at = elapsed + 1.8
				_place_wave_markers(wave_state.center)
				announcement.emit(tr("FIELD_WAVE_WARN") % [int(wave_state.current) + 1, int(wave_state.total)])
				cue.emit("warning")
			else:
				pending_wave_clears.append({"wave_id": str(wave_state.id), "pos": pos, "district": str(wave_state.district)})
				wave_state = {}
				next_wave_at = elapsed + Encounters.WAVE_COOLDOWN
	if not halted and not _drain_kills():
		if session.last_error == Loot.caption("SAVE_FAILED"):
			save_failed.emit(_drain_kills)
		else:
			halted = false
	elif not halted and not benchmark_mode and slot >= 0 and kind == "normal" and not is_named and not is_escort and wave_tag.is_empty() and boss_key.is_empty() and not is_instance_valid(boss) and wave_state.is_empty() and not is_instance_valid(named_boss) and is_instance_valid(hero):
		if elapsed >= next_named_at and _flat_dist(hero.global_position, world.entry_point()) >= Encounters.NAMED_MIN_ENTRY_DIST and is_encounter_safe(hero.global_position) and encounter_rng.randf() < Encounters.rate(difficulty, "named"):
			trigger_named()
		elif elapsed >= next_wave_at and is_encounter_safe(hero.global_position) and encounter_rng.randf() < Encounters.rate(difficulty, "wave"):
			trigger_wave()

func _drain_kills() -> bool:
	while not pending_kills.is_empty():
		var event := pending_kills[0]
		if not session.record_kill(region, difficulty, event.kind, event.id, event.pos,event):
			if session.last_error == Loot.caption("SAVE_FAILED"):
				halted = true
				return false
			pending_kills.pop_front()
			continue
		pending_kills.pop_front()
	while not pending_wave_clears.is_empty():
		var wc := pending_wave_clears[0]
		if not session.record_wave_clear(region, difficulty, str(wc.wave_id), wc.pos, str(wc.district)):
			if session.last_error == Loot.caption("SAVE_FAILED"):
				halted = true
				return false
			pending_wave_clears.pop_front()
			continue
		pending_wave_clears.pop_front()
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
		return {
			"name": boss.display_name,
			"hp": boss.hp,
			"max_hp": boss.max_hp,
			"shield": boss.shield_amount(),
			"phase": 2 if bool(boss.phase2) else 1,
			"is_named": false,
			"affix": "",
		}
	if is_instance_valid(named_boss) and is_instance_valid(hero):
		if bool(named_boss.pursuing_hero) or named_boss.global_position.distance_to(hero.global_position) <= 28.0:
			return {
				"name": named_boss.display_name,
				"hp": named_boss.hp,
				"max_hp": named_boss.max_hp,
				"shield": named_boss.shield_amount(),
				"phase": 1,
				"is_named": true,
				"affix": named_boss.affix_label(),
			}
	return {}

func active_wave_info() -> Dictionary:
	if wave_state.is_empty():
		return {}
	return {
		"wave": maxi(1, int(wave_state.get("current", 0))),
		"total": int(wave_state.get("total", 2)),
	}
