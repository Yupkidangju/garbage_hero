extends SceneTree

const Session = preload("res://scripts/session.gd")
const Potions = preload("res://data/potions.gd")
const Slot = preload("res://scripts/slot_store.gd")
const Hero = preload("res://scripts/player.gd")
const Loot = preload("res://data/loot_rules.gd")
const Terrain = preload("res://scripts/world.gd")
const Director = preload("res://scripts/field_director.gd")

var session
var hero
var service := ""
var checks := 0
var failures := 0
var temp: DirAccess

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("POTIONS " + label)

func run() -> void:
	temp = DirAccess.create_temp("garbagehero-potions")
	if not temp:
		push_error("POTIONS temporary directory unavailable")
		quit(1)
		return
	_test_save_shape()
	session = Session.new()
	hero = Hero.new()
	hero.process_mode = Node.PROCESS_MODE_DISABLED
	root.add_child(hero)
	session.potion_user = func(): return hero
	session.service_query = func(): return {"id":service,"route":session._data.active_route}
	var path := temp.get_current_dir()
	if not session.start_slot(path):
		push_error("POTIONS isolated save unavailable: " + session.last_error)
		quit(1)
		return
	check(session.ui_state().potion == {"count":0,"assigned":true,"price":6,"capacity":20}, "new empty assigned stack")
	var initial: Dictionary = session._begin()
	initial.coins = 40
	_fill_gear(initial)
	check(session._commit(initial), "prepared separate full equipment bag")
	check(not session.act("buy_potion", {"vendor":"shop"}), "remote vendor denied")
	service = "shop"
	var before: Dictionary = session._data.duplicate(true)
	var obstacle := _block_write()
	check(not session.act("buy_potion", {"vendor":"shop"}) and session._data == before, "failed purchase keeps whole save")
	check(DirAccess.remove_absolute(obstacle) == OK, "remove purchase obstruction")
	for i in 3:
		check(session.act("buy_potion", {"vendor":"shop"}), "shop accepts potion with full equipment bag")
	check(session._data.potions.count == 3 and session._data.coins == 22 and session._data.bag == before.bag
		and session._data.rng == before.rng, "stack and coin mutate without equipment or equipment rng")
	check(session.act("assign_potion", {"assigned":false}), "remove potion from shortcut")
	check(not session.act("drink_potion") and session._data.potions.count == 3, "full health refuses drinking")
	hero.hp = 9
	hero.max_hp = 101
	check(not session.act("use_potion_slot"), "empty shortcut refuses action")
	var before_use: Dictionary = session._data.duplicate(true)
	obstacle = _block_write()
	check(not session.act("drink_potion") and hero.hp == 9 and session._data == before_use and session.potion_cooldown() == 0,
		"failed save preserves quantity, HP and cooldown")
	check(DirAccess.remove_absolute(obstacle) == OK, "remove drinking obstruction")
	check(session.act("drink_potion") and hero.hp == 45 and session._data.potions.count == 2,
		"direct drinking while unassigned recovers ceil(35 percent)")
	session.tick_potion_cooldown(7.9)
	check(not session.act("drink_potion") and hero.hp == 45 and session._data.potions.count == 2, "cooldown denies a second potion")
	session.tick_potion_cooldown(0.11)
	hero.hp = 98
	check(session.act("assign_potion", {"assigned":true}) and session.act("use_potion_slot") and hero.hp == 101,
		"assigned shortcut only heals missing HP")
	session.tick_potion_cooldown(Potions.COOLDOWN)
	hero.hp = 0
	check(not session.act("drink_potion") and session._data.potions.count == 1, "cannot drink with zero HP")
	var reread := Slot.new(path).load_slot()
	check(reread.potions.count == 1 and reread.potions.assigned, "consumption and slot assignment survive read")
	hero.hp = 20
	check(session.act("depart", {"region":0,"difficulty":0}), "depart on normal")
	check(not session.act("buy_potion", {"vendor":"shop"}), "town shop cannot sell in field")
	service = "field_merchant"
	check(session.act("buy_potion", {"vendor":"field_merchant"}) and session._data.potions.count == 2,
		"discovered field service sells an actual potion")
	service = ""
	check(session.act("use_potion_slot") and hero.hp == 56, "shortcut consumes during field play without a service")
	_test_loot()
	await _test_field_pickup()
	hero.free()
	session.free()
	await process_frame
	print("POTIONS_TEST checks=%d failures=%d" % [checks,failures])
	quit(1 if failures else 0)

