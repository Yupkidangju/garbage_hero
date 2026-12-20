extends RefCounted

const Loot = preload("res://data/loot_rules.gd")
const Growth = preload("res://data/progression.gd")
const SLOTS = ["weapon", "armor", "shield", "boots", "helmet", "ring", "necklace"]
const TOWN_PRICES = [8, 10, 12, 10, 10, 12, 10, 8, 9, 13, 12, 10, 11]
const TRAVELER_G1_MULT := 2.2
const BAG_CAPACITY := 30
const FUSION_COUNT := 3
const MYTHIC_GRADE := 6
const WEAPON_JOBS := {"sword":"warrior", "mace":"warrior", "spear":"warrior", "staff":"mage", "bow":"archer"}

static func starter_weapon(job: String) -> int:
	return int({"warrior":0, "mage":8, "archer":7}.get(job, 0))

static func starter_armor(job: String) -> int:
	return int({"warrior":11, "mage":88, "archer":89}.get(job, 11))

static func affinity_label(item: Dictionary, job: String) -> String:
	if not Loot.is_identified(item):
		return ""
	var family: String = item.get("family","")
	if WEAPON_JOBS.has(family):
		return Loot.caption("WEAPON_PROFICIENT" if WEAPON_JOBS[family] == job else "WEAPON_UNFAMILIAR")
	match [item.get("armor_class",""), job]:
		["heavy","warrior"]: return Loot.caption("HEAVY_WARRIOR")
		["heavy","mage"]: return Loot.caption("HEAVY_MAGE")
		["heavy","archer"]: return Loot.caption("HEAVY_ARCHER")
		["cloth","mage"]: return Loot.caption("CLOTH_MAGE")
		["light","archer"]: return Loot.caption("LIGHT_ARCHER")
	return ""

static func sell_price(grade: int) -> int:
	var g := clampi(grade, 0, 6)
	return maxi(2, roundi(2.0 * pow(2.2, float(g))))

static func automatic_groups(items: Array, grade: int) -> Array:
	var groups := {}
	for item: Dictionary in items:
		if item.grade != grade or item.get("locked", false) or not Loot.is_identified(item):
			continue
		if not groups.has(item.design):
			groups[item.design] = []
		groups[item.design].append(item)
	return groups.values().filter(func(group: Array): return group.size() >= FUSION_COUNT)

static func can_receive(bag: Array, automatic: bool, incoming: Dictionary) -> bool:
	if bag.size() < BAG_CAPACITY:
		return true
	if not automatic or bag.size() > BAG_CAPACITY:
		return false
	var pending := bag.duplicate()
	if incoming.has("id"):
		pending.append(incoming)
	else:
		# 구매 전 상품에는 인스턴스가 없으므로 실제 생성될 감정 상태를 사용한다.
		pending.append({"design":incoming.design, "grade":incoming.grade, "identified":not Loot.starts_unidentified(incoming.grade)})
	# 유효한 만석 가방에 한 개만 들어온다. 어느 도안이든 첫 합성으로 두 칸이 확보된다.
	for grade in MYTHIC_GRADE:
		if not automatic_groups(pending, grade).is_empty():
			return true
	return false

static func _worn(data: Dictionary, slot: String) -> Dictionary:
	if slot == "weapon":
		return data.equipped
	return data.get("gear_slots", {}).get(slot, {})

static func slots(data: Dictionary) -> Dictionary:
	var result := {}
	for slot: String in SLOTS:
		result[slot] = Loot.describe(_worn(data, slot))
	return result

static func _add_stats(total: Dictionary, item: Dictionary) -> void:
	for stat in Loot.STATS:
		total[stat] += item.get(stat, 0)

