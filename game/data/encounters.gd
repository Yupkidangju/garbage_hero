extends RefCounted
## v0.6.0 Phase 5 조우·정예 특성 6종·네임드 필드 중급보스 18종·출현률 순수 데이터 모듈.

const NAMES: Translation = preload("res://data/monsters_ko.tres")

const WAVE_COOLDOWN := 45.0
const NAMED_COOLDOWN := 60.0
const MAX_EVENT_OVERFLOW := 6
const SAFE_ENTRY_DIST := 18.0
const SAFE_SERVICE_DIST := 14.0
const SAFE_WAYPOINT_DIST := 12.0
const NAMED_MIN_ENTRY_DIST := 28.0

const RATES := [
	{"mixed_pack": 0.12, "wave": 0.04, "named": 0.03, "boss_escort": 0.08},
	{"mixed_pack": 0.17, "wave": 0.065, "named": 0.045, "boss_escort": 0.13},
	{"mixed_pack": 0.22, "wave": 0.09, "named": 0.065, "boss_escort": 0.19},
	{"mixed_pack": 0.26, "wave": 0.115, "named": 0.085, "boss_escort": 0.25},
	{"mixed_pack": 0.30, "wave": 0.14, "named": 0.10, "boss_escort": 0.30},
]

const AFFIX_IDS := ["fiery", "frost", "venom", "aegis", "frenzied", "vanguard"]

const ELITE_AFFIXES := {
	"fiery": {"color": "ff8a47", "status": "burn", "status_dur": 4.0, "name_key": "AFFIX_fiery"},
	"frost": {"color": "75dcf5", "status": "chill", "status_dur": 3.5, "name_key": "AFFIX_frost"},
	"venom": {"color": "7fd65c", "status": "poison", "status_dur": 5.0, "name_key": "AFFIX_venom"},
	"aegis": {"color": "6ed0d8", "status": "", "status_dur": 0.0, "name_key": "AFFIX_aegis"},
	"frenzied": {"color": "e85b68", "status": "", "status_dur": 0.0, "name_key": "AFFIX_frenzied"},
	"vanguard": {"color": "ffd37a", "status": "", "status_dur": 0.0, "name_key": "AFFIX_vanguard"},
}

