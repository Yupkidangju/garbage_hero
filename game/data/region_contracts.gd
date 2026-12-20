extends RefCounted

const Layout = preload("res://scripts/world/field_layout.gd")
const Monsters = preload("res://data/monsters.gd")
const TEXT: Translation = preload("res://data/quests_ko.tres")
const HUD_TEXT: Translation = preload("res://data/hud_ko.tres")
const MAP_TEXT: Translation = preload("res://data/map_ko.tres")
const KINDS := ["species", "district", "patrol"]
const TARGETS := {"species":3, "district":5, "patrol":2}
const FIRST_ID := 24

static func initialize(data: Dictionary) -> void:
	if data.has("repeat_quests"):
		return
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	data.quest_rng = rng.state
	data.repeat_quests = []
	for region in Layout.TITLES.size():
		data.repeat_quests.append(_draw(data, region, 0, ""))

static func _draw(data: Dictionary, region: int, generation: int, previous: String) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.state = data.quest_rng
	var kinds := KINDS.duplicate()
	kinds.erase(previous)
	var kind: String = kinds[rng.randi_range(0, kinds.size() - 1)]
	var limit: int = Monsters.NORMAL[region].size() if kind == "species" else (Layout.DISTRICT_COUNT if kind == "district" else Layout.TITLES[region].size())
	var subject := rng.randi_range(0, limit - 1)
	var second := -1
	if kind == "patrol":
		second = (subject + rng.randi_range(1, limit - 1)) % limit
	data.quest_rng = rng.state
	return {"id":FIRST_ID + generation * Layout.TITLES.size() + region, "kind":kind, "subject":subject,
		"second":second, "accepted":false, "progress":0, "visited":0}

static func valid(data: Dictionary) -> bool:
	if not data.get("quest_rng") is int or not data.get("repeat_quests") is Array or data.repeat_quests.size() != Layout.TITLES.size():
		return false
	for region in Layout.TITLES.size():
		var q: Variant = data.repeat_quests[region]
		if not q is Dictionary or not q.get("id") is int or q.id < FIRST_ID or (q.id - FIRST_ID) % Layout.TITLES.size() != region:
			return false
		if not q.get("kind") in KINDS or not q.get("accepted") is bool or not q.get("progress") is int:
			return false
		if q.progress < 0 or q.progress > TARGETS[q.kind] or (not q.accepted and q.progress != 0):
			return false
		if not q.get("subject") is int or not q.get("second") is int or not q.get("visited") is int:
			return false
		var limit: int = Monsters.NORMAL[region].size() if q.kind == "species" else (Layout.DISTRICT_COUNT if q.kind == "district" else Layout.TITLES[region].size())
		if q.subject < 0 or q.subject >= limit:
			return false
		if q.kind == "patrol":
			if q.second < 0 or q.second >= limit or q.second == q.subject or q.visited < 0 or q.visited > 3:
				return false
			if q.progress != (q.visited & 1) + ((q.visited >> 1) & 1):
				return false
		elif q.second != -1 or q.visited != 0:
			return false
	return true

static func view(data: Dictionary, region: int) -> Dictionary:
	var q: Dictionary = data.repeat_quests[region]
	var target: int = TARGETS[q.kind]
	var description := ""
	match q.kind:
		"species":
			var species_name := Monsters.NAMES.get_message(Monsters.display_key(region, "normal", q.subject))
			description = TEXT.get_message("repeat_species_goal") % [species_name, target]
		"district":
			var district := MAP_TEXT.get_message("district_%d_%d" % [region, q.subject])
			description = TEXT.get_message("repeat_district_goal") % [district, target]
		"patrol":
			var first := MAP_TEXT.get_message("landmark_" + str(Layout.TITLES[region][q.subject]))
			var second := MAP_TEXT.get_message("landmark_" + str(Layout.TITLES[region][q.second]))
			description = TEXT.get_message("repeat_patrol_goal") % [first, second]
	return {"id":q.id, "region":region, "repeatable":true,
		"name":TEXT.get_message("repeat_" + str(q.kind) + "_name") % HUD_TEXT.get_message("region%d" % region),
		"description":description, "target":target, "progress":q.progress, "accepted":q.accepted,
		"eligible":q.accepted and q.progress == target, "claimed":false, "prerequisite":"", "reward":_reward(region)}

static func _reward(region: int) -> int:
	return 8 + region * 2

static func accept(data: Dictionary, id: int) -> bool:
	var q: Dictionary = data.repeat_quests[(id - FIRST_ID) % Layout.TITLES.size()]
	if q.id != id or q.accepted:
		return false
	q.accepted = true
	return true

static func claim(data: Dictionary, id: int) -> bool:
	var region := (id - FIRST_ID) % Layout.TITLES.size()
	var q: Dictionary = data.repeat_quests[region]
	if q.id != id or not q.accepted or q.progress != TARGETS[q.kind]:
		return false
	data.coins += _reward(region)
	var generation := floori(float(id - FIRST_ID) / Layout.TITLES.size()) + 1
	data.repeat_quests[region] = _draw(data, region, generation, q.kind)
	return true

static func kill(data: Dictionary, region: int, species: int, district: String) -> void:
	var q: Dictionary = data.repeat_quests[region]
	if not q.accepted or q.progress >= TARGETS[q.kind]:
		return
	if (q.kind == "species" and q.subject == species) or (q.kind == "district" and district == "%d:district_%d" % [region, q.subject]):
		q.progress += 1

static func patrol(data: Dictionary, region: int, landmark: String) -> bool:
	var q: Dictionary = data.repeat_quests[region]
	if not q.accepted or q.kind != "patrol":
		return false
	var index: int = Layout.TITLES[region].find(landmark.get_slice(":", 1))
	var bit := 1 if index == q.subject else (2 if index == q.second else 0)
	if bit == 0 or (q.visited & bit) != 0:
		return false
	q.visited |= bit
	q.progress += 1
	return true
