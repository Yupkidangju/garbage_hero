extends Node

signal changed
signal notice(message: String)

const Loot = preload("res://data/loot_rules.gd")
const Slot = preload("res://scripts/slot_store.gd")
const Growth = preload("res://data/progression.gd")
const Equipment = preload("res://scripts/equipment.gd")
const FieldServices = preload("res://data/field_services.gd")
const Quests = preload("res://data/quest_book.gd")
const Difficulty = preload("res://data/difficulty_rules.gd")
const Potions = preload("res://data/potions.gd")
const StatusEffects = preload("res://data/status_effects.gd")
const InnRules = preload("res://data/inn_rules.gd")
const FogOfWar = preload("res://scripts/world/fog_of_war.gd")
const FieldLayout = preload("res://scripts/world/field_layout.gd")
const MAP_TEXT: Translation = preload("res://data/map_ko.tres")
const BAG_SIZE = Equipment.BAG_CAPACITY
const CHEST_SIZE = 120
const MAX_DROPS_PER_ROUTE = 48
var _data: Dictionary = {}
var _slot: RefCounted
var _last_merge := {}
var _new_merge := {}
var _messages: Array[String] = []
var last_error := ""
var service_query: Callable
var potion_user: Callable
var _treating := false
var _potion_seconds := 0.0
var _consumable_cooldowns: Dictionary = {}
var _inn_buff := ""

static func _fresh_waypoints() -> Dictionary:
	var out := {}
	for r in Difficulty.REGION_COUNT:
		out[str(r)] = ["%d:wp_entry" % r]
	return out

static func _fresh_fog() -> Dictionary:
	var out := {}
	for r in Difficulty.REGION_COUNT:
		out[str(r)] = PackedByteArray()
	return out

static func _ensure_v5_fields(data: Dictionary) -> void:
	if not data.has("inn_buff") or not (data.inn_buff is String) or (data.inn_buff != "" and not InnRules.valid_buff(data.inn_buff)):
		data.inn_buff = ""
	if not data.has("waypoints") or not (data.waypoints is Dictionary):
		data.waypoints = _fresh_waypoints()
	for r in Difficulty.REGION_COUNT:
		var rk := str(r)
		var entry_id := "%d:wp_entry" % r
		if not data.waypoints.has(rk) or not (data.waypoints[rk] is Array):
			data.waypoints[rk] = [entry_id]
		elif not data.waypoints[rk].has(entry_id):
			data.waypoints[rk].insert(0, entry_id)
	if not data.has("fog_of_war") or not (data.fog_of_war is Dictionary):
		data.fog_of_war = _fresh_fog()
	for r in Difficulty.REGION_COUNT:
		var rk := str(r)
		if not data.fog_of_war.has(rk) or not (data.fog_of_war[rk] is PackedByteArray):
			data.fog_of_war[rk] = PackedByteArray()
		else:
			var sz: int = (data.fog_of_war[rk] as PackedByteArray).size()
			if sz != 0 and sz != FogOfWar.BYTE_COUNT:
				data.fog_of_war[rk] = PackedByteArray()

func active_waypoints(region: int) -> Array[String]:
	var out: Array[String] = []
	if region < 0 or region >= Difficulty.REGION_COUNT:
		return out
	var entry_id := "%d:wp_entry" % region
	var raw: Array = _data.get("waypoints", {}).get(str(region), [entry_id])
	for wp in raw:
		if wp is String and FieldLayout.valid_waypoint(region, wp) and not out.has(wp):
			out.append(wp)
	if not out.has(entry_id):
		out.insert(0, entry_id)
	return out

func activate_waypoint(region: int, wp_id: String, fog_data := PackedByteArray()) -> bool:
	if _data.is_empty() or _slot == null or _slot.unreadable:
		return false
	if region < 0 or region >= Difficulty.REGION_COUNT or not FieldLayout.valid_waypoint(region, wp_id):
		return false
	var rk := str(region)
	var cur := active_waypoints(region)
	var fog_valid := fog_data.size() == FogOfWar.BYTE_COUNT
	var prev_fog: Variant = _data.get("fog_of_war", {}).get(rk, PackedByteArray())
	var fog_changed: bool = fog_valid and (not (prev_fog is PackedByteArray) or fog_data != (prev_fog as PackedByteArray))
	if cur.has(wp_id) and not fog_changed:
		return true
	var next := _begin()
	_ensure_v5_fields(next)
	if not (next.waypoints[rk] as Array).has(wp_id):
		(next.waypoints[rk] as Array).append(wp_id)
	if fog_valid:
		next.fog_of_war[rk] = fog_data.duplicate()
	return _commit(next)

func fog_bytes(region: int) -> PackedByteArray:
	if _data.is_empty() or region < 0 or region >= Difficulty.REGION_COUNT:
		return PackedByteArray()
	var raw: Variant = _data.get("fog_of_war", {}).get(str(region), PackedByteArray())
	if raw is PackedByteArray and (raw.size() == 0 or raw.size() == FogOfWar.BYTE_COUNT):
		return raw.duplicate()
	return PackedByteArray()

func save_fog(region: int, bytes: PackedByteArray) -> bool:
	if _data.is_empty() or _slot == null or _slot.unreadable:
		return false
	if region < 0 or region >= Difficulty.REGION_COUNT:
		return false
	if bytes.size() != 0 and bytes.size() != FogOfWar.BYTE_COUNT:
		return false
	var rk := str(region)
	var existing: Variant = _data.get("fog_of_war", {}).get(rk, PackedByteArray())
	if existing is PackedByteArray and existing == bytes:
		return true
	var next := _begin()
	_ensure_v5_fields(next)
	next.fog_of_war[rk] = bytes.duplicate()
	return _commit(next)

func service_at(id: String) -> bool:
	if not service_query.is_valid() or _data.is_empty():
		return false
	var context: Dictionary = service_query.call()
	if context.get("id", "") != id:
		return false
	var route: int = _data.active_route
	return (route >= 0 and context.get("route", -1) == route) if id in ["field_merchant","healer","waypoint"] else route < 0

