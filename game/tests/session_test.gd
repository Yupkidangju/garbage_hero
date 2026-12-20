extends SceneTree

const Session = preload("res://scripts/session.gd")
const Loot = preload("res://data/loot_rules.gd")
var failures := 0
var assertions := 0
var serial := 0
var temp: DirAccess
var session: Node

func _initialize() -> void:
	temp = DirAccess.create_temp("garbagehero-session")
	if temp == null:
		push_error("Could not create isolated test directory")
		quit(1)
		return
	_distribution()
	_difficulty_rewards()
	_legacy_difficulty()
	_campaign()
	_inventory()
	_recovery()
	if session:
		session.free()
	print("Session tests: %d checks, %d failures." % [assertions, failures])
	quit(1 if failures else 0)

func check(value: bool, label: String) -> bool:
	assertions += 1
	if not value:
		failures += 1
		push_error(label)
	return value

func _start(folder: String) -> bool:
	if is_instance_valid(session):
		session.free()
	session = Session.new()
	return check(session.start_slot(temp.get_current_dir().path_join(folder)), "open " + folder)

func _distribution() -> void:
	var previous_mean := 0.0
	for level in range(1, 71):
		var weight_sum := 0.0
		for value in Loot.weights(level):
			weight_sum += value
		check(is_equal_approx(weight_sum, 100), "weights at %d" % level)
	for grade in 7:
		var lo: int = Loot.ATTACK_MIN[grade]
		var hi: int = Loot.ATTACK_MAX[grade]
		var count := hi - lo + 1
		var max_mean := 0.0
		for first in range(lo, hi + 1):
			for second in range(lo, hi + 1):
				max_mean += maxi(first, second) / float(count * count)
		var mean := lerpf((lo + hi) / 2.0, max_mean, Loot.REROLL[grade])
		check(mean > previous_mean and (grade == 0 or lo <= Loot.ATTACK_MAX[grade - 1]), "mean/overlap %d" % grade)
		previous_mean = mean
	check(Loot.field_level(5, 3) == 70, "maximum level")
	var tester := Session.new()
	var history := {"normal_receipts":{}}
	for id in [4,2,7,8,6,1,3,5]:
		check(tester._accept_normal(history, "out-of-order-%d" % id), "accept separate spawn %d" % id)
	check(history.normal_runs["out-of-order"] == [[1,8]] and not tester._accept_normal(history, "out-of-order-3"), "compact ordered receipts retain duplicate detection")
	tester.free()

