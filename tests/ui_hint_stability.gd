extends "ui_workshop.gd"

func _verify() -> void:
	watchdog_deadline = Time.get_ticks_msec()+120000
	change_scene_to_file("res://scenes/main.tscn")
	await scene_changed
	game = current_scene
	root.size = Vector2i(1280,720)
	await _settle(8)
	await _press(KEY_I)
	var close: Button = game.hud.find_child("Close",true,false)
	_aim(close.get_global_rect().get_center())
	await _settle(3)
	var before: Rect2 = game.hud.menu_scroll.get_global_rect()
	var item: Button = game.hud.find_child("BagItem%d"%int(fixture_items[0][0]),true,false)
	_aim(item.get_global_rect().get_center())
	await _settle(3)
	var after: Rect2 = game.hud.menu_scroll.get_global_rect()
	print("HINT_LAYOUT before=",before," after=",after)
	check(before.is_equal_approx(after),"hover help does not move content or action targets")
	await _click("Navsettings")
	await _click("Navinventory")
	check(game.hud.return_to!="inventory","global navigation cannot create a self-parent")
	await _click("Navsettings")
	await _click("Navmap")
	await _press(KEY_ESCAPE)
	check(not game.hud.panel_open(),"leaving settings through a sibling tab discards its temporary parent")
	for step in 8:
		if not game.hud.panel_open(): break
		await _press(KEY_ESCAPE)
	await _press(KEY_ESCAPE)
	await _click("OpenInventory")
	await _click("Navsettings")
	await _click("Navmap")
	await _press(KEY_ESCAPE)
	check(game.hud.active=="pause","sibling navigation preserves an outer pause menu")
	for step in 8:
		if not game.hud.panel_open(): break
		await _press(KEY_ESCAPE)
	await _service("shop")
	await _click("Offer7")
	var stats: Control = game.hud.find_child("SelectedStats",true,false)
	var attack := stats.find_child("StatValueatk",true,false) as Label if stats else null
	check(attack!=null and attack.text.contains("–"),"unrolled merchant equipment displays its attack range")
	await _finish_test()
