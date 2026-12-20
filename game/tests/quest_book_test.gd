extends SceneTree

const Book = preload("res://data/quest_book.gd")
const Layout = preload("res://scripts/world/field_layout.gd")
const Session = preload("res://scripts/session.gd")
var failures := 0
var checks := 0

func check(condition: bool, label: String) -> bool:
	checks += 1
	if not condition:
		failures += 1
		push_error(label)
	return condition

func _initialize() -> void:
	var data := {"coins":0, "claimed":[false,false,false,true,false,false,false],
		"first_merge":false, "routes":[], "progression":{"level":1,"ranks":{"hook":1}}}
	for i in 24:
		data.routes.append({"cleared":false})
	data.routes[18].cleared = true
	Book.initialize(data)
	var entries := Book.views(data)
	check(entries.size() == Book.COUNT + 6 and data.claimed.size() == Book.COUNT, "24 fixed and 6 regional repeat postings")
	check(entries[3].claimed and not entries[4].claimed, "preserve legacy claim identity")
	check(entries[1].progress == 0 and not entries[1].eligible and not entries[1].prerequisite.is_empty(), "unaccepted quest has no active progress")
	for entry: Dictionary in entries:
		check(not entry.name.is_empty() and not entry.description.is_empty() and entry.target > 0, "localized objective %d" % entry.id)
	check(not Book.claim(data, -1) and not Book.claim(data, entries.size()) and not Book.claim(data, 1), "invalid or locked claim does not pay")
	data.first_merge = true
	check(not Book.claim(data, 0) and Book.accept(data, 0) and Book.claim(data, 0) and data.coins == 12, "first merge reward requires acceptance")
	check(Book.accept(data, 1) and Book.views(data)[1].progress == 1 and Book.claim(data, 1) and data.coins == 32 and not Book.claim(data, 1), "prior boss clear counted only after acceptance")
	for id in range(7,Book.COUNT):
		if id != 9:
			check(Book.accept(data,id), "accept optional quest %d" % id)
	data.progression.level = 3
	data.progression.ranks.hook = 3
	data.progression.ranks.spin = 1
	entries = Book.views(data)
	check(entries[7].progress == 3 and entries[7].eligible, "level milestone")
	check(not entries[8].eligible, "automatic spin award does not count as tree-exclusive training")
	check(entries[9].progress == 0 and not entries[9].eligible and not entries[9].prerequisite.is_empty(), "mastery remains unaccepted before prerequisite")
	data.progression.ranks.volley = 1
	check(Book.claim(data, 8) and Book.accept(data, 9) and Book.claim(data, 9), "training claim unlocks earlier mastery")
	Book.record_equip(data, "weapon", "spear")
	Book.record_equip(data, "shield", "")
	check(not Book.views(data)[10].eligible and Book.views(data)[11].progress == 0, "shield and melee do not count toward equipment objectives")
	Book.record_equip(data, "weapon", "bow")
	Book.record_equip(data, "weapon", "sword")
	Book.record_equip(data, "boots", "")
	Book.record_equip(data, "boots", "")
	Book.record_equip(data, "helmet", "")
	check(Book.views(data)[10].eligible and Book.views(data)[11].progress == 2, "swapping weapon preserves history and duplicate fitting counts once")
	Book.record_equip(data, "armor", "")
	check(Book.views(data)[11].eligible, "all three armor slots tried")
	check(not Book.record_landmark(data, -1, "gate") and not Book.record_landmark(data, 6, "gate") and not Book.record_landmark(data, 0, ""), "reject invalid exploration events")
	check(not Book.record_landmark(data, 0, "0:fake") and not Book.record_landmark(data, 1, "0:mill"), "unknown and cross-region identifiers rejected")
	for region in 6:
		var first := "%d:%s" % [region, Layout.TITLES[region][0]]
		check(Book.record_landmark(data, region, first), "first discovery")
		check(not Book.record_landmark(data, region, first), "revisit has no effect")
		check(Book.views(data)[12 + region].progress == 1, "region-specific progress")
		check(Book.record_landmark(data, region, "%d:%s" % [region, Layout.TITLES[region][1]]), "second discovery")
		check(Book.views(data)[12 + region].eligible, "regional survey complete")
	check(Book.claim(data, 12), "first regional reward")
	var loaded: Dictionary = bytes_to_var(var_to_bytes(data))
	Book.initialize(loaded)
	check(loaded == data and not Book.claim(loaded, 12), "history and claimed rewards survive reload")
	check(Book.views(loaded)[10].eligible and Book.views(loaded)[17].progress == 2, "completed optional objectives persist")
	check(Book.valid_history(loaded.quest_history), "valid completed history")
	for invalid in [null, {}, {"ranged":1,"armor_slots":{},"landmarks":{}},
			{"ranged":false,"armor_slots":{"weapon":true},"landmarks":{}},
			{"ranged":false,"armor_slots":{"armor":false},"landmarks":{}},
			{"ranged":false,"armor_slots":{},"landmarks":{"00":{"0:mill":true}}},
			{"ranged":false,"armor_slots":{},"landmarks":{"1":{"0:mill":true}}},
			{"ranged":false,"armor_slots":{},"landmarks":{"0":{"0:mill":false}}}]:
		check(not Book.valid_history(invalid), "reject malformed history: %s" % str(invalid))
	_session_quest_loop()
	_repeat_loop(data)
	_saved_repeat()
	_v060_outer_regression(data)
	print("Quest book: %d checks, %d failures." % [checks, failures])
	quit(1 if failures else 0)