const NAMED := [
	[
		{"id": "forest_tusk", "region": 0, "slot": 0, "base_index": 2, "species": "boar", "behavior": "charge", "affix": "frenzied", "hp_mult": 2.45, "power_mult": 1.38, "escorts": [0, 1, 3], "aura": "e85b68"},
		{"id": "forest_reaper", "region": 0, "slot": 1, "base_index": 6, "species": "branch_mantis", "behavior": "branch_shear", "affix": "venom", "hp_mult": 2.6, "power_mult": 1.42, "escorts": [1, 4, 5], "aura": "7fd65c"},
		{"id": "forest_bastion", "region": 0, "slot": 2, "base_index": 8, "species": "logsnail", "behavior": "log_guard", "affix": "aegis", "hp_mult": 2.75, "power_mult": 1.35, "escorts": [0, 7, 9], "aura": "6ed0d8"},
	],
	[
		{"id": "desert_sting", "region": 1, "slot": 0, "base_index": 1, "species": "scorpion", "behavior": "shards", "affix": "venom", "hp_mult": 2.5, "power_mult": 1.4, "escorts": [0, 2, 4], "aura": "7fd65c"},
		{"id": "desert_gale", "region": 1, "slot": 1, "base_index": 6, "species": "dune_vulture", "behavior": "crosswind", "affix": "vanguard", "hp_mult": 2.55, "power_mult": 1.42, "escorts": [0, 1, 5], "aura": "ffd37a"},
		{"id": "desert_citadel", "region": 1, "slot": 2, "base_index": 8, "species": "sandshield", "behavior": "sand_guard", "affix": "aegis", "hp_mult": 2.8, "power_mult": 1.36, "escorts": [2, 7, 9], "aura": "6ed0d8"},
	],
	[
		{"id": "grave_warden", "region": 2, "slot": 0, "base_index": 4, "species": "armor", "behavior": "cleave", "affix": "frenzied", "hp_mult": 2.55, "power_mult": 1.44, "escorts": [0, 1, 2], "aura": "e85b68"},
		{"id": "grave_fang", "region": 2, "slot": 1, "base_index": 5, "species": "bonehound", "behavior": "bone_pounce", "affix": "frost", "hp_mult": 2.45, "power_mult": 1.42, "escorts": [1, 3, 6], "aura": "75dcf5"},
		{"id": "grave_reliquary", "region": 2, "slot": 2, "base_index": 7, "species": "coffin", "behavior": "coffin_latch", "affix": "aegis", "hp_mult": 2.8, "power_mult": 1.38, "escorts": [2, 8, 9], "aura": "6ed0d8"},
	],
	[
		{"id": "swamp_captain", "region": 3, "slot": 0, "base_index": 0, "species": "spearman", "behavior": "thrust", "affix": "vanguard", "hp_mult": 2.5, "power_mult": 1.4, "escorts": [1, 2, 4], "aura": "ffd37a"},
		{"id": "swamp_croaker", "region": 3, "slot": 1, "base_index": 1, "species": "toad", "behavior": "poison", "affix": "venom", "hp_mult": 2.6, "power_mult": 1.42, "escorts": [2, 5, 6], "aura": "7fd65c"},
		{"id": "swamp_maw", "region": 3, "slot": 2, "base_index": 8, "species": "bogclam", "behavior": "clam_snap", "affix": "aegis", "hp_mult": 2.8, "power_mult": 1.4, "escorts": [3, 7, 9], "aura": "6ed0d8"},
	],
	[
		{"id": "snow_charger", "region": 4, "slot": 0, "base_index": 3, "species": "bellgoat", "behavior": "double_charge", "affix": "frost", "hp_mult": 2.55, "power_mult": 1.44, "escorts": [0, 1, 4], "aura": "75dcf5"},
		{"id": "snow_crusher", "region": 4, "slot": 1, "base_index": 2, "species": "mitten", "behavior": "pound", "affix": "aegis", "hp_mult": 2.75, "power_mult": 1.42, "escorts": [1, 5, 6], "aura": "6ed0d8"},
		{"id": "snow_tempest", "region": 4, "slot": 2, "base_index": 9, "species": "owlfrost", "behavior": "snow_cross", "affix": "vanguard", "hp_mult": 2.6, "power_mult": 1.46, "escorts": [4, 7, 8], "aura": "ffd37a"},
	],
	[
		{"id": "volcano_titan", "region": 5, "slot": 0, "base_index": 5, "species": "slaggolem", "behavior": "seismic", "affix": "fiery", "hp_mult": 2.65, "power_mult": 1.46, "escorts": [0, 1, 3], "aura": "ff8a47"},
		{"id": "volcano_kiln", "region": 5, "slot": 1, "base_index": 6, "species": "slaglobster", "behavior": "smelt", "affix": "frenzied", "hp_mult": 2.6, "power_mult": 1.48, "escorts": [2, 4, 7], "aura": "e85b68"},
		{"id": "volcano_pylon", "region": 5, "slot": 2, "base_index": 9, "species": "obsidianspire", "behavior": "eruption", "affix": "aegis", "hp_mult": 2.8, "power_mult": 1.5, "escorts": [1, 3, 8], "aura": "6ed0d8"},
	],
]


static func rate(difficulty: int, kind: String) -> float:
	var row: Dictionary = RATES[clampi(difficulty, 0, RATES.size() - 1)]
	return float(row.get(kind, 0.0))


static func wave_count(difficulty: int) -> int:
	return 2 if difficulty <= 1 else 3


static func boss_escort_count(difficulty: int) -> int:
	return 1 if difficulty <= 1 else 2


static func named_escort_count(difficulty: int) -> int:
	if difficulty <= 0:
		return 3
	return 4 if difficulty <= 2 else 5


static func affix_ids() -> Array:
	return AFFIX_IDS.duplicate()


static func affix_def(id: String) -> Dictionary:
	return ELITE_AFFIXES.get(id, {})


static func affix_label(id: String) -> String:
	var key := "AFFIX_" + id
	var text := NAMES.get_message(key)
	return id if text == key or text.is_empty() else text


static func named_for_region(region: int) -> Array:
	if region < 0 or region >= NAMED.size():
		return []
	return NAMED[region]


static func all_named() -> Array:
	var out := []
	for region_list: Array in NAMED:
		out.append_array(region_list)
	return out


static func named_by_id(id: String) -> Dictionary:
	for region_list: Array in NAMED:
		for entry: Dictionary in region_list:
			if str(entry.id) == id:
				return entry
	return {}


static func named_label(id: String) -> String:
	var key := "NAMED_" + id
	var text := NAMES.get_message(key)
	return id if text == key or text.is_empty() else text