func can_map_travel() -> bool:
	if not service_query.is_valid() or _data.is_empty():
		return false
	var route: int = _data.active_route
	if route < 0:
		return false
	var context: Dictionary = service_query.call()
	return context.get("route", -1) == route and bool(context.get("map_travel_ok", false))

func discover_field_merchant() -> bool:
	if _data.is_empty() or _data.active_route < 0 or not _data.has("field_merchant"):
		return false
	if _data.field_merchant.discovered:
		return true
	var next := _begin()
	next.field_merchant.discovered = true
	return _commit(next)

func _empty_route() -> Dictionary:
	return {"phase":"hunt", "trace":0, "minis":0, "cycle":1, "rest":0, "cleared":false, "drops":[]}

func _new_slot(job: String = "warrior", initial_difficulty: int = 0) -> Dictionary:
	var routes := []
	for index in Difficulty.ROUTE_COUNT:
		routes.append(_empty_route())
	var seeds := {}
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	for name_key in ["loot", "merge", "shop"]:
		rng.randi()
		seeds[name_key] = rng.state
	var design: int = Equipment.starter_weapon(job)
	var data := {"schema":Slot.SCHEMA, "seq":0, "coins":0, "next_id":3, "bag":[], "chest":[],
		"progression":Growth.fresh(job), "gear_slots":{"armor":Loot.starter_item(2, Equipment.starter_armor(job))}, "cache_cycles":{},
		"tutorial_design":design, "equipped":Loot.starter_item(1, design), "difficulty_selected":initial_difficulty,
		"auto":true, "first_merge":false, "forest_kills":0, "bonus_stage":0, "routes":routes,
		"claimed":[false,false,false,false,false,false,false], "active_route":-1, "pending_traveler":-1,
		"traveler_visits":0, "traveler":{"available":false,"sold":false,"region":-1}, "rng":seeds, "normal_receipts":{}}
	Quests.initialize(data)
	Potions.initialize(data)
	data["inn_buff"] = ""
	data["waypoints"] = _fresh_waypoints()
	data["fog_of_war"] = _fresh_fog()
	return data

func start_slot(folder: String = "user://save", mode := "auto", job := "warrior", expected_seq := -1,
		initial_difficulty: int = 0) -> bool:
	if mode not in ["auto", "new", "replace", "continue"] or job not in ["warrior", "mage", "archer"] or not Difficulty.valid_rank(initial_difficulty):
		return _fail("LOAD_FAILED")
	_slot = Slot.new(folder)
	_data = _slot.load_slot()
	_potion_seconds = 0.0
	_consumable_cooldowns = {}
	_inn_buff = ""
	_last_merge = {}
	last_error = ""
	if _slot.unreadable:
		_data = {}
		return _fail("LOAD_FAILED")
	if mode == "new" and not _data.is_empty() or mode == "continue" and _data.is_empty():
		return _fail("LOAD_FAILED")
	if mode == "replace" and (_data.is_empty() or _data.seq != expected_seq):
		return _fail("LOAD_FAILED")
	if _data.is_empty() or mode == "replace":
		_begin()
		var candidate := _new_slot(job, initial_difficulty)
		candidate.seq = int(_data.get("seq", 0))
		return _commit(candidate)
	var restored: bool = _slot.recovered
	var old_schema: int = int(_data.schema)
	var migrated: bool = old_schema < Slot.SCHEMA
	if old_schema == 1:
		_data.progression = Growth.from_legacy(_data.first_merge, _data.routes[0].cleared)
		_data.gear_slots = {}
	if old_schema < 4:
		Growth.migrate_class(_data.progression, job)
		_data.tutorial_design = 0
		Quests.initialize(_data)
		if not _data.has("cache_cycles"):
			_data.cache_cycles = {}
	var added_difficulties := _expand_difficulties()
	if old_schema < 5:
		Growth.migrate_v5(_data.progression)
		Potions.migrate_v5(_data)
		_ensure_v5_fields(_data)
		_data.schema = Slot.SCHEMA
	_inn_buff = str(_data.get("inn_buff", ""))
	var normalized: bool = Growth.normalize_legacy(_data.progression)
	if _data.active_route < 0 and not migrated:
		_prune_receipts(_data)
	if _data.active_route >= 0:
		if not act("return", {"preserve_receipts": migrated}):
			return false
	elif migrated or normalized or added_difficulties:
		if not _commit(_begin()):
			return false
	else:
		changed.emit()
	if restored:
		notice.emit(Loot.caption("RECOVERED"))
	return true

func _expand_difficulties() -> bool:
	if _data.routes.size() != Difficulty.LEGACY_ROUTE_COUNT:
		return false
	Potions.initialize(_data)
	# 기존 노선 인덱스, 처치 영수증, 바닥 장비와 캐시 기록을 그대로 계승한다.
	_data.legacy_ending = _data.routes.back().cleared
	@warning_ignore("integer_division")
	_data.difficulty_selected = maxi(0, int(_data.active_route) / Difficulty.REGION_COUNT)
	while _data.routes.size() < Difficulty.ROUTE_COUNT:
		_data.routes.append(_empty_route())
	return true

func _prune_receipts(data: Dictionary) -> void:
	if data.has("normal_runs") and data.normal_runs is Dictionary:
		var keys: Array = data.normal_runs.keys()
		while keys.size() > 256:
			data.normal_runs.erase(keys.pop_front())
	if data.has("normal_receipts") and data.normal_receipts is Dictionary:
		var rkeys: Array = data.normal_receipts.keys()
		while rkeys.size() > 512:
			data.normal_receipts.erase(rkeys.pop_front())

func _begin() -> Dictionary:
	last_error = ""
	_messages = []
	_new_merge = {}
	return _data.duplicate(true)

func _fail(key: String) -> bool:
	return _refuse(Loot.caption(key))

func _refuse(reason: String) -> bool:
	last_error = reason
	notice.emit(last_error)
	return false

func _commit(candidate: Dictionary) -> bool:
	candidate.seq += 1
	if not _slot.commit(candidate):
		return _fail("SAVE_FAILED")
	_data = candidate
	if not _new_merge.is_empty():
		_last_merge = _new_merge
	var committed_messages := _messages.duplicate()
	changed.emit()
	for message in committed_messages:
		notice.emit(message)
	return true

