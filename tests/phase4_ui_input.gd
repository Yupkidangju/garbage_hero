extends "ui_030.gd"

func _verify() -> void:
	watchdog_deadline = Time.get_ticks_msec() + (420000 if not capture_dir.is_empty() else 180000)
	change_scene_to_file("res://scenes/main.tscn")
	await scene_changed
	game = current_scene
	await _settle(8)
	# Give coins + XP + set items for Phase 4 UI verification
	var prep: Dictionary = game.session._begin()
	prep.coins = 600
	game.session.Growth.gain(prep.progression, 70, "boss")
	var rng := RandomNumberGenerator.new()
	rng.seed = 4040
	for design_id in [128, 129, 130, 131]:
		prep.bag.append(game.session.Loot.weapon(prep.next_id, design_id, 1, rng))
		prep.next_id += 1
	check(game.session._commit(prep), "prepared Phase 4 UI fixture")
	await _settle(4)

	# 1. Verify 3-tab Skill Tree (Tabtree 12 shared / Tabjob 3 job / Tabattributes) & Assign3 (KEY_T)
	await _press(KEY_K)
	check(game.hud.active == "skills" and paused, "K opens skills menu")
	var shared_graph: Control = game.hud.modal.find_child("SkillGraph", true, false)
	check(shared_graph != null and shared_graph.get_child_count() == 12, "Shared tab renders 12 skill cards")
	# IMP-F053: verify planar 4x3 layout has no card penetrations for prerequisite edges
	var g_cards := {}
	for ch in shared_graph.get_children():
		if ch is Button and str(ch.name).begins_with("Skill"):
			g_cards[str(ch.name).trim_prefix("Skill")] = ch.get_rect()
	var g_pen := 0
	for sid: String in game.session.Growth.SKILLS:
		var pre := str(game.session.Growth.SKILLS[sid].prerequisite)
		if pre.is_empty() or not g_cards.has(pre) or not g_cards.has(sid): continue
		var sr: Rect2 = g_cards[pre]
		var tr_r: Rect2 = g_cards[sid]
		var sc := sr.get_center()
		var tc := tr_r.get_center()
		for oid: String in g_cards:
			if oid == pre or oid == sid: continue
			var orr: Rect2 = g_cards[oid]
			if absf(tc.x - sc.x) < 12.0 and orr.position.x < sc.x and orr.end.x > sc.x and orr.position.y > minf(sc.y, tc.y) and orr.end.y < maxf(sc.y, tc.y):
				g_pen += 1
			if absf(tc.y - sc.y) < 12.0 and orr.position.y < sc.y and orr.end.y > sc.y and orr.position.x > minf(sc.x, tc.x) and orr.end.x < maxf(sc.x, tc.x):
				g_pen += 1
	check(g_pen == 0, "IMP-F053 shared 12-skill tree has zero card penetrations (%d)" % g_pen)
	await _click("Tabjob")
	var job_graph: Control = game.hud.modal.find_child("SkillGraph", true, false)
	check(job_graph != null and job_graph.get_child_count() == 3, "Job tab renders 3 job skill cards")
	await _click("Skillbrace")
	await _click("LearnSkill")
	check(int(game.snapshot.progression.ranks.brace) == 2, "Job starter skill upgrades to rank 2")
	await _click("Assign3")
	check(str(game.snapshot.progression.loadout[3]) == "brace", "Assign3 binds brace to slot 4 (T)")
	check(not is_instance_valid(game.hud.celebration) or not game.hud.celebration.visible, "DBG-F082 celebration hidden while skills modal open")
	await _capture("v060_phase4_skills_ui")
	await _press(KEY_ESCAPE)

	# 2. Verify set bonuses in inventory detail (ItemSetInfo) + 4pc tooltip (IMP-F053)
	await _press(KEY_I)
	for item: Dictionary in game.snapshot.bag:
		if int(item.get("design", -1)) in [128, 129, 130, 131]:
			await _click("BagItem%d" % int(item.id))
			await _click("Equip")
	var set_worn_count := 0
	for s_entry: Dictionary in game.snapshot.stats.get("active_sets", []):
		if str(s_entry.id) == "set_volcano" and bool(s_entry.active_4):
			set_worn_count = int(s_entry.count)
	check(set_worn_count == 4, "Equipped full 4pc set_volcano via real UI clicks")
	var set_lbl: Node = game.hud.modal.find_child("StatSet_set_volcano", true, false)
	if set_lbl != null and set_lbl.get_parent() != null and set_lbl.get_parent().get_parent() != null:
		var set_tip := str(set_lbl.get_parent().get_parent().tooltip_text)
		check(set_tip.contains("(2)") and set_tip.contains("(4)"), "IMP-F053 4pc StatSet tooltip includes both 2pc and 4pc bonuses")
	else:
		check(false, "IMP-F053 StatSet_set_volcano badge exists")
	await _click("Tabequipped")
	await _click("Slotweapon")
	check(game.hud.modal.find_child("ItemSetInfo", true, false) != null, "ItemSetInfo displayed in item details")
	await _capture("v060_phase4_items_sets")

	# 3. Verify 6 consumables in bag & shop + scroll unit "개" + shop buy reason (IMP-F053)
	await _click("Tabpotion")
	check(game.hud.modal.find_child("ItemCount_mp_potion", true, false) != null, "Bag displays extra consumables")
	var use_el := game.hud.modal.find_child("UseItem_atk_elixir", true, false) as Button
	check(use_el != null and use_el.disabled, "DBG-F085 UseItem_atk_elixir disabled in town")
	await _press(KEY_ESCAPE)
	await _service("shop")
	await _click("Tabpotion")
	await _click("BuyItem_mp_potion")
	await _click("BuyItem_atk_elixir")
	await _click("BuyItem_return_scroll")
	check(int(game.snapshot.consumables.items.mp_potion.count) == 1, "Bought mp_potion")
	check(int(game.snapshot.consumables.items.atk_elixir.count) == 1, "Bought atk_elixir")
	check(int(game.snapshot.consumables.items.return_scroll.count) == 1, "Bought return_scroll")
	var rs_lbl := game.hud.modal.find_child("ItemCount_return_scroll", true, false) as Label
	check(rs_lbl != null and rs_lbl.text.contains("개"), "IMP-F053 return_scroll displays 개 unit: " + (rs_lbl.text if rs_lbl else ""))
	await _capture("v060_phase4_consumables_ui")
	await _press(KEY_ESCAPE)

	# 4. Verify DBG-F075 modal DOM immediate updates + IMP-F048 hp_potion slot swap + live cooldowns (DBG-F074)
	await _press(KEY_I)
	await _click("Tabpotion")
	await _click("AssignItem_mp_potion_0")
	var hp_slot_lbl := game.hud.modal.find_child("PotionSlotLabel", true, false) as Label
	check(hp_slot_lbl != null and hp_slot_lbl.text.contains(game.hud.S.binding("use_item_2")), "IMP-F048 hp_potion shows actual swapped slot 2 key: " + (hp_slot_lbl.text if hp_slot_lbl else ""))
	await _click("AssignItem_hp_potion_0")
	await _click("AssignItem_atk_elixir_1")
	var slot_btn_after := game.hud.modal.find_child("AssignItem_atk_elixir_1", true, false) as Button
	check(str(game.snapshot.consumables.slots[1]) == "atk_elixir" and slot_btn_after != null and slot_btn_after.text.contains("해제"), "DBG-F075 AssignItem_atk_elixir_1 DOM updates immediately")
	await _press(KEY_ESCAPE)
	await _service("coach")
	await _click("Route0")
	await _click("Depart")
	await _settle(10)
	await _press(KEY_T)
	await _settle(6)
	check(game.player.shield_amount() > 0, "KEY_T casts brace in slot 4 and grants shield")
	await _press(KEY_2)
	await _settle(4)
	check(int(game.snapshot.consumables.items.atk_elixir.count) == 0, "KEY_2 spends atk_elixir in field")
	var cd_initial := float(game.hud.art.info.get("consumables", {}).get("items", {}).get("atk_elixir", {}).get("remaining", 0.0))
	check(cd_initial > 30.0, "DBG-F074 initial atk_elixir cooldown visible in HUD (%.1f)" % cd_initial)
	game.session.tick_potion_cooldown(1.2)
	game._refresh()
	var cd_after := float(game.hud.art.info.get("consumables", {}).get("items", {}).get("atk_elixir", {}).get("remaining", 99.0))
	check(cd_after < cd_initial - 0.5, "DBG-F074 atk_elixir cooldown decrements live in HUD (%.1f -> %.1f)" % [cd_initial, cd_after])
	var art_f: float = clampf(game.hud.screen.size.y / 720.0, 0.86, 1.35)
	var art_m: float = clampf(game.hud.screen.size.x / art_f * 0.023, 16.0, 38.0)
	var hero_bottom: float = (art_m + game.hud.art.hero_height()) * art_f
	var quick_rect: Rect2 = game.hud.quick.get_global_rect()
	check(quick_rect.position.y >= hero_bottom - 0.5 or quick_rect.position.x > 400.0, "quick bar clears expanded hero card with status pills")
	await _capture("v060_phase4_hud_combat")
	# DBG-F075: Re-open bag potion tab, use mp_potion, assert DOM updates, then Esc and check 0px overlap
	var prep_mp: Dictionary = game.session._begin()
	game.session.Potions.set_count(prep_mp, "mp_potion", 2)
	game.session._commit(prep_mp)
	game.player.mp = 5.0
	game._refresh()
	await _press(KEY_I)
	await _click("Tabpotion")
	await _click("UseItem_mp_potion")
	var mp_cnt_lbl := game.hud.modal.find_child("ItemCount_mp_potion", true, false) as Label
	check(mp_cnt_lbl != null and mp_cnt_lbl.text.contains("1 /"), "DBG-F075 UseItem_mp_potion DOM count updates immediately: " + (mp_cnt_lbl.text if mp_cnt_lbl else ""))
	await _press(KEY_ESCAPE)
	await _settle(2)
	var hero_bot2: float = game.hud.art.hero_rect(game.hud.screen.size).end.y
	var qr2: Rect2 = game.hud.quick.get_global_rect()
	check(qr2.position.y >= hero_bot2 - 0.5 or qr2.position.x > 400.0, "DBG-F075 Esc close maintains 0px overlap with hero card")

	# 5. 9-combo (3 resolutions x 3 text scales) check for DBG-F081 (9-slot bar) & DBG-F082 (badges/banner/POI)
	for sid_st in ["burn","chill","poison","stun","shield","berserk","elixir_atk","elixir_swift","elixir_guard"]:
		game.player.apply_status(sid_st, 30.0, 25.0 if sid_st == "shield" else -1.0)
	game._refresh()
	game.hud._celebrate("level_up", {"level": 15, "levels": 1})
	for vp: Vector2i in [Vector2i(800, 600), Vector2i(1280, 720), Vector2i(1920, 1080)]:
		root.size = vp
		root.content_scale_size = vp
		for ts: float in [1.0, 1.25, 1.5]:
			game.hud.prefs.prefs.text_scale = ts
			game.hud._apply_settings()
			game.hud._position_celebration()
			await _settle(3)
			var frame_sz: Vector2 = game.hud.screen.size
			var sr: Rect2 = game.hud.art.skill_row_rect(frame_sz)
			var qr: Rect2 = game.hud.quick.get_global_rect()
			check(not qr.intersects(sr), "quick does not overlap 9-slot combat bar at %s %.2f" % [str(vp), ts])
			# DBG-F081: cd rect never intersects keycap on all 9 slots & labels fit with zero ellipsis
			var cd_ok := true
			for s_i in 9:
				var m: Dictionary = game.hud.art.skill_slot_metrics(frame_sz, s_i)
				if (m.cd as Rect2).intersects(m.keycap as Rect2):
					cd_ok = false
			check(cd_ok, "DBG-F081 9/9 combat slots cd∩keycap==false at %s %.2f" % [str(vp), ts])
			var fit_px: int = game.hud.art._fit_font_px(game.hud.S.t("attack"), float(game.hud.art.skill_slot_metrics(frame_sz, 0).label_w), int(game.hud.art.skill_slot_metrics(frame_sz, 0).label_pt))
			var atk_w: float = game.hud.art.body_font.get_string_size(game.hud.S.t("attack"), HORIZONTAL_ALIGNMENT_LEFT, -1, fit_px).x
			check(atk_w <= float(game.hud.art.skill_slot_metrics(frame_sz, 0).label_w) + 0.5, "DBG-F081 attack label fits without truncation at %s %.2f" % [str(vp), ts])
			# DBG-F082: 9-status overflow chip / count, celebration & POI clear top HUD
			var hr: Rect2 = game.hud.art.hero_rect(frame_sz)
			var lr: Rect2 = game.hud.art.location_rect(frame_sz)
			var pl: Dictionary = game.hud.art._status_pill_layout(hr.position.x, hr.position.y, hr.size.x)
			check((pl.items as Array).size() + int(pl.overflow) >= 9, "DBG-F082 9 statuses represented (items+overflow) at %s %.2f" % [str(vp), ts])
			if is_instance_valid(game.hud.celebration) and game.hud.celebration.visible:
				var cel_r: Rect2 = game.hud.celebration.get_global_rect()
				check(not cel_r.intersects(hr) and not cel_r.intersects(lr), "DBG-F082 celebration clears hero & location at %s %.2f" % [str(vp), ts])
			var poi_l: Dictionary = game.poi.compute_arrow_layout(Vector2.UP, "BOSS", 15, 0.33)
			var poi_r: Rect2 = poi_l.rect
			check(not poi_r.intersects(hr) and not poi_r.intersects(qr), "DBG-F082 GuardianPoi clears hero & quick at %s %.2f" % [str(vp), ts])
			for pkind in ["skills", "inventory"]:
				game.hud.open_panel(pkind, false)
				if pkind == "inventory":
					game.hud.section = "potion"
					game.hud._render()
				await _settle(2)
				var mr: Rect2 = game.hud.modal.get_global_rect()
				check(root.get_visible_rect().encloses(mr), "%s modal inside viewport at %s %.2f" % [pkind, str(vp), ts])
				check(game.hud.body.size.x <= game.hud.menu_scroll.size.x + 1.0, "%s no horizontal overflow at %s %.2f" % [pkind, str(vp), ts])
				game.hud.close_panel()
				await _settle(2)
	# DBG-F088: 800x600 active boss + 0/9 statuses celebration & 8-dir GuardianPoi clear boss_rect (0 px^2)
	root.size = Vector2i(800, 600)
	root.content_scale_size = Vector2i(800, 600)
	game.set_process(false)
	game.set_physics_process(false)
	game.player.set_physics_process(false)
	for st_count in [0, 9]:
		game.player.statuses.clear()
		if st_count == 9:
			for sid_st in ["burn","chill","poison","stun","shield","berserk","elixir_atk","elixir_swift","elixir_guard"]:
				game.player.apply_status(sid_st, 30.0, 25.0 if sid_st == "shield" else -1.0)
		for ts: float in [1.0, 1.25, 1.5]:
			game.hud.prefs.prefs.text_scale = ts
			game.hud._apply_settings()
			game._refresh()
			game.hud.info["boss"] = {"name": "수레등 고목왕", "hp": 150, "max_hp": 340, "shield": 30, "phase": 2, "is_named": false, "affix": ""}
			game.hud.art.info = game.hud.info
			game.hud._celebrate("level_up", {"level": 15, "levels": 1})
			await _settle(2)
			var br: Rect2 = game.hud.art.boss_rect(game.hud.screen.size)
			var cel_b: Rect2 = game.hud.celebration.get_global_rect()
			check(br.size.y > 0.0 and not cel_b.intersects(br), "DBG-F088 800x600 %.2f st=%d cel∩boss==0 (%s vs %s)" % [ts, st_count, str(cel_b), str(br)])
			var poi_ok := true
			for deg in [0, 45, 90, 135, 180, 225, 270, 315]:
				var dvec := Vector2.UP.rotated(deg_to_rad(float(deg)))
				var pl_b: Dictionary = game.poi.compute_arrow_layout(dvec, "BOSS", 15, 0.33)
				if (pl_b.rect as Rect2).intersects(br):
					poi_ok = false
			check(poi_ok, "DBG-F088 800x600 %.2f st=%d 8-dir poi∩boss==0" % [ts, st_count])
	game.player.set_physics_process(true)
	game.set_physics_process(true)
	game.set_process(true)
	# Horizontal-only avoidance sanity: shifting right of a small left avoid rect does not drop vertically
	var prev_prov: Callable = game.poi.avoid_rects_provider
	var small_left := Rect2(20, 180, 280, 40)
	game.poi.avoid_rects_provider = func(): return [small_left]
	var h_check: Dictionary = game.poi.compute_arrow_layout(Vector2(-1, -0.5), "BOSS", 10, 0.33)
	check((h_check.center as Vector2).y < small_left.end.y, "DBG-F088 horizontal resolution avoids spurious vertical jump (y=%.1f)" % (h_check.center as Vector2).y)
	game.poi.avoid_rects_provider = prev_prov
	print("PHASE4_UI_INPUT %d checks, %d failures, %d clicks" % [checks, failures, successful_clicks])
	await game.prepare_shutdown()
	game.queue_free()
	await _settle(2)
	quit(1 if failures else 0)
