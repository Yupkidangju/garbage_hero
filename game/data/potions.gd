extends RefCounted

const TEXT: Translation = preload("res://data/potion_ko.tres")
const PRICE := 6
const CAPACITY := 20
const DROP_LIMIT := 48
const COOLDOWN := 8.0
const SLOT_COUNT := 3
const IDS := ["hp_potion", "mp_potion", "atk_elixir", "swift_elixir", "guard_elixir", "return_scroll"]
const EXTRA_IDS := ["mp_potion", "atk_elixir", "swift_elixir", "guard_elixir", "return_scroll"]
const DEFS := {
	"hp_potion": {"price": 6, "cooldown": 8.0, "glyph": "potion", "name_key": "NAME", "desc_key": "DESC_hp_potion", "elixir": ""},
	"mp_potion": {"price": 6, "cooldown": 8.0, "glyph": "mp_potion", "name_key": "NAME_mp_potion", "desc_key": "DESC_mp_potion", "elixir": ""},
	"atk_elixir": {"price": 14, "cooldown": 35.0, "glyph": "atk_elixir", "name_key": "NAME_atk_elixir", "desc_key": "DESC_atk_elixir", "elixir": "elixir_atk"},
	"swift_elixir": {"price": 14, "cooldown": 35.0, "glyph": "swift_elixir", "name_key": "NAME_swift_elixir", "desc_key": "DESC_swift_elixir", "elixir": "elixir_swift"},
	"guard_elixir": {"price": 14, "cooldown": 35.0, "glyph": "guard_elixir", "name_key": "NAME_guard_elixir", "desc_key": "DESC_guard_elixir", "elixir": "elixir_guard"},
	"return_scroll": {"price": 12, "cooldown": 5.0, "glyph": "return_scroll", "name_key": "NAME_return_scroll", "desc_key": "DESC_return_scroll", "elixir": ""},
}


static func valid_id(item_id: String) -> bool:
	return DEFS.has(item_id)


static func price_of(item_id: String) -> int:
	return int(DEFS[item_id].price) if DEFS.has(item_id) else PRICE


static func cooldown_of(item_id: String) -> float:
	return float(DEFS[item_id].cooldown) if DEFS.has(item_id) else COOLDOWN


static func caption(key: String) -> String:
	return TEXT.get_message(key)


static func fresh_consumables() -> Dictionary:
	var counts := {}
	for id: String in EXTRA_IDS:
		counts[id] = 0
	return {"counts": counts, "slots": ["hp_potion", "mp_potion", ""]}


static func initialize(data: Dictionary) -> void:
	if not data.has("potions"):
		# 파생 난수는 기존 전리품 난수의 진행을 소비하지 않는다.
		data.potions = {"count": 0, "assigned": true, "rng": int(data.rng.loot) ^ 0x51057EA}
	if not data.has("consumables"):
		var cons := fresh_consumables()
		cons.slots[0] = "hp_potion" if bool(data.potions.get("assigned", true)) else ""
		data.consumables = cons


static func migrate_v5(data: Dictionary) -> void:
	initialize(data)
	var cons: Dictionary = data.consumables
	if not cons.get("counts") is Dictionary:
		cons.counts = {}
	for id: String in EXTRA_IDS:
		cons.counts[id] = clampi(int(cons.counts.get(id, 0)), 0, CAPACITY)
	if not cons.get("slots") is Array:
		cons.slots = ["hp_potion", "mp_potion", ""]
	while cons.slots.size() < SLOT_COUNT:
		cons.slots.append("")
	if cons.slots.size() > SLOT_COUNT:
		cons.slots.resize(SLOT_COUNT)
	if not bool(data.potions.get("assigned", true)):
		for i in cons.slots.size():
			if cons.slots[i] == "hp_potion":
				cons.slots[i] = ""
	else:
		if not cons.slots.has("hp_potion"):
			var empty_idx: int = cons.slots.find("")
			cons.slots[empty_idx if empty_idx >= 0 else 0] = "hp_potion"
	data.potions.assigned = cons.slots.has("hp_potion")


static func valid(data: Dictionary) -> bool:
	var potions: Variant = data.get("potions")
	return potions is Dictionary and potions.get("count") is int and int(potions.count) >= 0 \
		and int(potions.count) <= CAPACITY and potions.get("assigned") is bool and potions.get("rng") is int


