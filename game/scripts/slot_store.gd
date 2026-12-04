extends RefCounted

# 최신 파일을 쓰는 동안에도 이전 정상 파일을 그대로 읽을 수 있는 두 세대 저장.
const MAGIC = "GH01"
const SCHEMA = 3
const Growth = preload("res://data/progression.gd")
const Equipment = preload("res://scripts/equipment.gd")
const Loot = preload("res://data/loot_rules.gd")
const Quests = preload("res://data/quest_book.gd")
const BAG_LIMIT = 30
const CHEST_LIMIT = 120
const VALID_PHASES := ["hunt", "mini", "boss", "rest"]
var directory: String
var active_bank := -1
var unreadable := false
var recovered := false

func _init(folder: String) -> void:
	directory = ProjectSettings.globalize_path(folder).simplify_path()

func _path(bank: int) -> String:
	return directory.path_join("slot-v3-%d.sav" % bank)

func _digest(bytes: PackedByteArray) -> PackedByteArray:
	var hash := HashingContext.new()
	hash.start(HashingContext.HASH_SHA256)
	hash.update(bytes)
	return hash.finish()

func _read(path: String, schema: int = SCHEMA) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var file := FileAccess.open(path, FileAccess.READ)
	if not file or file.get_length() < 37 or file.get_buffer(4).get_string_from_ascii() != MAGIC:
		return {}
	var checksum := file.get_buffer(32)
	var bytes := file.get_buffer(file.get_length() - file.get_position())
	if _digest(bytes) != checksum:
		return {}
	var decoded: Variant = bytes_to_var(bytes)
	if not decoded is Dictionary or decoded.get("schema") != schema or not decoded.get("seq") is int:
		return {}
	for key in ["coins", "next_id", "active_route", "equipped", "bag", "chest", "auto", "first_merge", "forest_kills",
		"bonus_stage", "routes", "claimed", "traveler", "pending_traveler", "rng", "normal_receipts"]:
		if not decoded.has(key):
			return {}
	var quest_count: int = 7 if schema == 1 else (18 if schema == 2 else Quests.COUNT)
	if not decoded.routes is Array or decoded.routes.size() != 24 or not decoded.claimed is Array or decoded.claimed.size() != quest_count:
		return {}
	for claimed in decoded.claimed:
		if not claimed is bool:
			return {}
	if not _core_schema_valid(decoded, schema):
		return {}
	if schema >= 2:
		if not decoded.get("gear_slots") is Dictionary or not Equipment.valid_slots(decoded):
			return {}
		if not Growth.valid(decoded.get("progression")) or not Quests.valid_history(decoded.get("quest_history")):
			return {}
	if schema == SCHEMA and not _cache_records_valid(decoded):
		return {}
	return decoded

func _valid_item(item: Variant, seen: Dictionary, require_pos: bool, max_id_ref: Array) -> bool:
	if not item is Dictionary or item.is_empty():
		return false
	if not item.get("id") is int or item.id <= 0 or seen.has(item.id):
		return false
	if not item.get("design") is int or item.design < 0 or item.design >= Loot.BLUEPRINTS.size():
		return false
	if not item.get("grade") is int or item.grade < 0 or item.grade > 6:
		return false
	if not item.get("order") is int or item.order < 0 or not item.get("locked") is bool:
		return false
	if not item.get("atk") is int or item.atk < 0 or not item.get("crit") is int or item.crit < 0:
		return false
	for stat in ["max_hp", "defense"]:
		var v: Variant = item.get(stat, 0)
		if not v is int or v < 0:
			return false
	var spd: Variant = item.get("speed", 0.0)
	if typeof(spd) not in [TYPE_FLOAT, TYPE_INT] or not is_finite(float(spd)) or float(spd) < 0.0:
		return false
	if require_pos:
		var pos: Variant = item.get("pos")
		if not pos is Vector3 or not pos.is_finite():
			return false
	seen[item.id] = true
	if item.id > max_id_ref[0]:
		max_id_ref[0] = item.id
	return true

