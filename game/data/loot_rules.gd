extends Resource

const TEXT: Translation = preload("res://data/session_ko.tres")
const HUD_TEXT: Translation = preload("res://data/hud_ko.tres")
const MAP_TEXT: Translation = preload("res://data/map_ko.tres")
const CATALOG: JSON = preload("res://data/item_catalog.json")
const Difficulty = preload("res://data/difficulty_rules.gd")
const MoveBook = preload("res://data/combat_moves.gd")
const ATTACK_MIN = [8, 11, 14, 18, 23, 30, 39]
const ATTACK_MAX = [12, 16, 21, 27, 35, 45, 58]
const REROLL = [0.0, 0.15, 0.25, 0.4, 0.55, 0.7, 0.85]
# 저장된 도안 번호는 고정이다. 열은 종류, 기본 위력 배수, 치명 가산이다.
const BLUEPRINTS = [
	["sword",1.0,0], ["sword",1.0,2], ["sword",1.10,0], ["sword",1.15,-1],
	["sword",0.95,3], ["sword",1.05,1], ["sword",1.20,-2],
	["bow",0.90,2], ["staff",1.05,0], ["spear",1.0,1], ["mace",1.12,-1],
	["armor",1.0,0], ["shield",1.0,0], ["boots",1.0,0],
	["helmet",1.0,0], ["ring",1.0,0], ["necklace",1.0,0],
	["bow",1.05,3], ["staff",1.16,1], ["mace",1.22,0],
	["spear",1.10,2], ["bow",1.09,3], ["mace",1.27,-1],
	["boots",1.20,0], ["ring",1.20,1], ["helmet",1.20,0],
	["necklace",1.20,1], ["armor",1.20,0], ["shield",1.20,0],
	["sword",1.24,2],
	["bow",1.18,-1], ["bow",1.08,4], ["bow",0.97,6], ["bow",1.28,-2], ["bow",1.14,3],
	["staff",0.98,4], ["staff",1.22,-1], ["staff",1.08,2], ["staff",1.02,5], ["staff",1.30,-2], ["staff",1.17,3],
	["spear",1.03,3], ["spear",1.23,-1], ["spear",0.96,5], ["spear",1.10,3], ["spear",1.28,-2], ["spear",1.20,2],
	["mace",1.04,3], ["mace",1.30,-2], ["mace",1.08,1], ["mace",1.15,2], ["mace",1.16,1],
	["armor",1.05,0], ["armor",1.08,0], ["armor",1.02,0], ["armor",1.12,0], ["armor",1.15,0], ["armor",1.20,0],
	["shield",1.06,0], ["shield",1.10,0], ["shield",1.14,0], ["shield",1.12,0], ["shield",1.16,0], ["shield",1.20,0],
	["boots",1.10,0], ["boots",1.08,0], ["boots",1.02,0], ["boots",1.18,0], ["boots",1.12,0], ["boots",1.20,0],
	["helmet",1.06,0], ["helmet",1.08,0], ["helmet",1.10,0], ["helmet",1.16,0], ["helmet",1.18,0], ["helmet",1.20,0],
	["ring",1.04,1], ["ring",1.10,2], ["ring",1.10,0], ["ring",1.12,2], ["ring",1.15,-1], ["ring",1.20,1],
	["necklace",1.04,0], ["necklace",1.08,2], ["necklace",1.10,0], ["necklace",1.15,0], ["necklace",1.16,1], ["necklace",1.20,1],
	["armor",1.0,0], ["armor",1.0,0],
	["sword",1.04,2], ["armor",1.11,0], ["helmet",1.12,0], ["boots",1.14,0], ["bow",1.02,2], ["shield",1.13,0], ["staff",1.08,1], ["ring",1.11,2],
	["spear",1.09,2], ["armor",1.09,0], ["boots",1.15,0], ["necklace",1.12,1], ["sword",1.11,1], ["mace",1.12,-1], ["helmet",1.13,0], ["ring",1.14,1],
	["mace",1.17,0], ["armor",1.10,0], ["helmet",1.14,0], ["ring",1.13,2], ["bow",1.13,3], ["shield",1.16,0], ["staff",1.15,0], ["boots",1.11,0],
	["bow",1.16,2], ["armor",1.12,0], ["shield",1.15,0], ["necklace",1.14,1], ["spear",1.18,1], ["helmet",1.13,0], ["ring",1.15,2],
	["staff",1.21,1], ["armor",1.14,0], ["boots",1.16,0], ["helmet",1.15,0], ["sword",1.21,2], ["shield",1.17,0], ["necklace",1.16,1],
	["sword",1.25,1], ["armor",1.18,0], ["helmet",1.17,0], ["ring",1.18,2], ["mace",1.27,-1], ["spear",1.29,2], ["boots",1.18,0],
]
const WEAPONS = ["sword", "bow", "staff", "spear", "mace"]
const TWO_HANDED = ["bow", "staff", "spear"]
const STATS = ["atk", "crit", "defense", "max_hp", "speed"]
const TOWN_DESIGNS = [0, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 88, 89]
const REGIONAL_DESIGNS = [
	[1,17,23,35,41,47,52,58,70,76,82,90,91,92,93,94,95,97],
	[2,18,24,30,42,48,53,59,64,71,83,98,99,100,101,102,103,105],
	[3,19,25,31,36,43,54,60,65,77,84,107,108,109,110,111,112,113],
	[4,20,26,32,37,49,55,61,66,72,78,114,115,116,117,118,119],
	[5,21,27,38,44,50,62,67,73,79,85,121,122,123,124,125,126],
	[6,22,28,33,39,45,56,68,74,80,86,128,129,130,131,132,134],
]
const ARTIFACT_DESIGNS = [[29,63,96], [34,69,104], [40,75,106], [46,81,120], [51,87,127], [57,133]]
const EFFECT_INT_KEYS := ["pierce", "mana_on_hit"]
const EFFECT_KEYS := [
	"pierce", "lifesteal", "area", "burn_chance", "chill_chance", "poison_chance",
	"stun_chance", "cdr", "mana_on_hit", "thorns", "boss_damage", "crit_damage",
]
const EFFECT_CAPS := {
	"pierce": 3, "lifesteal": 0.12, "area": 0.35,
	"burn_chance": 0.45, "chill_chance": 0.45, "poison_chance": 0.45, "stun_chance": 0.25,
	"cdr": 0.30, "mana_on_hit": 4, "thorns": 0.35, "boss_damage": 0.30, "crit_damage": 0.45,
}
const SETS := {
	"set_forest": {
		"pieces": [94, 91, 92, 93],
		"2": {"stats": {"max_hp": 35, "defense": 3}, "effects": {"thorns": 0.08}},
		"4": {"stats": {"atk": 6}, "effects": {"burn_chance": 0.14, "cdr": 0.08}},
	},
	"set_desert": {
		"pieces": [98, 99, 100, 101],
		"2": {"stats": {"crit": 5, "speed": 0.20}, "effects": {"boss_damage": 0.08}},
		"4": {"stats": {"atk": 7}, "effects": {"crit_damage": 0.18, "mana_on_hit": 1}},
	},
	"set_grave": {
		"pieces": [112, 107, 108, 109],
		"2": {"stats": {"max_hp": 40, "crit": 4}, "effects": {"chill_chance": 0.10}},
		"4": {"stats": {"defense": 6}, "effects": {"stun_chance": 0.10, "mana_on_hit": 1}},
	},
	"set_swamp": {
		"pieces": [114, 115, 119, 117],
		"2": {"stats": {"max_hp": 45, "defense": 4}, "effects": {"poison_chance": 0.12}},
		"4": {"stats": {"atk": 7}, "effects": {"lifesteal": 0.05, "thorns": 0.10}},
	},
	"set_snow": {
		"pieces": [121, 122, 123, 124],
		"2": {"stats": {"defense": 5, "speed": 0.18}, "effects": {"chill_chance": 0.14}},
		"4": {"stats": {"max_hp": 60}, "effects": {"cdr": 0.12, "boss_damage": 0.12}},
	},
	"set_volcano": {
		"pieces": [128, 129, 130, 131],
		"2": {"stats": {"atk": 8, "defense": 5}, "effects": {"burn_chance": 0.14}},
		"4": {"stats": {"atk": 12, "crit": 6}, "effects": {"boss_damage": 0.16, "crit_damage": 0.20}},
	},
}
const WEIGHT_LOW = [82.0, 16.0, 2.0, 0.0, 0.0, 0.0, 0.0]
const WEIGHT_MID = [43.0, 32.0, 17.0, 6.5, 1.4, 0.1, 0.0]
const WEIGHT_HIGH = [18.0, 31.0, 27.0, 15.0, 7.5, 1.4, 0.1]

