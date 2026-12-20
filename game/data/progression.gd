extends RefCounted

const TEXT: Translation = preload("res://data/progression_ko.tres")
const Difficulty = preload("res://data/difficulty_rules.gd")
const ATTRIBUTES := ["strength", "vitality", "agility", "intelligence"]
const LEGACY_SHARED_IDS := ["hook", "spin", "slam", "volley", "nova", "rush"]
const JOB_SKILLS := {"warrior": "brace", "mage": "ember", "archer": "piercing_arrow"}
const JOB_TREES := {
	"warrior": {
		"brace": {"level": 1, "prerequisite": "", "starter": true, "col": 0, "row": 0},
		"iron_cleave": {"level": 4, "prerequisite": "brace", "starter": false, "col": 1, "row": 0},
		"fortress_roar": {"level": 8, "prerequisite": "iron_cleave", "starter": false, "col": 2, "row": 0},
	},
	"mage": {
		"ember": {"level": 1, "prerequisite": "", "starter": true, "col": 0, "row": 0},
		"glacial_lance": {"level": 4, "prerequisite": "ember", "starter": false, "col": 1, "row": 0},
		"arcane_tempest": {"level": 8, "prerequisite": "glacial_lance", "starter": false, "col": 2, "row": 0},
	},
	"archer": {
		"piercing_arrow": {"level": 1, "prerequisite": "", "starter": true, "col": 0, "row": 0},
		"viper_shot": {"level": 4, "prerequisite": "piercing_arrow", "starter": false, "col": 1, "row": 0},
		"rain_of_scrap": {"level": 8, "prerequisite": "viper_shot", "starter": false, "col": 2, "row": 0},
	},
}
const SKILLS := {
	"hook": {"level": 1, "prerequisite": "", "col": 0, "row": 0},
	"spin": {"level": 2, "prerequisite": "hook", "col": 1, "row": 0},
	"slam": {"level": 4, "prerequisite": "spin", "col": 2, "row": 0},
	"shock_stomp": {"level": 6, "prerequisite": "slam", "col": 3, "row": 0},
	"ignite_slash": {"level": 3, "prerequisite": "hook", "col": 0, "row": 1},
	"volley": {"level": 2, "prerequisite": "hook", "col": 1, "row": 1},
	"rush": {"level": 5, "prerequisite": "spin", "col": 2, "row": 1},
	"war_cry": {"level": 7, "prerequisite": "shock_stomp", "col": 3, "row": 1},
	"venom_dart": {"level": 3, "prerequisite": "volley", "col": 0, "row": 2},
	"nova": {"level": 4, "prerequisite": "volley", "col": 1, "row": 2},
	"frost_wave": {"level": 3, "prerequisite": "volley", "col": 2, "row": 2},
	"aegis_ward": {"level": 5, "prerequisite": "rush", "col": 3, "row": 2},
}
const LEGACY_SLOTS := {"spin": 1, "slam": 2}
const SLOT_COUNT := 4
const MAX_RANK := 5
const MAX_LEVEL := 70
const INT64_MAX := 9223372036854775807
const XP_MULTIPLIERS := {"normal": 1, "mini": 5, "boss": 12}


static func shared_skill_ids() -> Array[String]:
	var out: Array[String] = []
	for id: String in SKILLS:
		out.append(id)
	return out


static func job_skill_ids(job: String) -> Array[String]:
	var out: Array[String] = []
	if not JOB_TREES.has(job):
		return out
	var tree: Dictionary = JOB_TREES[job]
	for id: String in tree:
		out.append(id)
	return out


static func all_skill_ids() -> Array[String]:
	var out := shared_skill_ids()
	for job: String in ["warrior", "mage", "archer"]:
		out.append_array(job_skill_ids(job))
	return out


static func is_job_skill(id: String) -> bool:
	for job: String in JOB_TREES:
		if (JOB_TREES[job] as Dictionary).has(id):
			return true
	return false


