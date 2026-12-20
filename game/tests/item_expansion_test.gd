extends SceneTree

const Loot = preload("res://data/loot_rules.gd")
const Equipment = preload("res://scripts/equipment.gd")
const Session = preload("res://scripts/session.gd")
var checks := 0
var failures := 0

func check(value: bool, label: String) -> void:
	checks += 1
	if not value:
		failures += 1
		push_error(label)

func _initialize() -> void:
	_legacy_generation()
	_catalog()
	_regional_acquisition()
	_targeted_shop()
	_equipped_effects()
	_new_design_transactions()
	print("Item expansion tests: %d checks, %d failures." % [checks, failures])
	quit(1 if failures else 0)

func _legacy_generation() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 2026112403
	var values := []
	for design in 29:
		for grade in 7:
			var item := Loot.weapon(design * 7 + grade + 1, design, grade, rng)
			item.erase("identified")
			values.append(item)
	var fingerprint := var_to_bytes([values, rng.state]).hex_encode().sha256_text()
	check(fingerprint == "1d4d3a6064d608c41ce6f895825ca82813080f0a3e145f8a98f7ec5ef8adf8e0",
		"0.2 designs 0..28 keep generated stats and final RNG across seven grades")

func _catalog() -> void:
	check(Loot.BLUEPRINTS.size() == 135, "135 blueprints excluding grade variations")
	var kinds := {}
	var names := {}
	var shapes := {}
	var family_stats := {}
	for design in Loot.BLUEPRINTS.size():
		var view := Loot.design_view(design, 0)
		var kind := Loot.kind(design)
		kinds[kind] = kinds.get(kind, 0) + 1
		check(not names.has(view.name), "distinct translated item name %d" % design)
		names[view.name] = true
		check(not str(view.get("description", "")).is_empty(), "item lore %d" % design)
		check(not str(view.get("role", "")).is_empty(), "functional role %d" % design)
		check(view.get("icon", "") == "res://assets/ui/items/item_%03d.png" % design, "bound icon %d" % design)
		check(view.description != "DESC_%d" % design and view.role != "ROLE_%d" % design, "real Korean item text %d" % design)
		check(not shapes.has(view.archetype) and not str(view.visual.feature).is_empty(), "distinct readable silhouette %d" % design)
		shapes[view.archetype] = true
		check(Loot.catalog(design).id == design and Loot.catalog(design).kind == kind, "visual and gameplay identity %d" % design)
		if not family_stats.has(kind):
			family_stats[kind] = {}
		var stat_range: String = Loot.range_text(design, 6) + "|" + str(view.effect_text)
		check(not family_stats[kind].has(stat_range), "functional stat tradeoff for %s design %d" % [kind,design])
		family_stats[kind][stat_range] = true
		check(view.effect_id.is_empty() == view.effect_text.is_empty(), "passive and caption agree %d" % design)
		if not str(view.effect_id).is_empty():
			check(view.effects.has(view.effect_id), "IMP-F056 effect_id matches effects for design %d (%s)" % [design, str(view.effect_id)])
	var expected_kinds := {"sword":12, "bow":11, "staff":11, "spear":11, "mace":11, "armor":16, "shield":12, "boots":13, "helmet":14, "ring":13, "necklace":11}
	for kind in expected_kinds:
		check(kinds.get(kind, 0) == int(expected_kinds[kind]), "distinct %s blueprints" % kind)
	var saved := {"id":707, "order":3, "design":25, "grade":4, "atk":0, "crit":0,
		"defense":77, "max_hp":123, "locked":true}
	var original := saved.duplicate(true)
	var shown := Loot.describe(saved)
	check(saved == original and shown.defense == 77 and shown.max_hp == 123 and shown.locked,
		"describing stored older equipment never rerolls or rewrites its values")