static func caption(key: String) -> String:
	return TEXT.get_message(key)

static func kind(design: int) -> String:
	if design < 0 or design >= BLUEPRINTS.size():
		return ""
	return BLUEPRINTS[design][0]

static func slot(design: int) -> String:
	var item_kind := kind(design)
	return "weapon" if item_kind in WEAPONS else item_kind

static func catalog(design: int) -> Dictionary:
	if design < 0 or design >= BLUEPRINTS.size():
		return {}
	return CATALOG.data[design]

static func regional_pool(region: int) -> Array:
	if region < 0 or region >= REGIONAL_DESIGNS.size():
		return []
	return REGIONAL_DESIGNS[region] + ARTIFACT_DESIGNS[region]

static func _district_index(region: int, district: String) -> int:
	for index in 7:
		if district == "%d:district_%d" % [region, index]:
			return index
	return -1

static func drop_weights(region: int, district: String = "") -> Dictionary:
	# 지도와 동일한 고정 소지역 ID로 집중 도안을 고른다. 유물도 자연 드롭에 포함한다.
	var result := {0:120}
	for design in TOWN_DESIGNS.slice(1):
		result[design] = 28
	var pool := regional_pool(region)
	if pool.is_empty():
		return result
	var focus := _district_index(region, district)
	var local_total := 0
	for design: int in pool:
		var profile := catalog(design)
		var weight := 1 if profile.artifact else 4
		if focus >= 0 and int(profile.district) == focus:
			weight *= 4
		result[design] = weight
		local_total += weight
	# 정수 가중치 합은 지역 공통 40%, 지역 60%다. 추가 RNG 호출 없이 선택한다.
	var common_total := 120 + 28 * (TOWN_DESIGNS.size() - 1)
	for design: int in pool:
		result[design] *= common_total * 3
	for design: int in TOWN_DESIGNS:
		result[design] *= local_total * 2
	return result