func _difficulty_rewards() -> void:
	var experience := [6, 15, 30, 60, 120]
	var drop_rng := RandomNumberGenerator.new()
	var sword_state := 0
	for seed_value in 32:
		drop_rng.seed = seed_value
		var start_state := drop_rng.state
		if Loot.draw_design(0, drop_rng) == 0:
			sword_state = start_state
			break
	check(sword_state != 0, "deterministic sword drop fixture")
	var previous_power := 0
	for rank in experience.size():
		var name := "difficulty-%d" % rank
		var folder := temp.get_current_dir().path_join(name)
		var run := Session.new()
		if not check(run.start_slot(folder, "new", "mage", -1, rank), "create at selected rank %d" % rank):
			run.free()
			continue
		check(run.ui_state().difficulty_selected == rank and run.can_travel(0, rank) and not run.can_travel(1, rank), "rank %d is selectable for the opening forest" % rank)
		check(not run.act("set_difficulty", {"difficulty":4}), "difficulty setting needs elder proximity")
		run.service_query = func(): return {"id":"elder"}
		check(not run.act("set_difficulty", {"difficulty":5}) and not run.act("set_difficulty", {"difficulty":"1"}), "reject invalid ranks")
		check(run.act("depart", {"region":0, "difficulty":rank}), "enter rank %d" % rank)
		check(not run.act("set_difficulty", {"difficulty":0}), "cannot change difficulty in field")
		check(run.record_kill(0, rank, "normal", "difficulty-first-1", Vector3.ONE), "record actual rewards for rank %d" % rank)
		var growth: Dictionary = run.ui_state().progression
		var earned: int = growth.xp
		for level in range(1, growth.level):
			earned += run.Growth._xp_next(level)
		check(earned == experience[rank], "first normal creature XP at rank %d is %d" % [rank, earned])
		run._data.rng.loot = sword_state
		check(run.record_kill(0, rank, "normal", "difficulty-elite-2", Vector3.ONE, {"elite":true}), "elite drops at rank %d" % rank)
		var drop: Dictionary = run._data.routes[rank * 6].drops.back()
		check(drop.design == 0 and drop.grade >= rank and drop.atk > previous_power, "same sword roll yields higher attack at rank %d" % rank)
		previous_power = drop.atk
		for kill in range(3, 10):
			check(run.record_kill(0, rank, "normal", "difficulty-first-%d" % kill, Vector3.ONE), "opening forest kill %d" % kill)
		check(run._data.bonus_stage == 3 and run.world_state(0, rank).drops.filter(func(item): return item.design == 8 and item.grade == 0).size() >= 3,
			"mage's guaranteed starter weapons remain viable at rank %d" % rank)
		print("DIFFICULTY_REWARDS rank=%d XP=%d equipment_grade=%d equipment_power=%d" % [rank, earned, drop.grade, drop.get("atk", 0)])
		check(run.act("return"), "return to elder")
		var selected := (rank + 1) % experience.size()
		check(run.act("set_difficulty", {"difficulty":selected}), "elder sets rank %d in town" % selected)
		check(run.start_slot(folder, "continue") and run.ui_state().difficulty_selected == selected, "chosen rank survives reload")
		run.free()

func _legacy_difficulty() -> void:
	var folder := temp.get_current_dir().path_join("difficulty-pre-expansion")
	var run := Session.new()
	var old: Dictionary = run._new_slot()
	old.schema = 4
	old.routes.resize(24)
	old.erase("difficulty_selected")
	old.erase("potions")
	old.erase("consumables")
	old.erase("inn_buff")
	old.erase("waypoints")
	old.erase("fog_of_war")
	var v4_ranks := {}
	for k in ["hook", "spin", "slam", "volley", "nova", "rush", "brace"]:
		v4_ranks[k] = old.progression.ranks.get(k, 1 if k in ["hook", "brace"] else 0)
	old.progression.ranks = v4_ranks
	old.progression.loadout = old.progression.loadout.slice(0, 3)
	old.routes[23].cleared = true
	old.routes[4].cleared = true
	old.routes[23].trace = 11
	var store = run.Slot.new(folder)
	DirAccess.make_dir_recursive_absolute(folder)
	var original: String = store._schema_path(4, 0)
	var payload := var_to_bytes(old)
	var hash := HashingContext.new()
	hash.start(HashingContext.HASH_SHA256)
	hash.update(payload)
	var wf := FileAccess.open(original, FileAccess.WRITE)
	if wf:
		wf.store_buffer("GH01".to_ascii_buffer() + hash.finish() + payload)
		wf.close()
	if not check(FileAccess.file_exists(original), "write prior schema4 payload with 24 routes"):
		run.free()
		return
	var fingerprint := FileAccess.get_sha256(original)
	check(run.start_slot(folder, "continue"), "load 24-route schema4 bank")
	check(run._data.routes.size() == 30 and run._data.routes.slice(0, 24) == old.routes and run.ui_state().ending,
		"24 old routes remain byte-equivalent as dictionaries and old ending remains complete")
	check(run.can_travel(5, 4) and run.world_state(5, 4).trace == 0 and not run.world_state(5, 4).cleared,
		"top-tier volcano is accessible with its own untouched progress")
	check(FileAccess.get_sha256(original) == fingerprint, "migration writes the other bank")
	check(run.start_slot(folder, "continue") and run.ui_state().cleared.size() == 30 and run.ui_state().ending, "expanded bank reloads")
	run.free()

