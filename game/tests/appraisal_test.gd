extends SceneTree

const Session = preload("res://scripts/session.gd")
const Loot = preload("res://data/loot_rules.gd")
const SlotStore = preload("res://scripts/slot_store.gd")
const Equipment = preload("res://scripts/equipment.gd")

class FailedSave extends SlotStore:
	func commit(_data: Dictionary) -> bool:
		return false

var checks := 0
var failures := 0

func check(value: bool, label: String) -> bool:
	checks += 1
	if not value:
		failures += 1
		push_error(label)
	return value

func _initialize() -> void:
	var temp := DirAccess.create_temp("garbagehero-appraisal")
	var session := Session.new()
	if temp and check(session.start_slot(temp.get_current_dir()), "open isolated slot"):
		test_appraisal(session, temp.get_current_dir())
		if check(session.start_slot(temp.get_current_dir().path_join("trade")), "open isolated trade slot"):
			test_trade_capacity(session)
	else:
		failures += 1
	session.free()
	print("Appraisal tests: %d checks, %d failures." % [checks, failures])
	quit(1 if failures else 0)

func test_appraisal(session, folder: String) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 774
	var ids := []
	var originals := []
	for i in 3:
		var item: Dictionary = session._new_weapon(session._data, 34, 5, rng)
		session._data.bag.append(item)
		ids.append(item.id)
		originals.append(item.duplicate(true))
	check(session.act("auto", {"enabled":true}) and session.ui_state().bag.size() == 3,
		"unidentified legendary materials survive automatic synthesis")
	var view: Dictionary = session.ui_state().bag[0]
	check(view.appraisal_cost == 20 and view.design == -1 and not view.identified
		and not view.has("atk") and not view.has("effects") and not view.has("comparison")
		and view.weapon_type == "bow", "public view only identifies family and grade")
	check(not session.act("equip", {"id":ids[0]}), "equip refuses unappraised legendary")
	check(session.act("auto", {"enabled":false}) and not session.act("merge", {"ids":ids}),
		"manual synthesis refuses unappraised legendary")
	check(session.act("store", {"id":ids[0]}) and not session.ui_state().chest[0].identified
		and session.act("withdraw", {"id":ids[0]}), "chest round-trip keeps seal")
	check(not session.act("appraise", {"id":ids[0]}), "no remote appraisal")
	var location := {"id":"shop"}
	session.service_query = func(): return location
	check(not session.act("appraise", {"id":ids[0]}) and session._data.coins == 0, "insufficient funds")
	session._data.coins = 100
	check(session.act("auto", {"enabled":true}), "save prepared money and enable automatic synthesis")
	var before: Dictionary = session._data.duplicate(true)
	var store = session._slot
	session._slot = FailedSave.new(folder)
	check(not session.act("appraise", {"id":ids[0]}) and before == session._data, "write failure preserves coins and item")
	session._slot = store
	var streams: Dictionary = session._data.rng.duplicate(true)
	for id in ids:
		check(session.act("appraise", {"id":id}), "town appraiser unlocks item %s" % id)
	check(session._data.coins == 40 and not session.act("appraise", {"id":ids[0]})
		and session._data.coins == 40 and session._data.rng == streams, "one fee per item and no appraisal RNG")
	check(session.ui_state().bag.size() == 3, "third appraisal never immediately consumes its result")
	for i in ids.size():
		var actual: Dictionary = session._data.bag[session._find(session._data.bag, ids[i])]
		var expected: Dictionary = originals[i].duplicate()
		expected.identified = true
		check(actual == expected and not Loot.describe(actual).effect_text.is_empty(), "same rolled stats and effects after appraisal")
	check(session.start_slot(folder) and session._data.bag.size() == 3 and session._data.coins == 40,
		"saved appraisals survive reloading")
	check(session.act("auto", {"enabled":true}), "request another synthesis")
	var mythic: Dictionary = session.ui_state().bag[0]
	check(mythic.grade == 6 and not mythic.identified and mythic.appraisal_cost == 40
		and not session.ui_state().last_merge.has("atk_delta"), "mythic fusion result is masked including comparison")
	check(session.act("depart", {"region":0, "difficulty":0}), "enter field")
	check(not session.act("appraise", {"id":mythic.id}), "town service cannot appraise during expedition")
	location.assign({"id":"field_merchant", "route":1})
	check(not session.act("appraise", {"id":mythic.id}), "merchant must belong to current route")
	location.route = 0
	check(session.act("appraise", {"id":mythic.id}) and session._data.coins == 0
		and session.act("equip", {"id":mythic.id}), "field merchant unlocks mythic and it can be used")
	var old: Dictionary = originals[0].duplicate()
	old.erase("identified")
	check(Loot.describe(old).identified and Loot.describe(old).atk == old.atk, "old saved legendary is already usable")