static func draw_design(region: int, rng: RandomNumberGenerator, district: String = "") -> int:
	var entries := drop_weights(region, district)
	var total := 0
	for value in entries.values():
		total += int(value)
	var roll := rng.randi_range(0, total - 1)
	for design: int in entries:
		roll -= int(entries[design])
		if roll < 0:
			return design
	return 0

static func field_level(region: int, difficulty: int) -> int:
	return 1 + 3 * region + 18 * difficulty

static func field_grade(region: int, difficulty: int, source_bonus: int, rng: RandomNumberGenerator) -> int:
	var level: int = Difficulty.region_level(region) + Difficulty.GRADE_LEVEL_BONUS[difficulty] + source_bonus
	return maxi(Difficulty.MIN_DROP_GRADE[difficulty], draw_grade(mini(70, level), rng))

static func weights(level: int) -> Array[float]:
	var first := WEIGHT_LOW if level <= 34 else WEIGHT_MID
	var last := WEIGHT_MID if level <= 34 else WEIGHT_HIGH
	var blend := clampf((level - 1) / 33.0 if level <= 34 else (level - 34) / 36.0, 0, 1)
	var result: Array[float] = []
	for i in 7:
		result.append(lerpf(first[i], last[i], blend))
	return result

static func draw_grade(level: int, rng: RandomNumberGenerator) -> int:
	var roll := rng.randf() * 100
	var entries := weights(level)
	for i in entries.size():
		roll -= entries[i]
		if roll < 0:
			return i
	# randf는 1.0도 반환하므로 확률 0인 꼬리 등급을 건너뛴다.
	for i in range(entries.size() - 1, -1, -1):
		if entries[i] > 0:
			return i
	return 0

