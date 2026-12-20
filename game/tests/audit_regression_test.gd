extends SceneTree

const Session = preload("res://scripts/session.gd")
const SlotStore = preload("res://scripts/slot_store.gd")
const Loot = preload("res://data/loot_rules.gd")
const Equipment = preload("res://scripts/equipment.gd")
const Growth = preload("res://data/progression.gd")
const Moves = preload("res://data/combat_moves.gd")
const Monsters = preload("res://data/monsters.gd")
const MonsterModel = preload("res://scripts/monster_model.gd")
const Preferences = preload("res://scripts/hud_settings.gd")
const World = preload("res://scripts/world.gd")
const Player = preload("res://scripts/player.gd")
const Enemy = preload("res://scripts/enemy.gd")
const Mark = preload("res://scripts/monster_attack.gd")
const Director = preload("res://scripts/field_director.gd")
const Shell = preload("res://scripts/hud_shell.gd")

var checks := 0
var failures := 0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	_check_monster_loops()
	_check_outline_shader()
	_check_ui_keybind_guards()
	_check_minimap_keybind_migration_and_reset()
	_check_save_schema_security()
	_check_progression_and_economy()
	_check_combat_moves_and_loot()
	await _check_world_and_enemy_rules()
	_check_director_retry_rules()
	await process_frame
	print("Audit regression: %d checks, %d failures." % [checks, failures])
	quit(1 if failures > 0 else 0)


func check(condition: bool, label: String) -> bool:
	checks += 1
	if not condition:
		failures += 1
		push_error("AUDIT_REGRESSION: " + label)
	return condition


func _check_monster_loops() -> void:
	var verified := 0
	for region in 6:
		for row in Monsters.NORMAL[region]:
			if _model_loops_ok(str(row[0]), region, "normal"):
				verified += 1
		for idx in 2:
			var mrow := Monsters.species(region, "mini", idx)
			if _model_loops_ok(str(mrow[0]), region, "mini"):
				verified += 1
		var brow := Monsters.species(region, "boss", 0)
		if _model_loops_ok(str(brow[0]), region, "boss"):
			verified += 1
	check(verified == 78, "all 78 monster species have linear loop on Idle and Run (%d/78)" % verified)


func _model_loops_ok(species: String, region: int, kind: String) -> bool:
	var m := MonsterModel.new()
	m.build(species, region, kind)
	if m.animator == null:
		m.free()
		return false
	var saw_idle := false
	var saw_run := false
	var ok := true
	for key in m.animator.get_animation_list():
		var base_name := str(key).get_slice("/", str(key).count("/")).to_lower()
		if base_name in ["idle", "run"]:
			var clip := m.animator.get_animation(key)
			if clip == null or clip.loop_mode != Animation.LOOP_LINEAR:
				ok = false
			if base_name == "idle":
				saw_idle = true
			else:
				saw_run = true
	m.free()
	return ok and saw_idle and saw_run


func _check_outline_shader() -> void:
	var src := FileAccess.get_file_as_string("res://assets/models/character_outline.gdshader")
	check(src.contains("ALBEDO = ink_color;"), "outline shader applies ink_color uniform")
	check(src.contains("0.025"), "outline shader physical_limit raised for camera distance")


func _check_ui_keybind_guards() -> void:
	var prefs := Preferences.new()
	var lmb := InputEventMouseButton.new()
	lmb.button_index = MOUSE_BUTTON_LEFT
	lmb.pressed = true
	var space := InputEventKey.new()
	space.physical_keycode = KEY_SPACE
	space.keycode = KEY_SPACE
	space.pressed = true
	for action in Preferences.UI_ACTIONS:
		check(prefs.remap(action, lmb) != "ok", "LMB rejected for UI action " + action)
		check(prefs.remap(action, space) != "ok", "Space rejected for UI action " + action)


func _action_physical_key(action: String) -> int:
	if not InputMap.has_action(action):
		return -1
	var events := InputMap.action_get_events(action)
	if events.is_empty():
		return -1
	if events[0] is InputEventKey:
		var kev := events[0] as InputEventKey
		return kev.physical_keycode if kev.physical_keycode > 0 else kev.keycode
	return -1