func _normal(region: int, difficulty: int) -> bool:
	serial += 1
	return check(session.record_kill(region, difficulty, "normal", "rat-%d" % serial, Vector3.ONE), "normal %d" % serial)

func _boss(region: int, difficulty: int, kind: String) -> bool:
	var world: Dictionary = session.world_state(region, difficulty)
	if not check(world.phase == kind and not world.spawn_id.is_empty(), "expected phase " + kind):
		return false
	var count: int = world.drops.size()
	if not check(session.record_kill(region, difficulty, kind, world.spawn_id, Vector3.ZERO), "kill " + kind):
		return false
	check(not session.record_kill(region, difficulty, kind, world.spawn_id, Vector3.ZERO), "duplicate " + kind)
	var after: Dictionary = session.world_state(region, difficulty)
	check(after.drops.size() == count + (2 if kind == "boss" else 1), "guaranteed drops " + kind)
	return true

func _campaign() -> void:
	if not _start("campaign"):
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = 72431
	for channel in ["loot", "merge", "shop"]:
		rng.randi()
		session._data.rng[channel] = rng.state
	var initial: Dictionary = session.ui_state()
	check(initial.coins == 0 and initial.bag.is_empty() and initial.auto and initial.equipped.atk == 10, "starting equipment")
	check(not session.can_travel(1, 0) and not session.act("depart", {"region":1, "difficulty":0}), "locked route")
	for index in 30:
		var region := index % 6
		@warning_ignore("integer_division")
		var difficulty := index / 6
		if not check(session.act("depart", {"region":region, "difficulty":difficulty}), "depart %d" % index):
			return
		for mini in 2:
			for n in 12:
				if not _normal(region, difficulty):
					return
				if index == 0 and mini == 0 and n == 8:
					var seen := {}
					for drop in session.world_state(0, 0).drops:
						check(not seen.has(drop.id), "unique ground item ID")
						seen[drop.id] = true
						check(session.pickup(drop.id), "ground pickup")
					check(session.ui_state().first_merge, "guaranteed first common merge")
				if index == 0 and mini == 0 and n == 10:
					var prior_spawn := "rat-%d" % serial
					check(session.world_state(0, 0).trace == 11, "trace before return")
					if not _start("campaign"):
						return
					check(session.act("depart", {"region":0,"difficulty":0}) and session.world_state(0, 0).trace == 11, "11 traces after restart")
					check(not session.record_kill(0, 0, "normal", prior_spawn, Vector3.ZERO), "late duplicate from previous expedition")
			if index == 0 and mini == 0:
				var token: String = session.world_state(0, 0).spawn_id
				if not _start("campaign"):
					return
				check(session.act("depart", {"region":0,"difficulty":0}) and token == session.world_state(0, 0).spawn_id, "boss survives restart with same identity")
			if not _boss(region, difficulty, "mini"):
				return
		if not _boss(region, difficulty, "boss"):
			return
		check(session.world_state(region, difficulty).rest == 30, "rest entered")
		check(session.tick_rest(region, difficulty, 8) and session.world_state(region, difficulty).rest == 22, "rest consumed")
		check(session.act("return"), "return")
		check(not session.tick_rest(region, difficulty, 22), "rest frozen in town")
		if index == 0:
			var town: Dictionary = session.ui_state()
			check(town.forest_clear and town.traveler.available and town.traveler.region == 0, "first clear and traveler")
			session.service_query = func(): return {"id":"elder"}
			check(session.act("accept_quest", {"quest":0}) and session.act("claim", {"quest":0}), "accept and redeem earlier first merge")
			check(session.act("accept_quest", {"quest":1}) and session.act("claim", {"quest":1}), "accept and redeem earlier forest clear")
			check(not session.act("claim", {"quest":1}), "one claim only")
			session.service_query = func(): return {"id":"traveler"}
			check(session.act("buy", {"vendor":"traveler"}) and not session.act("buy", {"vendor":"traveler"}), "one traveler purchase")
			var bought: Dictionary = session.ui_state().bag.back()
			check(bought.design == 1 and bought.grade == 1, "traveler blueprint")
			session.service_query = func(): return {"id":"chest"}
			check(session.act("store", {"id":bought.id}) and session.ui_state().chest[0] == bought, "chest identity")
			check(session.act("withdraw", {"id":bought.id}), "withdraw")
		if index == 23:
			check(not session.ui_state().ending, "Hell does not complete a new profile")
	check(session.ui_state().ending and session.ui_state().cleared.count(true) == 30, "30 cleared + ending")
	if not _start("campaign"):
		return
	check(session.ui_state().ending, "saved ending")
	check(session.act("depart", {"region":5,"difficulty":4}) and session.tick_rest(5, 4, 22), "revisit after ending")
	for mini in 2:
		for n in 12:
			if not _normal(5, 4):
				return
		if not _boss(5, 4, "mini"):
			return
	if _boss(5, 4, "boss"):
		check(session.world_state(5, 4).cycle == 3, "second complete cycle")

