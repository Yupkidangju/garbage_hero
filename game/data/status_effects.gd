extends RefCounted
## 공용 상태이상 6종(burn/chill/poison/stun/shield/berserk) 및 영약 버프 3종 프레임워크.

const HUD_TEXT: Translation = preload("res://data/hud_ko.tres")
const STATUS_IDS := ["burn", "chill", "poison", "stun", "shield", "berserk"]
const ELIXIR_IDS := ["elixir_atk", "elixir_swift", "elixir_guard"]
const ALL_IDS := ["burn", "chill", "poison", "stun", "shield", "berserk", "elixir_atk", "elixir_swift", "elixir_guard"]
const STUN_IMMUNE_DURATION := 3.0

const DEFS := {
	"burn": {"duration": 4.0, "tick": 1.0, "power": 5.0, "color": Color("#f27935"), "glyph": "status_burn"},
	"chill": {"duration": 4.0, "tick": 0.0, "power": 0.30, "color": Color("#70d6f0"), "glyph": "status_chill"},
	"poison": {"duration": 5.0, "tick": 1.0, "power": 4.0, "color": Color("#7fd65c"), "glyph": "status_poison"},
	"stun": {"duration": 1.2, "tick": 0.0, "power": 0.0, "color": Color("#f6d24f"), "glyph": "status_stun"},
	"shield": {"duration": 6.0, "tick": 0.0, "power": 25.0, "color": Color("#6ed0d8"), "glyph": "status_shield"},
	"berserk": {"duration": 6.0, "tick": 0.0, "power": 0.25, "color": Color("#e84c5c"), "glyph": "status_berserk"},
	"elixir_atk": {"duration": 30.0, "tick": 0.0, "power": 0.20, "color": Color("#f09a4b"), "glyph": "atk_elixir"},
	"elixir_swift": {"duration": 30.0, "tick": 0.0, "power": 0.20, "color": Color("#66e0c2"), "glyph": "swift_elixir"},
	"elixir_guard": {"duration": 30.0, "tick": 0.0, "power": 0.25, "color": Color("#9ab4d8"), "glyph": "guard_elixir"},
}


static func valid_id(kind: String) -> bool:
	return DEFS.has(kind)


static func apply(map: Dictionary, kind: String, duration: float = -1.0, power: float = -1.0, is_boss: bool = false, is_mini: bool = false, is_elite: bool = false) -> bool:
	if not DEFS.has(kind) or not is_finite(duration) or not is_finite(power):
		return false
	var def: Dictionary = DEFS[kind]
	var dur := float(def.duration) if duration <= 0.0 else duration
	var pwr := float(def.power) if power < 0.0 else power
	if not is_finite(dur) or not is_finite(pwr) or dur <= 0.0:
		return false
	if kind == "shield" and pwr <= 0.0:
		return false
	if kind == "stun":
		if float(map.get("_stun_immune", 0.0)) > 0.0 or map.has("stun"):
			return false
		if is_boss:
			dur = minf(dur, 0.35)
		elif is_mini:
			dur = minf(dur, 0.50)
		else:
			dur = minf(dur, 1.20)
		if dur <= 0.0:
			return false
	if map.has(kind):
		var cur: Dictionary = map[kind]
		cur.remaining = maxf(float(cur.remaining), dur)
		cur.power = maxf(float(cur.power), pwr)
		cur.is_boss = bool(cur.get("is_boss", false)) or is_boss
		cur.is_mini = bool(cur.get("is_mini", false)) or is_mini
		cur.is_elite = bool(cur.get("is_elite", false)) or is_elite
		return true
	map[kind] = {
		"remaining": dur,
		"tick_timer": float(def.tick),
		"power": pwr,
		"is_boss": is_boss,
		"is_mini": is_mini,
		"is_elite": is_elite,
	}
	return true