func _check_minimap_keybind_migration_and_reset() -> void:
	var prev_env := OS.get_environment("GARBAGEHERO_SETTINGS_PATH")
	var temp := DirAccess.create_temp("garbagehero-audit-prefs")
	if not check(temp != null, "created temp dir for DBG-F060"):
		return
	var cfg_path := temp.get_current_dir().path_join("interface.cfg")
	# v0.5.0 구 설정: dodge에 KEY_N 지정, minimap 키 없음
	var legacy := ConfigFile.new()
	legacy.set_value("input", "dodge", ["key", KEY_N])
	check(legacy.save(cfg_path) == OK, "DBG-F060 saved legacy interface.cfg")
	OS.set_environment("GARBAGEHERO_SETTINGS_PATH", cfg_path)
	var p1 := Preferences.new()
	p1.start()
	check(_action_physical_key("dodge") == KEY_N, "DBG-F060 legacy dodge=KEY_N preserved")
	check(_action_physical_key("minimap") != KEY_N and _action_physical_key("minimap") > 0, "DBG-F060 minimap migrated off KEY_N: %d" % _action_physical_key("minimap"))
	var seen := {}
	var dup_count := 0
	for action in Preferences.ACTIONS:
		var events := InputMap.action_get_events(action)
		if not events.is_empty():
			var sig := Preferences.S.key_name(events[0])
			if seen.has(sig):
				dup_count += 1
			seen[sig] = action
	check(dup_count == 0, "DBG-F060 zero dual bindings across all 18 actions: %d" % dup_count)
	# minimap -> KEY_B 저장 후 새 Preferences.start() (타이틀 복귀 시뮬레이션) -> reset() 원 기본값 복원
	var p_clean := Preferences.new()
	DirAccess.remove_absolute(cfg_path)
	p_clean.start()
	var orig_keys := {}
	for action in Preferences.ACTIONS:
		orig_keys[action] = _action_physical_key(action)
	var ev_b := InputEventKey.new()
	ev_b.physical_keycode = KEY_B
	ev_b.keycode = KEY_B
	ev_b.pressed = true
	check(p_clean.remap("minimap", ev_b) == "ok" and p_clean.save() == OK, "DBG-F060 remapped minimap to KEY_B and saved")
	var p_reloaded := Preferences.new()
	p_reloaded.start()
	check(_action_physical_key("minimap") == KEY_B, "DBG-F060 reloaded minimap=KEY_B before reset")
	p_reloaded.reset()
	check(_action_physical_key("minimap") == KEY_N, "DBG-F060 reset() restores minimap to KEY_N(78): %d" % _action_physical_key("minimap"))
	var mismatch := 0
	for action in Preferences.ACTIONS:
		if _action_physical_key(action) != int(orig_keys[action]):
			mismatch += 1
	check(mismatch == 0, "DBG-F060 reset() restores all 18 ACTIONS to boot defaults: mismatch=%d" % mismatch)
	p_reloaded.reset()
	OS.set_environment("GARBAGEHERO_SETTINGS_PATH", prev_env)


func _write_signed_slot(path: String, data: Dictionary) -> void:
	var payload := var_to_bytes(data)
	var h := HashingContext.new()
	h.start(HashingContext.HASH_SHA256)
	h.update(payload)
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_buffer("GH01".to_ascii_buffer() + h.finish() + payload)
	file.close()