# 경계 사례의 시작 상태만 구성하고 실제 거래 진입점에서 결과를 검증한다.
func _add(design: int, grade: int, locked: bool = false) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = session._data.next_id
	var item: Dictionary = session._new_weapon(session._data, design, grade, rng)
	item.locked = locked
	session._data.bag.append(item)
	return item

func _inventory() -> void:
	if not _start("inventory"):
		return
	check(session.act("auto", {"enabled":false}), "manual mode")
	var a := _add(0, 0)
	var b := _add(0, 0)
	var c := _add(0, 0, true)
	var other := _add(1, 0)
	check(not session.act("merge", {"ids":[a.id,b.id,c.id]}), "protected material")
	check(not session.act("merge", {"ids":[a.id,a.id,b.id]}), "duplicate material")
	check(not session.act("merge", {"ids":[a.id,b.id,other.id]}), "different blueprints")
	check(not session.act("merge", {"ids":[a.id,b.id,1]}), "equipped item excluded")
	check(session.act("lock", {"id":c.id}) and session.act("merge", {"ids":[a.id,b.id,c.id]}), "manual merge")
	var bag: Array = session.ui_state().bag
	check(bag.size() == 2 and bag[1].grade == 1 and session.ui_state().last_merge.item.id == bag[1].id, "manual result preview")
	var gear: Dictionary = bag[1]
	check(session.act("equip", {"id":gear.id}) and session.ui_state().equipped == gear, "equip")
	check(not session.act("sell", {"id":gear.id}) and session.act("unequip", {"id":gear.id}), "equipped sale and unequip")
	check(session.act("sell", {"id":gear.id}) and session.ui_state().coins == 4, "sale amount")
	session._data.bag.clear()
	for i in 9:
		_add(0, 0)
	check(session.act("auto", {"enabled":true}) and session.ui_state().bag.size() == 1 and session.ui_state().bag[0].grade == 2, "nine-to-one chain")
	session._data.bag.clear()
	for i in 729:
		_add(0, 0)
	check(session.act("auto", {"enabled":true}) and session.ui_state().bag.size() == 3
		and session.ui_state().bag.all(func(item): return item.grade == 5 and not item.identified),
		"729 common materials stop at three unappraised legendary items")
	session._data.bag.clear()
	for i in 4:
		var item := _add(0, 0)
		item.atk = 10
		item.crit = 3
	var strongest_id: int = session._data.bag[2].id
	session._data.bag[2].crit = 4
	check(session.act("auto", {"enabled":true}) and session.ui_state().bag[0].id == strongest_id, "keep higher crit when attacks tie")
	session._data.bag.clear()
	for i in 28:
		_add(0, 6)
	_add(0, 0)
	_add(0, 0)
	session._data.coins = 100
	check(session.act("buy", {"vendor":"shop"}) and session.ui_state().bag.size() == 29, "full bag accepts purchase resulting in merge")
	check(session.ui_state().bag[27].grade == 6, "highest grade remains protected from merging")
	check(session.act("buy", {"vendor":"shop"}), "last available slot")
	var before: Dictionary = session._data.duplicate(true)
	check(not session.act("buy", {"vendor":"shop"}) and session._data == before, "rejected purchase retains RNG, IDs, balance and all items")
	check(session.act("depart", {"region":0,"difficulty":0}), "travel with full bag")
	var rng := RandomNumberGenerator.new()
	session._ground_item(session._data, session._data.routes[0], 6, 0, Vector3(3, 0, 7), rng)
	var ground: Dictionary = session.world_state(0, 0).drops[0]
	check(not session.pickup(ground.id), "full bag leaves ground item")
	check(session.act("return") and session.act("depart", {"region":0, "difficulty":0}), "ground revisit")
	check(session.world_state(0, 0).drops[0] == ground, "persistent dropped stats and position")
	check(session.act("return") and session.act("auto", {"enabled":false}), "manual mode in town")
	var chest_item := _add(6, 0)
	session._data.chest.append(session._data.bag.pop_back())
	before = session._data.duplicate(true)
	check(not session.act("withdraw", {"id":chest_item.id}) and session._data == before, "full manual bag preserves chest item and balance")
	for i in 119:
		_add(6, 1)
		session._data.chest.append(session._data.bag.pop_back())
	before = session._data.duplicate(true)
	check(not session.act("store", {"id":session._data.bag[0].id}) and session._data == before, "full chest retains bag item")