func _v060_outer_regression(data: Dictionary) -> void:
	# v0.6.0 외곽 소지역(5..6) 및 신규 랜드마크(patrol 4..5)·신규 보물함(outpost/shrine) 호환 확인
	var copy: Dictionary = data.duplicate(true)
	copy.repeat_quests[0] = {"id": 90, "kind": "district", "subject": 5, "second": -1, "accepted": true, "progress": 0, "visited": 0}
	Book.Repeat.kill(copy, 0, 0, "0:district_5")
	check(copy.repeat_quests[0].progress == 1, "repeat district quest accepts district_5")
	copy.repeat_quests[0] = {"id": 91, "kind": "district", "subject": 6, "second": -1, "accepted": true, "progress": 0, "visited": 0}
	Book.Repeat.kill(copy, 0, 0, "0:district_6")
	check(copy.repeat_quests[0].progress == 1, "repeat district quest accepts district_6")
	copy.repeat_quests[0] = {"id": 92, "kind": "patrol", "subject": 4, "second": 5, "accepted": true, "progress": 0, "visited": 0}
	check(Book.Repeat.patrol(copy, 0, "0:%s" % Layout.TITLES[0][4]) and Book.Repeat.patrol(copy, 0, "0:%s" % Layout.TITLES[0][5]), "repeat patrol accepts outer landmarks 4 and 5")
	check(Book.valid_landmark(0, "0:lumber_camp") and Book.valid_landmark(0, "0:moss_watch"), "new outer landmarks valid for quest history")

