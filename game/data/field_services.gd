extends RefCounted

const Loot = preload("res://data/loot_rules.gd")

static func depart(data: Dictionary, region: int) -> void:
	var rng := RandomNumberGenerator.new()
	# 첫 방문에서 전용 스트림을 파생한 뒤에는 상점·전리품 RNG를 소비하지 않는다.
	rng.state = data.get("field_rng", int(data.rng.shop) ^ 0x46B27)
	data.field_merchant = {"available":true, "region":region, "site":rng.randi_range(0,2),
		"visit":rng.randi_range(0,1000000), "discovered":false, "sold":false, "sold_designs":[]}
	data.field_rng = rng.state

static func valid(data: Dictionary) -> bool:
	if data.has("field_rng") and not data.field_rng is int:
		return false
	if data.active_route < 0:
		return not data.has("field_merchant") or data.field_merchant == {}
	var vendor: Variant = data.get("field_merchant")
	if not vendor is Dictionary or not data.get("field_rng") is int:
		return false
	if vendor.get("available") != true or vendor.get("region") != int(data.active_route) % 6:
		return false
	if not vendor.get("site") is int or vendor.site < 0 or vendor.site > 2:
		return false
	if not vendor.get("visit") is int or vendor.visit < 0 or not vendor.get("discovered") is bool:
		return false
	if not vendor.get("sold") is bool or not vendor.get("sold_designs") is Array:
		return false
	var sold := {}
	for design in vendor.sold_designs:
		if not design is int or design not in Loot.regional_pool(vendor.region) or sold.has(design):
			return false
		sold[design] = true
	return true

static func heal_cost(current: int, maximum: int) -> int:
	return ceili(float(maxi(0,maximum-current)) / 10.0)
