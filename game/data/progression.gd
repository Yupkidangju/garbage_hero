extends RefCounted

const TEXT: Translation = preload("res://data/progression_ko.tres")
const Difficulty = preload("res://data/difficulty_rules.gd")
const ATTRIBUTES := ["strength", "vitality", "agility", "intelligence"]
const JOB_SKILLS := {"warrior":"brace", "mage":"ember", "archer":"piercing_arrow"}
const SKILLS := {
	"hook": {"level":1, "prerequisite":""},
	"spin": {"level":2, "prerequisite":"hook"},
	"slam": {"level":4, "prerequisite":"spin"},
	"volley": {"level":2, "prerequisite":"hook"},
	"nova": {"level":4, "prerequisite":"volley"},
	"rush": {"level":5, "prerequisite":"spin"}
}
const LEGACY_SLOTS := {"spin":1, "slam":2}
const MAX_RANK := 5
const MAX_LEVEL := 70
const INT64_MAX := 9223372036854775807
const XP_MULTIPLIERS := {"normal":1, "mini":5, "boss":12}


static func fresh(job: String = "warrior") -> Dictionary:
	var ranks := {}
	for id in SKILLS:
		ranks[id] = 1 if id == "hook" else 0
	var p := {"level":1, "xp":0, "stat_points":0, "skill_points":0,
		"attributes":{"strength":0, "vitality":0, "agility":0},
		"ranks":ranks, "loadout":["hook", "", ""], "grants":[]}
	migrate_class(p,job)
	p.loadout[1] = JOB_SKILLS[job]
	return p


static func migrate_class(p: Dictionary, job: String) -> void:
	p.job = job
	p.attributes.intelligence = int(p.attributes.get("intelligence",0))
	for skill in JOB_SKILLS.values():
		p.ranks.erase(skill)
	p.ranks[JOB_SKILLS[job]] = 1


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


static func gain(p: Dictionary, field_level: int, kind: String, difficulty: int = 0) -> int:
	if not XP_MULTIPLIERS.has(kind) or field_level < 1 or field_level > 70 or not Difficulty.valid_rank(difficulty):
		return 0
	if p.level >= MAX_LEVEL:
		p.xp = 0
		return 0
	var old_level: int = p.level
	p.xp += roundi((6 + 2 * (field_level - 1)) * XP_MULTIPLIERS[kind] * Difficulty.XP_MULTIPLIERS[difficulty])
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
	if not SKILLS.has(skill) or p.skill_points < 1:
		return false
	var rank: int = p.ranks[skill]
	var rule: Dictionary = SKILLS[skill]
	return rank < MAX_RANK and p.level >= rule.level + rank and (
		rule.prerequisite == "" or p.ranks[rule.prerequisite] > 0)


static func learn(p: Dictionary, skill: String) -> bool:
	if not _can_learn(p, skill):
		return false
	p.skill_points -= 1
	p.ranks[skill] += 1
	return true


static func equip(p: Dictionary, slot: int, skill: String) -> bool:
	if slot < 0 or slot >= p.loadout.size():
		return false
	if skill != "" and p.ranks.get(skill, 0) == 0:
		return false
	if skill != "":
		var previous: int = p.loadout.find(skill)
		if previous >= 0:
			p.loadout[previous] = p.loadout[slot]
	p.loadout[slot] = skill
	return true


static func grant_legacy(p: Dictionary, skill: String) -> bool:
	if not LEGACY_SLOTS.has(skill) or skill in p.grants:
		return false
	p.grants.append(skill)
	if p.ranks[skill] > 0:
		# 이미 레벨업 포인트로 선습득한 경우 스킬 포인트 1점을 환급해 영구 손실을 방지한다.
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
	return false


static func damage_multiplier(rank: int) -> float:
	return (1.0 + 0.2 * (mini(rank, MAX_RANK) - 1)) if rank > 0 else 0.0


static func caption(key: String) -> String:
	return TEXT.get_message(key)


static func level_notice(p: Dictionary, levels: int) -> String:
	return caption("LEVEL_UP") % [p.level, 3 * levels, levels]


static func describe(p: Dictionary) -> Dictionary:
	var catalog := []
	for id: String in SKILLS:
		var rule: Dictionary = SKILLS[id]
		var rank: int = p.ranks[id]
		catalog.append({"id":id, "name":caption("SKILL_" + id), "description":caption("DESC_" + id),
			"rank":rank, "max_rank":MAX_RANK, "level_required":rule.level + rank if rank < MAX_RANK else 0,
			"prerequisite":rule.prerequisite, "can_learn":_can_learn(p, id), "cost":1,
			"damage_percent":roundi(100 * damage_multiplier(rank)),
			"next_damage_percent":roundi(100 * damage_multiplier(rank + 1)) if rank < MAX_RANK else 0})
	if JOB_SKILLS.has(p.get("job","")):
		var skill: String = JOB_SKILLS[p.job]
		catalog.append({"id":skill, "name":caption("SKILL_"+skill), "description":caption("DESC_"+skill),
			"rank":1,"max_rank":1,"level_required":1,"prerequisite":"","can_learn":false,"cost":0,
			"damage_percent":100,"next_damage_percent":100})
	return {"job":p.get("job","warrior"),"level":p.level, "xp":p.xp, "xp_next":_xp_next(p.level), "stat_points":p.stat_points,
		"skill_points":p.skill_points, "attributes":p.attributes.duplicate(), "ranks":p.ranks.duplicate(),
		"loadout":p.loadout.duplicate(), "catalog":catalog}


