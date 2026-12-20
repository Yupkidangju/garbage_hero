extends SceneTree

var files: DirAccess
var failures := 0
var game
var cursor := Vector2.ZERO


func _initialize() -> void:
	files = DirAccess.create_temp("garbagehero-area-map")
	ProjectSettings.set_setting("garbage_hero/test_auto_start", true)
	OS.set_environment("GARBAGEHERO_SAVE_DIR", files.get_current_dir().path_join("save"))
	OS.set_environment("GARBAGEHERO_SETTINGS_PATH", files.get_current_dir().path_join("settings.cfg"))
	root.size = Vector2i(1280, 720)
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_KEEP
	_run.call_deferred()


func _run() -> void:
	change_scene_to_file("res://scenes/main.tscn")
	await scene_changed
	game = current_scene
	await _wait(4)
	_key(KEY_M, true)
	_key(KEY_M, false)
	await _wait(4)
	_check(paused and game.hud.active == "map", "M opens the town map and pauses the session")
	var map: Control = game.hud.modal.find_child("AreaMap", true, false)
	if not is_instance_valid(map):
		_check(false, "HUD contains map")
		quit(1)
		return
	_check(map._map_texture != null and map.map_data.points.has("coach"), "Terrain and active coach point")
	_check(map.map_data.points.has("traveler") == game.world.traveler_visible, "Visiting merchant availability")
	_check(map.map_data.bounds.size == Vector2(96, 80) and map.map_data.points.has("door_inn") and map.map_data.points.has("door_shop"), "Phase 3 expanded town map includes 96x80 bounds and building doors")
	# Town map overlay & legend check across 3 resolutions × 100%/150%
	for sz: Vector2 in [Vector2(440, 430), Vector2(720, 480), Vector2(1060, 560), Vector2(1180, 660)]:
		for ts: float in [1.0, 1.5]:
			map.text_scale = ts
			map.size = sz
			await _wait(1)
			var tom: Dictionary = map.overlay_metrics()
			_check(tom.marker_overlaps == 0 and tom.label_marker_overlaps == 0 and tom.label_overlaps == 0 and tom.reserved_overlaps == 0, "Phase 3 town (%s, %.2f) overlay clean: %s" % [str(sz), ts, str(tom)])
			var tlm: Dictionary = map.legend_metrics()
			_check(float(tlm.max_line_w) <= float(tlm.text_w) + 0.5, "Phase 3 town (%s, %.2f) legend clean: %s" % [str(sz), ts, str(tlm)])
			if sz in [Vector2(440, 430), Vector2(720, 480)] and ts == 1.0:
				var sb: Dictionary = map._scale_bar_spec(map._chart_rect())
				_check(float(sb.bar_w) >= 42.0, "IMP-F040 town scale bar >= 42px at %s: %.2f" % [str(sz), float(sb.bar_w)])
	# IMP-F041: Core facility door icons mapped distinctly
	var AreaMapIcons := preload("res://scripts/area_map.gd")
	_check(AreaMapIcons.DOOR_ICONS.get("door_shop") == "shop" and AreaMapIcons.DOOR_ICONS.get("door_inn") == "inn" and AreaMapIcons.DOOR_ICONS.get("door_elder") == "elder" and AreaMapIcons.DOOR_ICONS.get("door_chest") == "chest", "IMP-F041 core facility door icon mapping")
	map.text_scale = 1.0
	map.size = Vector2(1110, 370)
	await _wait(1)
	# DBG-F064: Verify 9 distinct chart textures (town + 8 interiors) and RGB8 -> L8 conversion guard
	var AreaMapCls := preload("res://scripts/area_map.gd")
	var unique_tex := {}
	unique_tex[AreaMapCls.chart_texture(map.map_data).get_instance_id()] = "town"
	var probe_world := preload("res://scripts/world.gd").new()
	root.add_child(probe_world)
	for int_id: String in ["shop", "inn", "elder", "chest", "house_1", "house_2", "house_3", "house_4"]:
		probe_world.build_interior(int_id)
		var i_snap: Dictionary = AreaMapCls.snapshot(probe_world, game.player, null)
		var i_tex: Texture2D = AreaMapCls.chart_texture(i_snap)
		_check(i_tex != null and i_tex.get_size() == Vector2(512, 448), "DBG-F064 interior texture 512x448: " + int_id)
		if i_tex != null:
			unique_tex[i_tex.get_instance_id()] = int_id
	_check(unique_tex.size() == 9, "DBG-F064 9 distinct cached textures for town + 8 interiors: %d" % unique_tex.size())
	var rgb_mask := Image.create_empty(32, 32, false, Image.FORMAT_RGB8)
	rgb_mask.fill(Color(0.9, 0.9, 0.9))
	var rgb_data := {
		"region": -1,
		"interior": true,
		"chart_id": "test_rgb_guard",
		"bounds": Rect2(-5, -5, 10, 10),
		"texture_bounds": Rect2(-5, -5, 10, 10),
		"roads": ImageTexture.create_from_image(rgb_mask),
		"road_image": rgb_mask,
	}
	var rgb_tex: Texture2D = AreaMapCls.chart_texture(rgb_data)
	_check(rgb_tex != null, "DBG-F064 RGB8 mask converted to L8 cleanly without error")
	AreaMapCls._charts.erase("test_rgb_guard")
	# DBG-F064 Phase 6: verify all 15 prebaked map charts load cleanly and match expected sizes
	var pre_checks := [["town", Vector2i(768, 604)]]
	for r_i in 6:
		pre_checks.append(["field_%d" % r_i, Vector2i(1024, 896)])
	for iid: String in ["shop", "inn", "elder", "chest", "house_1", "house_2", "house_3", "house_4"]:
		pre_checks.append(["interior_" + iid, Vector2i(512, 448)])
	var t_pre0 := Time.get_ticks_usec()
	for entry: Array in pre_checks:
		var p_path := "res://assets/maps/%s.png" % str(entry[0])
		var p_tex: Texture2D = load(p_path) as Texture2D if ResourceLoader.exists(p_path) else null
		_check(p_tex != null and Vector2i(p_tex.get_size()) == entry[1], "DBG-F064 prebaked chart %s size %s" % [p_path, str(entry[1])])
	var pre_ms := (Time.get_ticks_usec() - t_pre0) / 1000.0
	_check(pre_ms < 500.0, "DBG-F064 15 prebaked charts loaded quickly: %.1fms" % pre_ms)
	# DBG-F099: Verify chart_texture() returns CompressedTexture2D and matches bake_chart_image() pixels
	var parity_cases: Array = [{"label": "town", "snap": map.map_data}]
	probe_world.build(0, 0)
	parity_cases.append({"label": "field_0", "snap": AreaMapCls.snapshot(probe_world, game.player, null)})
	probe_world.build_interior("inn")
	parity_cases.append({"label": "interior_inn", "snap": AreaMapCls.snapshot(probe_world, game.player, null)})
	var prev_prebaked: bool = AreaMapCls.use_prebaked
	AreaMapCls.use_prebaked = true
	for pcase: Dictionary in parity_cases:
		var p_label := str(pcase.label)
		var p_snap: Dictionary = pcase.snap
		var p_ckey := str(p_snap.get("chart_id", p_snap.region))
		AreaMapCls._charts.erase(p_ckey)
		var ctex: Texture2D = AreaMapCls.chart_texture(p_snap)
		_check(ctex is CompressedTexture2D, "DBG-F099 %s chart_texture returns CompressedTexture2D" % p_label)
		var pre_img: Image = ctex.get_image() if ctex != null else null
		var bake_img: Image = AreaMapCls.bake_chart_image(p_snap)
		var ok_imgs: bool = pre_img != null and bake_img != null and pre_img.get_size() == bake_img.get_size()
		if ok_imgs and pre_img.get_format() != bake_img.get_format():
			pre_img = pre_img.duplicate()
			pre_img.convert(bake_img.get_format())
		var diff_bytes := -1
		if ok_imgs:
			var a_bytes: PackedByteArray = pre_img.get_data()
			var b_bytes: PackedByteArray = bake_img.get_data()
			diff_bytes = 0 if a_bytes == b_bytes else 1
		_check(ok_imgs and diff_bytes == 0, "DBG-F099 %s prebaked matches bake_chart_image pixel-for-pixel (diff=%d)" % [p_label, diff_bytes])
	AreaMapCls.use_prebaked = prev_prebaked
	# IMP-F040: Interior legend hides road row ("way")
	probe_world.build_interior("inn")
	var inn_map := AreaMapCls.new()
	inn_map.map_data = AreaMapCls.snapshot(probe_world, game.player, null)
	inn_map.size = Vector2(720, 480)
	root.add_child(inn_map)
	await _wait(1)
	_check(not bool(inn_map.legend_metrics().has_way), "IMP-F040 interior legend omits road row")
	# DBG-F068: Field filters disabled do not hide town/interior markers
	inn_map.filters = {"waypoints": false, "caches": false, "landmarks": false, "services": false}
	_check(inn_map._filter_on("services") and inn_map._filter_on("landmarks"), "DBG-F068 interior ignores disabled filters")
	inn_map.queue_free()
	probe_world.queue_free()
	var start: Vector3 = game.player.global_position
	_key(KEY_W, true)
	_key(KEY_Q, true)
	await _wait(7)
	_key(KEY_W, false)
	_key(KEY_Q, false)
	_check(game.player.global_position.is_equal_approx(start) and game.player.cooldowns().hook == 0,
		"Movement and skill input stay paused")
	await _capture("map_town")
	# DBG-F058 & DBG-F061: Town zoom footprint clipping + dynamic scale bar accuracy (< 1%)
	for tz: float in [1.0, 2.0, 2.5, 3.0]:
		map.zoom = tz
		map.pan_norm = Vector2(0.5, 0.5)
		var tc: Rect2 = map._chart_rect()
		var t_spec: Dictionary = map._scale_bar_spec(tc)
		var expected_w := float(t_spec.step) * float(t_spec.px_per_meter)
		var err_pct := absf(float(t_spec.bar_w) - expected_w) / maxf(1.0, expected_w) * 100.0
		_check(err_pct < 1.0, "DBG-F061 town scale bar %.1fx error < 1%%: %.2f%%" % [tz, err_pct])
		if tz > 1.0:
			var clipped: Array = map._clipped_footprints(tc)
			var outside_verts := 0
			var check_rect := tc.grow(0.5)
			for fp: Dictionary in clipped:
				for v: Vector2 in fp.polygon:
					if not check_rect.has_point(v):
						outside_verts += 1
			_check(outside_verts == 0, "DBG-F058 town %.1fx footprints clipped inside chart: outside=%d" % [tz, outside_verts])
	map.reset_view()
	_key(KEY_M, true)
	_key(KEY_M, false)
	await _wait(2)
	_check(not paused and not game.hud.panel_open() and game.player.cooldowns().hook == 0, "M resumes without a buffered skill")
	game.session.act("depart", {"region": 0, "difficulty": 0})
	game._enter(0, 0)
	await _wait(3)
	for i in 12:
		game.session.record_kill(0, 0, "normal", "map_%d" % i, game.world.boss_point())
	var fog_initial: float = game.world.fog_progress()
	_check(fog_initial > 0.0 and fog_initial < 0.25, "FoW starts partially revealed near entry: %.3f" % fog_initial)
	# Closed-map direct command must be blocked
	var entry_pos: Vector3 = game.player.global_position
	var wp_list: Array = game.world.waypoint_points()
	var wp_west: Dictionary = wp_list[1]
	game.world.activate_waypoint(wp_west.id)
	game._command("map_waypoint_travel", {"id": wp_west.id})
	_check(game.player.global_position.is_equal_approx(entry_pos), "map_waypoint_travel blocked while map closed")
	_key(KEY_M, true)
	_key(KEY_M, false)
	await _wait(4)
	map = game.hud.modal.find_child("AreaMap", true, false)
	_check(map.map_data.points.has("return") and map.map_data.guardian.pending, "Return stone and pending guardian marker")
	_check(map.map_data.landmarks.size() == 7 and map.map_data.bounds.size == Vector2(512, 448), "Expanded chart and its landmarks")
	_check(map.map_data.districts.size() == 7 and map.map_data.caches.size() == 5 and map.map_data.crossings.size() == 4 and map.map_data.waypoints.size() == 3, "Expanded chart keeps 7 districts, 5 caches, 4 crossings, and 3 waypoints")
	_check(map.map_data.has("waters") and map.map_data.has("stream"), "Chart keeps both water zones and stream curve")
	_check(map.chart_texture_size().x >= 1024 and map.chart_texture_size().y >= 896, "High-res 1024x896 cartography texture: %s" % str(map.chart_texture_size()))
	_check(map.map_data.guardian.pos.is_equal_approx(game.world.Layout.ARENAS[0]), "Pending guardian at arena")
	var om: Dictionary = map.overlay_metrics()
	_check(om.marker_overlaps == 0 and om.label_marker_overlaps == 0 and om.label_overlaps == 0, "IMP-F025 zero marker/label overlaps: %s" % str(om))
	var lm: Dictionary = map.legend_metrics()
	_check(lm.has_wp, "IMP-F025 waypoint legend entry included")
	# Zoom / pan / reset via real mouse wheel, drag, and button
	var chart_center: Vector2 = map.get_global_rect().position + map._chart_rect().get_center()
	_wheel(chart_center, MOUSE_BUTTON_WHEEL_UP)
	await _wait(2)
	_check(map.zoom > 1.05, "Mouse wheel zooms map in: %.2f" % map.zoom)
	for _k in 8:
		_wheel(chart_center, MOUSE_BUTTON_WHEEL_UP)
	await _wait(2)
	_check(is_equal_approx(map.zoom, 3.0), "Zoom clamped at MAX_ZOOM=3.0: %.2f" % map.zoom)
	var pan_before: Vector2 = map.pan_norm
	await _drag(chart_center, chart_center + Vector2(-80, -60))
	await _wait(2)
	_check(map.pan_norm != pan_before, "Left-drag pans zoomed map")
	await _click_btn("MapZoomReset")
	_check(is_equal_approx(map.zoom, 1.0) and map.pan_norm.is_equal_approx(Vector2(0.5, 0.5)), "Reset button restores 100%% view")
	# IMP-F034: 100% map toolbar buttons >= 44px height
	for tb_name: String in ["MapZoomOut", "MapZoomReset", "MapZoomIn", "Filterwaypoints", "Filtercaches", "Filterlandmarks", "Filterservices"]:
		var tb := game.hud.modal.find_child(tb_name, true, false) as BaseButton
		_check(is_instance_valid(tb) and tb.size.y >= 44.0, "IMP-F034 toolbar button %s height >= 44px: %.1f" % [tb_name, tb.size.y if is_instance_valid(tb) else -1.0])
	# IMP-F033: map_surface_hint dynamically substitutes minimap binding
	var hint_lbl := game.hud.modal.find_child("MapSurfaceHint", true, false) as Label
	_check(is_instance_valid(hint_lbl) and hint_lbl.text.contains("N:"), "IMP-F033 map_surface_hint shows default N: %s" % (hint_lbl.text if is_instance_valid(hint_lbl) else ""))
	# Filter toggles, OFF font_color, and persistence across close/reopen
	var gold_col: Color = load("res://scripts/hud_style.gd").GOLD
	for cat: String in ["waypoints", "caches", "landmarks", "services"]:
		await _click_btn("Filter" + cat)
		_check(not map.get_filter(cat), "Filter toggle hides " + cat)
		var off_btn := game.hud.modal.find_child("Filter" + cat, true, false) as Button
		_check(is_instance_valid(off_btn) and off_btn.get_theme_color("font_color") != gold_col, "IMP-F034 OFF filter font_color differs from GOLD: " + cat)
		await _click_btn("Filter" + cat)
		_check(map.get_filter(cat), "Filter toggle restores " + cat)
	await _click_btn("Filtercaches")
	_key(KEY_M, true)
	_key(KEY_M, false)
	await _wait(2)
	_key(KEY_M, true)
	_key(KEY_M, false)
	await _wait(4)
	map = game.hud.modal.find_child("AreaMap", true, false)
	_check(not map.get_filter("caches"), "IMP-F034 filter state persists across map reopen")
	await _click_btn("Filtercaches")
	_check(map.get_filter("caches"), "IMP-F034 restored caches filter")
	# DBG-F058: Field 2.2x zoom off-screen marker culling, compass clearance, and off-screen waypoint rejection
	map.zoom = 2.2
	map.pan_norm = Vector2(0.45, 0.50)
	var zc: Rect2 = map._chart_rect()
	var zlayout: Dictionary = map._compute_overlay_layout(zc)
	var zom: Dictionary = map.overlay_metrics()
	_check(int(zom.reserved_overlaps) == 0, "DBG-F058 field 2.2x zero compass/scale overlap: %s" % str(zom))
	var off_wp_count := 0
	for wp_src in map.map_data.get("waypoints", []):
		var raw_p: Vector2 = map._at(wp_src.pos, zc)
		if not zc.has_point(raw_p):
			off_wp_count += 1
			for placed_wp: Dictionary in zlayout.waypoints:
				_check(str(placed_wp.id) != str(wp_src.id), "DBG-F058 off-screen waypoint culled: " + str(wp_src.id))
	_check(off_wp_count > 0, "DBG-F058 test verified at least one off-screen waypoint at 2.2x")
	for wp_vis: Dictionary in zlayout.waypoints:
		_check(zc.has_point(wp_vis.raw_pos), "DBG-F058 visible waypoint raw_pos inside chart")
	_check(map.waypoint_at(Vector2(zc.end.x - 10.0, zc.position.y + 10.0)).is_empty(), "DBG-F058 compass edge click returns empty waypoint_at")
	map.reset_view()
	# Security checks on map_waypoint_travel (while at ENTRY, away from waypoints)
	game.combat_lock = 2.0
	game._command("map_waypoint_travel", {"id": wp_west.id})
	_check(game.player.global_position.is_equal_approx(entry_pos), "map_waypoint_travel blocked during combat_lock")
	game.combat_lock = 0.0
	game._command("map_waypoint_travel", {"id": wp_list[2].id})
	_check(game.player.global_position.is_equal_approx(entry_pos), "map_waypoint_travel blocks locked waypoint")
	var prev_hp: int = game.player.hp
	game.player.hp = 0
	game._command("map_waypoint_travel", {"id": wp_west.id})
	_check(game.player.global_position.is_equal_approx(entry_pos), "map_waypoint_travel blocks dead hero")
	game.player.hp = prev_hp
	# Real mouse click on active wp_west pin teleports hero & reveals FoW
	_key(KEY_M, true)
	_key(KEY_M, false)
	await _wait(2)
	_key(KEY_M, true)
	_key(KEY_M, false)
	await _wait(4)
	map = game.hud.modal.find_child("AreaMap", true, false)
	var west_local: Vector2 = map.waypoint_screen_pos(wp_west.id)
	var west_screen: Vector2 = map.get_global_rect().position + west_local
	await _click_pos(west_screen)
	await _wait(4)
	_check(not game.hud.panel_open() and game.player.global_position.distance_to(wp_west.pos) < 1.0, "Real click on active map waypoint teleports hero")
	_check(game.world.fog_progress() > fog_initial, "Teleport arrival reveals new FoW area: %.3f -> %.3f" % [fog_initial, game.world.fog_progress()])
	# Self-waypoint rejection while standing AT wp_west
	_key(KEY_M, true)
	_key(KEY_M, false)
	await _wait(4)
	var at_west: Vector3 = game.player.global_position
	game._command("map_waypoint_travel", {"id": wp_west.id})
	await _wait(2)
	_check(game.hud.panel_open() and game.player.global_position.is_equal_approx(at_west), "map_waypoint_travel blocks self waypoint")
	_key(KEY_ESCAPE, true)
	_key(KEY_ESCAPE, false)
	await _wait(2)
	# SEC-F010: error_layer blocks can_map_travel() and service_at("waypoint")
	game._show_retry(func(): return true)
	await _wait(2)
	_check(not game.session.can_map_travel(), "SEC-F010 error_layer blocks can_map_travel()")
	_check(not game.session.service_at("waypoint"), "SEC-F010 error_layer blocks service_at(waypoint)")
	game._retry_saves()
	await _wait(2)
	# IMP-F033: remapping minimap to KEY_B updates map_surface_hint dynamically
	var ev_b := InputEventKey.new()
	ev_b.physical_keycode = KEY_B
	ev_b.keycode = KEY_B
	ev_b.pressed = true
	_check(game.hud.prefs.remap("minimap", ev_b) == "ok", "IMP-F033 remap minimap to KEY_B")
	_key(KEY_M, true)
	_key(KEY_M, false)
	await _wait(3)
	var b_hint := game.hud.modal.find_child("MapSurfaceHint", true, false) as Label
	_check(is_instance_valid(b_hint) and b_hint.text.contains("B:"), "IMP-F033 map_surface_hint reflects remapped B:: %s" % (b_hint.text if is_instance_valid(b_hint) else ""))
	_key(KEY_ESCAPE, true)
	_key(KEY_ESCAPE, false)
	await _wait(2)
	game.hud.prefs.reset()
	# Return for live guardian & 150% screenshot
	game.player.global_position = game.world.entry_point()
	for i in 125:
		await physics_frame
	_check(is_instance_valid(game.director.boss), "Guardian spawned")
	game.director.boss.position += Vector3(1.3, 0, -0.4)
	game.hud.prefs.prefs.text_scale = 1.5
	game.hud._apply_settings()
	_key(KEY_M, true)
	_key(KEY_M, false)
	await _wait(4)
	map = game.hud.modal.find_child("AreaMap", true, false)
	var pos: Vector3 = game.world.axes.to_local(game.director.boss.global_position)
	_check(map.map_data.guardian.pos.is_equal_approx(Vector2(pos.x, pos.z)) and not map.map_data.guardian.pending,
		"Live guardian follows actual world position")
	var viewport_size := root.get_visible_rect().size
	var bounds := map.get_global_rect()
	print("Map viewport ", viewport_size, " page ", bounds)
	_check(bounds.end.x <= viewport_size.x and bounds.end.y <= viewport_size.y, "150% map fits viewport")
	await _capture("map_forest")
	# IMP-F028: 800x600 + 150% text scale legend width check
	map.size = Vector2(720, 480)
	var narrow_lm: Dictionary = map.legend_metrics()
	_check(float(narrow_lm.max_line_w) <= float(narrow_lm.text_w) + 0.5, "IMP-F028 800x600 150%% legend fits without clipping: %s" % str(narrow_lm))
	# All 6 regions overlay & legend checks across 3 resolutions
	for r_idx in 6:
		var test_map: Control = load("res://scripts/area_map.gd").new()
		var test_world = load("res://scripts/world.gd").new()
		root.add_child(test_world)
		test_world.build(r_idx)
		test_map.map_data = load("res://scripts/area_map.gd").snapshot(test_world, game.player, null)
		root.add_child(test_map)
		for sz: Vector2 in [Vector2(720, 480), Vector2(1060, 560), Vector2(1180, 660)]:
			for ts: float in [1.0, 1.25, 1.5]:
				test_map.text_scale = ts
				test_map.size = sz
				await _wait(1)
				var rm: Dictionary = test_map.overlay_metrics()
				_check(rm.marker_overlaps == 0 and rm.label_marker_overlaps == 0 and rm.label_overlaps == 0 and rm.reserved_overlaps == 0, "Phase 2 region %d (%s, %.2f) overlay clean: %s" % [r_idx, str(sz), ts, str(rm)])
				var rlm: Dictionary = test_map.legend_metrics()
				_check(float(rlm.max_line_w) <= float(rlm.text_w) + 0.5, "Phase 2 region %d (%s, %.2f) legend clean: %s" % [r_idx, str(sz), ts, str(rlm)])
				_check(bool(rlm.has_caches), "IMP-F034 region %d (%s, %.2f) legend includes caches" % [r_idx, str(sz), ts])
				_check(float(rlm.road_end_x) + 2.0 <= float(rlm.text_x), "DBG-F061 region %d (%s, %.2f) road legend clear of text: end=%.1f text_x=%.1f" % [r_idx, str(sz), ts, float(rlm.road_end_x), float(rlm.text_x)])
		test_map.queue_free()
		test_world.queue_free()
	# DBG-F068: Disable field services/landmarks filters, return to town & open map, verify unfiltered town and preserved field filters
	game.hud.map_filters["services"] = false
	game.hud.map_filters["landmarks"] = false
	game.hud.close_panel()
	await _wait(2)
	game._return_to_town()
	await _wait(5)
	_key(KEY_M, true)
	_key(KEY_M, false)
	await _wait(4)
	var town_map_chk: Control = game.hud.modal.find_child("AreaMap", true, false)
	_check(is_instance_valid(town_map_chk) and town_map_chk._filter_on("services") and town_map_chk._filter_on("landmarks"), "DBG-F068 town map ignores disabled field filters")
	_check(not bool(game.hud.map_filters.services) and not bool(game.hud.map_filters.landmarks), "DBG-F068 field map_filters preserved across town map open")
	game.hud.map_filters["services"] = true
	game.hud.map_filters["landmarks"] = true
	game.hud.close_panel()
	await _wait(2)
	print("Area map: %d failure(s), real M/Esc/wheel/drag/click input, cartography, FoW, and waypoint travel" % failures)
	for voice in game.voices:
		voice.stop()
	paused = false
	game.queue_free()
	await _wait(8)
	if DisplayServer.get_name() == "headless":
		OS.delay_msec(160)
	quit(1 if failures else 0)