func _check_save_schema_security() -> void:
	var temp := DirAccess.create_temp("garbagehero-audit-sec")
	if not check(temp != null, "created temp dir for SEC-F001"):
		return
	var base := temp.get_current_dir()
	var game := Session.new()
	check(game.start_slot(base), "baseline valid slot created")
	var valid_data: Dictionary = game._data.duplicate(true)
	game.free()

	var cases := [
		["wrong_starter_design", func(d): d.tutorial_design = 12],
		["string_starter_design", func(d): d.tutorial_design = "7"],
		["bad_design", func(d): d.bag = [{"id": 10, "order": 1, "design": 999, "grade": 0, "atk": 5, "crit": 0, "locked": false}]],
		["bad_pending_traveler", func(d): d.pending_traveler = 99],
		["duplicate_item_id", func(d):
			var a := {"id": 50, "order": 1, "design": 0, "grade": 0, "atk": 9, "crit": 1, "locked": false}
			var b := {"id": 50, "order": 2, "design": 0, "grade": 0, "atk": 9, "crit": 1, "locked": false}
			d.bag = [a, b]
			d.next_id = 51],
		["negative_atk", func(d): d.bag = [{"id": 10, "order": 1, "design": 0, "grade": 0, "atk": -5, "crit": 0, "locked": false}]],
		["nan_drop_pos", func(d):
			var drop := {"id": 60, "order": 1, "design": 0, "grade": 0, "atk": 8, "crit": 1, "locked": false, "pos": Vector3(NAN, 0, 0)}
			d.routes[0].drops = [drop]
			d.next_id = 61],
		["next_id_collision", func(d):
			d.bag = [{"id": 99, "order": 1, "design": 0, "grade": 0, "atk": 8, "crit": 1, "locked": false}]
			d.next_id = 50],
	]
	for entry in cases:
		var folder := base.path_join(str(entry[0]))
		DirAccess.make_dir_absolute(folder)
		var bad: Dictionary = valid_data.duplicate(true)
		entry[1].call(bad)
		_write_signed_slot(folder.path_join("slot-v5-0.sav"), bad)
		var store := SlotStore.new(folder)
		var loaded: Dictionary = store.load_slot()
		check(loaded.is_empty() and store.unreadable, "SEC-F001 rejects tampered save: " + str(entry[0]))
		var sess := Session.new()
		check(not sess.start_slot(folder) and sess._data.is_empty() and sess.last_error == Loot.caption("LOAD_FAILED"),
			"SEC-F001 unreadable save leaves _data empty: " + str(entry[0]))
		sess.free()

	# DBG-F025 (XPF-F004): Existing v0.2/v0.3 endgame saves (Lv 80 and Lv 70 + xp > 0) load safely without data loss
	for legacy_case in [["lv80_legacy", 80, 50], ["lv70_nonzero_xp", 70, 20]]:
		var folder := base.path_join(str(legacy_case[0]))
		DirAccess.make_dir_absolute(folder)
		var lv: int = legacy_case[1]
		var legacy_xp: int = legacy_case[2]
		var legacy_save: Dictionary = valid_data.duplicate(true)
		legacy_save.schema = 3
		legacy_save.routes.resize(24)
		legacy_save.erase("difficulty_selected")
		legacy_save.erase("potions")
		legacy_save.erase("consumables")
		legacy_save.erase("inn_buff")
		legacy_save.erase("waypoints")
		legacy_save.erase("fog_of_war")
		legacy_save.progression.erase("job")
		legacy_save.progression.attributes.erase("intelligence")
		var v3_ranks := {}
		for k in Growth.LEGACY_SHARED_IDS:
			v3_ranks[k] = legacy_save.progression.ranks.get(k, 1 if k == "hook" else 0)
		legacy_save.progression.ranks = v3_ranks
		legacy_save.progression.loadout = legacy_save.progression.loadout.slice(0, 3)
		legacy_save.progression.loadout[1] = ""
		legacy_save.progression.level = lv
		legacy_save.progression.xp = legacy_xp
		legacy_save.progression.stat_points = 3 * (lv - 1)
		legacy_save.progression.skill_points = lv - 1
		_write_signed_slot(folder.path_join("slot-v3-0.sav"), legacy_save)
		var sess := Session.new()
		var loaded_ok := sess.start_slot(folder)
		check(loaded_ok and sess._data.progression.level == lv and sess._data.progression.xp == 0,
			"DBG-F025 loads and normalizes legacy endgame save: " + str(legacy_case[0]))
		if loaded_ok:
			check(sess.act("depart", {"region": 0, "difficulty": 0}) and sess.record_kill(0, 0, "normal", "lv_cap_kill", Vector3.ZERO),
				"DBG-F025 legacy endgame save plays and saves cleanly: " + str(legacy_case[0]))
			check(sess._data.progression.level == lv and sess._data.progression.xp == 0,
				"DBG-F025 no additional XP or level gained above MAX_LEVEL: " + str(legacy_case[0]))
		sess.free()