func test_trade_capacity(session) -> void:
	session.service_query = func(): return {"id":"chest"}
	var rng := RandomNumberGenerator.new()
	rng.seed = 1024
	var state: Dictionary = session._begin()
	for design in range(1,27):
		state.bag.append(session._new_weapon(state,design,0,rng))
	for grade in [3,3,4,4]:
		state.bag.append(session._new_weapon(state,0,grade,rng))
	var incoming: Dictionary = session._new_weapon(state,0,3,rng)
	state.chest.append(incoming)
	check(session._commit(state), "save 30 slots with two possible cascade stages")
	var before: Dictionary = session._data.duplicate(true)
	var chest_item: Dictionary = session.ui_state().chest[0]
	check(Equipment.can_receive(session.ui_state().bag,true,chest_item) and not Equipment.can_receive(state.bag,false,incoming),
		"only automatic mode admits the incoming third material into 30 slots")
	check(before == session._data and session.act("withdraw",{"id":incoming.id})
		and session._data.bag.size()==27 and session._data.chest.is_empty(),
		"withdrawal completes both cascade stages without probe side effects")
	var final_item: Dictionary = session._data.bag.back()
	check(final_item.grade==5 and not Loot.is_identified(final_item), "cascade stops at a newly unappraised legendary")
	var data: Dictionary = session._begin()
	data.bag.clear()
	data.chest.clear()
	for design in range(1,29):
		data.bag.append(session._new_weapon(data,design,0,rng))
	for i in 2:
		var material: Dictionary = session._new_weapon(data,0,5,rng)
		material.identified = true
		data.bag.append(material)
	var third: Dictionary = session._new_weapon(data,0,5,rng)
	data.chest.append(third)
	check(session._commit(data), "save twin identified legendary materials")
	var offer := Loot.design_view(0,5)
	check(not Equipment.can_receive(session.ui_state().bag,true,offer),
		"future purchases use their generated appraisal state")
	var copy: Dictionary = session._data.duplicate(true)
	check(not Equipment.can_receive(session.ui_state().bag,true,session.ui_state().chest[0])
		and not session.act("withdraw",{"id":third.id}) and session._data == copy,
		"unappraised incoming third cannot pay for its own space")
	data = session._begin()
	data.chest[0].identified = true
	data.chest[0].locked = true
	check(session._commit(data), "save protected identified incoming material")
	copy = session._data.duplicate(true)
	check(not Equipment.can_receive(session.ui_state().bag,true,session.ui_state().chest[0])
		and not session.act("withdraw",{"id":third.id}) and session._data == copy,
		"protected incoming third cannot pay for its own space")
	data = session._begin()
	data.bag.pop_front()
	data.auto = false
	check(session._commit(data) and Equipment.can_receive(session.ui_state().bag,false,session.ui_state().chest[0])
		and session.act("withdraw",{"id":third.id}) and session._data.bag.size()==30,
		"one free slot accepts the protected item in manual mode")