static func bonuses(data: Dictionary) -> Dictionary:
	var eff := {}
	for key: String in Loot.EFFECT_KEYS:
		eff[key] = 0 if key in Loot.EFFECT_INT_KEYS else 0.0
	var total := {"atk":4 if data.equipped.is_empty() else 0, "crit":0, "defense":0, "max_hp":0, "speed":0.0,
		"effects":eff, "active_sets":[]}
	var set_counts := {}
	for slot: String in SLOTS:
		var item := _worn(data, slot)
		_add_stats(total, item)
		var design := int(item.get("design", -1))
		var passive := Loot.effects(design)
		for effect: String in passive:
			if eff.has(effect):
				eff[effect] = float(eff[effect]) + float(passive[effect])
		var sid := Loot.set_id_of(design)
		if not sid.is_empty():
			set_counts[sid] = int(set_counts.get(sid, 0)) + 1
	var active_sets: Array[Dictionary] = []
	for sid: String in set_counts:
		var count := int(set_counts[sid])
		var sdef: Dictionary = Loot.SETS.get(sid, {})
		if sdef.is_empty():
			continue
		for tier_val in [2, 4]:
			if count >= tier_val:
				var tier_data: Dictionary = sdef.get(str(tier_val), {})
				var stats_bonus: Dictionary = tier_data.get("stats", {})
				for stat_key: String in stats_bonus:
					total[stat_key] = total[stat_key] + stats_bonus[stat_key]
				var eff_bonus: Dictionary = tier_data.get("effects", {})
				for ek: String in eff_bonus:
					if eff.has(ek):
						eff[ek] = float(eff[ek]) + float(eff_bonus[ek])
		if count >= 1:
			var info := Loot.set_info(sid)
			info["count"] = count
			info["active_2"] = count >= 2
			info["active_4"] = count >= 4
			active_sets.append(info)
	for effect: String in Loot.EFFECT_CAPS:
		eff[effect] = minf(float(eff[effect]), float(Loot.EFFECT_CAPS[effect]))
	for ik: String in Loot.EFFECT_INT_KEYS:
		eff[ik] = int(roundi(float(eff[ik])))
	total.active_sets = active_sets
	var job := str(data.get("progression", {}).get("job", "warrior"))
	var family := Loot.kind(int(data.equipped.get("design", -1)))
	var armor := Loot.catalog(int(_worn(data, "armor").get("design", -1)))
	var armor_class := str(armor.get("armor_class", ""))
	total.weapon_family = family
	total.weapon_factor = 1.0 if family.is_empty() or WEAPON_JOBS.get(family) == job else 0.75
	total.defense_factor = 1.15 if job == "warrior" and armor_class == "heavy" else 1.0
	total.magic_factor = 1.0
	total.speed_factor = 1.0
	if job == "mage":
		total.magic_factor = float({"cloth":1.15, "heavy":0.80}.get(armor_class, 1.0))
	if job == "archer":
		total.speed_factor = float({"light":1.08, "heavy":0.88}.get(armor_class, 1.0))
	return total

static func _stats_for_slots(worn: Dictionary, progression: Dictionary) -> Dictionary:
	return Growth.stats(progression, bonuses({"equipped":worn.get("weapon", {}), "gear_slots":worn, "progression":progression}))

static func compared_stats(item: Dictionary, equipment: Dictionary, progression: Dictionary) -> Dictionary:
	var slot := Loot.slot(int(item.get("design", -1)))
	if slot.is_empty() or progression.is_empty() or not Loot.is_identified(item):
		return {}
	if slot == "shield" and Loot.kind(equipment.get("weapon", {}).get("design",-1)) in Loot.TWO_HANDED:
		return {}
	var after := equipment.duplicate()
	after[slot] = item
	if Loot.kind(int(item.design)) in Loot.TWO_HANDED:
		after.erase("shield")
	return _stats_for_slots(after, progression)