func _test_save_shape() -> void:
	var folder := temp.get_current_dir().path_join("save-shape")
	var run := Session.new()
	var older := run._new_slot("mage", 3)
	older.seq = 13
	older.potions.count = 16
	var normal := older.duplicate(true)
	normal.seq = 14
	normal.potions = {"count":17, "assigned":false, "rng":175502803256928504}
	normal.consumables.slots = ["", "mp_potion", ""]
	normal.coins = 321
	normal.routes[0].trace = 8
	normal.routes[0].potion_drops = [{"id":normal.next_id, "pos":Vector3.ONE}]
	normal.next_id += 1
	var store := Slot.new(folder)
	check(store.commit(older) and store.commit(normal), "prepare two valid 30-route banks")
	var healthy_bank := store.active_bank
	var original := [FileAccess.get_sha256(store._path(0)), FileAccess.get_sha256(store._path(1))]
	var candidate := normal.duplicate(true)
	candidate.seq = 15
	candidate.erase("potions")
	var accepted := store.commit(candidate)
	var same_banks := original == [FileAccess.get_sha256(store._path(0)), FileAccess.get_sha256(store._path(1))]
	var no_temp := not FileAccess.file_exists(store._path(0) + ".tmp") and not FileAccess.file_exists(store._path(1) + ".tmp")
	print("F037 write accepted=",accepted," both_banks_same=",same_banks," no_temp=",no_temp," seq=",candidate.seq)
	check(not accepted and same_banks and no_temp and store.active_bank == healthy_bank,
		"reject incomplete current write without changing banks or leaving a temporary file")
	check(not store.commit({}) and original == [FileAccess.get_sha256(store._path(0)), FileAccess.get_sha256(store._path(1))],
		"empty payload cannot match a failed read result or replace a bank")
	for key in ["count", "assigned", "rng"]:
		var corrupt := normal.duplicate(true)
		corrupt.seq = 15
		corrupt.potions.erase(key)
		check(not store.commit(corrupt), "reject omitted mandatory potion field " + key)
	var externally_written := store._path(1 - healthy_bank)
	check(_write_signed(externally_written, candidate), "write newest incomplete bank with a correct checksum")
	var reader := Slot.new(folder)
	var found := reader.load_slot()
	var summary := Slot.new(folder).summary()
	check(found == normal and reader.recovered and not reader.unreadable, "reader selects earlier complete bank")
	check(summary.state == "ready" and summary.recovered and summary.seq == 14 and summary.job == "mage",
		"title summary reports the earlier ready bank and recovery")
	var notices: Array[String] = []
	run.notice.connect(func(message: String): notices.append(message))
	var opened := run.start_slot(folder, "continue")
	var visible: Dictionary = run.ui_state().get("potion", {})
	print("F037 read seq=",found.get("seq", -1)," recovered=",reader.recovered," summary=",summary.state,
		" continued=",opened," count=",visible.get("count", -1)," assigned=",visible.get("assigned"),
		" saved_potions=",found.get("potions", {})," recovery_notice=",Loot.caption("RECOVERED") in notices)
	check(opened and run._data == normal and visible.get("count") == 17 and visible.get("assigned") == false
		and Loot.caption("RECOVERED") in notices, "normal continue preserves full payload and announces bank recovery")
	check(run.act("assign_potion", {"assigned":true}), "new valid command replaces the incomplete bank")
	var repaired := normal.duplicate(true)
	repaired.seq = 15
	repaired.potions.assigned = true
	repaired.consumables.slots = ["hp_potion", "mp_potion", ""]
	var refreshed := Slot.new(folder)
	var restarted := refreshed.load_slot()
	print("F037 repaired seq=",restarted.get("seq",-1)," recovered=",refreshed.recovered,
		" retained_prior_sha=",FileAccess.get_sha256(store._path(healthy_bank)) == original[healthy_bank])
	check(restarted == repaired and not refreshed.recovered and FileAccess.get_sha256(store._path(healthy_bank)) == original[healthy_bank],
		"repaired latest bank reopens and older complete bank stays byte-identical")
	candidate.seq = 16
	check(_write_signed(store._path(0), candidate), "write first incomplete bank")
	candidate.seq = 17
	check(_write_signed(store._path(1), candidate), "write second incomplete bank")
	reader = Slot.new(folder)
	summary = reader.summary()
	opened = run.start_slot(folder, "continue")
	print("F037 both_missing state=",summary.state," unreadable=",reader.unreadable," continued=",opened)
	check(summary.state == "damaged" and reader.unreadable and not reader.recovered and not opened,
		"two incomplete banks are unreadable")
	run.free()

func _write_signed(path: String, payload: Dictionary) -> bool:
	var bytes := var_to_bytes(payload)
	var hash := HashingContext.new()
	hash.start(HashingContext.HASH_SHA256)
	hash.update(bytes)
	var file := FileAccess.open(path, FileAccess.WRITE)
	if not file:
		return false
	file.store_buffer("GH01".to_ascii_buffer() + hash.finish() + bytes)
	var ok := file.get_error() == OK
	file.close()
	return ok

func _fill_gear(data: Dictionary) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 63
	for i in Session.BAG_SIZE:
		data.bag.append(Loot.weapon(data.next_id, 0, 0, rng))
		data.next_id += 1

func _block_write() -> String:
	var slot = session._slot
	var obstruction: String = slot._path(1 - slot.active_bank) + ".tmp"
	check(DirAccess.make_dir_absolute(obstruction) == OK, "obstruct next save")
	return obstruction

