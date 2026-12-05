extends RefCounted

const TEXT: Translation = preload("res://data/potion_ko.tres")
const PRICE := 6
const CAPACITY := 20
const DROP_LIMIT := 48
const COOLDOWN := 8.0

static func caption(key: String) -> String:
	return TEXT.get_message(key)

static func initialize(data: Dictionary) -> void:
	if not data.has("potions"):
		# 파생 난수는 기존 전리품 난수의 진행을 소비하지 않는다.
		data.potions = {"count":0, "assigned":true, "rng":int(data.rng.loot) ^ 0x51057EA}

static func valid(data: Dictionary) -> bool:
	var potions: Variant = data.get("potions")
	return potions is Dictionary and potions.get("count") is int and potions.count >= 0 \
		and potions.count <= CAPACITY and potions.get("assigned") is bool and potions.get("rng") is int

static func view(data: Dictionary) -> Dictionary:
	var potions: Dictionary = data.get("potions", {})
	return {"count":potions.get("count",0), "assigned":potions.get("assigned",true), "price":PRICE, "capacity":CAPACITY}

static func maybe_drop(data: Dictionary, route: Dictionary, kind: String, pos: Vector3) -> void:
	if kind == "normal":
		var rng := RandomNumberGenerator.new()
		rng.state = data.potions.rng
		var succeeds := rng.randf() < 0.08
		data.potions.rng = rng.state
		if not succeeds:
			return
	var drops: Array = route.get_or_add("potion_drops", [])
	drops.append({"id":data.next_id, "pos":pos + Vector3(-0.35,0,0)})
	data.next_id += 1
	if drops.size() > DROP_LIMIT:
		drops.pop_front()

static func recovery(max_hp: int) -> int:
	# 20으로 나누어 계산하면 큰 저장값에서도 정수 곱셈이 넘치지 않는다.
	@warning_ignore("integer_division")
	return (max_hp / 20) * 7 + ((max_hp % 20) * 7 + 19) / 20