func _route(region: int, difficulty: int) -> int:
	return Difficulty.route_index(region, difficulty)

func can_travel(region: int, difficulty: int) -> bool:
	var index := _route(region, difficulty)
	return not _data.is_empty() and index >= 0 and (region == 0 or Difficulty.region_cleared(_data.routes, region - 1))

func _boss_id(index: int, state: Dictionary) -> String:
	if state.phase != "mini" and state.phase != "boss":
		return ""
	var serial: int = state.minis + 1 if state.phase == "mini" else 1
	return "%d/%d/%s/%d" % [index, state.cycle, state.phase, serial]

func world_state(region: int, difficulty: int) -> Dictionary:
	var index := _route(region, difficulty)
	if index < 0 or _data.is_empty():
		return {"phase":"hunt", "trace":0, "minis":0, "cycle":1, "rest":0, "cleared":false, "drops":[], "spawn_id":""}
	var view: Dictionary = _data.routes[index].duplicate()
	view.spawn_id = _boss_id(index, view)
	var drops := []
	for item in view.drops:
		drops.append(Loot.describe(item))
	view.drops = drops
	view.potion_drops = view.get("potion_drops", []).duplicate(true)
	view.opened_caches = []
	for id in _data.cache_cycles.get(str(index), {}):
		if _data.cache_cycles[str(index)][id] == view.cycle:
			view.opened_caches.append(id)
	return view

func ui_state() -> Dictionary:
	if _data.is_empty():
		return {}
	var bag := []
	for item in _data.bag:
		bag.append(Loot.describe(item))
	var chest := []
	for item in _data.chest:
		chest.append(Loot.describe(item))
	var cleared := []
	for route in _data.routes:
		cleared.append(route.cleared)
	var equipment: Dictionary = Equipment.slots(_data)
	return {"coins":_data.coins, "bag":bag, "chest":chest, "equipped":Loot.describe(_data.equipped),
		"potion":Potions.view(_data),
		"consumables":Potions.consumables_view(_data, _consumable_cooldowns),
		"equipment":equipment, "progression":Growth.describe(_data.progression),
		"stats":InnRules.apply_stats(Growth.stats(_data.progression, Equipment.bonuses(_data)), _inn_buff),
		"inn_buff":InnRules.describe(_inn_buff),
		"active_waypoints":_data.get("waypoints", {}).duplicate(true),
		"offers":{"shop":Equipment.offers("shop", _data.traveler, _data), "traveler":Equipment.offers("traveler", _data.traveler, _data),
			"field_merchant":Equipment.offers("traveler", _data.get("field_merchant", {}), _data)},
		"field_merchant":_data.get("field_merchant", {}).duplicate(true),
		"auto":_data.auto, "first_merge":_data.first_merge, "forest_clear":Difficulty.region_cleared(_data.routes, 0),
		"ending":cleared.back() or _data.get("legacy_ending", false), "difficulty_selected":_data.difficulty_selected,
		"traveler":_data.traveler.duplicate(true), "quests":Quests.views(_data), "cleared":cleared, "last_merge":_last_merge.duplicate(true)}

func _stream(data: Dictionary, channel: String) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.state = data.rng[channel]
	return rng

func _new_weapon(data: Dictionary, design: int, grade: int, rng: RandomNumberGenerator) -> Dictionary:
	var item := Loot.weapon(data.next_id, design, grade, rng)
	data.next_id += 1
	return item

func _ground_item(data: Dictionary, route: Dictionary, design: int, grade: int, pos: Vector3, rng: RandomNumberGenerator) -> void:
	var item := _new_weapon(data, design, grade, rng)
	item.pos = pos
	route.drops.append(item)
	while route.drops.size() > MAX_DROPS_PER_ROUTE:
		route.drops.pop_front()

# 일반 몬스터는 원정 식별자와 출현 순번으로 구분한다. 연속된 순번은 범위로
# 보존해 수천 번의 처치 뒤에도 늦게 도착한 이전 원정의 처치 알림을 걸러낸다.
func _accept_normal(data: Dictionary, spawn_id: String) -> bool:
	if data.normal_receipts.has(spawn_id):
		return false
	var split := spawn_id.rfind("-")
	var suffix := spawn_id.substr(split + 1)
	if split < 1 or not suffix.is_valid_int() or str(suffix.to_int()) != suffix or suffix.to_int() < 0:
		data.normal_receipts[spawn_id] = true
		return true
	var number := suffix.to_int()
	var prefix := spawn_id.left(split)
	if not data.has("normal_runs"):
		data.normal_runs = {}
	if not data.normal_runs.has(prefix):
		data.normal_runs[prefix] = []
	var ranges: Array = data.normal_runs[prefix]
	var i := 0
	while i < ranges.size() and int(ranges[i][1]) < number - 1:
		i += 1
	if i == ranges.size():
		ranges.append([number, number])
		return true
	var interval: Array = ranges[i]
	if number >= interval[0] and number <= interval[1]:
		return false
	if number < interval[0] - 1:
		ranges.insert(i, [number, number])
		return true
	interval[0] = mini(interval[0], number)
	interval[1] = maxi(interval[1], number)
	if i + 1 < ranges.size() and ranges[i+1][0] - 1 == interval[1]:
		interval[1] = ranges[i+1][1]
		ranges.remove_at(i+1)
	return true