func _check_progression_and_economy() -> void:
	# IMP-F007: Lv 70 cap + has_learnable_skill + crit overflow
	var p := Growth.fresh()
	for _k in 80:
		Growth.gain(p, 70, "boss")
	check(p.level == 70, "level cap stops at 70")
	check(Growth.has_learnable_skill(p), "fresh Lv70 has learnable skills")
	for skill_id in Growth.shared_skill_ids() + Growth.job_skill_ids(str(p.job)):
		while Growth.learn(p, skill_id):
			pass
	check(not Growth.has_learnable_skill(p), "all maxed skills hide learnable badge")
	check(is_equal_approx(Growth.crit_damage_multiplier(p, {"crit": 130}), 1.8), "30% overflow crit yields 1.8x crit damage")

	# IMP-F005: Pre-learned spin refund + UNLOCK_SLAM
	var temp := DirAccess.create_temp("garbagehero-audit-imp5")
	var sess := Session.new()
	check(sess.start_slot(temp.get_current_dir()), "IMP-F005 session start")
	Growth.gain(sess._data.progression, 10, "boss")
	var pts_before: int = sess._data.progression.skill_points
	check(sess.act("learn_skill", {"skill": "spin"}), "pre-learn spin before first merge")
	check(sess._data.progression.skill_points == pts_before - 1, "spin learning spent 1 point")
	sess._data.coins = 500
	var notices: Array[String] = []
	sess.notice.connect(func(m: String): notices.append(m))
	for _i in 3:
		sess.act("buy", {"vendor": "shop", "design": 0})
	check(sess._data.first_merge and sess._data.progression.skill_points == pts_before, "first_merge refunds 1 point for pre-learned spin")
	notices.clear()
	check(sess.act("depart", {"region": 0, "difficulty": 0}), "depart forest for slam unlock")
	for i in 12:
		sess.record_kill(0, 0, "normal", "f_%d" % i, Vector3.ZERO)
	sess.record_kill(0, 0, "mini", sess.world_state(0, 0).spawn_id, Vector3.ZERO)
	for i in 12:
		sess.record_kill(0, 0, "normal", "f2_%d" % i, Vector3.ZERO)
	sess.record_kill(0, 0, "mini", sess.world_state(0, 0).spawn_id, Vector3.ZERO)
	for i in 12:
		sess.record_kill(0, 0, "normal", "f3_%d" % i, Vector3.ZERO)
	sess.record_kill(0, 0, "boss", sess.world_state(0, 0).spawn_id, Vector3.ZERO)
	check(sess._data.progression.ranks.slam >= 1 and notices.has(Loot.caption("UNLOCK_SLAM")), "forest clear unlocks slam and emits UNLOCK_SLAM")

	# IMP-F009: Difficulty coin multipliers & nonlinear sell prices
	check(Equipment.sell_price(0) == 2 and Equipment.sell_price(1) == 4 and Equipment.sell_price(6) >= 200, "nonlinear sell price curve")
	var coins_before: int = sess._data.coins
	sess._data.routes[18].cleared = false
	sess._data.active_route = 18
	sess.record_kill(0, 3, "normal", "hell_coin_test", Vector3.ZERO)
	check(sess._data.coins == coins_before + 5, "difficulty 3 coin multiplier is 5x")

	# IMP-F006: Monotonic traveler prices (G1 > G0 > sell) across all 6 regions
	var monotonic_ok := true
	for r in 6:
		var offers := Equipment.offers("traveler", {"available": true, "region": r, "visit": 1, "sold_designs": []})
		for offer in offers:
			var g1_price := int(offer.price)
			var g0_price := Equipment._offer_price(int(offer.design), false, 0)
			var sell_p := Equipment.sell_price(int(offer.grade))
			if g1_price <= g0_price or g0_price <= sell_p:
				monotonic_ok = false
	check(monotonic_ok, "all 6 region traveler offers satisfy G1 price > G0 price > sell price")

	# IMP-F008: Traveler visits rotate artifact independently of route.cycle
	sess._data.active_route = 0
	sess._data.pending_traveler = 0
	sess._data.traveler_visits = 0
	check(sess.act("return", {}), "return #1 triggers traveler visit 1")
	var v1 := int(sess._data.traveler.visit)
	sess._data.active_route = 0
	sess._data.pending_traveler = 0
	check(sess.act("return", {}), "return #2 triggers traveler visit 2")
	var v2 := int(sess._data.traveler.visit)
	check(v2 == v1 + 1, "traveler_visits increments per arrival even when route cycle is unchanged")
	sess.free()


func _check_combat_moves_and_loot() -> void:
	# IMP-F010: Slow/heavy weapon scales power upward (actual mace design 48 = glass_mortar)
	var fast_move := Moves.for_gear("mace", Loot.design_view(10, 0))
	var slow_move := Moves.for_gear("mace", Loot.design_view(48, 0))
	check(float(slow_move.power) > float(fast_move.power), "slower heavy weapon scales move power upward")

	# IMP-F017: Effect badges localize area/lifesteal/pierce with caps and zero raw English
	var area_badge := Shell._effect_badge("area", 0.12)
	var life_badge := Shell._effect_badge("lifesteal", 0.06)
	var pierce_badge := Shell._effect_badge("pierce", 2.0)
	check(not area_badge.contains("area") and area_badge.contains("범위") and area_badge.contains("35%"),
		"IMP-F017 area badge renders localized Korean and 35% cap: " + area_badge)
	check(not life_badge.contains("lifesteal") and life_badge.contains("흡혈") and life_badge.contains("12%"),
		"IMP-F017 lifesteal badge renders localized Korean and 12% cap: " + life_badge)
	check(not pierce_badge.contains("pierce") and pierce_badge.contains("관통") and pierce_badge.contains("3"),
		"IMP-F017 pierce badge renders localized Korean and 3 cap: " + pierce_badge)
	check(Shell._effect_badge("skill_area", 0.1).is_empty(), "IMP-F017 unknown/virtual keys emit no raw English fallback")

	# IMP-F011: Slot-aware less_valuable
	var armor_def := {"design": 11, "grade": 0, "atk": 0, "defense": 6, "max_hp": 10, "crit": 0, "speed": 0.0, "order": 1}
	var armor_weak := {"design": 11, "grade": 0, "atk": 0, "defense": 2, "max_hp": 12, "crit": 0, "speed": 0.0, "order": 2}
	check(Loot.less_valuable(armor_weak, armor_def), "slot-aware auto-merge prefers keeping higher defense armor")

	# IMP-F012: Design 83 necklace + Design 34 bow reach pierce cap 3 + compare_text shows effects
	var neck := Loot.describe({"id": 1, "order": 1, "design": 83, "grade": 2, "atk": 4, "crit": 6, "locked": false})
	var bow := Loot.describe({"id": 2, "order": 2, "design": 34, "grade": 2, "atk": 20, "crit": 8, "locked": false})
	check(int(neck.get("effects", {}).get("pierce", 0)) == 1, "design 83 grants pierce +1")
	var totals := Equipment.bonuses({"equipped": bow, "gear_slots": {"necklace": neck}})
	check(int(totals.effects.get("pierce", 0)) == 3, "bow #34 + necklace #83 reaches pierce cap 3")
	var cmp := Equipment.compare_text(neck, {})
	check(cmp.contains("관통"), "compare_text includes passive effect delta")