func _key(code: Key, pressed: bool) -> void:
	var key := InputEventKey.new()
	key.keycode = code
	key.physical_keycode = code
	key.pressed = pressed
	Input.parse_input_event(key)
	Input.flush_buffered_events()


func _aim(pos: Vector2) -> void:
	root.warp_mouse(pos)
	var mapped := (root.get_final_transform() * pos).clamp(Vector2.ONE, Vector2(root.size) - Vector2.ONE)
	var move := InputEventMouseMotion.new()
	move.position = mapped
	move.global_position = mapped
	move.relative = mapped - cursor
	cursor = mapped
	Input.parse_input_event(move)
	Input.flush_buffered_events()


func _wheel(at: Vector2, button: MouseButton) -> void:
	_aim(at)
	var ev := InputEventMouseButton.new()
	ev.position = cursor
	ev.global_position = cursor
	ev.button_index = button
	ev.factor = 1.0
	ev.pressed = true
	Input.parse_input_event(ev)
	Input.flush_buffered_events()
	ev = ev.duplicate() as InputEventMouseButton
	ev.pressed = false
	Input.parse_input_event(ev)
	Input.flush_buffered_events()


func _click_pos(at: Vector2) -> void:
	_aim(at)
	await _wait(1)
	var dn := InputEventMouseButton.new()
	dn.position = cursor
	dn.global_position = cursor
	dn.button_index = MOUSE_BUTTON_LEFT
	dn.button_mask = MOUSE_BUTTON_MASK_LEFT
	dn.pressed = true
	Input.parse_input_event(dn)
	Input.flush_buffered_events()
	await _wait(1)
	var up := dn.duplicate() as InputEventMouseButton
	up.pressed = false
	up.button_mask = 0
	Input.parse_input_event(up)
	Input.flush_buffered_events()