func _regional_acquisition() -> void:
	var all_found := {}
	var rng := RandomNumberGenerator.new()
	rng.seed = 777312410
	for region in 6:
		var allowed := Loot.TOWN_DESIGNS + Loot.regional_pool(region)
		var local_found := {}
		for district in 7:
			var district_id := "%d:district_%d" % [region,district]
			for trial in 1200:
				var design := Loot.draw_design(region,rng,district_id)
				local_found[design] = true
				all_found[design] = true
			var weights := Loot.drop_weights(region,district_id)
			var common_weight := 0
			var regional_weight := 0
			for design: int in weights:
				if design in Loot.TOWN_DESIGNS:
					common_weight += int(weights[design])
				else:
					regional_weight += int(weights[design])
			check(common_weight * 3 == regional_weight * 2, "40/60 acquisition split %s" % district_id)
			for design: int in Loot.REGIONAL_DESIGNS[region]:
				if int(Loot.catalog(design).district) == district:
					var plain: Dictionary = Loot.drop_weights(region)
					var normal_share := float(plain[design]) / float(plain.values().reduce(func(a,b):return a+b,0))
					var focus_share := float(weights[design]) / float(weights.values().reduce(func(a,b):return a+b,0))
					check(focus_share > normal_share * 1.7, "district improves targeted collection %s design %d" % [district_id,design])
		check(local_found.has_all(allowed) and local_found.size() == allowed.size(),
			"natural regional samples reach all local designs and exclude foreign designs %d" % region)
	check(all_found.size() == 135, "all 135 blueprints are naturally obtainable across six fields")
	check(Loot.drop_weights(0,"1:district_0") == Loot.drop_weights(0), "foreign district cannot redirect a region's drops")
	var one := RandomNumberGenerator.new()
	one.seed = 176622
	var reference := RandomNumberGenerator.new()
	reference.state = one.state
	var weights := Loot.drop_weights(2,"2:district_4")
	var total: int = weights.values().reduce(func(a,b):return a+b,0)
	Loot.draw_design(2,one,"2:district_4")
	reference.randi_range(0,total-1)
	check(one.state == reference.state, "expanded design selection uses one draw from the saved stream")
	var longbow := Loot.design_view(30,0)
	var shortbow := Loot.design_view(31,0)
	check(longbow.combat_profile.windup > shortbow.combat_profile.windup
		and longbow.combat_profile.recovery > shortbow.combat_profile.recovery
		and longbow.combat_profile.range > shortbow.combat_profile.range,
		"heavy longbow and quick shortbow expose different real combat roles")
	check(longbow.combat_profile_text.contains("14.4") and shortbow.combat_profile_text.contains("10.2"),
		"visible weapon reach comes from actual combat profiles")
	check(longbow.source_text.contains("유리모래 사막") and longbow.source_text.contains("유리모래 언덕")
		and longbow.district_id == "1:district_1", "collection hint names its real map district")

func _targeted_shop() -> void:
	var data := {"routes":[], "equipped":{}, "gear_slots":{}, "bag":[], "coins":100000, "next_id":1,
		"traveler":{"available":false,"region":-1}, "rng":{"shop":1435666}}
	for index in 24:
		data.routes.append({"cleared":false})
	check(Equipment.offers("shop",data.traveler,data).size() == 13, "fresh town offers three armor classes")
	check(Equipment.buy(data,"shop",29) == "UNAVAILABLE", "regional commissions require their source boss")
	for region in 6:
		data.routes[region].cleared = true
	var before := data.duplicate(true)
	var offers := Equipment.offers("shop",data.traveler,data)
	check(data == before and offers.size() == 135, "six source bosses unlock an explicit offer for every blueprint")
	var seen := {}
	for offer: Dictionary in offers:
		var money: int = data.coins
		check(not seen.has(offer.design) and Equipment.buy(data,"shop",offer.design).is_empty(), "select design %d directly" % offer.design)
		seen[offer.design] = true
		var bought: Dictionary = data.bag.back()
		check(bought.design == offer.design and bought.grade == offer.grade and data.coins == money-offer.price,
			"the selected offer is exactly the item paid for %d" % offer.design)
	data.coins = 0
	before = data.duplicate(true)
	check(Equipment.buy(data,"shop",87) == "LOW_COINS" and data == before,
		"failed explicit purchase leaves IDs, saved RNG, wallet and items unchanged")
	for region in 6:
		var traveler := {"available":true,"region":region,"sold":true,"visit":0,"sold_designs":[]}
		var inventory := Equipment.offers("traveler",traveler,data)
		var expected_count: int = Loot.REGIONAL_DESIGNS[region].size() + 1
		check(inventory.size() == expected_count and inventory[0].sold and inventory[0].price > Equipment._offer_price(int(inventory[0].design), false, 0)
			and inventory[1].price > Equipment._offer_price(int(inventory[1].design), false, 0)
			and inventory[2].price > Equipment._offer_price(int(inventory[2].design), false, 0), "monotonic G1 prices and sold flag survive expanded traveler %d" % region)
		var stocked := {}
		for offer in inventory:
			stocked[offer.family] = true
		check(stocked.size() == 11, "regional traveler stocks every equipment family %d" % region)
		traveler.visit = 1
		var rotated := Equipment.offers("traveler",traveler,data)
		check(rotated.back().design != inventory.back().design, "visits rotate visible home-region artifact %d" % region)

