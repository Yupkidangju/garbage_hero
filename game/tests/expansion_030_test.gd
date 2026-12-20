extends SceneTree

const Session = preload("res://scripts/session.gd")
const Layout = preload("res://scripts/world/field_layout.gd")
const Slot = preload("res://scripts/slot_store.gd")
const Loot = preload("res://data/loot_rules.gd")
var checks := 0
var failures := 0
var temporary: DirAccess
var session

func _initialize() -> void:
	temporary = DirAccess.create_temp("garbagehero-030-session")
	_cache_and_elite()
	_v2_preservation()
	_v050_v4_preservation()
	if is_instance_valid(session):
		session.free()
	print("Expansion 0.3 session: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)

func check(ok: bool, message: String) -> bool:
	checks += 1
	if not ok:
		failures += 1
		push_error(message)
	return ok

func open_slot(name: String) -> bool:
	if is_instance_valid(session):
		session.free()
	session = Session.new()
	return check(session.start_slot(temporary.get_current_dir().path_join(name)), "open " + name)

func _cache_and_elite() -> void:
	if not open_slot("cache"):
		return
	check(session._data.schema == Slot.SCHEMA and session.ui_state().quests.size() == 30, "current save and regional quests")
	session.service_query = func(): return {"id":"elder"}
	check(session.act("accept_quest", {"quest":18}), "take forest treasure assignment")
	check(not session.open_cache(0, 0, "0:cache_grotto", Vector3.ZERO), "town has no field cache")
	check(session.act("depart", {"region":0, "difficulty":0}), "travel to forest")
	check(session.discover(0, 0, "0:grotto") and session._data.quest_history.landmarks["0"].has("0:grotto"), "new grotto discovery is a valid persisted landmark")
	check(session.discover(0, 0, "0:lumber_camp") and session._data.quest_history.landmarks["0"].has("0:lumber_camp"), "v0.6.0 outer landmark discovery persists")
	var before: Dictionary = session._data.duplicate(true)
	check(not session.open_cache(0, 0, "1:cache_grotto", Vector3.ZERO) and session._data == before, "reject cross-region reward")
	var layout := Layout.new(0)
	var cache_district := ""
	for cache: Dictionary in layout.caches:
		if cache.id == "0:cache_grotto":
			cache_district = layout.district_at(cache.pos)
	var rng := RandomNumberGenerator.new()
	rng.state = before.rng.loot
	var expected_design := Loot.draw_design(0, rng, cache_district)
	check(session.open_cache(0, 0, "0:cache_grotto", Vector3.ZERO), "open valid cache")
	check(session.world_state(0, 0).drops[0].design == expected_design, "cache focus comes from its actual district")
	check(session.ui_state().coins == 8 and session.world_state(0, 0).drops.size() == 1, "coin and floor item together")
	check(session.ui_state().quests[18].eligible and session.world_state(0, 0).opened_caches == ["0:cache_grotto"], "one treasure objective")
	before = session._data.duplicate(true)
	check(not session.open_cache(0, 0, "0:cache_grotto", Vector3.ZERO) and session._data == before, "repeat cache has no payout")
	var target: String = session._slot._path(1-session._slot.active_bank) + ".tmp"
	check(DirAccess.make_dir_absolute(target) == OK, "inject cache write failure")
	check(not session.open_cache(0, 0, "0:cache_ruin", Vector3.ONE) and session._data == before, "failed opening rolls back receipt loot and rng")
	check(DirAccess.remove_absolute(target) == OK and session.open_cache(0, 0, "0:cache_ruin", Vector3.ONE), "retry opening once")
	check(session.open_cache(0, 0, "0:cache_outpost", Vector3.RIGHT) and session.open_cache(0, 0, "0:cache_shrine", Vector3.BACK), "v0.6.0 outpost and shrine caches open cleanly")
	check(session.record_kill(0, 0, "normal", "elite-run-1", Vector3.ZERO, {"elite":true, "district":"0:district_2"}), "real elite receipt")
	var after: Dictionary = session._data.duplicate(true)
	check(after.coins == 35 and after.progression.xp == 12 and after.routes[0].trace == 1 and after.routes[0].drops.size() == 5, "elite doubles XP with one trace and guaranteed item")
	check(not session.record_kill(0, 0, "normal", "elite-run-1", Vector3.ZERO, {"elite":true}) and session._data == after, "duplicate elite cannot duplicate loot")
	check(open_slot("cache"), "reopen received cache")
	session.service_query = func(): return {"id":"elder"}
	check(not session.open_cache(0, 0, "0:cache_grotto", Vector3.ZERO), "cannot open field reward from town")
	check(session.act("claim", {"quest":18}) and not session.act("claim", {"quest":18}), "side reward paid once")
	check(session.act("depart", {"region":0, "difficulty":0}), "revisit same cycle")
	check(session.world_state(0, 0).opened_caches.size() == 4, "opened cache state persists")
	check(not session.open_cache(0, 0, "0:cache_grotto", Vector3.ZERO), "same cycle after reload still spent")
	# 주기 번호만 진행시킨 경계 사례다. 실제 보스 승리 순환은 캠페인 검사에서 확인한다.
	session._data.routes[0].cycle += 1
	check(session.open_cache(0, 0, "0:cache_grotto", Vector3.ZERO) and session.world_state(0, 0).opened_caches.size() == 1, "next boss cycle restocks caches")

func _v2_preservation() -> void:
	if not open_slot("seed"):
		return
	check(session.act("depart", {"region":0, "difficulty":0}), "build predecessor state")
	for i in 6:
		check(session.record_kill(0, 0, "normal", "old-generation-%d" % i, Vector3.ONE), "earn previous XP")
	check(session.act("return", {}), "return predecessor to town")
	var previous: Dictionary = session._data.duplicate(true)
	previous.schema = 2
	previous.routes.resize(24)
	for route: Dictionary in previous.routes:
		route.erase("potion_drops")
	for key in ["cache_cycles", "field_rng", "field_merchant", "tutorial_design", "accepted", "repeat_quests", "quest_rng", "difficulty_selected", "potions", "consumables", "inn_buff", "waypoints", "fog_of_war"]:
		previous.erase(key)
	previous.progression.erase("job")
	previous.progression.attributes.erase("intelligence")
	var legacy_ranks := {}
	for k in Slot.Growth.LEGACY_SHARED_IDS:
		legacy_ranks[k] = previous.progression.ranks.get(k, 1 if k == "hook" else 0)
	previous.progression.ranks = legacy_ranks
	previous.progression.loadout = previous.progression.loadout.slice(0, 3)
	previous.progression.loadout[1] = ""
	previous.claimed.resize(18)
	previous.quest_history.erase("caches")
	var folder: String = temporary.get_current_dir().path_join("legacy2")
	check(DirAccess.make_dir_absolute(folder) == OK, "prepare older two generations")
	var payload := var_to_bytes(previous)
	var hash := HashingContext.new()
	hash.start(HashingContext.HASH_SHA256)
	hash.update(payload)
	var raw := "GH01".to_ascii_buffer() + hash.finish() + payload
	for bank in 2:
		var f := FileAccess.open(folder.path_join("slot-v2-%d.sav" % bank), FileAccess.WRITE)
		f.store_buffer(raw)
		f.close()
	if not check(open_slot("legacy2"), "load schema2"):
		return
	var expected_growth: Dictionary = previous.progression.duplicate(true)
	expected_growth.job = "warrior"
	expected_growth.attributes.intelligence = 0
	expected_growth.ranks.brace = 1
	Slot.Growth.migrate_v5(expected_growth)
	check(session._data.schema == Slot.SCHEMA and session._data.progression == expected_growth, "schema2 XP points loadout retained plus new warrior traits and v5 slots")
	check(session._data.routes.size() == 30 and session._data.routes.slice(0, 24) == previous.routes and session._data.rng == previous.rng and session._data.equipped == previous.equipped, "schema2 items receipts routes RNG unchanged")
	for bank in 2:
		check(FileAccess.get_file_as_bytes(folder.path_join("slot-v2-%d.sav" % bank)) == raw, "prior generation bytes preserved")
	check(session._data.claimed.slice(0,18) == previous.claimed and session._data.claimed.size() == 24, "old claims preserved and new quests appended")


func _v050_v4_preservation() -> void:
	if not open_slot("v050_seed"):
		return
	check(session.act("depart", {"region":0, "difficulty":0}), "v050 depart")
	check(session.open_cache(0, 0, "0:cache_grotto", Vector3.ZERO), "v050 open legacy cache")
	check(session.discover(0, 0, "0:mill"), "v050 discover legacy landmark")
	check(session.act("return", {}), "v050 return")
	var v4_data: Dictionary = session._data.duplicate(true)
	v4_data.schema = 4
	v4_data.erase("consumables")
	v4_data.erase("inn_buff")
	v4_data.erase("waypoints")
	v4_data.erase("fog_of_war")
	v4_data.progression.loadout = v4_data.progression.loadout.slice(0, 3)
	var v4_ranks := {}
	for k in ["hook", "spin", "slam", "volley", "nova", "rush", "brace", "ember", "piercing_arrow"]:
		if v4_data.progression.ranks.has(k):
			v4_ranks[k] = v4_data.progression.ranks[k]
	v4_data.progression.ranks = v4_ranks
	var folder: String = temporary.get_current_dir().path_join("v050_bank")
	check(DirAccess.make_dir_absolute(folder) == OK, "prepare v050 v4 folder")
	var payload := var_to_bytes(v4_data)
	var hash := HashingContext.new()
	hash.start(HashingContext.HASH_SHA256)
	hash.update(payload)
	var raw := "GH01".to_ascii_buffer() + hash.finish() + payload
	for bank in 2:
		var f := FileAccess.open(folder.path_join("slot-v4-%d.sav" % bank), FileAccess.WRITE)
		f.store_buffer(raw)
		f.close()
	var summary := Slot.new(folder).summary()
	check(summary.state == "ready", "v4 save resumes directly without legacy class re-selection")
	if not check(open_slot("v050_bank"), "load v050 schema4"):
		return
	check(session._data.schema == 5 and session._data.routes.size() == 30 and session._data.active_route == -1, "v050 30-route schema4 migrated losslessly to schema5")
	for bank in 2:
		check(FileAccess.get_file_as_bytes(folder.path_join("slot-v4-%d.sav" % bank)) == raw, "original v4 bank bytes preserved untouched")
	check(session._data.has("consumables") and session._data.has("waypoints") and session._data.has("fog_of_war") and session._data.inn_buff == "", "v5 fields initialized on v4 migration")
	check(session.act("depart", {"region":0, "difficulty":0}), "v050 re-depart")
	check(not session.open_cache(0, 0, "0:cache_grotto", Vector3.ZERO), "v050 spent cache stays blocked")
	check(session.discover(0, 0, "0:lumber_camp") and session.open_cache(0, 0, "0:cache_outpost", Vector3.ZERO), "v050 accepts new outer landmark and outpost cache")