static func skill_def(id: String, job: String = "") -> Dictionary:
	if SKILLS.has(id):
		return SKILLS[id]
	if JOB_TREES.has(job) and (JOB_TREES[job] as Dictionary).has(id):
		return (JOB_TREES[job] as Dictionary)[id]
	for j: String in JOB_TREES:
		if (JOB_TREES[j] as Dictionary).has(id):
			return (JOB_TREES[j] as Dictionary)[id]
	return {}


static func _active_rule(p: Dictionary, skill: String) -> Dictionary:
	if SKILLS.has(skill):
		return SKILLS[skill]
	var job := str(p.get("job", ""))
	if JOB_TREES.has(job) and (JOB_TREES[job] as Dictionary).has(skill):
		return (JOB_TREES[job] as Dictionary)[skill]
	return {}


static func rank_of(p: Dictionary, skill: String) -> int:
	return int(p.get("ranks", {}).get(skill, 0))


static func fresh(job: String = "warrior") -> Dictionary:
	var ranks := {}
	for id: String in SKILLS:
		ranks[id] = 1 if id == "hook" else 0
	var p := {
		"level": 1, "xp": 0, "stat_points": 0, "skill_points": 0,
		"attributes": {"strength": 0, "vitality": 0, "agility": 0},
		"ranks": ranks, "loadout": ["hook", "", "", ""], "grants": []
	}
	migrate_class(p, job)
	migrate_v5(p)
	p.loadout[1] = JOB_SKILLS[job]
	return p


static func migrate_class(p: Dictionary, job: String) -> void:
	p.job = job
	p.attributes.intelligence = int(p.attributes.get("intelligence", 0))
	for j: String in JOB_TREES:
		for skill: String in (JOB_TREES[j] as Dictionary):
			if j != job:
				p.ranks.erase(skill)
	p.ranks[JOB_SKILLS[job]] = maxi(1, int(p.ranks.get(JOB_SKILLS[job], 0)))


static func migrate_v5(p: Dictionary) -> void:
	var job := str(p.get("job", "warrior"))
	if not JOB_TREES.has(job):
		job = "warrior"
		p.job = job
	if not p.has("attributes"):
		p.attributes = {"strength": 0, "vitality": 0, "agility": 0, "intelligence": 0}
	p.attributes.intelligence = int(p.attributes.get("intelligence", 0))
	if not p.has("ranks"):
		p.ranks = {}
	for id: String in SKILLS:
		if not p.ranks.has(id):
			p.ranks[id] = 1 if id == "hook" else 0
	for j: String in JOB_TREES:
		var tree: Dictionary = JOB_TREES[j]
		for id: String in tree:
			if j == job:
				if bool(tree[id].starter):
					p.ranks[id] = maxi(1, int(p.ranks.get(id, 0)))
				elif not p.ranks.has(id):
					p.ranks[id] = 0
			else:
				p.ranks.erase(id)
	if not p.has("loadout") or not (p.loadout is Array):
		p.loadout = ["hook", JOB_SKILLS[job], "", ""]
	while p.loadout.size() < SLOT_COUNT:
		p.loadout.append("")
	if p.loadout.size() > SLOT_COUNT:
		p.loadout.resize(SLOT_COUNT)


static func from_legacy(first_merge: bool, forest_clear: bool) -> Dictionary:
	var p := fresh()
	p.loadout[1] = ""
	if first_merge:
		grant_legacy(p, "spin")
	if forest_clear:
		grant_legacy(p, "slam")
	return p


static func _xp_next(level: int) -> int:
	var n := float(maxi(0, level - 1))
	var threshold := 30.0 + 15.0 * n + 0.8 * n * n
	return INT64_MAX if threshold >= float(INT64_MAX) else roundi(threshold)


static func gain(p: Dictionary, field_level: int, kind: String, difficulty: int = 0, extra_xp_mult: float = 1.0) -> int:
	if not XP_MULTIPLIERS.has(kind) or field_level < 1 or field_level > 70 or not Difficulty.valid_rank(difficulty):
		return 0
	if p.level >= MAX_LEVEL:
		p.xp = 0
		return 0
	var old_level: int = p.level
	p.xp += roundi((6 + 2 * (field_level - 1)) * XP_MULTIPLIERS[kind] * Difficulty.XP_MULTIPLIERS[difficulty] * maxf(0.0, extra_xp_mult))
	while p.level < MAX_LEVEL and p.xp >= _xp_next(p.level):
		p.xp -= _xp_next(p.level)
		p.level += 1
	if p.level >= MAX_LEVEL:
		p.xp = 0
	var gained: int = p.level - old_level
	p.stat_points += 3 * gained
	p.skill_points += gained
	return gained


