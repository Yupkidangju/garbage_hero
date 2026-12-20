extends SceneTree

var files: DirAccess
var checks := 0
var failures := 0
var game


func _initialize() -> void:
	files = DirAccess.create_temp("garbagehero-minimap-fow")
	ProjectSettings.set_setting("garbage_hero/test_auto_start", true)
	OS.set_environment("GARBAGEHERO_SAVE_DIR", files.get_current_dir().path_join("save"))
	OS.set_environment("GARBAGEHERO_SETTINGS_PATH", files.get_current_dir().path_join("settings.cfg"))
	root.size = Vector2i(1280, 720)
	_run.call_deferred()


func check(ok: bool, msg: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(msg)


func _run() -> void:
	change_scene_to_file("res://scenes/main.tscn")
	await scene_changed
	game = current_scene
	await _wait(5)
	var mini: Control = game.hud.minimap
	check(is_instance_valid(mini) and mini.visible, "CornerMinimap visible in town")
	check(mini.mouse_filter == Control.MOUSE_FILTER_IGNORE, "CornerMinimap does not block clicks")
	# Real KEY_N toggle
	_key(KEY_N, true)
	_key(KEY_N, false)
	await _wait(3)
	check(not mini.visible and not bool(game.hud.prefs.prefs.show_minimap), "KEY_N hides minimap and updates preference")
	var cfg := ConfigFile.new()
	check(cfg.load(files.get_current_dir().path_join("settings.cfg")) == OK and cfg.get_value("display", "show_minimap", true) == false, "show_minimap persisted to interface.cfg")
	_key(KEY_N, true)
	_key(KEY_N, false)
	await _wait(3)
	check(mini.visible and bool(game.hud.prefs.prefs.show_minimap), "KEY_N restores minimap")
	# Settings toggle
	game.hud.open_panel("settings", false)
	await _wait(4)
	check(not mini.visible, "CornerMinimap hides when modal opens")
	var toggle_btn := game.hud.modal.find_child("show_minimap", true, false) as BaseButton
	check(is_instance_valid(toggle_btn), "Settings contains show_minimap toggle")
	if is_instance_valid(toggle_btn):
		toggle_btn.pressed.emit()
		await _wait(3)
	check(not bool(game.hud.prefs.prefs.show_minimap), "Settings toggle disables show_minimap")
	toggle_btn = game.hud.modal.find_child("show_minimap", true, false) as BaseButton
	check(is_instance_valid(toggle_btn), "Settings rebuilds show_minimap toggle")
	if is_instance_valid(toggle_btn):
		toggle_btn.pressed.emit()
		await _wait(3)
	game.hud.close_panel()
	await _wait(3)
	check(mini.visible, "CornerMinimap reappears after closing Settings")
	# DBG-F057: Real town -> field transition WITHOUT manual _apply_settings() across 4 combos + return
	var AreaMap = load("res://scripts/area_map.gd")
	for vp: Vector2i in [Vector2i(1280, 720), Vector2i(800, 600)]:
		root.size = vp
		root.content_scale_size = vp
		for ts: float in [1.0, 1.5]:
			game.hud.prefs.prefs.text_scale = ts
			game.hud.prefs.prefs.show_minimap = true
			game.hud._apply_settings()
			game.session.act("return", {})
			game._enter(-1, 0)
			await _wait(4)
			game.session.act("depart", {"region": 0, "difficulty": 0})
			game._enter(0, 0)
			await _wait(4)
			var loc_field: Rect2 = game.hud.art.location_rect(Vector2(vp))
			var mr_field: Rect2 = mini.get_global_rect()
			check(mr_field.position.y >= loc_field.end.y + 6.0,
				"DBG-F057 field transition no overlap %s %.1f: mini.y=%.1f loc_end=%.1f" % [str(vp), ts, mr_field.position.y, loc_field.end.y])
			game.session.act("return", {})
			game._enter(-1, 0)
			await _wait(4)
			var loc_town: Rect2 = game.hud.art.location_rect(Vector2(vp))
			var mr_town: Rect2 = mini.get_global_rect()
			check(mr_town.position.y >= loc_town.end.y + 6.0 and mr_town.position.y <= loc_town.end.y + 18.0,
				"DBG-F057 town return gap clean %s %.1f: mini.y=%.1f loc_end=%.1f" % [str(vp), ts, mr_town.position.y, loc_town.end.y])
	# DBG-F057: Hidden minimap (show_minimap=false) skips baking & update_state; toggling ON syncs immediately
	root.size = Vector2i(1280, 720)
	root.content_scale_size = Vector2i(1280, 720)
	game.hud.prefs.prefs.text_scale = 1.0
	game.hud.prefs.prefs.show_minimap = false
	game.hud._apply_settings()
	AreaMap._charts.erase("0")
	mini._region = -2
	mini._chart_id = ""
	mini._map_texture = null
	game.session.act("depart", {"region": 0, "difficulty": 0})
	game._enter(0, 0)
	await _wait(4)
	check(not mini.visible, "DBG-F057 minimap stays hidden when show_minimap=false")
	check(not AreaMap._charts.has("0") and mini._map_texture == null, "DBG-F057 hidden minimap skips cold chart bake")
	# Open modal and toggle ON — must still skip update while modal open
	game.hud.open_panel("pause", false)
	await _wait(3)
	game.hud.prefs.prefs.show_minimap = true
	game.hud.sync_minimap(game.world, game.player, game.director)
	check(not mini.visible and not AreaMap._charts.has("0"), "DBG-F057 modal open skips minimap bake even with show_minimap=true")
	game.hud.close_panel()
	await _wait(3)
	check(mini.visible and AreaMap._charts.has("0") and mini._map_texture != null, "DBG-F057 closing modal immediately syncs & bakes minimap")
	# Live FoW growth
	var p0: float = game.world.fog_progress()
	var target: Vector3 = game.world._floor_point(Vector2(0.0, 80.0))
	game.player.global_position = target
	game.ui_clock = 0.0
	for _i in 8:
		await physics_frame
	check(game.world.fog_progress() > p0, "Player movement reveals FoW dynamically: %.3f -> %.3f" % [p0, game.world.fog_progress()])
	# DBG-F097: Stationary treasure cache open and waypoint activation must update _draw_sig and redraw
	var draw_count := [0]
	var on_mini_draw := func() -> void: draw_count[0] += 1
	mini.draw.connect(on_mini_draw)
	var test_caches: Array = game.world.map_data().get("caches", [])
	var opened_list: Array = game.director.state.get("opened_caches", [])
	var chosen_cache: Dictionary = {}
	for c_entry: Dictionary in test_caches:
		if not (c_entry.id in opened_list):
			chosen_cache = c_entry
			break
	check(not chosen_cache.is_empty(), "DBG-F097 found unopened cache for stationary redraw check")
	if not chosen_cache.is_empty():
		var cache_pos: Vector3 = game.world._floor_point(chosen_cache.pos)
		game.player.global_position = cache_pos
		game.world.reveal_fog_at(cache_pos)
		game.hud.sync_minimap(game.world, game.player, game.director)
		await _wait(2)
		var sig_cache0: int = mini._draw_sig
		draw_count[0] = 0
		if not game.director.state.has("opened_caches"):
			game.director.state["opened_caches"] = []
		game.director.state.opened_caches.append(chosen_cache.id)
		game.hud.sync_minimap(game.world, game.player, game.director)
		await _wait(2)
		check(mini._draw_sig != sig_cache0 and draw_count[0] >= 1,
			"DBG-F097 stationary cache open updates _draw_sig and redraws: sig=%d->%d draws=%d" % [sig_cache0, mini._draw_sig, draw_count[0]])
	var chosen_wp: Dictionary = {}
	for wp_entry: Dictionary in game.world.waypoint_points():
		if not bool(wp_entry.active):
			chosen_wp = wp_entry
			break
	check(not chosen_wp.is_empty(), "DBG-F097 found inactive waypoint for stationary redraw check")
	if not chosen_wp.is_empty():
		var wp_pos: Vector3 = chosen_wp.pos
		game.player.global_position = wp_pos
		game.world.reveal_fog_at(wp_pos)
		game.hud.sync_minimap(game.world, game.player, game.director)
		await _wait(2)
		var sig_wp0: int = mini._draw_sig
		draw_count[0] = 0
		game.world.activate_waypoint(str(chosen_wp.id))
		game.hud.sync_minimap(game.world, game.player, game.director)
		await _wait(2)
		check(mini._draw_sig != sig_wp0 and draw_count[0] >= 1,
			"DBG-F097 stationary waypoint activation updates _draw_sig and redraws: sig=%d->%d draws=%d" % [sig_wp0, mini._draw_sig, draw_count[0]])
	mini.draw.disconnect(on_mini_draw)
	# DBG-F062: Square field window, 150% label font size, 9-combo layout + Celebration + GuardianPoi avoidance
	var field_win: Rect2 = mini._view_rect_local()
	check(field_win.size.is_equal_approx(Vector2(112.0, 112.0)), "DBG-F062 field minimap window is 112x112 square: %s" % str(field_win.size))
	for vp: Vector2i in [Vector2i(800, 600), Vector2i(1280, 720), Vector2i(1920, 1080)]:
		root.size = vp
		root.content_scale_size = vp
		for ts: float in [1.0, 1.25, 1.5]:
			game.hud.prefs.prefs.text_scale = ts
			game.hud._apply_settings()
			await _wait(3)
			if is_equal_approx(ts, 1.5):
				check(mini.label_font_size() >= 12, "DBG-F062 150%% minimap label font >= 12px: %d" % mini.label_font_size())
			var mr: Rect2 = mini.get_global_rect()
			var qr: Rect2 = game.hud.quick.get_global_rect()
			var screen_rect := Rect2(Vector2.ZERO, Vector2(vp))
			check(screen_rect.encloses(mr), "Minimap inside viewport %s %.2f: %s" % [str(vp), ts, str(mr)])
			check(not mr.intersects(qr), "Minimap clear of Shortcuts %s %.2f: mini=%s quick=%s" % [str(vp), ts, str(mr), str(qr)])
			game.hud._celebrate("level_up", {"level": 2, "levels": 1})
			await _wait(1)
			var cr: Rect2 = game.hud.celebration.get_global_rect()
			check(not mr.intersects(cr), "DBG-F062 celebration clear of minimap %s %.2f: cel=%s mini=%s" % [str(vp), ts, str(cr), str(mr)])
			game.poi.size = Vector2(vp)
			game.poi.text_scale = ts
			var poi_layout: Dictionary = game.poi.compute_arrow_layout(Vector2(1.0, -0.35), "중간보스", 120, 0.33)
			var pr: Rect2 = poi_layout.rect
			check(not mr.intersects(pr), "DBG-F062 GuardianPoi clear of minimap %s %.2f: poi=%s mini=%s" % [str(vp), ts, str(pr), str(mr)])
	if is_instance_valid(game.hud.celebration):
		game.hud.celebration.queue_free()
		game.hud.celebration = null
	print("MINIMAP_FOW checks=%d failures=%d" % [checks, failures])
	for voice in game.voices:
		voice.stop()
	paused = false
	game.queue_free()
	await _wait(6)
	if DisplayServer.get_name() == "headless":
		OS.delay_msec(120)
	quit(1 if failures else 0)


func _key(code: Key, pressed: bool) -> void:
	var key := InputEventKey.new()
	key.keycode = code
	key.physical_keycode = code
	key.pressed = pressed
	Input.parse_input_event(key)
	Input.flush_buffered_events()


func _wait(count: int) -> void:
	for i in count:
		await process_frame