static func compare_text(item: Dictionary, equipment: Dictionary, progression: Dictionary = {}) -> String:
	if not Loot.is_identified(item):
		return Loot.caption("SEALED_COMPARISON")
	var slot := Loot.slot(item.design)
	var weapon: Dictionary = equipment.get("weapon", {})
	if slot == "shield" and Loot.kind(weapon.get("design", -1)) in Loot.TWO_HANDED:
		return Loot.caption("TWO_HANDS_BUSY")
	var build := Growth.fresh() if progression.is_empty() else progression
	var before := _stats_for_slots(equipment, build)
	var after := compared_stats(item, equipment, build)
	if after.is_empty():
		return ""
	var delta := {}
	for stat: String in Loot.STATS:
		delta[stat] = float(after.get(stat,0)) - float(before.get(stat,0))
	var base_text := Loot.stat_delta_text(delta)
	var spell_delta := int(after.spell_power) - int(before.spell_power)
	if spell_delta:
		var spell_text := Loot.caption("STAT_SPELL_DELTA") % spell_delta
		base_text = spell_text if base_text == Loot.caption("SAME_STATS") else base_text + " · " + spell_text
	var eff_parts := PackedStringArray()
	for effect: String in Loot.EFFECT_KEYS:
		var diff := float(after.effects.get(effect, 0.0)) - float(before.effects.get(effect, 0.0))
		if effect in Loot.EFFECT_INT_KEYS:
			if roundi(diff) != 0:
				eff_parts.append(Loot.caption("DELTA_" + effect.to_upper()) % roundi(diff))
		elif not is_zero_approx(diff):
			var pct := roundi((-diff if effect == "cdr" else diff) * 100.0)
			if pct != 0:
				eff_parts.append(Loot.caption("DELTA_" + effect.to_upper()) % pct)
	var before_sets := {}
	for entry: Dictionary in before.get("active_sets", []):
		before_sets[str(entry.id)] = int(entry.count)
	var after_sets := {}
	for entry: Dictionary in after.get("active_sets", []):
		after_sets[str(entry.id)] = int(entry.count)
	for sid: String in after_sets:
		var prev_c := int(before_sets.get(sid, 0))
		var next_c := int(after_sets[sid])
		if (prev_c < 2 and next_c >= 2) or (prev_c < 4 and next_c >= 4):
			eff_parts.append(Loot.caption("SET_TIER_DELTA") % [Loot.caption("SET_" + sid.to_upper()), prev_c, next_c])
	for sid: String in before_sets:
		var prev_c := int(before_sets[sid])
		var next_c := int(after_sets.get(sid, 0))
		if (prev_c >= 2 and next_c < 2) or (prev_c >= 4 and next_c < 4):
			eff_parts.append(Loot.caption("SET_TIER_DELTA") % [Loot.caption("SET_" + sid.to_upper()), prev_c, next_c])
	if eff_parts.is_empty():
		return base_text
	if base_text == Loot.caption("SAME_STATS"):
		return " · ".join(eff_parts)
	return base_text + " · " + " · ".join(eff_parts)

static func equipped_item(data: Dictionary, id: int) -> Dictionary:
	for slot: String in SLOTS:
		var item := _worn(data, slot)
		if item.get("id", -2) == id and not item.is_empty():
			return item
	return {}

static func valid_slots(data: Dictionary) -> bool:
	if not data.get("equipped") is Dictionary or not data.get("gear_slots", {}) is Dictionary:
		return false
	var gear: Dictionary = data.get("gear_slots", {})
	for slot in gear:
		if slot == "weapon" or slot not in SLOTS or not gear[slot] is Dictionary:
			return false
	var seen := {}
	for slot: String in SLOTS:
		var item := _worn(data, slot)
		if item.is_empty():
			continue
		if not item.get("id") is int or item.id <= 0 or seen.has(item.id):
			return false
		if not item.get("design") is int or Loot.slot(item.design) != slot:
			return false
		if not item.get("grade") is int or item.grade < 0 or item.grade > 6:
			return false
		if not item.get("order") is int or not item.get("locked") is bool:
			return false
		if not item.get("atk") is int or item.atk < 0 or not item.get("crit") is int or item.crit < 0:
			return false
		for stat in ["max_hp", "defense"]:
			var sv: Variant = item.get(stat, 0)
			if not sv is int or sv < 0:
				return false
		var spdv: Variant = item.get("speed", 0)
		if typeof(spdv) not in [TYPE_FLOAT, TYPE_INT] or not is_finite(float(spdv)) or float(spdv) < 0.0:
			return false
		seen[item.id] = true
	return _worn(data, "shield").is_empty() or Loot.kind(data.equipped.get("design", -1)) not in Loot.TWO_HANDED

static func _stow(data: Dictionary, slot: String) -> void:
	var item := _worn(data, slot)
	if item.is_empty():
		return
	data.bag.append(item)
	if slot == "weapon":
		data.equipped = {}
	else:
		data.gear_slots.erase(slot)