func _session_quest_loop() -> void:
	var folder := DirAccess.create_temp("garbagehero-quest")
	var session := Session.new()
	if not check(session.start_slot(folder.get_current_dir()), "start real slot for optional quests"):
		session.free()
		return
	check(not session.act("accept_quest", {"quest":12}), "acceptance requires speaking to the elder")
	session.service_query = func(): return {"id":"elder"}
	check(session.act("accept_quest", {"quest":12}), "accept before field survey")
	check(session.act("depart", {"region":0,"difficulty":0}), "depart for quest survey")
	var marks := Layout.new(0).landmarks
	check(session.discover(0, 0, marks[0].id) and session.discover(0, 0, marks[0].id), "discovery and idempotent revisit")
	check(not session.discover(1, 0, marks[0].id) and not session.discover(0, 0, "0:fake"), "reject invalid survey transactions")
	check(session.ui_state().quests[12].progress == 1, "duplicate discovery earns no survey credit")
	check(session.discover(0, 0, marks[1].id), "complete regional survey")
	check(not session.act("claim", {"quest":12}), "elder pays in village only")
	for cycle in 2:
		for count in 12:
			check(session.record_kill(0, 0, "normal", "quest-%d" % (12 * cycle + count), Vector3.ZERO), "earn field experience")
		var mini_id: String = session.world_state(0, 0).spawn_id
		check(session.record_kill(0, 0, "mini", mini_id, Vector3.ZERO), "earn miniboss experience")
	check(session.act("return"), "visit elder after survey")
	check(session.act("learn_skill", {"skill":"hook"}) and session.act("learn_skill", {"skill":"hook"}), "upgrade starter to rank three")
	check(not session.act("claim", {"quest":9}), "mastery waits for training claim")
	check(session.act("learn_skill", {"skill":"volley"}), "learn a tree-exclusive skill")
	var before: int = session.ui_state().coins
	var reward := 0
	for id in [7, 8, 9, 12]:
		reward += int(session.ui_state().quests[id].reward)
		if id != 12:
			check(session.act("accept_quest", {"quest":id}), "accept achieved fixed milestone")
		check(session.act("claim", {"quest":id}), "claim earned milestone %d" % id)
	for id in [10, 11]:
		check(session.act("accept_quest", {"quest":id}), "accept equipment milestone")
	check(session.ui_state().coins == before + reward, "elder pays displayed rewards")
	session.service_query = func(): return {"id":"shop"}
	for offer: Dictionary in session.ui_state().offers.shop:
		if offer.weapon_type != "bow" and offer.slot not in Book.ARMOR_SLOTS:
			continue
		if not check(session.act("buy", {"vendor":"shop","design":offer.design}), "buy quest gear"):
			continue
		var bought: Dictionary = session.ui_state().bag.back()
		check(session.act("equip", {"id":bought.id}) and session.act("unequip", {"id":bought.id}), "record equipment tried, then stowed")
	session.free()
	session = Session.new()
	check(session.start_slot(folder.get_current_dir()), "resume quest slot")
	session.service_query = func(): return {"id":"elder"}
	before = session.ui_state().coins
	check(not session.act("claim", {"quest":12}) and before == session.ui_state().coins, "restart cannot pay survey twice")
	var bank := 1 if session._slot.active_bank == 0 else 0
	var blocked: String = session._slot._path(bank) + ".tmp"
	check(DirAccess.make_dir_absolute(blocked) == OK, "block next staged save")
	check(not session.act("claim", {"quest":10}) and before == session.ui_state().coins and not session.ui_state().quests[10].claimed, "failed reward save rolls back money and claim")
	check(DirAccess.remove_absolute(blocked) == OK, "restore save writes")
	check(session.act("claim", {"quest":10}) and session.act("claim", {"quest":11}), "elder remembers stowed weapon and armor on restart")
	var total_after_all: int = session.ui_state().coins
	var damaged: Dictionary = session._data.duplicate(true)
	damaged.quest_history.armor_slots = {"unknown":true}
	var bytes := var_to_bytes(damaged)
	var file := FileAccess.open(session._slot._path(session._slot.active_bank), FileAccess.WRITE)
	file.store_buffer(session._slot.MAGIC.to_ascii_buffer())
	file.store_buffer(session._slot._digest(bytes))
	file.store_buffer(bytes)
	file.close()
	session.free()
	session = Session.new()
	check(session.start_slot(folder.get_current_dir()) and session._slot.recovered, "fall back after checksum-valid quest history corruption")
	session.service_query = func(): return {"id":"elder"}
	check(session.ui_state().quests[10].claimed and not session.ui_state().quests[11].claimed, "restore exact previous quest claims")
	check(session.act("claim", {"quest":11}) and session.ui_state().coins == total_after_all, "recovered bank can earn the same final total")
	session.free()

