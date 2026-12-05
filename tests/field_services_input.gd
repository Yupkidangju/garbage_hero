extends "ui_030.gd"

class FailedSave extends Slot:
	func commit(_data: Dictionary) -> bool:
		return false

# 서비스까지의 거리·전투 차단과 실제 F/마우스 UI를 격리 슬롯에서 검사한다.
func _verify() -> void:
	watchdog_deadline = Time.get_ticks_msec()+90000
	change_scene_to_file("res://scenes/main.tscn")
	await scene_changed
	game = current_scene
	await _settle(5)
	var seed_data: Dictionary = game.session._begin()
	var rng := RandomNumberGenerator.new()
	rng.seed = 7345
	var legendary: Dictionary = ItemBook.weapon(seed_data.next_id,7,5,rng)
	seed_data.next_id += 1
	seed_data.bag.append(legendary)
	check(game.session._commit(seed_data),"prepared a real unidentified legendary")
	check(game.session.act("depart",{"region":0,"difficulty":0}),"departure creates vendor stock")
	game._enter(0,0)
	var services: Dictionary = game.world.service_points()
	var area: Dictionary = game.AREA_MAP.snapshot(game.world,game.player,game.director)
	check(area.points.has("healer") and not area.points.has("field_merchant"),"camp marked before merchant discovery")
	check(not game.session.act("heal") and not game.session.act("appraise",{"id":legendary.id}),"remote services denied")
	game.player.global_position = services.healer
	game.player.hp = game.player.max_hp - 31
	game.player.mark_combat()
	await _press(KEY_F)
	check(not game.hud.panel_open(),"F refuses conversation in combat")
	await _press(KEY_I)
	check(game.hud.active=="inventory" and game.hud.find_child("NavContext",true,false)==null,
		"combat also hides healer shortcut from the open inventory")
	await _press(KEY_ESCAPE)
	for frame in 310:
		await physics_frame
	await _press(KEY_F)
	check(game.hud.active=="healer" and paused,"F opens healer in peaceful field")
	var price: int = game.session.FieldServices.heal_cost(game.player.hp, game.player.max_hp)
	var wallet: int = game.snapshot.coins
	var before_hp: int = game.player.hp
	var store = game.session._slot
	game.session._slot = FailedSave.new(folder.get_current_dir())
	check(not game.session.act("heal") and game.player.hp==before_hp and game.snapshot.coins==wallet,
		"failed save restores both quoted coins and live HP")
	game.session._slot = store
	await _click("Heal")
	check(game.player.hp==game.player.max_hp and game.snapshot.coins==wallet-price,"quoted price and full heal applied once")
	check(not game.session.act("heal") and game.snapshot.coins==wallet-price,"full HP cannot cause a second charge")
	await _press(KEY_ESCAPE)
	game.player.global_position = services.field_merchant
	await _settle(8)
	await _press(KEY_F)
	check(game.hud.active=="field_merchant" and paused,"F opens the encountered field merchant")
	area = game.AREA_MAP.snapshot(game.world,game.player,game.director)
	check(area.points.has("field_merchant"),"discovered merchant appears at its actual anchor")
	var row: Dictionary = game.snapshot.offers.field_merchant[0]
	wallet = game.snapshot.coins
	await _click("Offer%d"%int(row.design))
	await _click("Buy")
	check(game.snapshot.coins==wallet-int(row.price) and game.snapshot.offers.field_merchant[0].sold,
		"purchase charges once and depletes field stock")
	await _click("Tabappraise")
	await _click("AppraiseItem%d"%int(legendary.id))
	wallet = game.snapshot.coins
	await _click("Appraise")
	check(game.snapshot.coins==wallet-20 and not game.hud.find_child("AppraiseItem%d"%int(legendary.id),true,false),
		"field appraisal charges 20 and removes only the identified item from the queue")
	await _click("Tabsell")
	await _click("SellItem%d"%int(legendary.id))
	wallet = game.snapshot.coins
	game.player.global_position = game.world.entry_point()
	await _click("Sell")
	check(game.snapshot.coins==wallet,"stale open shop refuses sale after leaving vendor")
	game.player.global_position = services.field_merchant
	await _click("Sell")
	check(game.snapshot.coins==wallet+game.session.Equipment.sell_price(5),"field merchant buys selected item")
	print("FIELD_SERVICES %d checks, %d failures, %d clicks"%[checks,failures,successful_clicks])
	await game.prepare_shutdown()
	game.queue_free()
	await _settle(2)
	quit(1 if failures else 0)