func record_kill(region: int, difficulty: int, kind: String, spawn_id: String, pos: Vector3, context: Dictionary = {}) -> bool:
	var index := _route(region, difficulty)
	if _data.is_empty() or _slot == null or _slot.unreadable or index < 0 or index != _data.active_route or spawn_id.is_empty() or not pos.is_finite():
		return false
	var before: Dictionary = _data.routes[index]
	if kind != "normal" and (kind not in ["mini", "boss"] or before.phase != kind or spawn_id != _boss_id(index, before)):
		return false
	var next := _begin()
	var route: Dictionary = next.routes[index]
	var rng := _stream(next, "loot")
	var level := Difficulty.region_level(region)
	var grade_bonus := 0
	var draws := 0
	var elite := kind == "normal" and is_same(context.get("elite", false), true)
	var is_named := kind == "normal" and is_same(context.get("named", false), true)
	var is_escort := kind == "normal" and is_same(context.get("boss_escort", false), true)
	var coin_mult: float = Difficulty.COIN_MULTIPLIERS[difficulty]
	match kind:
		"normal":
			if not _accept_normal(next, spawn_id):
				return false
			Quests.Repeat.kill(next, region, int(context.get("species", -1)), str(context.get("kill_district", "")))
			if is_named:
				next.coins += roundi(6 * coin_mult)
				draws = 1
				grade_bonus = 4
			else:
				next.coins += roundi((3 if elite else 1) * coin_mult)
				var loot_level: int = level + Difficulty.GRADE_LEVEL_BONUS[difficulty]
				draws = 1 if elite or rng.randf() < 0.22 + 0.0025 * (loot_level - 1) else 0
			if region == 0:
				next.forest_kills += 1
				if next.bonus_stage < 3 and next.forest_kills >= (next.bonus_stage + 1) * 3:
					next.bonus_stage += 1
					_ground_item(next, route, int(next.get("tutorial_design", 0)), 0, pos, rng)
			if route.phase == "hunt" and not is_escort:
				route.trace = mini(12, route.trace + (2 if is_named else 1))
				if route.trace >= 12:
					route.trace = 0
					route.phase = "mini"
		"mini":
			next.coins += roundi(5 * coin_mult)
			next.pending_traveler = region
			draws = 1
			grade_bonus = 3
			route.minis += 1
			route.phase = "boss" if route.minis == 2 else "hunt"
		"boss":
			next.coins += roundi(20 * coin_mult)
			draws = 2
			grade_bonus = 6
			if not route.cleared:
				_messages.append(Loot.caption("ENDING" if index == Difficulty.ROUTE_COUNT - 1 else "FIRST_CLEAR"))
				if region == 0:
					var had_slam: bool = int(next.progression.ranks.get("slam", 0)) > 0
					if Growth.grant_legacy(next.progression, "slam"):
						_messages.append(Loot.caption("REFUND_SKILL_POINT" if had_slam else "UNLOCK_SLAM"))
			route.cleared = true
			route.phase = "rest"
			route.cycle += 1
			route.trace = 0
			route.minis = 0
			route.rest = 30
	var xp_mult: float = InnRules.xp_multiplier(_inn_buff)
	var levels: int = Growth.gain(next.progression, level, "mini" if is_named else kind, difficulty, xp_mult)
	if elite and not is_named:
		levels += Growth.gain(next.progression, level, kind, difficulty, xp_mult)
	if levels > 0:
		_messages.append(Growth.level_notice(next.progression, levels))
	for i in draws:
		var design: int = Loot.draw_design(region, rng, str(context.get("district", "")))
		var grade := Loot.field_grade(region, difficulty, grade_bonus, rng)
		var offset := Vector3(0.35, 0, 0) if i == 1 else Vector3.ZERO
		_ground_item(next, route, design, grade, pos + offset, rng)
	Potions.maybe_drop(next, route, "mini" if is_named else kind, pos)
	next.rng.loot = rng.state
	return _commit(next)

func record_wave_clear(region: int, difficulty: int, wave_id: String, pos: Vector3, district: String = "") -> bool:
	var index := _route(region, difficulty)
	if _data.is_empty() or _slot == null or _slot.unreadable or index < 0 or index != _data.active_route or not (wave_id is String) or wave_id.is_empty() or not pos.is_finite():
		return false
	var next := _begin()
	if not _accept_normal(next, "wave:" + wave_id):
		return false
	var route: Dictionary = next.routes[index]
	var rng := _stream(next, "loot")
	var level := Difficulty.region_level(region)
	var coin_mult: float = Difficulty.COIN_MULTIPLIERS[difficulty]
	next.coins += roundi(4 * coin_mult)
	var xp_mult: float = InnRules.xp_multiplier(_inn_buff)
	var levels: int = Growth.gain(next.progression, level, "normal", difficulty, xp_mult)
	levels += Growth.gain(next.progression, level, "normal", difficulty, xp_mult)
	if levels > 0:
		_messages.append(Growth.level_notice(next.progression, levels))
	var design: int = Loot.draw_design(region, rng, district)
	var grade := Loot.field_grade(region, difficulty, 2, rng)
	_ground_item(next, route, design, grade, pos, rng)
	next.rng.loot = rng.state
	_messages.append(tr("FIELD_WAVE_CLEAR"))
	return _commit(next)

func open_cache(region: int, difficulty: int, key: String, pos: Vector3) -> bool:
	var index := _route(region, difficulty)
	if _data.is_empty() or _slot == null or _slot.unreadable or index < 0 or _data.get("active_route", -1) != index or not Quests.FieldLayout.valid_cache(region, key) or not pos.is_finite():
		return false
	var route: Dictionary = _data.routes[index]
	if _data.cache_cycles.get(str(index), {}).get(key, 0) == route.cycle:
		return _fail("CACHE_EMPTY")
	var next := _begin()
	if not next.cache_cycles.has(str(index)):
		next.cache_cycles[str(index)] = {}
	next.cache_cycles[str(index)][key] = route.cycle
	next.quest_history.caches[key] = true
	next.coins += 8 + difficulty * 4
	var rng := _stream(next, "loot")
	var layout := Quests.FieldLayout.new(region)
	var district := ""
	for cache: Dictionary in layout.caches:
		if cache.id == key:
			district = layout.district_at(cache.pos)
			break
	var design: int = Loot.draw_design(region, rng, district)
	var grade := Loot.field_grade(region, difficulty, 6, rng)
	_ground_item(next, next.routes[index], design, grade, pos, rng)
	next.rng.loot = rng.state
	_messages.append(Loot.caption("CACHE_OPEN"))
	return _commit(next)

func tick_rest(region: int, difficulty: int, seconds: int) -> bool:
	var index := _route(region, difficulty)
	if _data.is_empty() or index < 0 or index != _data.active_route or seconds <= 0 or _data.routes[index].phase != "rest":
		return false
	var next := _begin()
	var route: Dictionary = next.routes[index]
	route.rest = maxi(0, route.rest - seconds)
	if route.rest == 0:
		route.phase = "hunt"
	return _commit(next)

