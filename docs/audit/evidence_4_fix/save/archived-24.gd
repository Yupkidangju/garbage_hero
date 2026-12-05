extends SceneTree

# 저장소의 감사 #4 작업물에서 당시에도 이관되지 않았던 뱅크만 읽는다.
const Session = preload("res://scripts/session.gd")
const Store = preload("res://scripts/slot_store.gd")
const Difficulty = preload("res://data/difficulty_rules.gd")

func _initialize() -> void:
	var source := OS.get_environment("GH_ARCHIVED_BANKS")
	var sandbox := DirAccess.create_temp("garbagehero-f037-archive")
	if source.is_empty() or not sandbox:
		quit(1)
		return
	var success := true
	for bank: int in 2:
		var bank_name := "slot-v4-%d.sav" % bank
		var from := source.path_join("v4-bank-%d" % bank).path_join(bank_name)
		var fingerprint := FileAccess.get_sha256(from)
		var into := sandbox.get_current_dir().path_join(str(bank))
		DirAccess.make_dir_recursive_absolute(into)
		var copy := into.path_join(bank_name)
		if fingerprint.is_empty() or DirAccess.copy_absolute(from, copy) != OK:
			quit(1)
			return
		var old_store := Store.new(into)
		var summary := old_store.summary()
		var old := old_store.load_slot()
		if old.is_empty() or old.has("potions") or old.routes.size() != Difficulty.LEGACY_ROUTE_COUNT:
			quit(1)
			return
		var run := Session.new()
		var opened := run.start_slot(into, "continue")
		var expanded: Dictionary = run._data.duplicate(true)
		var copied_state: bool = opened and (
			expanded.routes.slice(0, Difficulty.LEGACY_ROUTE_COUNT) == old.routes
			and expanded.coins == old.coins and expanded.bag == old.bag and expanded.chest == old.chest
			and expanded.gear_slots == old.gear_slots and expanded.progression == old.progression
			and expanded.rng == old.rng and expanded.cache_cycles == old.cache_cycles
			and expanded.quest_history == old.quest_history and expanded.normal_receipts == old.normal_receipts
		)
		var with_defaults: bool = opened and (
			expanded.routes.size() == Difficulty.ROUTE_COUNT
			and expanded.potions == {"count":0,"assigned":true,"rng":old.rng.loot ^ 0x51057EA}
			and expanded.active_route == -1 and expanded.seq == old.seq + 1
		)
		var preserved := fingerprint == FileAccess.get_sha256(from) and fingerprint == FileAccess.get_sha256(copy)
		var restarted := run.start_slot(into, "continue") and run._data == expanded
		print("F037 legacy bank=",bank," source_sha=",fingerprint," old_seq=",old.seq," old_route=",old.active_route,
			" summary=",summary.state," new_seq=",expanded.get("seq",-1)," job=",expanded.get("progression", {}).get("job",""),
			" defaults=",with_defaults," preserved_payload=",copied_state," both_sha_same=",preserved," restarted=",restarted)
		success = success and summary.state == "ready" and copied_state and with_defaults and preserved and restarted
		run.free()
	quit(0 if success else 1)