static func valid_consumables(cons: Variant, potions: Variant) -> bool:
	if not cons is Dictionary or not potions is Dictionary:
		return false
	if cons.size() != 2:
		return false
	for ck in cons.keys():
		if not (ck is String):
			return false
	var counts: Variant = cons.get("counts")
	var slots: Variant = cons.get("slots")
	if not counts is Dictionary or counts.size() != EXTRA_IDS.size():
		return false
	for ck in counts.keys():
		if not (ck is String):
			return false
	for id: String in EXTRA_IDS:
		if not counts.get(id) is int or int(counts[id]) < 0 or int(counts[id]) > CAPACITY:
			return false
	if not slots is Array or slots.size() != SLOT_COUNT:
		return false
	var seen := {}
	for s in slots:
		if not s is String:
			return false
		if s == "":
			continue
		if not DEFS.has(s) or seen.has(s):
			return false
		seen[s] = true
	return bool(potions.get("assigned", false)) == slots.has("hp_potion")


static func count_of(data: Dictionary, item_id: String) -> int:
	if item_id == "hp_potion":
		return int(data.get("potions", {}).get("count", 0))
	return int(data.get("consumables", {}).get("counts", {}).get(item_id, 0))


static func set_count(data: Dictionary, item_id: String, value: int) -> void:
	var clamped := clampi(value, 0, CAPACITY)
	if item_id == "hp_potion":
		data.potions.count = clamped
		return
	if not data.has("consumables"):
		migrate_v5(data)
	data.consumables.counts[item_id] = clamped


static func slots_of(data: Dictionary) -> Array[String]:
	var out: Array[String] = ["", "", ""]
	var raw: Array = data.get("consumables", {}).get("slots", ["hp_potion" if bool(data.get("potions", {}).get("assigned", true)) else "", "mp_potion", ""])
	for i in mini(SLOT_COUNT, raw.size()):
		out[i] = str(raw[i])
	return out


static func assign_slot(data: Dictionary, slot: int, item_id: String) -> bool:
	if slot < 0 or slot >= SLOT_COUNT:
		return false
	if item_id != "" and not DEFS.has(item_id):
		return false
	if not data.has("consumables"):
		migrate_v5(data)
	var slots: Array = data.consumables.slots
	if item_id != "":
		var prev: int = slots.find(item_id)
		if prev >= 0 and prev != slot:
			slots[prev] = slots[slot]
	slots[slot] = item_id
	data.potions.assigned = slots.has("hp_potion")
	return true


static func view(data: Dictionary) -> Dictionary:
	var potions: Dictionary = data.get("potions", {})
	return {"count": int(potions.get("count", 0)), "assigned": bool(potions.get("assigned", true)), "price": PRICE, "capacity": CAPACITY}


static func consumables_view(data: Dictionary, cooldowns: Dictionary = {}) -> Dictionary:
	var slots := slots_of(data)
	var items := {}
	for id: String in IDS:
		var def: Dictionary = DEFS[id]
		items[id] = {
			"id": id,
			"name": caption(str(def.name_key)),
			"description": caption(str(def.desc_key)),
			"count": count_of(data, id),
			"price": int(def.price),
			"capacity": CAPACITY,
			"cooldown": float(def.cooldown),
			"remaining": maxf(0.0, float(cooldowns.get(id, 0.0))),
			"glyph": str(def.glyph),
			"slot": slots.find(id),
		}
	return {"slots": slots, "items": items, "order": IDS.duplicate()}


static func maybe_drop(data: Dictionary, route: Dictionary, kind: String, pos: Vector3) -> void:
	if kind == "normal":
		var rng := RandomNumberGenerator.new()
		rng.state = data.potions.rng
		var succeeds := rng.randf() < 0.08
		data.potions.rng = rng.state
		if not succeeds:
			return
	var drops: Array = route.get_or_add("potion_drops", [])
	drops.append({"id": data.next_id, "pos": pos + Vector3(-0.35, 0, 0)})
	data.next_id += 1
	if drops.size() > DROP_LIMIT:
		drops.pop_front()


static func recovery(max_hp: int) -> int:
	# 20으로 나누어 계산하면 큰 저장값에서도 정수 곱셈이 넘치지 않는다.
	@warning_ignore("integer_division")
	return (max_hp / 20) * 7 + ((max_hp % 20) * 7 + 19) / 20


static func mp_recovery(max_mp: int) -> int:
	return maxi(10, roundi(float(max_mp) * 0.40))