func _find(items: Array, id: int) -> int:
	for i in items.size():
		if items[i].id == id:
			return i
	return -1

func _fuse(data: Dictionary, materials: Array) -> void:
	var base: Dictionary = materials[0]
	for item in materials:
		data.bag.erase(item)
	var rng := _stream(data, "merge")
	var result := _new_weapon(data, base.design, base.grade + 1, rng)
	data.rng.merge = rng.state
	data.bag.append(result)
	var view := Loot.describe(result)
	var equipment: Dictionary = Equipment.slots(data)
	var worn: Dictionary = equipment[view.slot]
	var base_atk: int = worn.get("atk", 4 if view.slot == "weapon" else 0)
	_new_merge = {"item":view, "comparison":Loot.caption("APPRAISAL_REQUIRED")}
	if Loot.is_identified(result):
		_new_merge.atk_delta = result.atk - base_atk
		_new_merge.crit_delta = result.crit - worn.get("crit", 0)
		_new_merge.comparison = Equipment.compare_text(view, equipment, data.progression)
	_messages.append(Loot.caption("MERGED_ITEM") % [Loot.caption("GRADE_%d" % base.grade), view.grade_name, view.name, view.stat_text])
	if base.design == int(data.get("tutorial_design", 0)) and not data.first_merge:
		data.first_merge = true
		var had_spin: bool = int(data.progression.ranks.get("spin", 0)) > 0
		if Growth.grant_legacy(data.progression, "spin"):
			_messages.append(Loot.caption("REFUND_SKILL_POINT" if had_spin else "UNLOCK_SPIN"))

func _auto_merge(data: Dictionary) -> void:
	if not data.auto:
		return
	# 낮은 등급부터 처리하면 이번 합성 결과가 다음 등급의 후보에 포함된다.
	for grade in Equipment.MYTHIC_GRADE:
		for group: Array in Equipment.automatic_groups(data.bag, grade):
			group.sort_custom(Loot.less_valuable)
			var count := Equipment.FUSION_COUNT
			for start in range(0, group.size() - count + 1, count):
				_fuse(data, group.slice(start, start + count))

func pickup(item_id: int) -> bool:
	return act("pickup", {"id":item_id})

