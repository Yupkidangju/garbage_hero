extends "ui_workshop.gd"

func _verify() -> void:
	watchdog_deadline = Time.get_ticks_msec()+120000
	change_scene_to_file("res://scenes/main.tscn")
	await scene_changed
	game = current_scene
	root.size = Vector2i(1280,720)
	await _settle(8)
	await _press(KEY_I)
	var boots: Dictionary = {}
	for item in game.snapshot.bag:
		if int(item.design)==13: boots = item
	await _click("BagItem%d"%int(boots.id))
	var stats: Control = game.hud.find_child("SelectedStats",true,false)
	var speed := stats.find_child("StatValuespeed",true,false) as Label if stats else null
	check(speed!=null and speed.text=="%.2f m/s"%float(boots.speed),"item speed keeps the actual additive m/s unit")
	await _click("Equip")
	await _click("Navsettings")
	await _click("Scale150")
	await _click("Close")
	await _click("Slotboots")
	stats = game.hud.find_child("SelectedStats",true,false)
	check(stats!=null and stats.find_child("StatValuespeed",true,false)!=null,"equipped item details remain available with large text and collapsed columns")
	for step in 8:
		if not game.hud.panel_open(): break
		await _press(KEY_ESCAPE)
	await _service("shop")
	await _click("Offer3")
	stats = game.hud.find_child("SelectedStats",true,false)
	var crit := stats.find_child("StatValuecrit",true,false) as Label if stats else null
	check(crit!=null and crit.text=="0–3%","merchant zero-minimum nonzero-maximum stat ranges remain visible")
	await _click("FilterNext")
	await _click("Tabsell")
	var filter := game.hud.find_child("ItemFilter",true,false) as OptionButton
	check(filter!=null and filter.is_visible_in_tree(),"sell catalog exposes the category filter that limits its items")
	if filter:
		await _click("FilterNext")
		check(game.hud.inventory_filter=="bow" and game.hud.find_child("SellItem%d"%int(fixture_items[7][0]),true,false)!=null,"sell category controls reveal another actual equipment family")
	var prepared: Dictionary = game.session._begin()
	var rng := RandomNumberGenerator.new()
	rng.seed = 313
	var rare: Dictionary = game.session._new_weapon(prepared,34,5,rng)
	prepared.bag.append(rare)
	var ready: bool = game.session._commit(prepared)
	check(ready,"prepare a sealed item in the isolated review slot")
	if ready:
		var coins: int = game.snapshot.coins
		await _click("Tabappraise")
		await _click("AppraiseItem%d" % rare.id)
		var quote := game.hud.find_child("Appraise",true,false) as Button
		check(quote != null and quote.text.contains("20"),"town merchant quotes the legendary appraisal fee")
		await _click("Appraise")
		check(game.snapshot.coins == coins-20 and game.hud.find_child("ItemUniqueEffect",true,false) != null
			and game.hud.find_child("Appraise",true,false) == null,"town appraisal reveals the item and removes its paid action")
	await _full_bag_trades()
	await _finish_test()

func _full_bag_trades() -> void:
	var data: Dictionary = game.session._begin()
	data.bag.clear()
	data.chest.clear()
	data.coins = 1000
	data.auto = true
	var rng := RandomNumberGenerator.new()
	rng.seed = 774
	var ids := []
	for i in 3:
		var rare: Dictionary = game.session._new_weapon(data,34,5,rng)
		data.bag.append(rare)
		ids.append(rare.id)
	for design in range(1,28):
		data.bag.append(game.session._new_weapon(data,design,0,rng))
	var stored: Dictionary = game.session._new_weapon(data,0,0,rng)
	stored.locked = true
	data.chest.append(stored)
	check(game.session._commit(data),"full bag fixture saved")
	await _settle()
	for id in ids:
		await _click("AppraiseItem%d"%id)
		await _click("Appraise")
		if id == ids[1]:
			data = game.session._data.duplicate(true)
	var appraised: Dictionary = game.session._data.duplicate(true)
	check(appraised.coins == 940 and appraised.bag.size() == 30,"third actual appraisal leaves all 30 items in place")
	check(game.session.act("lock",{"id":ids[0]}),"lock one appraised material")
	var locked: Dictionary = game.session._data.duplicate(true)
	for service_id in ["shop","chest"]:
		if game.hud.active != service_id:
			await _press(KEY_ESCAPE)
			await _service(service_id)
		await _click("Tabbuy" if service_id=="shop" else "Tabtake")
		for fixture in [["one_unidentified",data],["one_locked",locked],["all_appraised",appraised]]:
			# 각 버튼은 동일한 슬롯 상태에서 독립적으로 확인한다.
			check(game.session._commit(fixture[1].duplicate(true)),"restore "+str(fixture[0])+" for "+service_id)
			await _settle()
			if service_id == "shop":
				for i in game.hud.ITEM_FILTERS.size():
					if game.hud.inventory_filter == "all": break
					await _click("FilterPrevious")
				await _click("Offer0")
			else:
				await _click("ChestItem%d"%stored.id)
			await _trade_button(service_id,fixture[0],stored.id)

func _trade_button(service_id: String, scenario: String, stored_id: int) -> void:
	var buying := service_id == "shop"
	var action := "buy" if buying else "withdraw"
	var args := {"vendor":"shop","design":0} if buying else {"id":stored_id}
	var name_id := "Buy" if buying else "Transfer"
	var before: Dictionary = game.session._data.duplicate(true)
	game.hud._render()
	await _settle()
	check(game.session._data == before,"rendering capacity consumes no save state "+action+" "+scenario)
	var button := game.hud.find_child(name_id,true,false) as Button
	var enabled := button != null and not button.disabled
	var should_succeed := scenario == "all_appraised"
	check(enabled == should_succeed,"actual button readiness "+action+" "+scenario)
	var source := "session"
	if enabled:
		source = "click"
		await _click(name_id)
	else:
		var accepted: bool = game.session.act(action,args)
		check(accepted == should_succeed,"session admission "+action+" "+scenario)
	var after: Dictionary = game.session._data
	print("TRADE ",scenario," ",action," enabled=",enabled," dispatched=",source,
		" bag=",before.bag.size(),"->",after.bag.size()," coins=",before.coins,"->",after.coins,
		" chest=",before.chest.size(),"->",after.chest.size())
	if not should_succeed:
		check(after == before and game.session.last_error == ItemBook.caption("BAG_FULL"),
			"full bag rejection preserves item IDs, coins, chest, stock and RNG "+action+" "+scenario)
		return
	check(after.seq==before.seq+1 and after.bag.size()==29 and after.coins==before.coins-(8 if buying else 0)
		and after.chest.size()==(1 if buying else 0),"transaction commits once "+action)
	var fused: Array = after.bag.filter(func(item): return item.design==34 and item.grade==6 and not ItemBook.is_identified(item))
	check(fused.size()==1,"other materials produce exactly one sealed mythic "+action)
	if buying:
		check(after.bag.any(func(item): return item.id==before.next_id and item.design==0 and item.grade==0),
			"bought item belongs to the selected unrelated blueprint")
	else:
		check(after.bag.has(before.chest[0]),"withdrawal preserves the locked incoming item's identity and stats")