func _test_loot() -> void:
	var prep: Dictionary = session._begin()
	var rng := RandomNumberGenerator.new()
	for seed_value in 1000:
		rng.seed = seed_value
		prep.potions.rng = rng.state
		if rng.randf() < 0.08:
			break
	prep.potions.count = Potions.CAPACITY
	check(session._commit(prep), "prepare controlled normal drop and full potion stack")
	var original: Dictionary = session._data.duplicate(true)
	var obstruction := _block_write()
	check(not session.record_kill(0, 0, "normal", "potion-1", Vector3.ZERO) and session._data == original,
		"failed kill preserves potion rng and drop list")
	check(DirAccess.remove_absolute(obstruction) == OK, "remove kill obstruction")
	check(session.record_kill(0, 0, "normal", "potion-1", Vector3.ZERO), "actual kill transaction creates controlled potion")
	var drops: Array = session.world_state(0,0).potion_drops
	check(drops.size() == 1 and session._data.potions.rng == rng.state, "drop has independent rng")
	if drops.is_empty():
		return
	var id: int = drops[0].id
	check(not session.record_kill(0,0,"normal","potion-1",Vector3.ZERO) and session.world_state(0,0).potion_drops == drops,
		"duplicate kill cannot reroll")
	check(not session.pickup(id) and session.world_state(0,0).potion_drops == drops, "full stack leaves ground potion")
	session.tick_potion_cooldown(Potions.COOLDOWN)
	check(session.act("drink_potion") and session.pickup(id) and session._data.potions.count == Potions.CAPACITY,
		"drinking frees one space and potion pickup bypasses full equipment bag")
	check(not session.pickup(id), "consumed ground ID does not duplicate")
	var boss_test: Dictionary = session._begin()
	boss_test.routes[0].phase = "mini"
	check(session._commit(boss_test), "set up real minor boss receipt")
	var boss_id: String = session.world_state(0,0).spawn_id
	check(session.record_kill(0,0,"mini",boss_id,Vector3.ZERO) and session.world_state(0,0).potion_drops.size() == 1,
		"minor boss guarantees potion")
	check(session.act("return"), "return preserves route drop")
	check(session.start_slot(temp.get_current_dir()) and session.world_state(0,0).potion_drops.size() == 1,
		"ground potion survives resume")
	service = "shop"
	check(not session.act("buy_potion", {"vendor":"shop"}) and session._data.potions.count == Potions.CAPACITY,
		"shop refuses a full potion stack")
	var invalid: Dictionary = session._begin()
	invalid.potions.count = Potions.CAPACITY + 1
	check(not session._slot.commit(invalid), "on-disk reader rejects oversized stack")
	invalid.potions.count = Potions.CAPACITY
	invalid.routes[0].potion_drops[0].id = invalid.bag[0].id
	check(not session._slot.commit(invalid), "on-disk reader rejects shared gear identity")

func _test_field_pickup() -> void:
	var world := Terrain.new()
	root.add_child(world)
	world.build(0)
	var prepared: Dictionary = session._begin()
	prepared.auto = false
	check(session._commit(prepared) and session.act("depart", {"region":0,"difficulty":0}),
		"travel back to the retained bottle with full gear")
	var director := Director.new()
	root.add_child(director)
	director.initialize(session, world, hero, 0, 0)
	var drops: Array = session.world_state(0, 0).potion_drops
	check(drops.size()==1, "field exposes the retained potion")
	if not drops.is_empty():
		var id: int = drops[0].id
		var bottle: Node3D = director.loot_nodes.get(id)
		check(bottle != null and bottle.has_meta("potion") and bottle.get_child_count() == 2,
			"physical world renders bottle, cap and label")
		if bottle:
			hero.global_position = bottle.global_position + Vector3.LEFT * 3.0
			for tick in 18:
				await physics_frame
			check(director.loot_nodes.has(id), "physical pickup requires proximity")
			hero.global_position = bottle.global_position
			for tick in 18:
				await physics_frame
			check(director.potion_full_toast_at > director.elapsed and director.loot_nodes.has(id),
				"physical pickup leaves bottle when potion stack is full")
			hero.hp = 20
			check(session.act("drink_potion"), "drink at the bottle to clear a potion slot")
			for tick in 18:
				await physics_frame
			check(not director.loot_nodes.has(id) and session._data.potions.count == Potions.CAPACITY,
				"nearby physics tick collects bottle immediately after freeing space")
			check(director.bag_full_toast_at > director.elapsed and session._data.bag.size() == Session.BAG_SIZE,
				"full equipment bag does not block the separate potion pickup")
	director.free()
	world.free()
	var boss: Dictionary = session._begin()
	boss.routes[0].phase = "boss"
	boss.routes[0].minis = 2
	check(session._commit(boss), "set up real field boss receipt")
	var boss_id: String = session.world_state(0, 0).spawn_id
	check(session.record_kill(0,0,"boss",boss_id,Vector3.ZERO) and session.world_state(0,0).potion_drops.size() == 1,
		"field boss guarantees potion")