func act(action: String, args: Dictionary = {}) -> bool:
	if _data.is_empty() or not _slot or _slot.unreadable:
		return _fail("LOAD_FAILED")
	var town: bool = _data.active_route < 0
	if not town and action in ["store","withdraw","claim","depart"]:
		return _fail("UNAVAILABLE")
	if action in ["store","withdraw"] and service_query.is_valid() and not service_at("chest"):
		return _fail("UNAVAILABLE")
	if not town and action in ["sell","buy"] and not service_at("field_merchant"):
		return _fail("UNAVAILABLE")
	if action == "buy":
		var vendor_id := str(args.get("vendor", ""))
		if (town and vendor_id not in ["shop","traveler"]) or (not town and vendor_id != "field_merchant"):
			return _fail("UNAVAILABLE")
		if service_query.is_valid() and not service_at(vendor_id):
			return _fail("UNAVAILABLE")
	if action == "sell" and town and service_query.is_valid() and not service_at("shop"):
		return _fail("UNAVAILABLE")
	if action == "heal":
		return _treat_at_camp()
	if action == "inn_rest":
		return _rest_at_inn()
	if action == "inn_buff":
		var raw_buff: Variant = args.get("buff", null)
		if not (raw_buff is String):
			return _fail("UNAVAILABLE")
		return _buy_inn_buff(raw_buff as String)
	if action in ["drink_potion", "use_potion_slot"]:
		return _drink_potion(action == "use_potion_slot")
	if action == "buy_consumable":
		return _buy_consumable(args)
	if action == "assign_consumable":
		return _assign_consumable(args)
	if action == "use_consumable":
		return _use_consumable(args)
	var next := _begin()
	var id := int(args.get("id", -1))
	var idx := _find(next.bag, id)
	match action:
		"set_difficulty":
			var selected: Variant = args.get("difficulty")
			if not town or not service_at("elder") or not Difficulty.valid_rank(selected):
				return _fail("UNAVAILABLE")
			if next.difficulty_selected == selected:
				return true
			next.difficulty_selected = selected
		"appraise":
			if not (service_at("shop") if town else service_at("field_merchant")):
				return _fail("UNAVAILABLE")
			if idx < 0 or Loot.is_identified(next.bag[idx]):
				return _fail("UNAVAILABLE")
			var item: Dictionary = next.bag[idx]
			var fee := Loot.appraisal_cost(item)
			if next.coins < fee:
				return _fail("LOW_COINS")
			next.coins -= fee
			item.identified = true
			var revealed := Loot.describe(item)
			_messages.append(Loot.caption("APPRAISED_ITEM") % [revealed.name, revealed.stat_text])
		"depart":
			var region := int(args.get("region", -1))
			var difficulty := int(args.get("difficulty", -1))
			if not can_travel(region, difficulty):
				return _fail("UNAVAILABLE")
			next.active_route = _route(region, difficulty)
			FieldServices.depart(next, region)
			next.traveler = {"available":false,"sold":false,"region":-1}
		"return":
			if town:
				return true
			next.active_route = -1
			next.inn_buff = ""
			next.erase("field_merchant")
			if not bool(args.get("preserve_receipts", false)):
				_prune_receipts(next)
			if next.pending_traveler >= 0:
				var visit_count: int = int(next.get("traveler_visits", 0)) + 1
				next.traveler_visits = visit_count
				next.traveler = {"available":true,"sold":false,"region":next.pending_traveler, "visit":visit_count}
				next.pending_traveler = -1
		"pickup":
			if town:
				return false
			var ground: Dictionary = next.routes[next.active_route]
			var potion_drops: Array = ground.get("potion_drops", [])
			var potion_index := _find(potion_drops, id)
			if potion_index >= 0:
				if next.potions.count >= Potions.CAPACITY:
					return _refuse(Potions.caption("FULL"))
				potion_drops.remove_at(potion_index)
				next.potions.count += 1
				_messages.append(Potions.caption("PICKED"))
				return _commit(next)
			var drops: Array = next.routes[next.active_route].drops
			var drop_index := _find(drops, id)
			if drop_index < 0:
				return false
			var item: Dictionary = drops.pop_at(drop_index)
			item.erase("pos")
			next.bag.append(item)
			var view := Loot.describe(item)
			_messages.append(Loot.caption("PICKED") % [view.grade_name, view.name])
			_auto_merge(next)
		"auto":
			if not args.get("enabled") is bool:
				return false
			next.auto = args.enabled
			_auto_merge(next)
		"merge":
			if next.auto or not _manual_merge(next, args.get("ids", [])):
				return _fail("INVALID_MERGE")
		"equip":
			if idx < 0:
				return false
			var item: Dictionary = next.bag[idx]
			var error: String = Equipment.equip(next, item)
			if not error.is_empty():
				return _fail(error)
			var view := Loot.describe(item)
			Quests.record_equip(next, view.slot, view.weapon_type)
			_auto_merge(next)
		"unequip":
			var error: String = Equipment.unequip(next, id)
			if not error.is_empty():
				return _fail(error)
			_auto_merge(next)
		"lock":
			var item: Dictionary
			if idx >= 0:
				item = next.bag[idx]
			else:
				item = Equipment.equipped_item(next, id)
				if item.is_empty():
					var chest_index := _find(next.chest, id)
					if chest_index < 0:
						return false
					item = next.chest[chest_index]
			item.locked = not item.locked
			if idx >= 0 and not item.locked:
				_auto_merge(next)
		"store":
			if idx < 0:
				return false
			if next.chest.size() >= CHEST_SIZE:
				return _fail("CHEST_FULL")
			next.chest.append(next.bag.pop_at(idx))
		"withdraw":
			var chest_index := _find(next.chest, id)
			if chest_index < 0:
				return false
			next.bag.append(next.chest.pop_at(chest_index))
			_auto_merge(next)
		"sell":
			if idx < 0 or next.bag[idx].locked:
				return _fail("PROTECTED")
			var item: Dictionary = next.bag.pop_at(idx)
			next.coins += Equipment.sell_price(item.grade)
		"buy":
			if args.has("design") and not args.design is int:
				return _fail("UNAVAILABLE")
			var error: String = Equipment.buy(next, str(args.get("vendor", "")), int(args.get("design", -1)))
			if not error.is_empty():
				return _fail(error)
			_auto_merge(next)
		"buy_potion":
			var raw_vendor: Variant = args.get("vendor", null)
			if not (raw_vendor is String):
				return _fail("UNAVAILABLE")
			var vendor := raw_vendor as String
			if vendor not in ["shop", "field_merchant"] or not service_at(vendor):
				return _fail("UNAVAILABLE")
			if next.potions.count >= Potions.CAPACITY:
				return _refuse(Potions.caption("FULL"))
			if next.coins < Potions.PRICE:
				return _fail("LOW_COINS")
			next.coins -= Potions.PRICE
			next.potions.count += 1
			_messages.append(Potions.caption("BOUGHT"))
		"assign_potion":
			if not args.get("assigned") is bool:
				return false
			if next.potions.assigned == args.assigned:
				return true
			if args.assigned:
				Potions.assign_slot(next, 0, "hp_potion")
			else:
				var idx_hp: int = Potions.slots_of(next).find("hp_potion")
				if idx_hp >= 0:
					Potions.assign_slot(next, idx_hp, "")
				else:
					next.potions.assigned = false
		"accept_quest", "claim":
			if not town or not service_at("elder") or not args.get("quest") is int:
				return _fail("UNAVAILABLE")
			var success := Quests.accept(next, args.quest) if action == "accept_quest" else Quests.claim(next, args.quest)
			if not success:
				return _fail("UNAVAILABLE")
		"allocate_stat":
			if not (args.get("stat", null) is String) or not Growth.allocate(next.progression, args.stat):
				return _refuse(Growth.caption("INVALID_STAT"))
		"learn_skill":
			if not (args.get("skill", null) is String) or not Growth.learn(next.progression, args.skill):
				return _refuse(Growth.caption("INVALID_SKILL"))
		"equip_skill":
			if not args.get("slot") is int or not args.get("skill") is String or not Growth.equip(next.progression, args.slot, args.skill):
				return _refuse(Growth.caption("INVALID_LOADOUT"))
		_:
			return false
	if next.bag.size() > BAG_SIZE:
		return _fail("BAG_FULL")
	var returning_from_field := action == "return" and not town
	var prev_buff := _inn_buff
	if returning_from_field:
		_inn_buff = ""
	var saved := _commit(next)
	if returning_from_field and not saved:
		_inn_buff = prev_buff
	return saved

func consumables_view() -> Dictionary:
	return Potions.consumables_view(_data, _consumable_cooldowns)

func potion_cooldown(item_id: String = "hp_potion") -> float:
	if item_id == "hp_potion":
		return _potion_seconds
	return maxf(0.0, float(_consumable_cooldowns.get(item_id, 0.0)))

func tick_potion_cooldown(delta: float) -> void:
	var dt := maxf(0.0, delta)
	_potion_seconds = maxf(0.0, _potion_seconds - dt)
	_consumable_cooldowns["hp_potion"] = _potion_seconds
	for id: String in Potions.EXTRA_IDS:
		if _consumable_cooldowns.has(id):
			var rem := maxf(0.0, float(_consumable_cooldowns[id]) - dt)
			if rem <= 0.0:
				_consumable_cooldowns.erase(id)
			else:
				_consumable_cooldowns[id] = rem

func _buy_consumable(args: Dictionary) -> bool:
	var raw_vendor: Variant = args.get("vendor", null)
	var raw_item: Variant = args.get("item", null)
	if not (raw_vendor is String) or not (raw_item is String):
		return _fail("UNAVAILABLE")
	var vendor := raw_vendor as String
	var item_id := raw_item as String
	if vendor not in ["shop", "field_merchant"] or not service_at(vendor) or not Potions.valid_id(item_id):
		return _fail("UNAVAILABLE")
	var price := Potions.price_of(item_id)
	var count := Potions.count_of(_data, item_id)
	if count >= Potions.CAPACITY:
		return _refuse(Potions.caption("FULL") if item_id == "hp_potion" else Potions.caption("FULL_ITEM") % Potions.caption(str(Potions.DEFS[item_id].name_key)))
	if int(_data.coins) < price:
		return _fail("LOW_COINS")
	var next := _begin()
	next.coins -= price
	Potions.set_count(next, item_id, count + 1)
	_messages.append(Potions.caption("BOUGHT") if item_id == "hp_potion" else Potions.caption("BOUGHT_ITEM") % Potions.caption(str(Potions.DEFS[item_id].name_key)))
	return _commit(next)