static func _draw_stat(lo: int, hi: int, grade: int, rng: RandomNumberGenerator) -> int:
	var value := rng.randi_range(lo, hi)
	if rng.randf() < REROLL[grade]:
		value = maxi(value, rng.randi_range(lo, hi))
	return value

static func _stat_values(design: int, power_roll: int, crit_roll: int) -> Dictionary:
	var row: Array = BLUEPRINTS[design]
	var power := power_roll * float(row[1])
	var crit := maxi(0, crit_roll + int(row[2]))
	var values := {"atk":roundi(power), "crit":crit}
	match row[0]:
		"armor": values = {"defense":maxi(1, roundi(power * 0.22)), "max_hp":roundi(power * 0.7)}
		"shield": values = {"defense":maxi(1, roundi(power * 0.34))}
		"boots": values = {"speed":snappedf(power * 0.026, 0.01)}
		"helmet": values = {"defense":maxi(1, roundi(power * 0.14)), "max_hp":roundi(power * 0.9)}
		"ring": values = {"atk":maxi(1, roundi(power * 0.23)), "crit":crit}
		"necklace": values = {"crit":crit, "max_hp":roundi(power * 1.3)}
	if design >= 29:
		var modifiers: Dictionary = catalog(design).modifiers
		for stat: String in modifiers:
			var value: float = float(values.get(stat, power)) * float(modifiers[stat])
			values[stat] = snappedf(value, 0.01) if stat == "speed" else maxi(0, roundi(value))
	return values

static func starter_item(id: int, design: int) -> Dictionary:
	var item := {"id":id, "order":id, "design":design, "grade":0, "atk":0, "crit":0, "locked":false}
	var power: int = ATTACK_MAX[0] if catalog(design).get("armor_class","") == "heavy" else 10
	item.merge(_stat_values(design, power, 3), true)
	return item

# 이 진입점과 기존 검의 두 난수 추첨 순서를 유지해 저장된 난수 스트림을 이어간다.
static func weapon(id: int, design: int, grade: int, rng: RandomNumberGenerator) -> Dictionary:
	var power := _draw_stat(ATTACK_MIN[grade], ATTACK_MAX[grade], grade, rng)
	var crit := _draw_stat(1 + grade, 4 + 2 * grade, grade, rng)
	var item := {"id":id, "order":id, "design":design, "grade":grade, "atk":0, "crit":0, "locked":false}
	item.merge(_stat_values(design, power, crit), true)
	if starts_unidentified(grade):
		item.identified = false
	return item

static func starts_unidentified(grade: int) -> bool:
	return grade >= 5

# 감정 필드가 없는 기존 저장의 장비는 그대로 사용할 수 있다.
static func is_identified(item: Dictionary) -> bool:
	return item.get("identified", true)

static func appraisal_cost(item: Dictionary) -> int:
	if is_identified(item):
		return 0
	return 40 if item.grade == 6 else 20

const SLOT_STAT_PRIORITY := {
	"weapon": ["atk", "crit", "defense", "max_hp", "speed"],
	"armor": ["defense", "max_hp", "atk", "crit", "speed"],
	"shield": ["defense", "max_hp", "atk", "crit", "speed"],
	"helmet": ["defense", "max_hp", "atk", "crit", "speed"],
	"boots": ["speed", "defense", "max_hp", "atk", "crit"],
	"ring": ["atk", "crit", "max_hp", "defense", "speed"],
	"necklace": ["max_hp", "crit", "atk", "defense", "speed"],
}