func _drag(from: Vector2, to: Vector2) -> void:
	_aim(from)
	await _wait(1)
	var dn := InputEventMouseButton.new()
	dn.position = cursor
	dn.global_position = cursor
	dn.button_index = MOUSE_BUTTON_LEFT
	dn.button_mask = MOUSE_BUTTON_MASK_LEFT
	dn.pressed = true
	Input.parse_input_event(dn)
	Input.flush_buffered_events()
	for i in 4:
		var p := from.lerp(to, float(i + 1) / 4.0)
		root.warp_mouse(p)
		var mapped := (root.get_final_transform() * p).clamp(Vector2.ONE, Vector2(root.size) - Vector2.ONE)
		var mv := InputEventMouseMotion.new()
		mv.position = mapped
		mv.global_position = mapped
		mv.relative = mapped - cursor
		mv.button_mask = MOUSE_BUTTON_MASK_LEFT
		cursor = mapped
		Input.parse_input_event(mv)
		Input.flush_buffered_events()
		await _wait(1)
	var up := dn.duplicate() as InputEventMouseButton
	up.position = cursor
	up.global_position = cursor
	up.pressed = false
	up.button_mask = 0
	Input.parse_input_event(up)
	Input.flush_buffered_events()


func _click_btn(btn_name: String) -> void:
	var btn := game.hud.modal.find_child(btn_name, true, false) as BaseButton
	_check(is_instance_valid(btn), "Button exists: " + btn_name)
	if is_instance_valid(btn):
		await _click_pos(btn.get_global_rect().get_center())
		await _wait(2)


func _wait(count: int) -> void:
	for i in count:
		await process_frame


func _check(value: bool, label: String) -> void:
	if not value:
		failures += 1
		push_error(label)


func _capture(label: String) -> void:
	if "--capture" in OS.get_cmdline_user_args():
		await RenderingServer.frame_post_draw
		var file := ProjectSettings.globalize_path("res://../art/review/" + label + ".png")
		_check(root.get_texture().get_image().save_png(file) == OK, "Saved visual evidence " + label)