static func allocate(p: Dictionary, stat: String) -> bool:
	if stat not in ATTRIBUTES or p.stat_points < 1:
		return false
	p.stat_points -= 1
	p.attributes[stat] += 1
	return true


static func _can_learn(p: Dictionary, skill: String) -> bool:
	var rule := _active_rule(p, skill)
	if rule.is_empty() or p.skill_points < 1:
		return false
	var rank: int = int(p.ranks.get(skill, 0))
	var prereq := str(rule.prerequisite)
	return rank < MAX_RANK and int(p.level) >= int(rule.level) + rank and (
		prereq == "" or int(p.ranks.get(prereq, 0)) > 0)


static func learn(p: Dictionary, skill: String) -> bool:
	if not _can_learn(p, skill):
		return false
	p.skill_points -= 1
	p.ranks[skill] = int(p.ranks.get(skill, 0)) + 1
	return true


static func learn_skill(p: Dictionary, skill: String) -> bool:
	return learn(p, skill)


static func equip(p: Dictionary, slot: int, skill: String) -> bool:
	if slot < 0 or slot >= p.loadout.size():
		return false
	if skill != "" and int(p.ranks.get(skill, 0)) == 0:
		return false
	if skill != "":
		var previous: int = p.loadout.find(skill)
		if previous >= 0:
			p.loadout[previous] = p.loadout[slot]
	p.loadout[slot] = skill
	return true


static func assign_slot(p: Dictionary, slot: int, skill: String) -> bool:
	return equip(p, slot, skill)


static func grant_legacy(p: Dictionary, skill: String) -> bool:
	if not LEGACY_SLOTS.has(skill) or skill in p.grants:
		return false
	p.grants.append(skill)
	if int(p.ranks.get(skill, 0)) > 0:
		p.skill_points += 1
		return true
	p.ranks[skill] = 1
	var preferred: int = LEGACY_SLOTS[skill]
	var free_slot: int = preferred if p.loadout[preferred] == "" else p.loadout.find("")
	if free_slot >= 0:
		p.loadout[free_slot] = skill
	return true


static func has_learnable_skill(p: Dictionary) -> bool:
	for id: String in SKILLS:
		if _can_learn(p, id):
			return true
	var job := str(p.get("job", ""))
	if JOB_TREES.has(job):
		for id: String in (JOB_TREES[job] as Dictionary):
			if _can_learn(p, id):
				return true
	return false


static func damage_multiplier(rank: int) -> float:
	return (1.0 + 0.2 * (mini(rank, MAX_RANK) - 1)) if rank > 0 else 0.0


static func caption(key: String) -> String:
	return TEXT.get_message(key)


static func level_notice(p: Dictionary, levels: int) -> String:
	return caption("LEVEL_UP") % [p.level, 3 * levels, levels]


static func _skill_entry(p: Dictionary, id: String, rule: Dictionary, tab: String) -> Dictionary:
	var rank := int(p.ranks.get(id, 0))
	return {
		"id": id,
		"tab": tab,
		"name": caption("SKILL_" + id),
		"description": caption("DESC_" + id),
		"rank": rank,
		"max_rank": MAX_RANK,
		"level_required": int(rule.level) + rank if rank < MAX_RANK else 0,
		"prerequisite": str(rule.prerequisite),
		"col": int(rule.get("col", 0)),
		"row": int(rule.get("row", 0)),
		"can_learn": _can_learn(p, id),
		"cost": 1,
		"damage_percent": roundi(100 * damage_multiplier(rank)),
		"next_damage_percent": roundi(100 * damage_multiplier(rank + 1)) if rank < MAX_RANK else 0,
	}