static func tick(map: Dictionary, delta: float) -> Dictionary:
	if not is_finite(delta) or delta <= 0.0:
		return {"dot_damage": 0, "dot_kinds": [], "expired": []}
	var dt := delta
	var dot_damage := 0
	var dot_kinds: Array[String] = []
	var expired: Array[String] = []
	if map.has("_stun_immune"):
		var rem_imm := float(map["_stun_immune"]) - dt
		if rem_imm <= 0.0:
			map.erase("_stun_immune")
		else:
			map["_stun_immune"] = rem_imm
	for kind in ALL_IDS:
		if not map.has(kind):
			continue
		var entry: Dictionary = map[kind]
		var def: Dictionary = DEFS[kind]
		var rem_before := maxf(0.0, float(entry.remaining))
		var eff_dt := minf(dt, rem_before)
		var tick_interval := float(def.tick)
		if tick_interval > 0.0 and eff_dt > 0.0:
			var t_left := float(entry.tick_timer) - eff_dt
			while t_left <= 0.0:
				dot_damage += maxi(1, roundi(float(entry.power)))
				dot_kinds.append(kind)
				t_left += tick_interval
			entry.tick_timer = t_left
		entry.remaining = rem_before - dt
		if float(entry.remaining) <= 0.0:
			var was_heavy := bool(entry.get("is_boss", false)) or bool(entry.get("is_mini", false)) or bool(entry.get("is_elite", false))
			map.erase(kind)
			expired.append(kind)
			if kind == "stun" and was_heavy:
				map["_stun_immune"] = STUN_IMMUNE_DURATION
	return {"dot_damage": dot_damage, "dot_kinds": dot_kinds, "expired": expired}


static func absorb_shield(map: Dictionary, incoming: int) -> Dictionary:
	if incoming <= 0 or not map.has("shield"):
		return {"absorbed": 0, "remaining": maxi(0, incoming)}
	var entry: Dictionary = map["shield"]
	var pool := maxi(0, roundi(float(entry.power)))
	if pool <= 0:
		map.erase("shield")
		return {"absorbed": 0, "remaining": incoming}
	var absorbed := mini(pool, incoming)
	var left_pool := pool - absorbed
	if left_pool <= 0:
		map.erase("shield")
	else:
		entry.power = float(left_pool)
	return {"absorbed": absorbed, "remaining": incoming - absorbed}


static func shield_amount(map: Dictionary) -> int:
	if not map.has("shield"):
		return 0
	return maxi(0, roundi(float(map["shield"].power)))


static func is_stunned(map: Dictionary) -> bool:
	return map.has("stun") and float(map["stun"].remaining) > 0.0


static func speed_mult(map: Dictionary) -> float:
	var mult := 1.0
	if map.has("chill"):
		mult *= 0.70
	if map.has("berserk"):
		mult *= 1.15
	if map.has("elixir_swift"):
		mult *= 1.20
	return mult


static func attack_cadence_mult(map: Dictionary) -> float:
	return 0.75 if map.has("chill") else 1.0


static func damage_mult(map: Dictionary) -> float:
	var mult := 1.0
	if map.has("berserk"):
		mult *= 1.25
	if map.has("elixir_atk"):
		mult *= 1.20
	return mult


static func damage_taken_mult(map: Dictionary) -> float:
	return 0.75 if map.has("elixir_guard") else 1.0


static func cdr_bonus(map: Dictionary) -> float:
	return 0.15 if map.has("elixir_swift") else 0.0


static func heal_mult(map: Dictionary) -> float:
	return 0.65 if map.has("poison") else 1.0


static func label_for(kind: String) -> String:
	var key := "status_" + kind
	var txt := HUD_TEXT.get_message(key)
	return txt if not txt.is_empty() else kind


static func view_list(map: Dictionary) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for kind: String in ALL_IDS:
		if not map.has(kind):
			continue
		var entry: Dictionary = map[kind]
		var def: Dictionary = DEFS[kind]
		out.append({
			"id": kind,
			"label": label_for(kind),
			"remaining": maxf(0.0, float(entry.remaining)),
			"shield": maxi(0, roundi(float(entry.power))) if kind == "shield" else 0,
			"color": def.color,
			"glyph": str(def.glyph),
		})
	return out
