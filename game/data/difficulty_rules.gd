extends RefCounted

const TEXT = preload("res://data/hud_ko.tres")
const COUNT := 5
const REGION_COUNT := 6
const ROUTE_COUNT := COUNT * REGION_COUNT
const LEGACY_ROUTE_COUNT := 4 * REGION_COUNT
const HP_MULTIPLIERS := [1.0, 1.65, 2.75, 4.60, 7.75]
const DAMAGE_MULTIPLIERS := [1.0, 1.40, 2.00, 2.85, 4.00]
const XP_MULTIPLIERS := [1.0, 2.5, 5.0, 10.0, 20.0]
const COIN_MULTIPLIERS := [1.0, 2.0, 3.5, 5.0, 8.0]
const GRADE_LEVEL_BONUS := [0, 18, 34, 52, 68]
const MIN_DROP_GRADE := [0, 1, 2, 3, 4]

static func valid_rank(rank: Variant) -> bool:
	return rank is int and rank >= 0 and rank < COUNT

static func caption(rank: int) -> String:
	return TEXT.get_message("diff%d" % clampi(rank, 0, COUNT - 1))

static func region_level(region: int) -> int:
	return 1 + 3 * region

static func route_index(region: int, rank: int) -> int:
	if region < 0 or region >= REGION_COUNT or not valid_rank(rank):
		return -1
	return rank * REGION_COUNT + region

static func region_cleared(routes: Array, region: int) -> bool:
	for index in range(region, routes.size(), REGION_COUNT):
		if routes[index].cleared:
			return true
	return false