static func describe(p: Dictionary) -> Dictionary:
	var catalog := []
	for id: String in SKILLS:
		catalog.append(_skill_entry(p, id, SKILLS[id], "shared"))
	var job := str(p.get("job", "warrior"))
	if JOB_TREES.has(job):
		var tree: Dictionary = JOB_TREES[job]
		for id: String in tree:
			catalog.append(_skill_entry(p, id, tree[id], "job"))
	return {
		"job": job, "level": p.level, "xp": p.xp, "xp_next": _xp_next(p.level),
		"stat_points": p.stat_points, "skill_points": p.skill_points,
		"attributes": p.attributes.duplicate(), "ranks": p.ranks.duplicate(),
		"loadout": p.loadout.duplicate(), "catalog": catalog,
	}


static func crit_damage_multiplier(p: Dictionary, bonuses: Dictionary) -> float:
	var raw_crit: int = int(bonuses.get("crit", 0)) + int(p.get("attributes", {}).get("agility", 0))
	var overflow := maxi(0, raw_crit - 100)
	var extra := float(bonuses.get("effects", {}).get("crit_damage", 0.0))
	return 1.5 + float(overflow) * 0.01 + extra


static func stats(p: Dictionary, bonuses: Dictionary) -> Dictionary:
	var base := float(bonuses.get("atk", 4))
	var affinity := float(bonuses.get("weapon_factor", 1.0))
	var intelligence := int(p.attributes.get("intelligence", 0))
	var family: String = bonuses.get("weapon_family", "")
	var stat := int(p.attributes.agility if family == "bow" else p.attributes.strength)
	var magic := maxi(1, roundi((base + 2 * intelligence) * affinity * float(bonuses.get("magic_factor", 1.0))))
	return {
		"atk": magic if family == "staff" else maxi(1, roundi((base + 2 * stat) * affinity)),
		"spell_power": magic,
		"max_mp": _resource_max(50 if p.get("job", "") == "mage" else 30, intelligence, 5),
		"crit": clampi(int(bonuses.get("crit", 0)) + int(p.attributes.agility), 0, 100),
		"crit_damage_multiplier": crit_damage_multiplier(p, bonuses),
		"defense": roundi(float(bonuses.get("defense", 0)) * float(bonuses.get("defense_factor", 1.0))),
		"max_hp": _resource_max(100 + mini(int(bonuses.get("max_hp", 0)), INT64_MAX - 100), int(p.attributes.vitality), 10),
		"speed": (5.0 + float(bonuses.get("speed", 0.0))) * float(bonuses.get("speed_factor", 1.0)),
		"effects": bonuses.get("effects", {}).duplicate(),
		"active_sets": bonuses.get("active_sets", []).duplicate(true),
	}


static func _resource_max(base: int, points: int, per_point: int) -> int:
	@warning_ignore("integer_division")
	if points > (INT64_MAX - base) / per_point:
		return INT64_MAX
	return base + points * per_point


static func normalize_legacy(p: Dictionary) -> bool:
	if int(p.get("level", 1)) >= MAX_LEVEL and int(p.get("xp", 0)) > 0:
		p.xp = 0
		return true
	return false


static func valid(p: Variant, legacy: bool = false, schema: int = 5) -> bool:
	if not p is Dictionary:
		return false
	for key in ["level", "xp", "stat_points", "skill_points"]:
		if not p.get(key) is int or int(p[key]) < 0:
			return false
	if int(p.level) < 1:
		return false
	var earned: int = int(p.level) - 1
	@warning_ignore("integer_division")
	if earned > (INT64_MAX - 30) / 15 or int(p.skill_points) > earned:
		return false
	var threshold := 30 + 15 * earned if legacy and int(p.level) >= MAX_LEVEL else _xp_next(int(p.level))
	if int(p.xp) >= threshold:
		return false
	var is_v5 := schema >= 5
	var raw_job: Variant = p.get("job", "")
	return (legacy or (raw_job is String and JOB_SKILLS.has(raw_job))) and _valid_attributes(p, legacy) and _valid_ranks(p, legacy, is_v5) and _valid_loadout(p, is_v5)