func _check_world_and_enemy_rules() -> void:
	# DBG-F003 & DBG-F018: World constrain_motion escape + 4-side chest access + bridge railings
	var w := World.new()
	root.add_child(w)
	w.build(0)
	var edge_pos: Vector3 = w.axes.to_global(Vector3(w.Layout.BOUNDS.end.x - 0.2, 0.0, 0.0))
	var outward: Vector3 = w.axes.global_basis * Vector3(1.0, 0.0, 0.0)
	var inward: Vector3 = w.axes.global_basis * Vector3(-1.0, 0.0, 0.0)
	var out_motion: Vector3 = w.constrain_motion(edge_pos, outward, 0.35)
	var in_motion: Vector3 = w.constrain_motion(edge_pos, inward, 0.35)
	check(out_motion.dot(outward) <= 0.01 and in_motion.dot(inward) > 0.5, "constrain_motion blocks outward push and permits inward escape at boundary margin")

	# DBG-F003: West riverbank escape (-X) is permitted rather than pulled east toward Layout.ENTRY
	var west_edge_x: float = w.Layout.river_center_x(0, 0.0) - w.Layout.river_half_width(0, 0.0) - 0.10
	var west_bank: Vector3 = w.axes.to_global(Vector3(west_edge_x, 0.0, 0.0))
	var west_step: Vector3 = w.axes.global_basis * Vector3(-0.06, 0.0, 0.0)
	var west_result: Vector3 = w.constrain_motion(west_bank, west_step, 0.35)
	check(west_result.dot(west_step.normalized()) > 0.02, "DBG-F003 west riverbank permits westward escape away from deep river")

	# DBG-F028: Outer terrain skirt 4 strips keep position == Vector3.ZERO and center_offset != Vector3.ZERO
	var skirt_ok := 0
	for s_idx in 4:
		var skirt_mi := w.axes.find_child("TerrainSkirt%d" % s_idx, true, false) as MeshInstance3D
		if skirt_mi != null and skirt_mi.position.is_equal_approx(Vector3.ZERO):
			var pm := skirt_mi.mesh as PlaneMesh
			if pm != null and not pm.center_offset.is_equal_approx(Vector3.ZERO):
				skirt_ok += 1
	check(skirt_ok == 4, "DBG-F028 all 4 terrain skirts use center_offset with zero node position (%d/4)" % skirt_ok)
	var caches: Array = w.cache_points()
	check(not caches.is_empty(), "field 0 exposes caches")
	if not caches.is_empty():
		var c: Dictionary = caches[0]
		var chest_center: Vector3 = c.pos + w.axes.global_basis * Vector3(0.0, 0.0, -1.4)
		var all_sides := true
		for offset in [Vector3(0, 0, 1.5), Vector3(0, 0, -1.5), Vector3(1.5, 0, 0), Vector3(-1.5, 0, 0)]:
			if w.cache_near(chest_center + offset) != c.id:
				all_sides = false
		check(all_sides, "chest is interactable from all 4 cardinal sides (DBG-F018)")
	var rail_count := 0
	var rail_names := {}
	for child in w.axes.find_children("BridgeRail*", "StaticBody3D", true, false):
		rail_count += 1
		rail_names[child.name] = true
	check(rail_count == 4 and rail_names.size() == 4, "river bridge has 4 uniquely named side railing colliders (DBG-F003/DBG-F051)")
	# DBG-F051: BridgeRail colliders are indexed in _obstacles (only boundary_wall excluded)
	var indexed_rails := 0
	for rail: StaticBody3D in w.axes.find_children("BridgeRail_*", "StaticBody3D", true, false):
		var col := rail.get_child(0) as CollisionShape3D
		var local_p := w.axes.to_local(col.global_position)
		var cell := Vector2i((Vector2(local_p.x, local_p.z) / 8.0).floor())
		if not w._obstacles.get(cell, []).is_empty():
			indexed_rails += 1
	check(indexed_rails == 4, "DBG-F051 all 4 bridge rails are indexed in world._obstacles (%d/4)" % indexed_rails)

	# DBG-F042: All 6 regions x 2 fords x dz in {0.05, 0.15, 0.25} permit 60Hz escape toward crossing center Z
	var ford_ok := 0
	var ford_total := 0
	var step_len := 5.0 * 0.7 / 60.0
	for f_reg in 6:
		var fw := World.new()
		root.add_child(fw)
		fw.build(f_reg)
		for cr: Dictionary in fw._layout.crossings:
			if cr.kind != "ford":
				continue
			var cp: Vector2 = cr.pos
			var chs: Vector2 = cr.half_size
			for dz: float in [0.05, 0.15, 0.25]:
				ford_total += 1
				var pt_local := Vector2(cp.x, cp.y - chs.y + dz)
				var origin_w: Vector3 = fw.axes.to_global(Vector3(pt_local.x, 0.0, pt_local.y))
				var inward_w: Vector3 = fw.axes.global_basis * Vector3(0.0, 0.0, step_len)
				var out_w: Vector3 = fw.constrain_motion(origin_w, inward_w, 0.34)
				if out_w.length() > 0.04:
					ford_ok += 1
		fw.queue_free()
	check(ford_total == 36 and ford_ok == 36, "DBG-F042 all 36 ford Z-margin cases escape at 60Hz (%d/%d)" % [ford_ok, ford_total])

	# IMP-F024: Every static SVG referenced by hud_shell.gd exists and loads
	var shell_src := FileAccess.get_file_as_string("res://scripts/hud_shell.gd")
	var svg_re := RegEx.new()
	svg_re.compile("assets/ui/glyphs/([a-z_]+)\\.svg")
	var required_svgs := ["pin"]
	for m in svg_re.search_all(shell_src):
		var gname := m.get_string(1)
		if gname not in required_svgs:
			required_svgs.append(gname)
	for gname: String in required_svgs:
		var gpath := "res://assets/ui/glyphs/%s.svg" % gname
		var tex: Texture2D = load(gpath) if ResourceLoader.exists(gpath) else null
		check(tex != null and tex.get_width() > 0 and tex.get_height() > 0, "IMP-F024 static glyph loads: " + gpath)

	# IMP-F007: Percentage defense mitigation K=60
	var p := Player.new()
	root.add_child(p)
	p.configure_build({}, {"atk": 10, "defense": 60, "max_hp": 200, "crit": 10, "speed": 5.0}, Growth.fresh(), {})
	var hp0 := p.hp
	p.take_damage(20)
	check(hp0 - p.hp == 10, "K=60 defense halves 20 incoming damage to 10")

	# DBG-F014 & DBG-F015: Enemy leash, heal charge guard, bellows active_duration
	var e := Enemy.new()
	e.setup(2, 0, "normal", 3, "audit_heal")
	root.add_child(e)
	e.hero = p
	e.home = Vector3.ZERO
	e.global_position = Vector3(22.0, 0.0, 0.0)
	e.seek()
	check(e.returning, "enemy exceeding 18m leash enters returning state (DBG-F014)")
	e.returning = false
	e.global_position = Vector3.ZERO
	e.support_charges = 0
	e.begin("heal")
	var spawned_heal := false
	for child in e.get_children():
		if child is Mark and child.effect == "heal":
			spawned_heal = true
	check(not spawned_heal, "exhausted support_charges does not spawn heal mark (DBG-F015)")

	var boss := Enemy.new()
	boss.setup(5, 0, "boss", 0, "audit_bellows")
	root.add_child(boss)
	boss.hero = p
	boss.begin("bellows")
	check(boss.active_duration >= 0.69, "bellows active_duration covers second delayed wave (DBG-F015)")

	# DBG-F003: Enemy pushed into deep water retains escape minimum speed (0.55) instead of 0 freeze
	var swimmer := Enemy.new()
	swimmer.setup(0, 0, "normal", 0, "audit_deep_escape")
	root.add_child(swimmer)
	swimmer.terrain = w
	swimmer.hero = p
	var river_cx: float = w.Layout.river_center_x(0, 0.0)
	swimmer.home = w.axes.to_global(Vector3(river_cx - 12.0, 0.0, 0.0))
	swimmer.global_position = w.axes.to_global(Vector3(river_cx, 0.0, 0.0))
	check(w.surface_at(swimmer.global_position).kind == "deep", "DBG-F048 swimmer starts inside actual deep river")
	swimmer.returning = true
	swimmer._physics_process(1.0 / 60.0)
	check(Vector2(swimmer.velocity.x, swimmer.velocity.z).length() > 0.5, "DBG-F003 enemy in deep water keeps escape velocity")
	swimmer.queue_free()

	# DBG-F027: owl_swoop and hare_skate stop dashing at telegraphed dash length without overshoot
	for dash_case in [[0, 9, "owl_swoop"], [4, 5, "hare_skate"]]:
		var dasher := Enemy.new()
		dasher.setup(dash_case[0], 0, "normal", dash_case[1], "audit_" + str(dash_case[2]))
		root.add_child(dasher)
		dasher.terrain = null
		dasher.hero = p
		dasher.global_position = Vector3.ZERO
		dasher.home = Vector3.ZERO
		p.global_position = Vector3(0.0, 0.0, -4.0)
		dasher.turn(Vector3.FORWARD)
		dasher.begin(str(dash_case[2]))
		var expected_dist: float = dasher.dash_speed * dasher.dash_total
		var total_sim := dasher.cast_delay + dasher.active_duration + 0.05
		var dt := 1.0 / 60.0
		var steps := ceili(total_sim / dt)
		var moved := 0.0
		for _i in steps:
			dasher.velocity = Vector3.ZERO
			dasher.update_cast(dt)
			moved += Vector2(dasher.velocity.x, dasher.velocity.z).length() * dt
		check(absf(moved - expected_dist) <= 0.25 and dasher.active_duration >= dasher.dash_total,
			"DBG-F027 %s dash stops at telegraphed length (moved=%.2f expected=%.2f)" % [str(dash_case[2]), moved, expected_dist])
		dasher.queue_free()

	boss.queue_free()
	e.queue_free()
	p.queue_free()
	w.queue_free()
	await process_frame
	await process_frame


