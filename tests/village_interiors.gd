extends SceneTree
## Phase 3 E2E 검증: 96×80m 수레마을 · 실내 8곳 진입/복귀 · 여관 숙박/버프 3종 · 평면도/미니맵/레이아웃.

const VillageLayout = preload("res://scripts/world/village_layout.gd")
const InnRules = preload("res://data/inn_rules.gd")
const Slot = preload("res://scripts/slot_store.gd")
const AreaMapCls = preload("res://scripts/area_map.gd")
const ALL_INTERIORS := ["shop", "inn", "elder", "chest", "house_1", "house_2", "house_3", "house_4"]

class FailingSlot extends RefCounted:
	var unreadable := false
	func commit(_data: Dictionary) -> bool:
		return false

var files: DirAccess
var checks := 0
var failures := 0
var game
var cursor := Vector2.ZERO


func _initialize() -> void:
	files = DirAccess.create_temp("garbagehero-village-interiors")
	var save_dir := files.get_current_dir().path_join("save")
	ProjectSettings.set_setting("garbage_hero/test_auto_start", true)
	OS.set_environment("GARBAGEHERO_SAVE_DIR", save_dir)
	OS.set_environment("GARBAGEHERO_SETTINGS_PATH", files.get_current_dir().path_join("settings.cfg"))
	root.size = Vector2i(1280, 720)
	var session_cls := load("res://scripts/session.gd")
	var setup = session_cls.new()
	var data: Dictionary = setup._new_slot("warrior", 0)
	setup.free()
	data.coins = 120
	if not Slot.new(save_dir).commit(data):
		push_error("VILLAGE_INTERIORS failed to seed save")
		quit(1)
		return
	_run.call_deferred()


