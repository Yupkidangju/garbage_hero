extends "ui_workshop.gd"

func _verify() -> void:
	watchdog_deadline = Time.get_ticks_msec()+120000
	change_scene_to_file("res://scenes/main.tscn")
	await scene_changed
	game = current_scene
	root.mode = Window.MODE_WINDOWED
	root.size = Vector2i(1920,1080)
	await _settle(8)
	check(root.size==Vector2i(1920,1080),"wide native window uses 1920x1080 pixels")
	await _press(KEY_I)
	_check_layout("1920x1080 inventory 100%")
	await _capture("menu-workshop-wide-inventory")
	await _click("Navskills")
	_check_layout("1920x1080 skills 100%")
	await _click("Navsettings")
	await _click("Scale150")
	await _click("Close")
	_check_layout("1920x1080 skills 150%")
	await _capture("menu-workshop-wide-skills-150")
	await _click("Navinventory")
	_check_layout("1920x1080 inventory 150%")
	await _capture("menu-workshop-wide-inventory-150")
	await _finish_test()