func _equipped_effects() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 14372
	var data := {"equipped":Loot.weapon(1,51,1,rng), "gear_slots":{}}
	data.gear_slots.armor = Loot.weapon(2,57,1,rng)
	data.gear_slots.ring = Loot.weapon(3,81,1,rng)
	var total := Equipment.bonuses(data)
	check(is_equal_approx(total.effects.lifesteal,0.12), "stacked lifesteal caps actual damage recovery at twelve percent")
	var ordinary_ring := Loot.describe(Loot.weapon(4,15,1,rng))
	var effective_loss := Equipment.compare_text(ordinary_ring, Equipment.slots(data), Equipment.Growth.fresh())
	check(effective_loss.contains(Loot.caption("DELTA_LIFESTEAL") % -4), "item comparison reflects capped equipped lifesteal")
	check(total.atk > data.equipped.atk and total.max_hp > 0 and total.defense > 0,
		"passives coexist with ordinary seven-slot bonuses")
	data.equipped = Loot.weapon(4,40,1,rng)
	data.gear_slots = {"helmet":Loot.weapon(5,75,1,rng), "necklace":Loot.weapon(6,87,1,rng)}
	total = Equipment.bonuses(data)
	check(is_equal_approx(total.effects.area,0.35), "three area bonuses respect thirty-five percent radius cap")
	data.equipped = Loot.weapon(7,34,1,rng)
	data.gear_slots = {}
	total = Equipment.bonuses(data)
	check(total.effects.pierce is int and total.effects.pierce == 2, "orbit bow supplies two additional projectile targets")
	data.equipped = {"id":1,"order":1,"design":0,"grade":6,"atk":99,"crit":9,"locked":false,"effects":{"lifesteal":1}}
	check(Equipment.bonuses(data).effects.lifesteal == 0.0, "passives come from real equipped design rather than stale item fields")