func _assign_consumable(args: Dictionary) -> bool:
	var raw_slot: Variant = args.get("slot", null)
	var raw_item: Variant = args.get("item", null)
	if not (raw_slot is int) or not (raw_item is String):
		return false
	var slot_idx := raw_slot as int
	var item_id := raw_item as String
	if slot_idx < 0 or slot_idx >= Potions.SLOT_COUNT or (item_id != "" and not Potions.valid_id(item_id)):
		return false
	var next := _begin()
	if not Potions.assign_slot(next, slot_idx, item_id):
		return false
	return _commit(next)

func _use_consumable(args: Dictionary) -> bool:
	var item_id := ""
	var from_slot := false
	if args.has("slot"):
		var raw_slot: Variant = args.get("slot", null)
		if not (raw_slot is int):
			return _fail("UNAVAILABLE")
		var slot_idx := raw_slot as int
		if slot_idx < 0 or slot_idx >= Potions.SLOT_COUNT:
			return _fail("UNAVAILABLE")
		var slots := Potions.slots_of(_data)
		item_id = slots[slot_idx]
		from_slot = true
		if item_id.is_empty():
			return _refuse(Potions.caption("UNASSIGNED_SLOT") % (slot_idx + 1))
	elif args.has("item"):
		var raw_item: Variant = args.get("item", null)
		if not (raw_item is String):
			return _fail("UNAVAILABLE")
		item_id = raw_item as String
	else:
		return _fail("UNAVAILABLE")
	if not Potions.valid_id(item_id):
		return _fail("UNAVAILABLE")
	if item_id == "hp_potion":
		return _drink_potion(from_slot)
	if not potion_user.is_valid():
		return _fail("UNAVAILABLE")
	var hero: Variant = potion_user.call()
	if not is_instance_valid(hero) or hero.hp <= 0 or hero.preview_mode:
		return _fail("UNAVAILABLE")
	var def: Dictionary = Potions.DEFS[item_id]
	var label := Potions.caption(str(def.name_key))
	if Potions.count_of(_data, item_id) <= 0:
		return _refuse(Potions.caption("EMPTY_ITEM") % label)
	if float(_consumable_cooldowns.get(item_id, 0.0)) > 0.0:
		return _refuse(Potions.caption("COOLDOWN_ITEM") % label)
	var context: Dictionary = service_query.call() if service_query.is_valid() else {}
	var next := _begin()
	var prev_cd := float(_consumable_cooldowns.get(item_id, 0.0))
	var prev_buff := _inn_buff
	var cd := float(def.cooldown)
	match item_id:
		"mp_potion":
			var mp_gain := mini(Potions.mp_recovery(int(hero.max_mp)), int(hero.max_mp) - floori(float(hero.mp)))
			if mp_gain <= 0:
				return _refuse(Potions.caption("FULL_MP"))
			Potions.set_count(next, item_id, Potions.count_of(next, item_id) - 1)
			_messages.append(Potions.caption("DRANK_MP") % mp_gain)
			_consumable_cooldowns[item_id] = cd
			if not _commit(next):
				_consumable_cooldowns[item_id] = prev_cd
				return false
			if hero.has_method("restore_mp"):
				hero.restore_mp(mp_gain)
			return true
		"atk_elixir", "swift_elixir", "guard_elixir":
			if int(_data.active_route) < 0:
				return _refuse(Potions.caption("ELIXIR_TOWN"))
			if service_query.is_valid() and (context.is_empty() or int(context.get("route", -1)) != int(_data.active_route)):
				return _fail("UNAVAILABLE")
			var elixir_id := str(def.elixir)
			Potions.set_count(next, item_id, Potions.count_of(next, item_id) - 1)
			_messages.append(Potions.caption("USED_ELIXIR") % label)
			_consumable_cooldowns[item_id] = cd
			if not _commit(next):
				_consumable_cooldowns[item_id] = prev_cd
				return false
			if hero.has_method("apply_elixir"):
				hero.apply_elixir(elixir_id)
			return true
		"return_scroll":
			if int(_data.active_route) < 0:
				return _refuse(Potions.caption("SCROLL_TOWN"))
			if not service_query.is_valid() or context.is_empty() or int(context.get("route", -1)) != int(_data.active_route):
				return _fail("UNAVAILABLE")
			if bool(context.get("in_combat", true)):
				return _refuse(Potions.caption("SCROLL_COMBAT"))
			var route_idx := int(_data.active_route)
			if args.has("fog_bytes"):
				var raw_fog: Variant = args.get("fog_bytes")
				if not (raw_fog is PackedByteArray):
					return _fail("UNAVAILABLE")
				var fbytes := raw_fog as PackedByteArray
				if fbytes.size() != 0 and fbytes.size() != FogOfWar.BYTE_COUNT:
					return _fail("UNAVAILABLE")
				if fbytes.size() == FogOfWar.BYTE_COUNT:
					if not next.has("fog_of_war") or not (next.fog_of_war is Dictionary):
						next.fog_of_war = _fresh_fog()
					next.fog_of_war[str(route_idx % Difficulty.REGION_COUNT)] = fbytes.duplicate()
			if args.has("rest_ticks"):
				var raw_rest: Variant = args.get("rest_ticks")
				if not (raw_rest is int) or int(raw_rest) < 0:
					return _fail("UNAVAILABLE")
				var r_ticks := int(raw_rest)
				if r_ticks > 0:
					var route: Dictionary = next.routes[route_idx]
					if route.phase == "rest":
						route.rest = maxi(0, int(route.rest) - r_ticks)
						if int(route.rest) == 0:
							route.phase = "hunt"
			Potions.set_count(next, item_id, Potions.count_of(next, item_id) - 1)
			next.active_route = -1
			next.inn_buff = ""
			next.erase("field_merchant")
			_prune_receipts(next)
			if next.pending_traveler >= 0:
				var visit_count: int = int(next.get("traveler_visits", 0)) + 1
				next.traveler_visits = visit_count
				next.traveler = {"available": true, "sold": false, "region": next.pending_traveler, "visit": visit_count}
				next.pending_traveler = -1
			_inn_buff = ""
			_messages.append(Potions.caption("USED_SCROLL"))
			_consumable_cooldowns[item_id] = cd
			if not _commit(next):
				_consumable_cooldowns[item_id] = prev_cd
				_inn_buff = prev_buff
				return false
			return true
	return false

