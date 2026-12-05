extends SceneTree

# v0.3.0 프로젝트에서만 실행한다. 실제 경험치·투자·습득·슬롯 작성기를 사용한다.
const OldSession = preload("res://scripts/session.gd")
const OldGrowth = preload("res://data/progression.gd")
const OldStore = preload("res://scripts/slot_store.gd")

func _initialize() -> void:
	var base := OS.get_environment("GH_LEGACY_OUTPUT")
	var session := OldSession.new()
	for level: int in [999, 1000]:
		var data: Dictionary = session._new_slot()
		data.rng = {"loot":103, "merge":207, "shop":311}
		var p: Dictionary = data.progression
		var grants := 0
		while p.level < level:
			if level - p.level < 4:
				OldGrowth.gain(p, 1, "normal")
			else:
				OldGrowth.gain(p, 70, "boss")
			grants += 1
		OldGrowth.gain(p, 1, "normal")
		for i in 12:
			OldGrowth.allocate(p, ["strength", "agility", "vitality"][i % 3])
		OldGrowth.learn(p, "volley")
		OldGrowth.learn(p, "volley")
		OldGrowth.equip(p, 2, "volley")
		var writer := OldStore.new(base.path_join(str(level)))
		data.seq = 18
		var ok: bool = p.level == level and p.xp == 9 and OldGrowth.valid(p) and writer.commit(data) and writer.load_slot() == data
		data.seq += 1
		OldGrowth.allocate(p, "strength")
		ok = ok and writer.commit(data) and writer.load_slot() == data
		print("v0.3.0 level=%d xp=%d grants=%d attributes=%s ranks=%s loadout=%s both_banks_round_trip=%s" % [p.level, p.xp, grants, p.attributes, p.ranks, p.loadout, ok])
		if not ok:
			session.free()
			quit(1)
			return
	session.free()
	quit()