func _new_design_transactions() -> void:
	var temp := DirAccess.create_temp("garbagehero-item030")
	var game := Session.new()
	if temp == null or not game.start_slot(temp.get_current_dir()):
		check(false,"open isolated 0.3 item session")
		game.free()
		return
	# 정직한 0.3 준비 상태: 첫 지역 보스 후 생기는 주문을 검사한다. 구버전 도안으로 위장하지 않는다.
	game._data.coins = 400
	game._data.routes[0].cleared = true
	check(game.act("auto",{"enabled":false}), "manual fusion for an unlocked new design")
	for index in 3:
		check(game.act("buy",{"vendor":"shop","design":29}), "buy exact new sword ingredient %d" % index)
	var materials := []
	for item in game._data.bag:
		materials.append(item.id)
	check(game.act("merge",{"ids":materials}), "three identical new blueprint copies fuse")
	var merged: Dictionary = game.ui_state().last_merge.item
	check(game._data.bag.size() == 1 and merged.design == 29 and merged.grade == 1 and not merged.effect_text.is_empty(),
		"new design fusion preserves blueprint and functional passive")
	check(game.act("equip",{"id":merged.id}) and is_equal_approx(game.ui_state().stats.effects.area,0.12),
		"new fused item reaches final player build effects")
	var persisted := game._data.duplicate(true)
	game.free()
	game = Session.new()
	check(game.start_slot(temp.get_current_dir()) and game._data == persisted,
		"new design, fused values and saved streams survive real disk reload")
	game.free()
	# IMP-F045: Boots/jewelry defense <= same-grade shield max defense across G0..G6; 113/123/134 G6 in [5, 9]
	for grade in 7:
		var max_shield := 0
		for d in Loot.BLUEPRINTS.size():
			if Loot.kind(d) == "shield":
				max_shield = maxi(max_shield, int(Loot._stat_values(d, Loot.ATTACK_MAX[grade], 4 + 2 * grade).get("defense", 0)))
		for d in Loot.BLUEPRINTS.size():
			if Loot.kind(d) in ["boots", "ring", "necklace"]:
				var d_def := int(Loot._stat_values(d, Loot.ATTACK_MAX[grade], 4 + 2 * grade).get("defense", 0))
				check(d_def <= max_shield, "IMP-F045 design %d G%d defense %d <= shield max %d" % [d, grade, d_def, max_shield])
	for b_id in [113, 123, 134]:
		var g6_def := int(Loot._stat_values(b_id, Loot.ATTACK_MAX[6], 16).get("defense", 0))
		check(g6_def >= 5 and g6_def <= 9, "IMP-F045 boots %d G6 defense in [5,9] (got %d)" % [b_id, g6_def])
	# IMP-F048: DELTA_CDR sign matches badge/set convention ("재사용 -8%")
	var rng2 := RandomNumberGenerator.new()
	rng2.seed = 4848
	var item92 := Loot.describe(Loot.weapon(901, 92, 1, rng2))
	var cmp92 := Equipment.compare_text(item92, {"weapon": {}, "armor": {}, "shield": {}, "boots": {}, "helmet": {}, "ring": {}, "necklace": {}}, Equipment.Growth.fresh("warrior"))
	check(cmp92.contains("재사용 -8%"), "IMP-F048 item_092 compare text uses negative CDR sign: " + cmp92)
	# IMP-F050: All 16 new weapon shapes registered in GEAR_PROFILES & multipliers <= 1.29
	var MoveBook = preload("res://data/combat_moves.gd")
	for wid in [90,94,96,98,102,103,106,110,112,114,118,121,125,128,132,133]:
		var shape := str(Loot.catalog(wid).visual.shape)
		check(MoveBook.GEAR_PROFILES.has(shape), "IMP-F050 GEAR_PROFILES contains " + shape)
		check(not Loot.catalog(wid).get("modifiers", {}).has("atk"), "IMP-F050 no double-stack atk modifier on %d" % wid)
		check(float(Loot.BLUEPRINTS[wid][1]) <= 1.291, "IMP-F050 weapon %d mult <= 1.29" % wid)
	# IMP-F055: REGIONAL_DESIGNS artifact==false, ARTIFACT_DESIGNS artifact==true, R2 drop weight & price hierarchy
	for r_idx in Loot.REGIONAL_DESIGNS.size():
		for d_id: int in Loot.REGIONAL_DESIGNS[r_idx]:
			check(not bool(Loot.catalog(d_id).artifact), "IMP-F055 regional design %d has artifact=false" % d_id)
		for a_id: int in Loot.ARTIFACT_DESIGNS[r_idx]:
			check(bool(Loot.catalog(a_id).artifact), "IMP-F055 artifact design %d has artifact=true" % a_id)
	var r2_weights := Loot.drop_weights(2, "2:district_6")
	check(int(r2_weights[112]) > int(r2_weights[106]), "IMP-F055 R2 drop weight prefers regional 112 (%d) over artifact 106 (%d)" % [int(r2_weights[112]), int(r2_weights[106])])
	check(Equipment._offer_price(106, false) > Equipment._offer_price(112, false), "IMP-F055 artifact 106 price (%d) > regional 112 (%d)" % [Equipment._offer_price(106, false), Equipment._offer_price(112, false)])
	# IMP-F057: heavy armor 99 defense > cloth armor 122 defense at G6
	var def99 := int(Loot._stat_values(99, Loot.ATTACK_MAX[6], 16).get("defense", 0))
	var def122 := int(Loot._stat_values(122, Loot.ATTACK_MAX[6], 16).get("defense", 0))
	check(def99 > def122, "IMP-F057 heavy armor 99 G6 defense (%d) > cloth armor 122 (%d)" % [def99, def122])