func _repeat_loop(data: Dictionary) -> void:
	# 기존 이정표를 이미 방문한 세이브에서 새 순찰을 수락한다.
	var old_rng: int = data.quest_rng
	for kind: String in Book.Repeat.KINDS:
		var q := {"id":24, "kind":kind, "subject":0, "second":1 if kind == "patrol" else -1,
			"accepted":false, "progress":0, "visited":0}
		data.repeat_quests[0] = q
		Book.Repeat.kill(data,0,0,"0:district_0")
		check(not Book.Repeat.patrol(data,0,"0:mill") and q.progress == 0, "prior events do not count for " + kind)
		check(Book.accept(data,24) and not Book.accept(data,24), "accept repeat once")
		Book.Repeat.kill(data,1,0,"0:district_0")
		Book.Repeat.kill(data,0,1,"0:district_1")
		check(q.progress == 0, "wrong region and target do not count")
		if kind == "patrol":
			check(Book.Repeat.patrol(data,0,"0:mill") and not Book.Repeat.patrol(data,0,"0:mill"), "patrol counts a prior landmark once")
			check(Book.Repeat.patrol(data,0,"0:mushrooms"), "second distinct patrol stop")
		else:
			for i in Book.Repeat.TARGETS[kind]:
				Book.Repeat.kill(data,0,0,"0:district_0")
		var resume: Dictionary = bytes_to_var(var_to_bytes(data))
		check(Book.valid_save(resume) and Book.views(resume)[24].eligible, "persist active offer and its exact progress")
		var before: int = resume.coins
		check(Book.claim(resume,24) and not Book.claim(resume,24) and resume.coins == before + 8, "pay once for an instance")
		var replacement: Dictionary = resume.repeat_quests[0]
		check(replacement.id == 30 and replacement.kind != kind and not replacement.accepted, "replace with a different unaccepted contract")
		check(not Book.accept(resume,24) and Book.valid_save(resume), "reject replay using old offer id")
		resume.repeat_quests[0].progress = 99
		check(not Book.valid_save(resume), "reject malformed saved repeating objective")
	check(data.quest_rng == old_rng, "progress and UI reads never reroll the board")

func _saved_repeat() -> void:
	var folder := DirAccess.create_temp("garbagehero-repeat")
	var session := Session.new()
	if not check(session.start_slot(folder.get_current_dir()), "start repeat quest save"):
		session.free()
		return
	session.service_query = func(): return {"id":"elder"}
	var q: Dictionary = session._data.repeat_quests[0].duplicate(true)
	var label := str(q.kind)
	var target: int = Book.Repeat.TARGETS[label]
	check(session.act("accept_quest", {"quest":q.id}) and session.act("depart", {"region":0,"difficulty":0}), "accept repeat and depart")
	for i in target:
		if label == "patrol":
			var key := "0:%s" % Layout.TITLES[0][q.subject if i == 0 else q.second]
			check(session.discover(0,0,key) and session.discover(0,0,key), "patrol repeat visit")
		else:
			var context := {"species":q.subject, "kill_district":"0:district_%d"%q.subject}
			check(session.record_kill(0,0,"normal","repeat-%d"%i,Vector3.ZERO,context), "valid kill counts")
			check(not session.record_kill(0,0,"normal","repeat-%d"%i,Vector3.ZERO,context), "duplicate kill rejected")
		check(session.ui_state().quests[24].progress == i + 1, "save accepted event just once")
	session.free()
	session = Session.new()
	check(session.start_slot(folder.get_current_dir()) and session.ui_state().quests[24].eligible, "eligible repeat survives return on reload")
	session.service_query = func(): return {"id":"elder"}
	var before: Dictionary = session._data.duplicate(true)
	var blocked: String = session._slot._path(1-session._slot.active_bank) + ".tmp"
	check(DirAccess.make_dir_absolute(blocked) == OK, "block repeat payout save")
	check(not session.act("claim", {"quest":q.id}) and before == session._data, "failed repeat transaction preserves progress, RNG and money")
	check(DirAccess.remove_absolute(blocked) == OK, "unblock repeat payout")
	check(session.act("claim", {"quest":q.id}) and session._data.coins == before.coins + 8 and not session.act("claim", {"quest":q.id}), "retry repeat payout once")
	var replacement: Dictionary = session._data.repeat_quests[0].duplicate(true)
	session.free()
	session = Session.new()
	check(session.start_slot(folder.get_current_dir()) and session._data.repeat_quests[0] == replacement and replacement.kind != q.kind, "new posting persists without reroll")
	session.free()