func _core_schema_valid(data: Dictionary, schema: int) -> bool:
	if not data.coins is int or data.coins < 0:
		return false
	if not data.next_id is int or data.next_id < 1:
		return false
	if not data.active_route is int or data.active_route < -1 or data.active_route >= 24:
		return false
	if not data.pending_traveler is int or data.pending_traveler < -1 or data.pending_traveler >= 6:
		return false
	if not data.auto is bool or not data.first_merge is bool:
		return false
	if not data.forest_kills is int or data.forest_kills < 0:
		return false
	if not data.bonus_stage is int or data.bonus_stage < 0 or data.bonus_stage > 3:
		return false
	if not data.bag is Array or data.bag.size() > BAG_LIMIT:
		return false
	if not data.chest is Array or data.chest.size() > CHEST_LIMIT:
		return false
	if not data.rng is Dictionary:
		return false
	for ch in ["loot", "merge", "shop"]:
		if not data.rng.get(ch) is int:
			return false
	if not data.traveler is Dictionary or not data.traveler.get("available") is bool:
		return false
	var t_reg: Variant = data.traveler.get("region", -1)
	if not t_reg is int or t_reg < -1 or t_reg >= 6:
		return false
	if data.traveler.has("sold_designs"):
		if not data.traveler.sold_designs is Array:
			return false
		for d_id in data.traveler.sold_designs:
			if not d_id is int or d_id < 0 or d_id >= Loot.BLUEPRINTS.size():
				return false
	if data.has("traveler_visits") and (not data.traveler_visits is int or data.traveler_visits < 0):
		return false
	if not data.normal_receipts is Dictionary:
		return false
	if data.has("normal_runs"):
		if not data.normal_runs is Dictionary:
			return false
		for prefix in data.normal_runs:
			if not prefix is String or not data.normal_runs[prefix] is Array:
				return false
			for pair in data.normal_runs[prefix]:
				if not pair is Array or pair.size() != 2 or not pair[0] is int or not pair[1] is int or pair[0] < 0 or pair[1] < pair[0]:
					return false
	var seen := {}
	var max_id := [0]
	if not data.equipped is Dictionary:
		return false
	if not data.equipped.is_empty():
		if not _valid_item(data.equipped, seen, false, max_id):
			return false
		if schema == 1 and Loot.slot(data.equipped.design) != "weapon":
			return false
	if schema >= 2:
		var gs: Variant = data.get("gear_slots", {})
		if not gs is Dictionary:
			return false
		for slot in gs:
			if not gs[slot] is Dictionary:
				return false
			if not gs[slot].is_empty() and not _valid_item(gs[slot], seen, false, max_id):
				return false
	for item in data.bag:
		if not _valid_item(item, seen, false, max_id):
			return false
	for item in data.chest:
		if not _valid_item(item, seen, false, max_id):
			return false
	for route in data.routes:
		if not route is Dictionary:
			return false
		if not route.get("phase") is String or route.phase not in VALID_PHASES:
			return false
		if not route.get("trace") is int or route.trace < 0 or route.trace >= 12:
			return false
		if not route.get("minis") is int or route.minis < 0 or route.minis > 2:
			return false
		if not route.get("cycle") is int or route.cycle < 1:
			return false
		if not route.get("rest") is int or route.rest < 0:
			return false
		if not route.get("cleared") is bool:
			return false
		if not route.get("drops") is Array:
			return false
		for drop in route.drops:
			if not _valid_item(drop, seen, true, max_id):
				return false
	return data.next_id > max_id[0]

func load_slot() -> Dictionary:
	unreadable = false
	recovered = false
	active_bank = -1
	var latest := {}
	var corrupt := false
	# 가장 최근 형식이 존재하면 그 두 세대만 복구한다. 이전 형식의 바이트는 보전한다.
	var schema := SCHEMA
	while schema > 1 and not FileAccess.file_exists(_schema_path(schema, 0)) and not FileAccess.file_exists(_schema_path(schema, 1)):
		schema -= 1
	for bank in 2:
		var path := _schema_path(schema, bank)
		var candidate := _read(path, schema)
		if candidate.is_empty():
			corrupt = corrupt or FileAccess.file_exists(path)
		elif latest.is_empty() or candidate.seq > latest.seq:
			latest = candidate
			active_bank = bank if schema == SCHEMA else -1
	unreadable = corrupt and latest.is_empty()
	recovered = corrupt and not latest.is_empty()
	return latest

func _schema_path(schema: int, bank: int) -> String:
	return directory.path_join("slot-%d.sav" % bank if schema == 1 else "slot-v%d-%d.sav" % [schema, bank])

func _cache_records_valid(data: Dictionary) -> bool:
	if not data.get("cache_cycles") is Dictionary or not data.quest_history.get("caches") is Dictionary:
		return false
	for route in data.cache_cycles:
		if not route is String or not route.is_valid_int() or str(route.to_int()) != route:
			return false
		var index: int = route.to_int()
		var receipts: Variant = data.cache_cycles[route]
		if index < 0 or index >= 24 or not receipts is Dictionary:
			return false
		for key in receipts:
			if not key is String or not Quests.FieldLayout.valid_cache(index % 6, key):
				return false
			if not receipts[key] is int or receipts[key] < 1 or receipts[key] > data.routes[index].cycle:
				return false
	return true

func commit(data: Dictionary) -> bool:
	if unreadable or DirAccess.make_dir_recursive_absolute(directory) != OK:
		return false
	var bank := 1 if active_bank == 0 else 0
	var path := _path(bank)
	var temp_path := path + ".tmp"
	var bytes := var_to_bytes(data)
	var file := FileAccess.open(temp_path, FileAccess.WRITE)
	if not file:
		return false
	file.store_buffer(MAGIC.to_ascii_buffer())
	file.store_buffer(_digest(bytes))
	file.store_buffer(bytes)
	file.flush()
	var success := file.get_error() == OK
	file.close()
	if not success or _read(temp_path) != data:
		if FileAccess.file_exists(temp_path):
			DirAccess.remove_absolute(temp_path)
		return false
	var backup_path := path + ".bak"
	var backed_up := false
	if FileAccess.file_exists(path):
		if FileAccess.file_exists(backup_path):
			DirAccess.remove_absolute(backup_path)
		if DirAccess.rename_absolute(path, backup_path) == OK:
			backed_up = true
		elif DirAccess.remove_absolute(path) != OK:
			DirAccess.remove_absolute(temp_path)
			return false
	var renamed := false
	for attempt in 3:
		if DirAccess.rename_absolute(temp_path, path) == OK:
			renamed = true
			break
	if not renamed:
		if backed_up and FileAccess.file_exists(backup_path):
			DirAccess.rename_absolute(backup_path, path)
		if FileAccess.file_exists(temp_path):
			DirAccess.remove_absolute(temp_path)
		return false
	if backed_up and FileAccess.file_exists(backup_path):
		DirAccess.remove_absolute(backup_path)
	active_bank = bank
	return true