func _recovery() -> void:
	if not _start("recovery"):
		return
	var folder := temp.get_current_dir().path_join("recovery")
	# 한쪽 세대를 보존한 채 임시 파일과 같은 이름의 폴더를 만들어 쓰기 실패를 재현한다.
	var target := folder.path_join("slot-v5-1.sav.tmp")
	check(DirAccess.make_dir_absolute(target) == OK, "inject save failure")
	var before: Dictionary = session._data.duplicate(true)
	check(not session.act("depart", {"region":0, "difficulty":0}) and session._data == before, "failed save is rolled back")
	DirAccess.remove_absolute(target)
	check(session.act("depart", {"region":0, "difficulty":0}), "retry after failed save")
	check(session.record_kill(0, 0, "normal", "n", Vector3.ZERO), "record")
	check(not session.record_kill(0, 0, "normal", "n", Vector3.ZERO), "duplicate normal")
	check(session.record_kill(0, 0, "normal", "n2", Vector3.ZERO), "second record")
	var latest := folder.path_join("slot-v5-%d.sav" % session._slot.active_bank)
	var bad := FileAccess.open(latest, FileAccess.WRITE)
	bad.store_string("truncated by test")
	bad.close()
	if _start("recovery"):
		check(session.ui_state().coins == 1, "previous intact bank recovered after corruption")
	var active := folder.path_join("slot-v5-%d.sav" % session._slot.active_bank)
	var inactive := folder.path_join("slot-v5-%d.sav" % (1 - session._slot.active_bank))
	for path in [active, inactive]:
		var damaged := FileAccess.open(path, FileAccess.WRITE)
		damaged.store_string("damaged")
		damaged.close()
	session.free()
	session = Session.new()
	check(not session.start_slot(folder), "two damaged banks block overwriting")
	check(not session.act("depart", {"region":0,"difficulty":0}), "blocked state rejects writes")
	check(FileAccess.get_file_as_string(active) == "damaged" and FileAccess.get_file_as_string(inactive) == "damaged", "preserve originals for recovery")