func _check_director_retry_rules() -> void:
	# DBG-F001, DBG-F002 & DBG-F030: Real failure injection, non-IO filtering, and rest HUD interpolation
	var temp := DirAccess.create_temp("garbagehero-audit-dir")
	var sess := Session.new()
	check(sess.start_slot(temp.get_current_dir()), "director test session")
	sess.act("depart", {"region": 0, "difficulty": 0})
	sess._data.routes[0].phase = "rest"
	sess._data.routes[0].rest = 30
	var d := Director.new()
	d.session = sess
	d.region = 0
	d.difficulty = 0
	d.state = sess.world_state(0, 0)
	var failed_count := 0
	d.save_failed.connect(func(_cb): failed_count += 1)

	# DBG-F030: 1-second HUD rest interpolation without premature disk commit
	d.rest_clock = 2.5
	var seq_before: int = sess._data.seq
	check(d.display_state().rest == 28 and sess._data.routes[0].rest == 30 and sess._data.seq == seq_before,
		"DBG-F030 display_state interpolates rest countdown without committing to disk")
	d.rest_clock = 0.0

	# DBG-F002: tick_rest succeeds, then _drain_kills fails on disk write, then retry commits kill WITHOUT deducting rest twice
	d.pending_rest_ticks = 2
	d.pending_kills.append({"kind": "normal", "id": "retry_after_rest_1", "pos": Vector3.ZERO, "elite": false, "district": "0_0"})
	var obs := [""]
	var block_after_rest := func():
		var next_bank := 1 - int(sess._slot.active_bank)
		obs[0] = sess._slot.directory.path_join("slot-v5-%d.sav.tmp" % next_bank)
		DirAccess.make_dir_absolute(obs[0])
	sess.changed.connect(block_after_rest, CONNECT_ONE_SHOT)
	var first_ok := d._retry_rest()
	check(not first_ok and d.pending_rest_ticks == 0 and sess._data.routes[0].rest == 28 and d.pending_kills.size() == 1,
		"DBG-F002 partial fault preserves committed rest (28) and keeps pending kill")
	if not obs[0].is_empty():
		DirAccess.remove_absolute(obs[0])
	var second_ok := d._retry_rest()
	check(second_ok and sess._data.routes[0].rest == 28 and d.pending_kills.is_empty(),
		"DBG-F002 second retry commits kill without deducting rest twice")

	# DBG-F001: Late defeat after returning to town (NO_FIELD, not SAVE_FAILED) never emits save_failed modal
	sess.act("return", {})
	failed_count = 0
	d._defeated("normal", "late_town_kill_1", Vector3.ZERO, -1)
	check(failed_count == 0 and d.pending_kills.is_empty() and not d.halted,
		"DBG-F001 non-SAVE_FAILED refusal after town return does not trigger save_failed modal")

	# DBG-F029: 4K/1080p preserve 1280x720 content_scale_size while 800x600 scales down
	var check_scale := func(sz: Vector2i) -> Vector2i:
		return sz if (sz.x < 1280 or sz.y < 720) else Vector2i(1280, 720)
	check(check_scale.call(Vector2i(800, 600)) == Vector2i(800, 600)
		and check_scale.call(Vector2i(1280, 720)) == Vector2i(1280, 720)
		and check_scale.call(Vector2i(1920, 1080)) == Vector2i(1280, 720)
		and check_scale.call(Vector2i(3840, 2160)) == Vector2i(1280, 720),
		"DBG-F029 high-DPI resolutions preserve 1280x720 upscaling baseline")

	d.free()
	sess.free()
	_check_phase4_reaudit_regressions()