static func crit_damage_multiplier(p: Dictionary, bonuses: Dictionary) -> float:
	var raw_crit: int = int(bonuses.get("crit", 0)) + int(p.get("attributes",{}).get("agility", 0))
	var overflow := maxi(0, raw_crit - 100)
	return 1.5 + float(overflow) * 0.01


static func stats(p: Dictionary, bonuses: Dictionary) -> Dictionary:
	var base := float(bonuses.get("atk",4))
	var affinity := float(bonuses.get("weapon_factor",1.0))
	var intelligence := int(p.attributes.get("intelligence",0))
	var family: String = bonuses.get("weapon_family","")
	var stat := int(p.attributes.agility if family == "bow" else p.attributes.strength)
	var magic := maxi(1,roundi((base + 2 * intelligence) * affinity * float(bonuses.get("magic_factor",1.0))))
	return {"atk":magic if family=="staff" else maxi(1,roundi((base + 2 * stat) * affinity)),
		"spell_power":magic, "max_mp":_resource_max(50 if p.get("job","")=="mage" else 30, intelligence, 5),
		"crit":clampi(int(bonuses.get("crit", 0)) + p.attributes.agility, 0, 100),
		"crit_damage_multiplier":crit_damage_multiplier(p, bonuses),
		"defense":roundi(float(bonuses.get("defense", 0))*float(bonuses.get("defense_factor",1.0))),
		"max_hp":_resource_max(100 + mini(int(bonuses.get("max_hp", 0)), INT64_MAX - 100), p.attributes.vitality, 10),
		"speed":(5.0 + float(bonuses.get("speed", 0.0)))*float(bonuses.get("speed_factor",1.0)),
		"effects":bonuses.get("effects", {}).duplicate()}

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


static func valid(p: Variant, legacy: bool = false) -> bool:
	if not p is Dictionary:
		return false
	for key in ["level", "xp", "stat_points", "skill_points"]:
		if not p.get(key) is int or p[key] < 0:
			return false
	if p.level < 1:
		return false
	var earned: int = p.level - 1
	# 구형 작성기는 64비트 정수로 30 + 15 × (level - 1)을 계산했다.
	# 유효했던 구간에서만 곱셈하므로 XP와 3점씩의 능력치 예산이 넘치지 않는다.
	@warning_ignore("integer_division")
	if earned > (INT64_MAX - 30) / 15 or p.skill_points > earned:
		return false
	var threshold := 30 + 15 * earned if legacy and p.level >= MAX_LEVEL else _xp_next(p.level)
	if p.xp >= threshold:
		return false
	return (legacy or JOB_SKILLS.has(p.get("job",""))) and _valid_attributes(p,legacy) and _valid_ranks(p,legacy) and _valid_loadout(p)


static func _valid_attributes(p: Dictionary, legacy: bool) -> bool:
	var attributes := ATTRIBUTES.slice(0,3) if legacy else ATTRIBUTES
	if not p.get("attributes") is Dictionary or p.attributes.size() != attributes.size():
		return false
	var remaining: int = 3 * (p.level - 1) - p.stat_points
	for key in attributes:
		if not p.attributes.get(key) is int or p.attributes[key] < 0 or p.attributes[key] > remaining:
			return false
		remaining -= p.attributes[key]
	return remaining == 0


static func _valid_ranks(p: Dictionary, legacy: bool) -> bool:
	if not p.get("ranks") is Dictionary or p.ranks.size() != SKILLS.size() + int(not legacy) or not p.get("grants") is Array:
		return false
	if not legacy and (not p.ranks.get(JOB_SKILLS[p.job]) is int or p.ranks[JOB_SKILLS[p.job]] != 1):
		return false
	var free_ranks := ["hook"]
	for granted in p.grants:
		if not granted is String or not LEGACY_SLOTS.has(granted) or granted in free_ranks:
			return false
		free_ranks.append(granted)
	var accounted_ranks: int = p.skill_points
	for id in SKILLS:
		if not p.ranks.get(id) is int:
			return false
		var rank: int = p.ranks[id]
		var free: int = int(id in free_ranks)
		if rank < free or rank > MAX_RANK:
			return false
		if rank > free:
			var rule: Dictionary = SKILLS[id]
			if p.level < rule.level + rank - 1:
				return false
			if rule.prerequisite != "" and (not p.ranks.get(rule.prerequisite) is int or p.ranks[rule.prerequisite] < 1):
				return false
		accounted_ranks += rank - free
	return accounted_ranks == p.level - 1


static func _valid_loadout(p: Dictionary) -> bool:
	if not p.get("loadout") is Array or p.loadout.size() != 3:
		return false
	var equipped := []
	for skill in p.loadout:
		if not skill is String:
			return false
		if skill == "":
			continue
		if int(p.ranks.get(skill,0)) < 1 or skill in equipped:
			return false
		equipped.append(skill)
	return true