# 이 함수들은 세션의 거래 사본만 수정한다. 합성 후 최종 가방 용량과 저장은 세션에서 확인한다.
static func equip(data: Dictionary, item: Dictionary) -> String:
	var index: int = data.bag.find(item)
	if index < 0:
		return "UNAVAILABLE"
	var actual: Dictionary = data.bag[index]
	if not Loot.is_identified(actual):
		return "APPRAISAL_REQUIRED"
	var slot := Loot.slot(actual.design)
	if slot.is_empty():
		return "UNAVAILABLE"
	if slot == "shield" and Loot.kind(data.equipped.get("design", -1)) in Loot.TWO_HANDED:
		return "TWO_HANDS_BUSY"
	data.bag.remove_at(index)
	_stow(data, slot)
	if slot == "weapon":
		if Loot.kind(actual.design) in Loot.TWO_HANDED:
			_stow(data, "shield")
		data.equipped = actual
	else:
		if not data.has("gear_slots"):
			data.gear_slots = {}
		data.gear_slots[slot] = actual
	return ""

static func unequip(data: Dictionary, id: int = -1) -> String:
	if id == -1:
		id = data.equipped.get("id", -1)
	var item := equipped_item(data, id)
	if item.is_empty():
		return "UNAVAILABLE"
	_stow(data, Loot.slot(item.design))
	return ""

static func town_designs(data: Dictionary) -> Array:
	var designs := Loot.TOWN_DESIGNS.duplicate()
	var cleared_regions := {}
	var routes: Array = data.get("routes", [])
	for index in routes.size():
		if routes[index].get("cleared", false):
			cleared_regions[index % 6] = true
	for region in 6:
		if cleared_regions.has(region):
			designs.append_array(Loot.regional_pool(region))
	return designs

static func _offer_price(design: int, regional: bool, _index: int = 0) -> int:
	var base_index := Loot.TOWN_DESIGNS.find(design)
	var base_price := 0
	if base_index >= 0:
		base_price = TOWN_PRICES[base_index]
	else:
		var profile := Loot.catalog(design)
		base_price = 34 if profile.artifact else 18 + int(profile.region) * 2
		if Loot.kind(design) in ["staff", "armor", "necklace"]:
			base_price += 4
	if regional:
		return roundi(float(base_price) * TRAVELER_G1_MULT)
	return base_price

static func offers(vendor: String, traveler: Dictionary, data: Dictionary = {}) -> Array[Dictionary]:
	var products: Array[Dictionary] = []
	var regional := vendor == "traveler"
	var region := int(traveler.get("region", -1))
	if regional and (not traveler.get("available", false) or region < 0 or region >= Loot.REGIONAL_DESIGNS.size()):
		return products
	if vendor not in ["shop", "traveler"]:
		return products
	var designs: Array = Loot.REGIONAL_DESIGNS[region].duplicate() if regional else town_designs(data)
	if regional:
		var artifacts: Array = Loot.ARTIFACT_DESIGNS[region]
		designs.append(artifacts[posmod(int(traveler.get("visit", 0)), artifacts.size())])
	var grade := 1 if regional else 0
	for index in designs.size():
		var design: int = designs[index]
		var product := Loot.design_view(design, grade)
		product.price = _offer_price(design, regional, index)
		product.sold = regional and (design in traveler.get("sold_designs", []) or (index == 0 and traveler.get("sold", false)))
		product.stock = (0 if product.sold else 1) if regional else -1
		product.source = "traveler" if regional else ("basic" if design in Loot.TOWN_DESIGNS else "commission")
		product.rotation = int(traveler.get("visit", 0)) if regional else 0
		product.stat_text = Loot.range_text(design, grade)
		products.append(product)
	return products

static func buy(data: Dictionary, vendor: String, design: int = -1) -> String:
	var vendor_stock: Dictionary = data.get("field_merchant", {}) if vendor == "field_merchant" else data.traveler
	var products := offers("traveler" if vendor == "field_merchant" else vendor, vendor_stock, data)
	var offer: Dictionary = {}
	for product in products:
		if design == -1 or product.design == design:
			offer = product
			break
	if offer.is_empty():
		return "UNAVAILABLE"
	if offer.sold:
		return "SOLD_OUT"
	if data.coins < offer.price:
		return "LOW_COINS"
	var rng := RandomNumberGenerator.new()
	rng.state = data.rng.shop
	data.bag.append(Loot.weapon(data.next_id, offer.design, offer.grade, rng))
	data.rng.shop = rng.state
	data.next_id += 1
	data.coins -= offer.price
	if vendor in ["traveler", "field_merchant"]:
		if not vendor_stock.has("sold_designs"):
			vendor_stock.sold_designs = []
		vendor_stock.sold_designs.append(offer.design)
		if offer.design == products[0].design:
			vendor_stock.sold = true
	return ""
