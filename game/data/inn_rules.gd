extends RefCounted
## 여관 숙박 및 선택 원정 버프 3종 규칙 (Save Schema v5에서 inn_buff String으로 영속화, 필드 귀환·사망·슬롯 교체 시 해제).

const REST_COST := 5
const BUFF_ORDER := ["stamina", "focus", "breeze"]
const BUFFS := {
	"stamina": {"cost": 12, "hp_pct": 0.20, "hp_min": 25},
	"focus": {"cost": 15, "power_pct": 0.15, "power_min": 2},
	"breeze": {"cost": 15, "speed_pct": 0.12, "xp_pct": 0.20},
}


static func valid_buff(id: String) -> bool:
	return BUFFS.has(id)


static func cost(id: String) -> int:
	return int(BUFFS[id].cost) if BUFFS.has(id) else 0


static func apply_stats(base_stats: Dictionary, buff_id: String) -> Dictionary:
	if not BUFFS.has(buff_id):
		return base_stats
	var out := base_stats.duplicate(true)
	match buff_id:
		"stamina":
			var cur_hp := int(out.get("max_hp", 100))
			var gain := maxi(int(BUFFS.stamina.hp_min), roundi(float(cur_hp) * float(BUFFS.stamina.hp_pct)))
			out.max_hp = cur_hp + gain
		"focus":
			var cur_atk := int(out.get("atk", 1))
			var cur_sp := int(out.get("spell_power", cur_atk))
			out.atk = cur_atk + maxi(int(BUFFS.focus.power_min), roundi(float(cur_atk) * float(BUFFS.focus.power_pct)))
			out.spell_power = cur_sp + maxi(int(BUFFS.focus.power_min), roundi(float(cur_sp) * float(BUFFS.focus.power_pct)))
		"breeze":
			out.speed = float(out.get("speed", 5.0)) * (1.0 + float(BUFFS.breeze.speed_pct))
	return out


static func xp_multiplier(buff_id: String) -> float:
	if buff_id == "breeze":
		return 1.0 + float(BUFFS.breeze.xp_pct)
	return 1.0


static func describe(buff_id: String) -> Dictionary:
	if not BUFFS.has(buff_id):
		return {}
	var data: Dictionary = BUFFS[buff_id].duplicate()
	data["id"] = buff_id
	return data