static func _valid_attributes(p: Dictionary, legacy: bool) -> bool:
	var attributes := ATTRIBUTES.slice(0, 3) if legacy else ATTRIBUTES
	if not p.get("attributes") is Dictionary or p.attributes.size() != attributes.size():
		return false
	var remaining: int = 3 * (int(p.level) - 1) - int(p.stat_points)
	for key in attributes:
		if not p.attributes.get(key) is int or int(p.attributes[key]) < 0 or int(p.attributes[key]) > remaining:
			return false
		remaining -= int(p.attributes[key])
	return remaining == 0


static func _valid_ranks(p: Dictionary, legacy: bool, is_v5: bool) -> bool:
	if not p.get("ranks") is Dictionary or not p.get("grants") is Array:
		return false
	var free_ranks := ["hook"]
	for granted in p.grants:
		if not granted is String or not LEGACY_SLOTS.has(granted) or granted in free_ranks:
			return false
		free_ranks.append(granted)
	var accounted_ranks: int = int(p.skill_points)
	if is_v5:
		var raw_job: Variant = p.get("job", "")
		if not (raw_job is String):
			return false
		var job := raw_job as String
		if not JOB_TREES.has(job):
			return false
		for rk in p.ranks.keys():
			if not (rk is String):
				return false
		var tree: Dictionary = JOB_TREES[job]
		var expected_size := SKILLS.size() + tree.size()
		if p.ranks.size() != expected_size:
			return false
		free_ranks.append(JOB_SKILLS[job])
		for id: String in SKILLS:
			if not p.ranks.get(id) is int:
				return false
			var rank := int(p.ranks[id])
			var free := int(id in free_ranks)
			if rank < free or rank > MAX_RANK:
				return false
			if rank > free:
				var rule: Dictionary = SKILLS[id]
				if int(p.level) < int(rule.level) + rank - 1:
					return false
				if str(rule.prerequisite) != "" and (not p.ranks.get(rule.prerequisite) is int or int(p.ranks[rule.prerequisite]) < 1):
					return false
			accounted_ranks += rank - free
		for id: String in tree:
			if not p.ranks.get(id) is int:
				return false
			var rank := int(p.ranks[id])
			var free := int(id in free_ranks)
			if rank < free or rank > MAX_RANK:
				return false
			if rank > free:
				var rule: Dictionary = tree[id]
				if int(p.level) < int(rule.level) + rank - 1:
					return false
				var prereq := str(rule.prerequisite)
				if prereq != "" and (not p.ranks.get(prereq) is int or int(p.ranks[prereq]) < 1):
					return false
			accounted_ranks += rank - free
		return accounted_ranks == int(p.level) - 1
	# v2 / v3 / v4 구버전 엄격 검증 (6개 공용 + 1개 고정 직업 스킬)
	var expected_legacy := LEGACY_SHARED_IDS.size() + int(not legacy)
	if p.ranks.size() != expected_legacy:
		return false
	if not legacy and (not p.ranks.get(JOB_SKILLS[p.job]) is int or int(p.ranks[JOB_SKILLS[p.job]]) != 1):
		return false
	for id: String in LEGACY_SHARED_IDS:
		if not p.ranks.get(id) is int:
			return false
		var rank := int(p.ranks[id])
		var free := int(id in free_ranks)
		if rank < free or rank > MAX_RANK:
			return false
		if rank > free:
			var rule: Dictionary = SKILLS[id]
			if int(p.level) < int(rule.level) + rank - 1:
				return false
			if str(rule.prerequisite) != "" and (not p.ranks.get(rule.prerequisite) is int or int(p.ranks[rule.prerequisite]) < 1):
				return false
		accounted_ranks += rank - free
	return accounted_ranks == int(p.level) - 1


static func _valid_loadout(p: Dictionary, is_v5: bool) -> bool:
	var expected_slots := SLOT_COUNT if is_v5 else 3
	if not p.get("loadout") is Array or p.loadout.size() != expected_slots:
		return false
	var equipped := []
	for skill in p.loadout:
		if not skill is String:
			return false
		if skill == "":
			continue
		if int(p.ranks.get(skill, 0)) < 1 or skill in equipped:
			return false
		equipped.append(skill)
	return true
