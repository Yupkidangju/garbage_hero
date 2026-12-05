extends "ui_workshop.gd"

# 같은 준비 슬롯을 사용해 창과 글자 크기만 바꾸며 메뉴의 실제 배치를 측정한다.
func _verify() -> void:
	watchdog_deadline = Time.get_ticks_msec() + 180000
	change_scene_to_file("res://scenes/main.tscn")
	await scene_changed
	game = current_scene
	await _settle(8)
	for viewport in [Vector2i(800,600), Vector2i(1280,720), Vector2i(1920,1080)]:
		root.size = viewport
		root.content_scale_size = viewport
		await _settle(4)
		for scale in [1.0, 1.25, 1.5]:
			game.hud.prefs.prefs.text_scale = scale
			for kind in ["inventory", "shop", "chest", "elder"]:
				game.hud.open_panel(kind, false)
				await _settle(7)
				var label := "%s-%dx%d-%d" % [kind, viewport.x, viewport.y, roundi(scale * 100)]
				_check_layout(label)
				_measure_cards(label)
				var buttons: Array[Node] = game.hud.body.find_children("*", "Button", true, false)
				var last: Button = null
				var small := PackedStringArray()
				for field: LineEdit in game.hud.body.find_children("*", "LineEdit", true, false):
					if field.is_visible_in_tree() and field.size.y < 43.99: small.append(str(field.name))
				for node in buttons:
					var button := node as Button
					if button.is_visible_in_tree():
						if button.size.y < 43.99: small.append(str(button.name))
						if not button.disabled and button.focus_mode == Control.FOCUS_ALL: last = button
				check(small.is_empty(), label + " minimum action height " + ",".join(small))
				if not capture_dir.is_empty() and viewport.x == 1280 and scale == 1.0:
					await _capture(label)
				if last:
					# Verify that the keyboard focus chain actually reaches the final live action.
					var target: Control = game.hud.modal.find_child("Close", true, false)
					var visited := {}
					var previous: Control
					while target and target != last and not visited.has(target):
						visited[target] = true
						previous = target
						target = target.find_next_valid_focus()
					check(target == last, label + " final keyboard action reachable")
					if previous and target == last:
						previous.grab_focus()
						await _press(KEY_TAB)
						check(root.gui_get_focus_owner() == last, label + " Tab reaches last action")
				game.hud.close_panel()
				await _settle(2)
	await _finish_test()

func _measure_cards(label: String) -> void:
	for grid_name in ["BagGrid", "OfferGrid", "ItemGrid"]:
		var grid := game.hud.body.find_child(grid_name, true, false) as GridContainer
		if not grid or grid.get_child_count() == 0: continue
		var first := grid.get_child(0) as Control
		var edge_gap := 0.0
		if grid.get_child_count() >= grid.columns:
			var last := grid.get_child(grid.columns - 1) as Control
			edge_gap = grid.size.x - last.position.x - last.size.x
		print("MENU_METRIC ", label, " columns=", grid.columns, " grid=", grid.size.x, " tile=", first.size, " unused=", edge_gap)
		check(absf(edge_gap) <= 1.0, label + " final full column aligns with grid edge")
		for i in range(grid.columns, grid.get_child_count()):
			var above := grid.get_child(i - grid.columns) as Control
			var below := grid.get_child(i) as Control
			check(absf(above.position.x - below.position.x) <= 1 and absf(above.size.y - below.size.y) <= 1, label + " aligned " + str(i))
