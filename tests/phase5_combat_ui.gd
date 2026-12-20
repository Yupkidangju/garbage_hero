extends "ui_030.gd"

const Encounters = preload("res://data/encounters.gd")
const AreaMap = preload("res://scripts/area_map.gd")
const Enemy = preload("res://scripts/enemy.gd")

func _verify() -> void:
	watchdog_deadline = Time.get_ticks_msec() + (420000 if not capture_dir.is_empty() else 180000)
	change_scene_to_file("res://scenes/main.tscn")
	await scene_changed
	game = current_scene
	await _settle(8)
	var prep: Dictionary = game.session._begin()
	prep.coins = 800
	game.session.Growth.gain(prep.progression, 25, "boss")
	for route: Dictionary in prep.routes:
		route.cleared = true
	check(game.session._commit(prep), "prepared Phase 5 UI fixture")
	await _settle(2)

	# Enter Forest D2
	check(game.session.act("depart", {"region": 0, "difficulty": 2}), "depart Forest D2")
	game._enter(0, 2)
	await _settle(4)
	var d = game.director
	d.set_physics_process(false)
	game.player.set_physics_process(false)
	var safe_spot := Vector3.INF
	for cand: Vector3 in d.candidates:
		if d.is_encounter_safe(cand) and d._flat_dist(cand, game.world.entry_point()) >= Encounters.NAMED_MIN_ENTRY_DIST:
			safe_spot = cand
			break
	check(safe_spot.is_finite(), "found safe spot in R0 D2")
	game.player.position = safe_spot
	var anchor := safe_spot + Vector3(0, 0, -4.5)
	if not d.is_encounter_safe(anchor):
		var found: Array = d._find_safe_spots(safe_spot, 1, 4.0, 9.0, true)
		if not found.is_empty(): anchor = found[0]
	game.player.look_at(Vector3(anchor.x, game.player.position.y, anchor.z), Vector3.UP)
	await _settle(2)

	# 1. Named pack HUD, Map marker, POI arrow & capture
	check(d.trigger_named(0, anchor), "trigger named pack in main.tscn")
	check(is_instance_valid(d.named_boss), "named_boss valid")
	d.named_boss.pursuing_hero = true
	for ev in d.event_enemies:
		if is_instance_valid(ev):
			ev.set_physics_process(false)
			ev.pursuing_hero = true
	d.named_boss.set_physics_process(false)
	game._refresh(true)
	await _settle(3)
	var gi: Dictionary = d.guardian_info()
	check(bool(gi.get("is_named", false)) and not str(gi.get("affix", "")).is_empty(), "guardian_info reports named boss & affix")
	var snap: Dictionary = AreaMap.snapshot(game.world, game.player, d)
	check(snap.has("guardian") and bool(snap.guardian.get("is_named", false)), "AreaMap snapshot marks named boss")
	check(bool(game.hud.minimap._guardian_is_named), "IMP-F063 minimap marks named boss with purple flag")
	var nb_rect: Rect2 = game.hud.art.boss_rect(game.hud.screen.size)
	check(nb_rect.size.y > 0.0, "named boss HUD rect is non-empty")
	if is_instance_valid(game.hud.celebration) and game.hud.celebration.visible:
		check(not game.hud.celebration.get_global_rect().intersects(nb_rect), "1280x720 cel∩named_boss==0 (%s vs %s)" % [str(game.hud.celebration.get_global_rect()), str(nb_rect)])
	await _capture("v060_phase5_named_pack")
	# Kill named boss and confirm reward persisted
	var coins_before := int(game.session._data.coins)
	var old_nb = d.named_boss
	d.named_boss.take_hit(100000, Vector3.ZERO, Vector3.ZERO, true)
	check(int(game.session._data.coins) > coins_before, "named kill awards coins")
	if is_instance_valid(old_nb):
		old_nb.queue_free()
	for ev in d.event_enemies.duplicate():
		if is_instance_valid(ev):
			ev.queue_free()
	d.event_enemies.clear()
	if is_instance_valid(game.hud.celebration):
		game.hud.celebration.queue_free()
		game.hud.celebration = null
	await _settle(2)

	# 2. Wave ambush warning markers, location card wave badge, capture & clear
	check(d.trigger_wave(safe_spot), "trigger wave ambush in main.tscn")
	game._refresh()
	await _settle(3)
	var w_info: Dictionary = d.active_wave_info()
	check(int(w_info.get("total", 0)) == 3, "D2 wave reports 3 total waves")
	d.elapsed += 2.0
	d._tick_wave(0.1)
	for ev in d.event_enemies:
		if is_instance_valid(ev):
			ev.set_physics_process(false)
	game._refresh()
	await _settle(3)
	check(int(game.hud.info.get("wave", {}).get("wave", 0)) == 1, "HUD info displays active wave 1/3")
	await _capture("v060_phase5_wave_ambush")
	# Clear wave markers & enemies before boss capture
	d._retire_wave()
	await _settle(2)

	# 3. Boss Phase 2 + Escorts + HUD shield bar + DBG-F088 800x600 check + capture
	var boss_pos: Vector3 = game.world.boss_point()
	game.player.position = boss_pos + Vector3(0, 0, 6.2)
	game.player.look_at(Vector3(boss_pos.x, game.player.position.y, boss_pos.z), Vector3.UP)
	d.boss = Enemy.new()
	d.boss.setup(0, 2, "boss", 0, "ui-boss-p2")
	d.boss.position = boss_pos
	d.boss.set_meta("safe_point", game.world.entry_point())
	d.add_child(d.boss)
	d.boss.set_physics_process(false)
	d.boss.hero = game.player
	d.boss_key = "0/1/boss/1"
	d.state = {"phase": "boss", "minis": 2, "trace": 0, "rest": 0, "drops": [], "potion_drops": [], "opened_caches": []}
	check(d.spawn_boss_escorts() == 2, "D2 boss spawns 2 escorts in main.tscn")
	for esc in d.boss_escorts:
		if is_instance_valid(esc):
			esc.set_physics_process(false)
	d.boss.take_hit(int(d.boss.max_hp * 0.55))
	check(bool(d.boss.phase2) and d.boss.shield_amount() > 0, "boss transitioned to Phase 2 with shield")
	# Set low HP so the capture clearly shows separated 2.5px top cyan shield strip over red HP bar (IMP-F063)
	d.boss.hp = maxi(1, roundi(float(d.boss.max_hp) * 0.14))
	d.boss.begin("treant_p2_sweep")
	for ch in d.boss.get_children():
		if ch.is_in_group("hostile_attack_areas"):
			ch.set_physics_process(false)
	game._refresh()
	await _settle(3)
	var bgi: Dictionary = game.hud.info.get("boss", {})
	check(int(bgi.get("phase", 1)) == 2 and int(bgi.get("shield", 0)) > 0, "HUD info reports boss Phase 2 & shield")
	check(not bool(game.hud.minimap._guardian_is_named), "IMP-F063 minimap marks field boss with non-named flag")
	await _capture("v060_phase5_boss_phase2")

	# Verify DBG-F088 800x600 boss_rect avoidance on live Phase 2 boss
	root.size = Vector2i(800, 600)
	root.content_scale_size = Vector2i(800, 600)
	game.set_process(false)
	game.set_physics_process(false)
	game.hud.prefs.prefs.text_scale = 1.25
	game.hud._apply_settings()
	game._refresh()
	game.hud._celebrate("level_up", {"level": 25, "levels": 1})
	await _settle(2)
	var br: Rect2 = game.hud.art.boss_rect(game.hud.screen.size)
	var cel_b: Rect2 = game.hud.celebration.get_global_rect()
	check(br.size.y > 0.0 and not cel_b.intersects(br), "800x600 P2 boss celebration avoids boss_rect")
	var poi_ok := true
	for deg in [0, 45, 90, 135, 180, 225, 270, 315]:
		var pl: Dictionary = game.poi.compute_arrow_layout(Vector2.UP.rotated(deg_to_rad(float(deg))), "BOSS", 12, 0.33)
		if (pl.rect as Rect2).intersects(br):
			poi_ok = false
	check(poi_ok, "800x600 P2 boss 8-dir POI avoids boss_rect")
	# DBG-F095: 800x600 x [1.0, 1.25, 1.5] x inn_buff="stamina" x st=0 zero overlap
	game.player.statuses.clear()
	game.hud.info["active_statuses"] = []
	game.hud.info["inn_buff"] = {"id": "stamina"}
	game.hud.art.info = game.hud.info
	for ts: float in [1.0, 1.25, 1.5]:
		game.hud.prefs.prefs.text_scale = ts
		game.hud._apply_settings()
		game.hud._celebrate("level_up", {"level": 25, "levels": 1})
		await _settle(2)
		var frame_sz: Vector2 = game.hud.screen.size
		var br_i: Rect2 = game.hud.art.boss_rect(frame_sz)
		var lr_i: Rect2 = game.hud.art.location_rect(frame_sz)
		var hr_i: Rect2 = game.hud.art.hero_rect(frame_sz)
		var cel_i: Rect2 = game.hud.celebration.get_global_rect()
		check(not br_i.intersects(lr_i), "DBG-F095 800x600 ts=%.2f inn=stamina st=0 br∩lr==0 (%s vs %s)" % [ts, str(br_i), str(lr_i)])
		check(not cel_i.intersects(br_i) and not cel_i.intersects(lr_i) and not cel_i.intersects(hr_i), "DBG-F095 800x600 ts=%.2f inn=stamina st=0 cel clears top HUD" % ts)
	# IMP-F062: all 18 named boss titles fit cleanly at 1280x720 1.50 and 800x600 all scales
	var fit_ok := true
	var title_font: Font = game.hud.art.title_font if game.hud.art.title_font != null else game.hud.art.body_font
	for spec: Dictionary in Encounters.all_named():
		var full_t := "[%s · %s] %s" % [game.hud.S.t("named_tag"), Encounters.affix_label(str(spec.affix)), Encounters.named_label(str(spec.id))]
		for vp_sz in [Vector2(800, 600), Vector2(1280, 720), Vector2(1920, 1080)]:
			for ts: float in [1.0, 1.25, 1.5]:
				game.hud.art.text_scale = ts
				var ui_sc := clampf(vp_sz.y / 720.0, 0.86, 1.35)
				var v_sz: Vector2 = vp_sz / ui_sc
				var mgn := clampf(v_sz.x * 0.023, 16.0, 38.0)
				var box_w: float = game.hud.art._boss_box(v_sz, mgn).size.x - 14.0
				var fit_px: int = game.hud.art.boss_title_fit_px(full_t, vp_sz)
				if title_font.get_string_size(full_t, HORIZONTAL_ALIGNMENT_LEFT, -1, fit_px).x > box_w + 0.5:
					fit_ok = false
					push_error("IMP-F062 overflow %s at %s ts=%.2f px=%d" % [full_t, str(vp_sz), ts, fit_px])
	check(fit_ok, "IMP-F062 all 18 named titles fit 9 combos without truncation")
	game.set_physics_process(true)
	game.set_process(true)

	print("PHASE5_COMBAT_UI %d checks, %d failures, %d clicks" % [checks, failures, successful_clicks])
	await game.prepare_shutdown()
	game.queue_free()
	await _settle(2)
	quit(1 if failures else 0)