static func less_valuable(a: Dictionary, b: Dictionary) -> bool:
	var item_slot := slot(int(a.get("design", -1)))
	var order: Array = SLOT_STAT_PRIORITY.get(item_slot, STATS)
	for stat: String in order:
		var av := float(a.get(stat, 0))
		var bv := float(b.get(stat, 0))
		if not is_equal_approx(av, bv):
			return av < bv
	return a.order < b.order

static func _format_number(stat: String, value: float, signed_value: bool = false) -> String:
	if stat == "speed":
		return ("%+.2f" if signed_value else "%.2f") % value
	return ("%+d" if signed_value else "%d") % roundi(value)

static func _stat_words(stat: String, number: String) -> String:
	return caption("STAT_" + stat.to_upper()) % number

static func stat_delta_text(delta: Dictionary) -> String:
	var parts := PackedStringArray()
	for stat: String in STATS:
		var value := float(delta.get(stat, 0))
		if not is_zero_approx(value):
			parts.append(_stat_words(stat, _format_number(stat, value, true)))
	return " · ".join(parts) if not parts.is_empty() else caption("SAME_STATS")

static func _ranges(design: int, grade: int) -> Array:
	return [_stat_values(design, ATTACK_MIN[grade], 1 + grade),
		_stat_values(design, ATTACK_MAX[grade], 4 + 2 * grade)]

static func _format_stats(minima: Dictionary, maxima: Dictionary) -> String:
	var parts := PackedStringArray()
	for stat: String in STATS:
		if not maxima.has(stat):
			continue
		var value := _format_number(stat, minima[stat])
		if minima[stat] != maxima[stat]:
			value += "–" + _format_number(stat, maxima[stat])
		parts.append(_stat_words(stat, value))
	return " · ".join(parts)

static func effects(design: int) -> Dictionary:
	var profile := catalog(design)
	return profile.get("effects", {}).duplicate()

static func effect_text(design: int) -> String:
	var parts := PackedStringArray()
	var passive := effects(design)
	for effect: String in passive:
		var value := float(passive[effect])
		var number := roundi(value if effect in EFFECT_INT_KEYS else 100.0 * value)
		parts.append(caption("EFFECT_" + effect.to_upper()) % number)
	return " · ".join(parts)

static func set_id_of(design: int) -> String:
	var profile := catalog(design)
	return str(profile.get("set_id", ""))

static func set_info(set_id: String) -> Dictionary:
	if not SETS.has(set_id):
		return {}
	return {
		"id": set_id,
		"name": caption("SET_" + set_id.to_upper()),
		"pieces": SETS[set_id].pieces.duplicate(),
		"bonus2_text": caption("SET_" + set_id.to_upper() + "_2"),
		"bonus4_text": caption("SET_" + set_id.to_upper() + "_4"),
	}

static func source_text(design: int) -> String:
	var profile := catalog(design)
	var region: int = int(profile.get("region", -1))
	if region < 0:
		return caption("SOURCE_COMMON")
	var region_name := HUD_TEXT.get_message("region%d" % region)
	var district_name := MAP_TEXT.get_message("district_%d_%d" % [region,int(profile.district)])
	return caption("SOURCE_ARTIFACT" if profile.artifact else "SOURCE_REGION") % [region_name,district_name]

