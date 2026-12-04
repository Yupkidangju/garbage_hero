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
	await _finish_test()
