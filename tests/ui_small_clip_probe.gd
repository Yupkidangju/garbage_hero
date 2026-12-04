extends "ui_workshop.gd"

func _verify() -> void:
	watchdog_deadline = Time.get_ticks_msec()+120000
	change_scene_to_file("res://scenes/main.tscn")
	await scene_changed
	game = current_scene
	root.mode = Window.MODE_WINDOWED
	root.size = Vector2i(800,600)
	root.content_scale_size = Vector2i(800,600)
	game.hud.prefs.prefs.text_scale = 1.5
	game.hud._apply_settings()
	await _settle(8)
	await _press(KEY_I)
	for value in [0,40,80,150]:
		game.hud.menu_scroll.scroll_vertical = value
		await _settle(4)
		var details := {}
		for id in ["MenuNavigation","PanelScroll","Tabbag","Tabequipped"]:
			var node: Control = game.hud.find_child(id,true,false)
			details[id] = {"rect":node.get_global_rect(),"clip":node.clip_contents,"z":node.z_index}
		print("SMALL_CLIP ",value," ",details)
		await _capture("menu-workshop-small-clip-%d"%value)
	await _finish_test()