static func design_view(design: int, grade: int) -> Dictionary:
	var profile := catalog(design)
	if profile.is_empty():
		return {}
	var item_kind := kind(design)
	var item_slot := slot(design)
	var view := {"design":design, "name":caption("DESIGN_%d" % design),
		"description":caption(profile.description_key), "role":caption(profile.role_key),
		"icon":"res://assets/ui/items/item_%03d.png" % design,
		"visual":profile.visual.duplicate(true), "family":item_kind, "archetype":str(profile.visual.shape),
		"region":int(profile.region), "district":int(profile.district), "artifact":bool(profile.artifact),
		"effect_id":str(profile.effect_id), "effect_text":effect_text(design), "effects":effects(design),
		"set_id":str(profile.get("set_id", "")),
		"set_name":caption("SET_" + str(profile.get("set_id", "")).to_upper()) if not str(profile.get("set_id", "")).is_empty() else "",
		"set_bonus2_text":caption("SET_" + str(profile.get("set_id", "")).to_upper() + "_2") if not str(profile.get("set_id", "")).is_empty() else "",
		"set_bonus4_text":caption("SET_" + str(profile.get("set_id", "")).to_upper() + "_4") if not str(profile.get("set_id", "")).is_empty() else "",
		"source_text":source_text(design), "district_id":"%d:district_%d" % [int(profile.region),int(profile.district)] if int(profile.region) >= 0 else "",
		"grade":grade, "grade_name":caption("GRADE_%d" % grade),
		"slot":item_slot, "slot_name":caption("SLOT_" + item_slot.to_upper()),
		"type_name":caption("TYPE_" + item_kind.to_upper()) if item_slot == "weapon" else caption("SLOT_" + item_slot.to_upper()),
		"weapon_type":item_kind if item_slot == "weapon" else "", "two_handed":item_kind in TWO_HANDED}
	view.combat_profile = {}
	if item_slot == "armor":
		view.armor_class = str(profile.armor_class)
		view.type_name = caption("ARMOR_" + view.armor_class.to_upper())
	view.combat_profile_text = ""
	if item_slot == "weapon":
		var action := "attack1" if item_kind == "sword" else item_kind
		var move: Dictionary = MoveBook.for_gear(action,view)
		view.combat_profile = move
		view.combat_profile_text = caption("COMBAT_PROFILE") % [float(move.windup)/60.0,float(move.recovery)/60.0,float(move.range)]
		if move.has("speed"):
			view.combat_profile_text += caption("COMBAT_PROJECTILE") % float(move.speed)
	return view

static func range_text(design: int, grade: int) -> String:
	var bounds := _ranges(design, grade)
	return _format_stats(bounds[0], bounds[1])

static func describe(item: Dictionary) -> Dictionary:
	if item.is_empty():
		return {}
	if not is_identified(item):
		var family := kind(item.design)
		var item_slot := slot(item.design)
		var slot_name := caption("SLOT_" + item_slot.to_upper())
		var type_name := caption("TYPE_" + family.to_upper()) if item_slot == "weapon" else slot_name
		var sealed := {"id":item.id, "design":-1, "grade":item.grade, "grade_name":caption("GRADE_%d" % item.grade),
			"identified":false, "appraisal_cost":appraisal_cost(item), "locked":item.locked,
			"name":caption("UNIDENTIFIED_NAME") % type_name, "slot":item_slot, "slot_name":slot_name,
			"type_name":type_name, "weapon_type":family if item_slot == "weapon" else "",
			"two_handed":family in TWO_HANDED, "stat_text":caption("APPRAISAL_REQUIRED"),
			"icon":"res://assets/ui/glyphs/search.svg"}
		if item.has("pos"):
			sealed.pos = item.pos
		return sealed
	var view := item.duplicate()
	view.identified = true
	view.appraisal_cost = 0
	var design: int = item.design
	view.merge(design_view(design, item.grade), true)
	var bounds := _ranges(design, mini(item.grade + 1, 6))
	var display := {}
	for stat in STATS:
		view[stat] = item.get(stat, 0)
		if bounds[1].has(stat):
			display[stat] = view[stat]
	view.stat_text = _format_stats(display, display)
	view.next_stat_text = _format_stats(bounds[0], bounds[1])
	view.next_min_atk = bounds[0].get("atk", 0)
	view.next_max_atk = bounds[1].get("atk", 0)
	view.next_min_crit = bounds[0].get("crit", 0)
	view.next_max_crit = bounds[1].get("crit", 0)
	return view