func _drink_potion(from_slot: bool) -> bool:
	if not potion_user.is_valid():
		return _fail("UNAVAILABLE")
	var hero: Variant = potion_user.call()
	if not is_instance_valid(hero) or hero.hp <= 0 or hero.preview_mode:
		return _fail("UNAVAILABLE")
	if from_slot and not _data.potions.assigned:
		return _refuse(Potions.caption("UNASSIGNED"))
	if _data.potions.count == 0:
		return _refuse(Potions.caption("EMPTY"))
	if _potion_seconds > 0.0:
		return _refuse(Potions.caption("COOLDOWN"))
	var h_mult := StatusEffects.heal_mult(hero.statuses) if hero.get("statuses") is Dictionary else 1.0
	var eff_rec := maxi(1, roundi(float(Potions.recovery(hero.max_hp)) * h_mult))
	var recovery := mini(eff_rec, hero.max_hp - hero.hp)
	if recovery <= 0:
		return _refuse(Potions.caption("FULL_HP"))
	var next := _begin()
	next.potions.count -= 1
	_messages.append(Potions.caption("DRANK") % recovery)
	# 생긴 변경 신호가 소비를 다시 호출해도 같은 물약을 중복 사용할 수 없다.
	_potion_seconds = Potions.COOLDOWN
	_consumable_cooldowns["hp_potion"] = _potion_seconds
	if not _commit(next):
		_potion_seconds = 0.0
		_consumable_cooldowns["hp_potion"] = 0.0
		return false
	hero.heal(recovery, false)
	return true

func _treat_at_camp() -> bool:
	if _treating or not service_at("healer"):
		return _fail("UNAVAILABLE")
	var context: Dictionary = service_query.call()
	var hero: Variant = context.get("hero")
	if not is_instance_valid(hero) or hero.hp <= 0:
		return _fail("UNAVAILABLE")
	var price := FieldServices.heal_cost(hero.hp, hero.max_hp)
	if price == 0:
		return _fail("UNAVAILABLE")
	if _data.coins < price:
		return _fail("LOW_COINS")
	var next := _begin()
	next.coins -= price
	_treating = true
	var saved := _commit(next)
	if saved:
		hero.heal(hero.max_hp, false)
	_treating = false
	return saved

func _rest_at_inn() -> bool:
	if _treating or _data.active_route >= 0 or not service_at("inn"):
		return _fail("UNAVAILABLE")
	var context: Dictionary = service_query.call()
	var hero: Variant = context.get("hero")
	if not is_instance_valid(hero) or hero.hp <= 0:
		return _fail("UNAVAILABLE")
	if hero.hp >= hero.max_hp and floori(hero.mp) >= hero.max_mp:
		return _fail("UNAVAILABLE")
	var price := InnRules.REST_COST
	if _data.coins < price:
		return _fail("LOW_COINS")
	var next := _begin()
	next.coins -= price
	_messages.append(preload("res://data/hud_ko.tres").get_message("inn_rest_done"))
	_treating = true
	var saved := _commit(next)
	if saved:
		hero.restore_full()
	_treating = false
	return saved

func _buy_inn_buff(buff_id: String) -> bool:
	if _treating or _data.active_route >= 0 or not service_at("inn") or not InnRules.valid_buff(buff_id):
		return _fail("UNAVAILABLE")
	if buff_id == _inn_buff:
		return _fail("UNAVAILABLE")
	var context: Dictionary = service_query.call()
	var hero: Variant = context.get("hero")
	if not is_instance_valid(hero) or hero.hp <= 0:
		return _fail("UNAVAILABLE")
	var price := InnRules.cost(buff_id)
	if _data.coins < price:
		return _fail("LOW_COINS")
	var next := _begin()
	next.coins -= price
	var hud_text: Translation = preload("res://data/hud_ko.tres")
	var prev_buff := _inn_buff
	var prev_max_hp: int = int(hero.max_hp)
	_inn_buff = buff_id
	next.inn_buff = buff_id
	_messages.append(hud_text.get_message("inn_buff_notice") % hud_text.get_message("inn_buff_" + buff_id))
	_treating = true
	var saved := _commit(next)
	if not saved:
		_inn_buff = prev_buff
	elif buff_id == "stamina" and is_instance_valid(hero) and hero.max_hp > prev_max_hp:
		hero.heal(hero.max_hp - prev_max_hp)
	_treating = false
	return saved

func _manual_merge(data: Dictionary, ids: Array) -> bool:
	if ids.size() != 3:
		return false
	var materials := []
	for id in ids:
		var idx := _find(data.bag, id)
		if idx < 0:
			return false
		var item: Dictionary = data.bag[idx]
		if item.locked or not Loot.is_identified(item) or item.grade == 6 or item in materials:
			return false
		if not materials.is_empty() and (item.design != materials[0].design or item.grade != materials[0].grade):
			return false
		materials.append(item)
	_fuse(data, materials)
	return true

func discover(region: int, difficulty: int, landmark: String) -> bool:
	var route := _route(region, difficulty)
	if _slot == null or _slot.unreadable or route < 0 or _data.get("active_route", -1) != route or not Quests.valid_landmark(region, landmark):
		return false
	var next := _begin()
	var first := Quests.record_landmark(next, region, landmark)
	var patrolled := Quests.Repeat.patrol(next, region, landmark)
	if not first and not patrolled:
		return true
	if first:
		var title := MAP_TEXT.get_message("landmark_" + landmark.get_slice(":", 1))
		_messages.append(MAP_TEXT.get_message("discovered") % title)
	return _commit(next)