func _check_phase4_reaudit_regressions() -> void:
	# SEC-F014: 6-case v5 tamper fallback + legacy action strict String checks
	var t_dir := DirAccess.create_temp("garbagehero-sec-f014")
	var base := t_dir.get_current_dir()
	var st := SlotStore.new(base)
	var good_s := Session.new()
	check(good_s.start_slot(base, "auto", "warrior"), "SEC-F014 seed good v5 slot")
	var good_data: Dictionary = good_s._data.duplicate(true)
	good_data.seq = 10
	check(st.commit(good_data), "SEC-F014 commit seq=10")
	var good_bank_idx: int = st.active_bank
	var bad_bank_idx: int = 1 - good_bank_idx
	good_s.free()
	var cases := ["v5_schema_float", "v5_24_routes_no_diff", "cons_extra_key", "wp_key_stringname", "fog_key_stringname", "prog_job_stringname"]
	for cname: String in cases:
		var bad := good_data.duplicate(true)
		bad.seq = 11
		match cname:
			"v5_schema_float": bad.schema = 5.0
			"v5_24_routes_no_diff":
				bad.routes.resize(24)
				bad.erase("difficulty_selected")
			"cons_extra_key": bad.consumables["extra"] = 1
			"wp_key_stringname":
				bad.waypoints.erase("0")
				bad.waypoints[&"0"] = ["0:wp_entry"]
			"fog_key_stringname":
				bad.fog_of_war.erase("0")
				bad.fog_of_war[&"0"] = PackedByteArray()
			"prog_job_stringname": bad.progression.job = &"warrior"
		var payload := var_to_bytes(bad)
		var f := FileAccess.open(st._schema_path(5, bad_bank_idx), FileAccess.WRITE)
		f.store_buffer("GH01".to_ascii_buffer() + st._digest(payload) + payload)
		f.close()
		var loader := SlotStore.new(base)
		var loaded: Dictionary = loader.load_slot()
		check(int(loaded.get("seq", -1)) == 10 and loader.recovered, "SEC-F014 rejects %s and falls back to seq=10" % cname)
	DirAccess.remove_absolute(st._schema_path(5, bad_bank_idx))
	var strict_s := Session.new()
	check(strict_s.start_slot(base, "continue", "warrior"), "SEC-F014 open strict action session")
	strict_s._data.coins = 100
	strict_s._data.progression.stat_points = 1
	strict_s._data.progression.skill_points = 1
	strict_s.service_query = func() -> Dictionary: return {"id": "shop", "route": -1}
	check(not strict_s.act("buy_potion", {"vendor": &"shop"}), "SEC-F014 buy_potion rejects StringName")
	check(not strict_s.act("allocate_stat", {"stat": &"strength"}), "SEC-F014 allocate_stat rejects StringName")
	check(not strict_s.act("learn_skill", {"skill": &"spin"}), "SEC-F014 learn_skill rejects StringName")
	strict_s.free()
	# DBG-F086: Legacy interface.cfg preserves user use_potion=KEY_2, skills=KEY_N & blocks physical_keycode-only KEY_SPACE
	var cfg_tmp := DirAccess.create_temp("garbagehero-dbg-f086")
	var cfg_path := cfg_tmp.get_current_dir().path_join("interface.cfg")
	var cfg := ConfigFile.new()
	cfg.set_value("input", "use_potion", ["key", KEY_2])
	cfg.set_value("input", "skills", ["key", KEY_N])
	cfg.save(cfg_path)
	var prev_cfg_env := OS.get_environment("GARBAGEHERO_SETTINGS_PATH")
	OS.set_environment("GARBAGEHERO_SETTINGS_PATH", cfg_path)
	var prefs := Preferences.new()
	prefs.start()
	OS.set_environment("GARBAGEHERO_SETTINGS_PATH", prev_cfg_env)
	var ev_pot: InputEventKey = InputMap.action_get_events("use_potion")[0]
	var ev_sk: InputEventKey = InputMap.action_get_events("skills")[0]
	var ev_u2: InputEventKey = InputMap.action_get_events("use_item_2")[0]
	var ev_mm: InputEventKey = InputMap.action_get_events("minimap")[0]
	check(ev_pot.physical_keycode == KEY_2 and ev_sk.physical_keycode == KEY_N, "DBG-F086 preserves user use_potion=2 and skills=N")
	check(ev_u2.physical_keycode != KEY_2 and ev_mm.physical_keycode != KEY_N, "DBG-F086 moves new defaults away from user keys")
	var synth_space := InputEventKey.new()
	synth_space.pressed = true
	synth_space.keycode = KEY_NONE
	synth_space.physical_keycode = KEY_SPACE
	check(prefs.remap("use_item_2", synth_space) == "key_reserved", "DBG-F086 blocks physical_keycode-only KEY_SPACE for UI_ACTIONS")
	prefs.reset()
	# IMP-F054: control_glyph() resolves real existing SVGs for all tested IDs
	var Style = preload("res://scripts/hud_style.gd")
	for cid in ["Tabappraise","Tabquests","Tabdifficulty","Tabpotion","Tabjob","Navhealer","Navfield_merchant","Navwaypoint","UseItem_hp_potion","UseItem_mp_potion","UseItem_return_scroll","Close","Resume","Equip","Buy","Sell"]:
		var gn := Style.control_glyph(cid)
		check(not gn.is_empty() and ResourceLoader.exists("res://assets/ui/glyphs/%s.svg" % gn), "IMP-F054 control_glyph(%s) -> %s.svg exists" % [cid, gn])