func check(ok: bool, msg: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("VILLAGE_INTERIORS: " + msg)


func _run() -> void:
	change_scene_to_file("res://scenes/main.tscn")
	await scene_changed
	game = current_scene
	await _wait(6)
	check(game.world.map_data().bounds.size == Vector2(96, 80), "Town bounds 96x80")
	check(is_equal_approx(game.player._camera.size, 15.0), "Outdoor camera size is 15.0")
	check(game.hud.minimap._view_rect_local().size.is_equal_approx(Vector2(44, 44)), "Outdoor town minimap is 44x44 follow window")

	# 원격 여관 호출 차단 및 SEC-F011 창고 원격 호출 차단
	check(not game.session.act("inn_rest", {}), "Remote inn_rest denied outdoors")
	check(not game.session.act("inn_buff", {"buff": "stamina"}), "Remote inn_buff denied outdoors")
	check(not game.session.act("inn_buff", {"buff": &"focus"}), "DBG-F070 Non-String inn_buff rejected")
	var test_item := {}
	if game.session._data.bag.is_empty():
		var rng := RandomNumberGenerator.new()
		rng.seed = 42
		test_item = preload("res://data/loot_rules.gd").weapon(game.session._data.next_id, 0, 0, rng)
		var seed_next: Dictionary = game.session._data.duplicate(true)
		seed_next.next_id += 1
		seed_next.bag.append(test_item)
		game.session._commit(seed_next)
	else:
		test_item = game.session._data.bag[0]
	var test_item_id: int = int(test_item.id)
	check(not game.session.act("store", {"id": test_item_id}), "SEC-F011 store denied outdoors")
	check(not game.session.act("withdraw", {"id": test_item_id}), "SEC-F011 withdraw denied outdoors")

	# DBG-F067: dur = 0.12 페이드 상태머신 회귀(Quickpause 차단 · player 동결 · paused=true 비동결 · 조기 실패 복원)
	game._fade_override = 0.12
	game.player.global_position = game.world.service_points()["door_inn"]
	await _wait_physics(2)
	game._enter_interior("inn", "door_inn")
	await _wait(2)
	check(game.transitioning and game.hud.transitioning, "DBG-F067 Transition flags active mid-fade")
	check(game._fade_rect.mouse_filter == Control.MOUSE_FILTER_STOP, "DBG-F067 Fade rect blocks mouse input mid-fade")
	check(not game.player.is_physics_processing() and not game.player.is_processing_unhandled_input(), "DBG-F067 Player frozen mid-fade")
	var qpause := game.hud.quick.find_child("Quickpause", true, false) as BaseButton
	if is_instance_valid(qpause):
		var qp_pt := qpause.get_global_rect().get_center()
		var dn := InputEventMouseButton.new()
		dn.position = qp_pt
		dn.global_position = qp_pt
		dn.button_index = MOUSE_BUTTON_LEFT
		dn.button_mask = MOUSE_BUTTON_MASK_LEFT
		dn.pressed = true
		Input.parse_input_event(dn)
		var up := dn.duplicate() as InputEventMouseButton
		up.pressed = false
		up.button_mask = 0
		Input.parse_input_event(up)
		Input.flush_buffered_events()
	game.hud.open_panel("pause")
	check(not game.hud.panel_open(), "DBG-F067 Quickpause/open_panel blocked mid-fade")
	paused = true
	await _wait(28)
	check(not game.transitioning and game.world.interior_id == "inn", "DBG-F067 Fade completes while tree is paused")
	paused = false
	check(is_zero_approx(game._fade_rect.color.a) and game._fade_rect.mouse_filter == Control.MOUSE_FILTER_IGNORE, "DBG-F067 Fade rect restored after completion")
	check(game.player.is_physics_processing() and game.player.is_processing_unhandled_input(), "DBG-F067 Player restored after completion")
	game._exit_interior()
	await _wait(28)
	check(not game.transitioning and not game.world.is_interior(), "DBG-F067 Exit interior completes cleanly")
	game._force_interior_build_fail = true
	game._enter_interior("shop", "door_shop")
	await _wait(28)
	game._force_interior_build_fail = false
	game._fade_override = -1.0
	check(not game.transitioning and not game.hud.transitioning, "DBG-F067 Early failure clears transitioning")
	check(is_zero_approx(game._fade_rect.color.a) and game._fade_rect.mouse_filter == Control.MOUSE_FILTER_IGNORE, "DBG-F067 Early failure restores fade rect alpha=0 & IGNORE")
	check(game.player.is_physics_processing() and game.player.is_processing_unhandled_input(), "DBG-F067 Early failure restores player processing")

	# 8곳 독립 실내 출입 · 카메라 · 조명 · 평면도 · 미니맵 · 주민 인사 · 정확한 문 복귀 좌표 검증
	for int_id: String in ALL_INTERIORS:
		var spec: Dictionary = VillageLayout.INTERIORS[int_id]
		var door_key := "door_" + int_id
		var door_pos: Vector3 = game.world.service_points()[door_key]
		game.player.global_position = door_pos
		await _wait_physics(4)
		game._update_service()
		check(game.service == door_key, "Service near door " + int_id)
		await _press(KEY_F)
		await _wait(4)
		check(game.world.is_interior() and game.world.interior_id == int_id, "Entered interior " + int_id)
		check(is_equal_approx(game.player._camera.size, 11.2), "Indoor camera size 11.2 in " + int_id)
		check(str(game.world.map_data().get("chart_id", "")) == "interior:" + int_id, "Interior chart_id matches " + int_id)
		check(game.hud.minimap._is_interior and game.hud.minimap._chart_id == "interior:" + int_id, "Minimap switched to interior " + int_id)
		check(game.world.service_points().has("exit") and not game.world.service_points().has(door_key), "Interior exposes exit not outdoor door " + int_id)
		var omni_count := 0
		for child in game.world.axes.get_children():
			if child is OmniLight3D:
				omni_count += 1
		check(omni_count >= 1, "Interior has warm OmniLight3D " + int_id)

		# M 키 실내 평면도 확인 및 boundary_wall 제외 검증
		await _press(KEY_M)
		await _wait(3)
		var map: Control = game.hud.modal.find_child("AreaMap", true, false)
		check(is_instance_valid(map) and bool(map.map_data.get("interior", false)), "M opens interior floorplan " + int_id)
		if is_instance_valid(map):
			check(map.chart_texture_size() == Vector2i(512, 448), "Interior map texture 512x448 " + int_id)
			var fps: Array = map.map_data.get("footprints", [])
			for fp: Dictionary in fps:
				for v: Vector2 in fp.polygon:
					check(map.map_data.bounds.grow(0.5).has_point(v), "Interior furniture footprint inside bounds " + int_id)
		await _press(KEY_M)
		await _wait(2)

		# 가정집 주민 인사 토스트 검증
		var svc_id := str(spec.service_id)
		if svc_id.begins_with("villager_"):
			game.player.global_position = game.world.service_points()[svc_id]
			await _wait_physics(4)
			await _press(KEY_F)
			await _wait(2)
			check(not str(game.hud.art.message).is_empty(), "Villager greeting toast shown for " + svc_id)

		# 출구로 마을 복귀 및 정확한 문 앞 좌표 검증
		var expected_ret: Vector3 = game.world._location(VillageLayout.building_by_id(int_id).return_pos)
		game.player.global_position = game.world.service_points()["exit"]
		await _wait_physics(4)
		await _press(KEY_F)
		await _wait(4)
		check(not game.world.is_interior() and game.world.interior_id.is_empty(), "Exited interior " + int_id)
		check(is_equal_approx(game.player._camera.size, 15.0), "Outdoor camera restored after " + int_id)
		var ret_dist := Vector2(game.player.global_position.x - expected_ret.x, game.player.global_position.z - expected_ret.z).length()
		check(ret_dist < 0.35, "Returned to exact door pos for %s: dist=%.3f" % [int_id, ret_dist])
		check(not game.hud.minimap._is_interior and game.hud.minimap._chart_id == "town", "Minimap restored to town after " + int_id)

	# 여관 서비스 · 숙박 · 버프 3종 · Schema v4 보존 · XP 배수 · 귀환/사망 해제
	game.player.global_position = game.world.service_points()["door_inn"]
	await _wait_physics(4)
	await _press(KEY_F)
	await _wait(4)
	check(not game.session.act("store", {"id": test_item_id}), "SEC-F011 store denied inside inn")
	game.player.global_position = game.world.service_points()["inn"]
	await _wait_physics(4)
	await _press(KEY_F)
	await _wait(4)
	check(game.hud.active == "inn", "F opens Inn panel")
	# IMP-F039: 여관 모달 좌하단은 elder 초상이 아닌 inn.svg 배지와 inn_greeting 툴팁 사용
	var p_elder: Node = game.hud.modal.find_child("Portraitelder", true, false)
	var p_inn := game.hud.modal.find_child("Portraitinn", true, false) as Control
	var inn_greet: String = preload("res://data/hud_ko.tres").get_message("inn_greeting")
	check(p_elder == null and is_instance_valid(p_inn), "IMP-F039 Inn modal uses Portraitinn instead of Portraitelder")
	check(is_instance_valid(p_inn) and p_inn.tooltip_text.contains(inn_greet), "IMP-F039 Portraitinn tooltip uses inn_greeting")
	var rest_btn := game.hud.modal.find_child("InnRest", true, false) as Button
	check(is_instance_valid(rest_btn) and rest_btn.disabled, "InnRest disabled when HP/MP full")

	# 체력/마나 소모 후 숙박(5코인)
	var coins_before: int = int(game.snapshot.coins)
	game.player.hp = maxi(1, game.player.max_hp - 35)
	game.player.mp = maxf(0.0, float(game.player.max_mp - 15))
	game._refresh()
	await _wait(3)
	rest_btn = game.hud.modal.find_child("InnRest", true, false) as Button
	check(is_instance_valid(rest_btn) and not rest_btn.disabled, "InnRest enabled when injured/low MP")
	await _click_node("InnRest")
	check(int(game.snapshot.coins) == coins_before - InnRules.REST_COST, "InnRest deducts 5 coins")
	check(game.player.hp == game.player.max_hp and floori(game.player.mp) == game.player.max_mp, "InnRest restores full HP and MP")

	# 버프 1: stamina
	var base_max_hp: int = int(game.snapshot.stats.max_hp)
	var coins_pre_s: int = int(game.snapshot.coins)
	await _click_node("InnBuff_stamina")
	var expected_hp_gain := maxi(int(InnRules.BUFFS.stamina.hp_min), roundi(float(base_max_hp) * float(InnRules.BUFFS.stamina.hp_pct)))
	check(int(game.snapshot.coins) == coins_pre_s - InnRules.cost("stamina"), "Stamina buff cost deducted")
	check(int(game.snapshot.stats.max_hp) == base_max_hp + expected_hp_gain and game.player.max_hp == base_max_hp + expected_hp_gain, "Stamina boosts max_hp")
	check(game.player.hp == game.player.max_hp, "Stamina tops up hp delta")
	check(not game.session.act("inn_buff", {"buff": "stamina"}), "Duplicate stamina buff refused")

	# 버프 2: focus (stamina 대체) + DBG-F070 단일 원자적 changed.emit() 및 스냅샷 정합 검증
	var base_atk: int = int(game.snapshot.stats.atk)
	var base_sp: int = int(game.snapshot.stats.spell_power)
	var coins_pre_f: int = int(game.snapshot.coins)
	var emit_log := []
	var on_changed := func():
		var snap: Dictionary = game.session.ui_state()
		emit_log.append({"coins": int(snap.coins), "buff": str(snap.get("inn_buff", {}).get("id", ""))})
	game.session.changed.connect(on_changed)
	await _click_node("InnBuff_focus")
	game.session.changed.disconnect(on_changed)
	check(emit_log.size() == 1, "DBG-F070 inn_buff emits changed exactly once: %d" % emit_log.size())
	if not emit_log.is_empty():
		check(emit_log[0].coins == coins_pre_f - InnRules.cost("focus") and emit_log[0].buff == "focus", "DBG-F070 atomic snapshot on changed: %s" % str(emit_log[0]))
	var expected_atk_gain := maxi(int(InnRules.BUFFS.focus.power_min), roundi(float(base_atk) * float(InnRules.BUFFS.focus.power_pct)))
	var expected_sp_gain := maxi(int(InnRules.BUFFS.focus.power_min), roundi(float(base_sp) * float(InnRules.BUFFS.focus.power_pct)))
	check(int(game.snapshot.stats.max_hp) == base_max_hp, "Focus replaces stamina max_hp")
	check(int(game.snapshot.stats.atk) == base_atk + expected_atk_gain and int(game.snapshot.stats.spell_power) == base_sp + expected_sp_gain, "Focus boosts atk and spell_power")
	check(not game.session.act("inn_buff", {"buff": &"breeze"}), "DBG-F070 StringName buff rejected")
	# DBG-F070 SAVE_FAILED 롤백 검증
	var orig_slot: RefCounted = game.session._slot
	game.session._slot = FailingSlot.new()
	check(not game.session.act("inn_buff", {"buff": "breeze"}), "DBG-F070 SAVE_FAILED returns false")
	check(str(game.session._inn_buff) == "focus", "DBG-F070 SAVE_FAILED rolls back _inn_buff")
	game.session._slot = orig_slot

	# DBG-F072: InnBuff_breeze 구매 전에 3해상도 × 100%/150% 여관 UI 배치/높이 및 6/6 포커스 체인 실실행 검증
	var focus_chain_tested := 0
	for vp: Vector2i in [Vector2i(800, 600), Vector2i(1280, 720), Vector2i(1920, 1080)]:
		root.size = vp
		root.content_scale_size = vp
		for ts: float in [1.0, 1.5]:
			game.hud.prefs.prefs.text_scale = ts
			game.hud._apply_settings()
			game.hud._render()
			await _wait(4)
			var mr: Rect2 = game.hud.modal.get_global_rect()
			for bname: String in ["InnRest", "InnBuff_stamina", "InnBuff_focus", "InnBuff_breeze"]:
				var btn := game.hud.modal.find_child(bname, true, false) as Button
				check(is_instance_valid(btn) and btn.size.y >= 43.99, "Inn button %s >= 44px at %s %.1f" % [bname, str(vp), ts])
				if is_instance_valid(btn):
					var br: Rect2 = btn.get_global_rect()
					check(br.position.x >= mr.position.x - 0.5 and br.end.x <= mr.end.x + 0.5, "Inn button %s fits horizontally in modal at %s %.1f: btn=%s modal=%s" % [bname, str(vp), ts, str(br), str(mr)])
			# Keyboard focus chain from Close MUST reach enabled InnBuff_breeze
			var focus_cur: Control = game.hud.modal.find_child("Close", true, false)
			var last_btn: Control = game.hud.modal.find_child("InnBuff_breeze", true, false)
			check(is_instance_valid(focus_cur) and is_instance_valid(last_btn) and not (last_btn as BaseButton).disabled, "DBG-F072 InnBuff_breeze enabled for focus chain at %s %.1f" % [str(vp), ts])
			if is_instance_valid(focus_cur) and is_instance_valid(last_btn) and not (last_btn as BaseButton).disabled:
				var visited := {}
				while focus_cur and focus_cur != last_btn and not visited.has(focus_cur):
					visited[focus_cur] = true
					focus_cur = focus_cur.find_next_valid_focus()
				check(focus_cur == last_btn, "DBG-F072 Inn focus chain reaches InnBuff_breeze at %s %.1f" % [str(vp), ts])
				focus_chain_tested += 1
	check(focus_chain_tested == 6, "DBG-F072 Focus chain executed 6/6 combos: %d" % focus_chain_tested)
	root.size = Vector2i(1280, 720)
	root.content_scale_size = Vector2i(1280, 720)
	game.hud.prefs.prefs.text_scale = 1.0
	game.hud._apply_settings()
	game.hud._render()
	await _wait(3)

	# 버프 3: breeze (focus 대체 + 속도 + 경험치 +20%)
	var base_speed: float = float(game.snapshot.stats.speed)
	await _click_node("InnBuff_breeze")
	check(is_equal_approx(float(game.snapshot.stats.speed), base_speed * 1.12), "Breeze boosts speed +12%")
	check(int(game.snapshot.stats.atk) == base_atk, "Breeze replaces focus atk")

	# Save Schema v5 영속화 확인 (inn_buff 저장 및 재접속 유지)
	check(int(game.session._data.schema) == 5 and str(game.session._data.get("inn_buff", "")) == "breeze", "Save Schema v5 persists inn_buff=breeze")
	game.hud.close_panel()
	await _wait(2)

	# SEC-F011: 창고 실내 입출고 허용 확인
	game.player.global_position = game.world.service_points()["exit"]
	await _wait_physics(4)
	await _press(KEY_F)
	await _wait(4)
	game.player.global_position = game.world.service_points()["door_chest"]
	await _wait_physics(4)
	await _press(KEY_F)
	await _wait(4)
	game.player.global_position = game.world.service_points()["chest"]
	await _wait_physics(4)
	game._update_service()
	check(game.session.act("store", {"id": test_item_id}), "SEC-F011 store allowed inside chest")
	check(game.session.act("withdraw", {"id": test_item_id}), "SEC-F011 withdraw allowed inside chest")

	# 필드 출발 -> breeze 경험치 +20% 검증 -> 귀환 시 버프 해제
	game.session.act("depart", {"region": 0, "difficulty": 0})
	game._enter(0, 0)
	await _wait(4)
	var xp_before: int = int(game.session._data.progression.xp)
	check(game.session.record_kill(0, 0, "normal", "innxp-1", game.world.entry_point()), "Record kill with breeze buff")
	var xp_gain: int = int(game.session._data.progression.xp) - xp_before
	check(xp_gain == roundi(6.0 * 1.2), "Breeze grants +20%% XP on normal kill: got %d expected %d" % [xp_gain, roundi(6.0 * 1.2)])
	game._return_to_town()
	await _wait(6)
	check(game.snapshot.get("inn_buff", {}).is_empty(), "Field return clears Inn buff")
	check(is_equal_approx(float(game.snapshot.stats.speed), base_speed), "Field return restores base speed")

	# 사망 귀환 시 버프 해제 검증
	game.player.global_position = game.world.service_points()["door_inn"]
	await _wait_physics(4)
	await _press(KEY_F)
	await _wait(4)
	game.player.global_position = game.world.service_points()["inn"]
	await _wait_physics(4)
	check(game.session.act("inn_buff", {"buff": "stamina"}), "Buy stamina before death test")
	check(not game.snapshot.get("inn_buff", {}).is_empty(), "Stamina active before departure")
	game.session.act("depart", {"region": 0, "difficulty": 0})
	game._enter(0, 0)
	await _wait(4)
	game._on_death()
	await _wait(8)
	check(game.region < 0 and game.snapshot.get("inn_buff", {}).is_empty(), "Death return clears Inn buff")

	print("VILLAGE_INTERIORS checks=%d failures=%d" % [checks, failures])
	for voice in game.voices:
		voice.stop()
	paused = false
	game.queue_free()
	await _wait(6)
	if DisplayServer.get_name() == "headless":
		OS.delay_msec(120)
	quit(1 if failures else 0)


func _click_node(btn_name: String) -> void:
	var btn := game.hud.modal.find_child(btn_name, true, false) as BaseButton
	check(is_instance_valid(btn) and not btn.disabled, "Clickable button " + btn_name)
	if is_instance_valid(btn):
		var pt := btn.get_global_rect().get_center()
		root.warp_mouse(pt)
		var mapped := (root.get_final_transform() * pt).clamp(Vector2.ONE, Vector2(root.size) - Vector2.ONE)
		var mv := InputEventMouseMotion.new()
		mv.position = mapped
		mv.global_position = mapped
		mv.relative = mapped - cursor
		cursor = mapped
		Input.parse_input_event(mv)
		Input.flush_buffered_events()
		await _wait(1)
		for pressed in [true, false]:
			var mb := InputEventMouseButton.new()
			mb.position = cursor
			mb.global_position = cursor
			mb.button_index = MOUSE_BUTTON_LEFT
			mb.button_mask = MOUSE_BUTTON_MASK_LEFT if pressed else 0
			mb.pressed = pressed
			Input.parse_input_event(mb)
			Input.flush_buffered_events()
			await _wait(1)
		await _wait(4)


func _press(code: Key) -> void:
	for pressed in [true, false]:
		var key := InputEventKey.new()
		key.keycode = code
		key.physical_keycode = code
		key.pressed = pressed
		Input.parse_input_event(key)
		Input.flush_buffered_events()
		await _wait(1)
	await _wait(2)


func _wait(count: int) -> void:
	for _i in count:
		await process_frame


func _wait_physics(count: int) -> void:
	for _i in count:
		await physics_frame
