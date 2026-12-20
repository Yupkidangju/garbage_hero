extends SceneTree

const StatusEffects = preload("res://data/status_effects.gd")
const Growth = preload("res://data/progression.gd")
const Potions = preload("res://data/potions.gd")
const Loot = preload("res://data/loot_rules.gd")
const Equipment = preload("res://scripts/equipment.gd")
const Session = preload("res://scripts/session.gd")
const Slot = preload("res://scripts/slot_store.gd")
const World = preload("res://scripts/world.gd")
const VillageLayout = preload("res://scripts/world/village_layout.gd")
const MoveBook = preload("res://data/combat_moves.gd")
const Hero = preload("res://scripts/player.gd")
const Enemy = preload("res://scripts/enemy.gd")

var checks := 0
var failures := 0

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("PHASE4_COMBAT " + label)

func run() -> void:
	_test_status_effects()
	_test_unique_effects_and_sets()
	_test_skills_catalog()
	await _test_consumables_and_security()
	await _test_combat_runtime()
	_test_v5_roundtrip_and_fow_and_bridge()
	print("PHASE4_COMBAT %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)

func _test_status_effects() -> void:
	var m := {}
	check(StatusEffects.apply(m, "burn", 4.0, 6.0), "apply burn")
	check(StatusEffects.apply(m, "poison", 5.0, 5.0), "apply poison")
	check(StatusEffects.apply(m, "chill", 4.0), "apply chill")
	check(StatusEffects.apply(m, "berserk", 6.0), "apply berserk")
	check(StatusEffects.apply(m, "shield", 6.0, 40.0), "apply shield")
	check(is_equal_approx(StatusEffects.speed_mult(m), 0.70 * 1.15), "chill+berserk speed mult")
	check(is_equal_approx(StatusEffects.damage_mult(m), 1.25), "berserk damage mult")
	check(is_equal_approx(StatusEffects.heal_mult(m), 0.65), "poison heal mult")
	var abs_res := StatusEffects.absorb_shield(m, 25)
	check(int(abs_res.absorbed) == 25 and int(abs_res.remaining) == 0 and StatusEffects.shield_amount(m) == 15, "shield partial absorb")
	abs_res = StatusEffects.absorb_shield(m, 30)
	check(int(abs_res.absorbed) == 15 and int(abs_res.remaining) == 15 and StatusEffects.shield_amount(m) == 0, "shield break remainder")
	var tick_res := StatusEffects.tick(m, 1.1)
	check(int(tick_res.dot_damage) == 11, "burn+poison tick damage: %d" % int(tick_res.dot_damage))
	# Boss stun cap (0.35s) & 3.0s immunity lockout + no refresh stunlock (IMP-F046)
	var boss_m := {}
	check(StatusEffects.apply(boss_m, "stun", 1.2, 0.0, true, false, false), "boss accepts capped stun")
	check(float(boss_m["stun"].remaining) <= 0.351, "boss stun capped at 0.35s")
	var boss_stun_total := 0.0
	for _r in 10:
		StatusEffects.apply(boss_m, "stun", 1.2, 0.0, true, false, false)
		var step := 0.25
		if StatusEffects.is_stunned(boss_m):
			boss_stun_total += minf(step, float(boss_m["stun"].remaining))
		StatusEffects.tick(boss_m, step)
	check(boss_stun_total <= 0.36, "IMP-F046 boss stun cannot be stunlock-refreshed beyond 0.35s (got %.3f)" % boss_stun_total)
	check(not StatusEffects.is_stunned(boss_m) and float(boss_m.get("_stun_immune", 0.0)) > 0.5, "boss enters 3s stun immunity")
	check(not StatusEffects.apply(boss_m, "stun", 1.2, 0.0, true, false, false), "boss immune to repeat stun")
	# Elite stun 3.0s immunity (IMP-F046)
	var elite_m := {}
	check(StatusEffects.apply(elite_m, "stun", 1.2, 0.0, false, false, true), "elite accepts stun")
	StatusEffects.tick(elite_m, 1.25)
	check(not StatusEffects.is_stunned(elite_m) and float(elite_m.get("_stun_immune", 0.0)) >= 2.9, "IMP-F046 elite enters 3.0s stun immunity")
	check(not StatusEffects.apply(elite_m, "stun", 1.2, 0.0, false, false, true), "IMP-F046 elite rejects immediate re-stun")
	# Mini-boss stun cap (0.50s)
	var mini_m := {}
	check(StatusEffects.apply(mini_m, "stun", 1.2, 0.0, false, true, false), "mini accepts capped stun")
	check(float(mini_m["stun"].remaining) <= 0.501, "mini stun capped at 0.50s")
	# DBG-F083: tick cap + NaN/INF/zero-shield rejection
	var cap_m := {}
	StatusEffects.apply(cap_m, "burn", 0.5, 5.0)
	cap_m["burn"].tick_timer = 0.1
	var cap_res := StatusEffects.tick(cap_m, 3.0)
	check(int(cap_res.dot_damage) == 5 and (cap_res.dot_kinds as Array).size() == 1, "DBG-F083 remaining=0.5 dt=3.0 ticks exactly once")
	var big_m := {}
	StatusEffects.apply(big_m, "burn", 4.0, 5.0)
	var big_res := StatusEffects.tick(big_m, 100.0)
	check((big_res.dot_kinds as Array).size() <= 4, "DBG-F083 burn 4s dt=100.0 ticks <= 4")
	check(not StatusEffects.apply(big_m, "burn", NAN, 5.0) and not StatusEffects.apply(big_m, "burn", INF, 5.0), "DBG-F083 rejects NAN/INF duration")
	check(not StatusEffects.apply(big_m, "shield", 6.0, 0.0) and not big_m.has("shield"), "DBG-F083 rejects zero shield")
	# Elixirs
	var el := {}
	StatusEffects.apply(el, "elixir_atk", 30.0)
	StatusEffects.apply(el, "elixir_swift", 30.0)
	StatusEffects.apply(el, "elixir_guard", 30.0)
	check(is_equal_approx(StatusEffects.damage_mult(el), 1.20), "elixir_atk +20% dmg")
	check(is_equal_approx(StatusEffects.speed_mult(el), 1.20) and is_equal_approx(StatusEffects.cdr_bonus(el), 0.15), "elixir_swift +20% spd & 15% cdr")
	check(is_equal_approx(StatusEffects.damage_taken_mult(el), 0.75), "elixir_guard -25% dmg taken")

func _test_unique_effects_and_sets() -> void:
	check(Loot.EFFECT_KEYS.size() == 12, "12 unique effects defined")
	check(Loot.SETS.size() == 6, "6 regional sets defined")
	var rng := RandomNumberGenerator.new()
	rng.seed = 4242
	# Equip full set_volcano (128, 129, 130, 131) -> verify 2pc & 4pc active and caps respected
	var data := {
		"equipped": Loot.weapon(1, 128, 2, rng),
		"gear_slots": {
			"armor": Loot.weapon(2, 129, 2, rng),
			"helmet": Loot.weapon(3, 130, 2, rng),
			"ring": Loot.weapon(4, 131, 2, rng),
		},
		"progression": Growth.fresh("warrior"),
	}
	var b := Equipment.bonuses(data)
	check(b.active_sets.size() == 1 and int(b.active_sets[0].count) == 4 and bool(b.active_sets[0].active_4), "set_volcano 4pc detected")
	check(float(b.effects.burn_chance) > 0.30 and float(b.effects.burn_chance) <= float(Loot.EFFECT_CAPS.burn_chance), "burn_chance boosted & capped")
	check(float(b.effects.boss_damage) >= 0.30 - 0.0001 and float(b.effects.boss_damage) <= float(Loot.EFFECT_CAPS.boss_damage), "boss_damage 4pc bonus capped at 30%")
	check(float(b.effects.crit_damage) >= 0.20 - 0.0001 and float(b.effects.crit_damage) <= float(Loot.EFFECT_CAPS.crit_damage), "crit_damage 4pc bonus active")
	# Compare text reflects set delta
	var plain_ring := Loot.describe(Loot.weapon(9, 15, 2, rng))
	var cmp := Equipment.compare_text(plain_ring, Equipment.slots(data), data.progression)
	check(cmp.contains("4→3") or cmp.contains("세트"), "compare_text reports set tier loss: " + cmp)
	# IMP-F044 + IMP-F049: Equip ALL 6 regional sets via real Session.act("equip") + valid_slots() + zero-penalty class balance
	var set_jobs := {"warrior": 0, "mage": 0, "archer": 0}
	for sid: String in Loot.SETS:
		var s_temp := DirAccess.create_temp("garbagehero-p4-set-" + sid)
		var ss := Session.new()
		check(ss.start_slot(s_temp.get_current_dir(), "auto", "warrior"), "open set test session " + sid)
		var pieces: Array = Loot.SETS[sid].pieces
		var best_job_ok := false
		for job_name: String in ["warrior", "mage", "archer"]:
			var sd := ss._data.duplicate(true)
			sd.progression = Growth.fresh(job_name)
			sd.equipped = {}
			sd.gear_slots = {}
			for p_idx in pieces.size():
				var pid := int(pieces[p_idx])
				var sl := Loot.slot(pid)
				var it := Loot.weapon(100 + p_idx, pid, 1, rng)
				if sl == "weapon": sd.equipped = it
				else: sd.gear_slots[sl] = it
			var jbon := Equipment.bonuses(sd)
			if is_equal_approx(float(jbon.weapon_factor), 1.0) and float(jbon.defense_factor) >= 1.0 and float(jbon.magic_factor) >= 1.0 and float(jbon.speed_factor) >= 1.0:
				best_job_ok = true
				set_jobs[job_name] += 1
				break
		check(best_job_ok, "IMP-F049 set has zero-penalty job " + sid)
		var prep := ss._begin()
		prep.bag.clear()
		var ids: Array[int] = []
		for p_idx in pieces.size():
			var pid := int(pieces[p_idx])
			prep.bag.append(Loot.weapon(prep.next_id, pid, 1, rng))
			ids.append(int(prep.next_id))
			prep.next_id += 1
		check(ss._commit(prep), "seed set pieces in bag " + sid)
		for iid: int in ids:
			check(ss.act("equip", {"id": iid}), "IMP-F044 Session.act equip %s item %d" % [sid, iid])
		check(Equipment.valid_slots(ss._data), "IMP-F044 Equipment.valid_slots after equipping " + sid)
		var sb := Equipment.bonuses(ss._data)
		var found_4pc := false
		for se: Dictionary in sb.active_sets:
			if str(se.id) == sid and bool(se.active_2) and bool(se.active_4):
				found_4pc = true
		check(found_4pc, "IMP-F044 real equip activates 4pc for " + sid)
		ss.free()
	check(int(set_jobs.warrior) == 2 and int(set_jobs.mage) == 2 and int(set_jobs.archer) == 2, "IMP-F049 6 sets balanced 2W/2M/2A: %s" % str(set_jobs))

func _test_skills_catalog() -> void:
	check(Growth.shared_skill_ids().size() == 12, "12 shared skills")
	check(Growth.all_skill_ids().size() == 21, "21 total skills (12 shared + 3x3 job)")
	for id: String in Growth.all_skill_ids():
		check(MoveBook.MOVES.has(id), "MoveBook defines " + id)
	for job: String in ["warrior", "mage", "archer"]:
		var p := Growth.fresh(job)
		check(p.loadout.size() == 4, "4 loadout slots for " + job)
		check(Growth.valid(p, false, 5), "fresh v5 progression valid for " + job)
		Growth.gain(p, 70, "boss")
		Growth.gain(p, 70, "boss")
		for sid: String in Growth.job_skill_ids(job):
			while Growth.learn(p, sid):
				pass
			check(int(p.ranks[sid]) == 5, "job skill reaches rank 5: " + sid)
		check(Growth.valid(p, false, 5), "maxed job tree validates for " + job)

func _test_consumables_and_security() -> void:
	var temp := DirAccess.create_temp("garbagehero-p4-cons")
	var session := Session.new()
	var service_box := {"id": ""}
	var hero := Hero.new()
	hero.preview_mode = false
	root.add_child(hero)
	session.service_query = func() -> Dictionary:
		return {"id": str(service_box.id), "route": int(session._data.get("active_route", -1)), "hero": hero, "in_combat": bool(service_box.get("combat", false))}
	session.potion_user = func(): return hero
	check(session.start_slot(temp.get_current_dir(), "auto", "mage"), "open fresh v5 session")
	session._data.coins = 500
	# SEC-F011 isolation: cannot buy consumable without shop/field_merchant
	check(not session.act("buy_consumable", {"vendor": "shop", "item": "mp_potion"}), "buy blocked outside shop")
	check(not session.act("buy_consumable", {"vendor": 123, "item": "mp_potion"}), "strict String vendor check")
	check(not session.act("buy_consumable", {"vendor": "shop", "item": 999}), "strict String item check")
	service_box.id = "shop"
	for cid: String in Potions.IDS:
		check(session.act("buy_consumable", {"vendor": "shop", "item": cid}), "buy consumable " + cid)
	# return_scroll blocked in town
	check(not session.act("use_consumable", {"item": "return_scroll"}), "return_scroll blocked in town")
	# Elixirs blocked in town (DBG-F085)
	check(not session.act("use_consumable", {"item": "atk_elixir"}), "DBG-F085 atk_elixir blocked in town")
	# Assign slot 2 -> return_scroll
	check(session.act("assign_consumable", {"slot": 2, "item": "return_scroll"}), "assign return_scroll to slot 2")
	check(Potions.slots_of(session._data)[2] == "return_scroll", "slot 2 stores return_scroll")
	# Depart -> SAVE_FAILED rollback in field context (DBG-F087), elixir allowed, poisoned hp_potion heals without double mult, return_scroll Fail-Closed
	check(session.act("depart", {"region": 0, "difficulty": 0}), "depart for field consumable checks")
	var obs: String = session._slot._path(1 - session._slot.active_bank) + ".tmp"
	check(DirAccess.make_dir_absolute(obs) == OK, "block save for elixir rollback")
	var mp_before := Potions.count_of(session._data, "atk_elixir")
	check(not session.act("use_consumable", {"item": "atk_elixir"}), "DBG-F087 failed commit rejects atk_elixir in field")
	check(session.last_error == Loot.caption("SAVE_FAILED"), "DBG-F087 atk_elixir rollback hit SAVE_FAILED (not ELIXIR_TOWN): " + session.last_error)
	check(Potions.count_of(session._data, "atk_elixir") == mp_before and is_equal_approx(session.potion_cooldown("atk_elixir"), 0.0), "failed elixir rolls back count and cooldown")
	DirAccess.remove_absolute(obs)
	check(session.act("use_consumable", {"item": "atk_elixir"}) and not hero.active_statuses().is_empty(), "DBG-F085 atk_elixir applies status buff in field")
	hero.max_hp = 100
	hero.hp = 80
	hero.statuses.clear()
	hero.apply_status("poison", 5.0, 4.0)
	var notices := []
	session.notice.connect(func(msg: String): notices.append(msg))
	check(session.act("use_consumable", {"item": "hp_potion"}), "poisoned hp_potion succeeds")
	check(hero.hp == 100 and str(notices.back()).contains("20"), "DBG-F085 poisoned 80/100 hp_potion heals exact 20 and toast matches: %d %s" % [hero.hp, str(notices)])
	# DBG-F089: paid camp healer restores full HP even while poisoned
	hero.hp = 40
	hero.statuses.clear()
	hero.apply_status("poison", 5.0, 4.0)
	service_box.id = "healer"
	check(session.act("heal", {}), "DBG-F089 camp healer treats poisoned hero")
	check(hero.hp == 100, "DBG-F089 camp healer restores full 100 HP while poisoned (got %d)" % hero.hp)
	service_box.combat = true
	check(not session.act("use_consumable", {"slot": 2}), "return_scroll blocked in combat")
	service_box.combat = false
	var prev_sq := session.service_query
	session.service_query = func() -> Dictionary: return {}
	check(not session.act("use_consumable", {"slot": 2}), "SEC-F013 return_scroll Fail-Closed on empty context")
	session.service_query = prev_sq
	check(session.act("use_consumable", {"slot": 2}) and int(session._data.active_route) == -1, "return_scroll returns safely out of combat")
	hero.free()
	session.free()
	await _test_main_scene_sec_f013_and_dbg_f076()

func _test_combat_runtime() -> void:
	var hero := Hero.new()
	hero.preview_mode = false
	var enemy := Enemy.new()
	enemy.setup(0, 0, "normal", 0, "p4-thorns")
	root.add_child(hero)
	root.add_child(enemy)
	await physics_frame
	hero.configure_build(
		Loot.describe(Loot.starter_item(1, 0)),
		{"atk": 20, "spell_power": 20, "max_mp": 50, "crit": 0, "defense": 0, "max_hp": 120, "speed": 5.0,
			"effects": {"thorns": 0.35, "cdr": 0.30, "mana_on_hit": 3, "boss_damage": 0.30, "crit_damage": 0.45}},
		Growth.fresh("warrior"),
		{}
	)
	var ehp_before: int = enemy.hp
	hero.apply_status("shield", 6.0, 15.0)
	check(hero.shield_amount() == 15, "hero shield active")
	check(hero.take_damage(20, enemy), "hero takes hit with thorns+shield")
	check(hero.shield_amount() == 0 and hero.hp == 115, "shield absorbed 15 of 20 damage")
	check(enemy.hp < ehp_before, "thorns reflected damage to attacker")
	hero.mp = 10.0
	check(hero._deal_hit(enemy, Vector3.ZERO, 10.0, 0, Vector3.FORWARD, false, {"mana_on_hit": 3}), "hit with mana_on_hit")
	check(floori(hero.mp) == 13, "mana_on_hit restored 3 MP")
	# DBG-F079 / DBG-F087: Real frontal guard scarab reduces normal frontal hit 10->4, while DoT & thorns bypass guard 100%
	var scarab := Enemy.new()
	scarab.setup(0, 0, "normal", 3, "p4-guard")
	root.add_child(scarab)
	scarab.hero = hero
	scarab.global_position = hero.global_position + Vector3(0, 0, -2.0)
	scarab.turn(Vector3.BACK)
	scarab.hp = scarab.max_hp
	check(scarab.species == "scarab" and scarab.behavior in Enemy.GUARDS, "DBG-F087 real scarab fixture is in Enemy.GUARDS (%s/%s)" % [scarab.species, scarab.behavior])
	var sh_ctrl := scarab.hp
	var normal_dealt := scarab.take_hit(10, Vector3.ZERO, Vector3.ZERO, false)
	check(normal_dealt == 4 and sh_ctrl - scarab.hp == 4, "DBG-F087 frontal non-bypass hit reduced 10->4 (got %d)" % normal_dealt)
	var sh0 := scarab.hp
	var dot_dealt := scarab.take_hit(5, Vector3.ZERO, Vector3.ZERO, true)
	var thorns_dealt := scarab.take_hit(7, Vector3.ZERO, Vector3.ZERO, true)
	check(dot_dealt == 5 and thorns_dealt == 7 and sh0 - scarab.hp == 12, "DBG-F079 guard bypass applies full 5 DoT & 7 thorns")
	# IMP-F047: Poisoned enemy ally receives 0.65x heal from enemy healer
	var healer_e := Enemy.new()
	healer_e.setup(2, 0, "normal", 3, "p4-healer")
	var ally_ok := Enemy.new()
	ally_ok.setup(0, 0, "normal", 0, "p4-ally-ok")
	var ally_psn := Enemy.new()
	ally_psn.setup(0, 0, "normal", 0, "p4-ally-psn")
	for n in [healer_e, ally_ok, ally_psn]:
		root.add_child(n)
		n.global_position = Vector3.ZERO
		n.max_hp = 200
		n.hp = 100
	ally_psn.apply_status("poison", 5.0, 4.0)
	healer_e.support_charges = 3
	healer_e.support("heal")
	check(ally_ok.hp - 100 == 16 and ally_psn.hp - 100 == roundi(16.0 * 0.65), "IMP-F047 poisoned ally heal reduced 0.65x (%d vs %d)" % [ally_ok.hp - 100, ally_psn.hp - 100])
	# IMP-F051 / IMP-F057 / DBG-F087: Enemy shield absorbs damage (+impact cue on non-bypass) + berserk Mark 1.25x
	var ally_cues: Array[String] = []
	ally_ok.cue.connect(func(k: String): ally_cues.append(k))
	ally_ok.apply_status("shield", 6.0, 12.0)
	var hp_pre := ally_ok.hp
	check(ally_ok.take_hit(10, Vector3.ZERO, Vector3.ZERO, false) == 0 and ally_ok.hp == hp_pre, "IMP-F051 enemy shield absorbs incoming hit")
	check("impact" in ally_cues, "IMP-F057 enemy shield full absorb emits impact cue")
	var MarkScript = preload("res://scripts/monster_attack.gd")
	var dummy_hero := Hero.new()
	dummy_hero.preview_mode = false
	dummy_hero.hp = 100
	dummy_hero.max_hp = 100
	root.add_child(dummy_hero)
	dummy_hero.set_physics_process(false)
	dummy_hero.global_position = Vector3(12.0, 0, 0)
	var b_enemy := Enemy.new()
	b_enemy.setup(0, 0, "normal", 0, "p4-berserk")
	root.add_child(b_enemy)
	b_enemy.set_physics_process(false)
	b_enemy.global_position = Vector3(12.0, 0, 0)
	b_enemy.power = 12
	b_enemy.hero = dummy_hero
	var prev_hp_d := dummy_hero.hp
	var m_base := MarkScript.new()
	m_base.configure(b_enemy, Vector3(12.0, 0, 0), Vector3.FORWARD, "circle", 3.0, 0.0, TAU, 0.1, 0.3, "")
	b_enemy.add_child(m_base)
	m_base.set_physics_process(false)
	m_base._physics_process(0.15)
	var base_loss := prev_hp_d - dummy_hero.hp
	m_base.queue_free()
	dummy_hero.hp = 100
	dummy_hero._hurt_grace = 0.0
	b_enemy.apply_status("berserk", 6.0)
	var m_brk := MarkScript.new()
	m_brk.configure(b_enemy, Vector3(12.0, 0, 0), Vector3.FORWARD, "circle", 3.0, 0.0, TAU, 0.1, 0.3, "")
	b_enemy.add_child(m_brk)
	m_brk.set_physics_process(false)
	m_brk._physics_process(0.15)
	var brk_loss := 100 - dummy_hero.hp
	m_brk.queue_free()
	check(base_loss == 12 and brk_loss == 15, "DBG-F087 enemy berserk Mark deals 1.25x damage (12->15, got %d->%d)" % [base_loss, brk_loss])
	b_enemy.queue_free()
	dummy_hero.queue_free()
	# DBG-F078: Chilled enemy cast clock matches monster_attack mark clock
	var boss_c := Enemy.new()
	boss_c.setup(0, 0, "boss", 0, "p4-chill-sync")
	root.add_child(boss_c)
	boss_c.hero = hero
	boss_c.apply_status("chill", 10.0)
	boss_c.begin("roots")
	var mark_node: Node = null
	for ch in boss_c.get_children():
		if ch.get("effect") != null and ch.get("windup") != null:
			mark_node = ch
			break
	var mark_fired_t := -1.0
	var boss_active_t := -1.0
	var t_acc := 0.0
	var dt := 1.0 / 60.0
	for _f in 180:
		t_acc += dt
		if is_instance_valid(mark_node):
			mark_node._physics_process(dt)
			if mark_fired_t < 0.0 and bool(mark_node.fired):
				mark_fired_t = t_acc
		var prev_phase := boss_c.phase
		boss_c.update_cast(dt * StatusEffects.attack_cadence_mult(boss_c.statuses))
		if boss_active_t < 0.0 and prev_phase == "windup" and boss_c.phase != "windup":
			boss_active_t = t_acc
		if mark_fired_t >= 0.0 and boss_active_t >= 0.0:
			break
	check(mark_fired_t > 0.0 and boss_active_t > 0.0 and absf(mark_fired_t - boss_active_t) < 0.04, "DBG-F078 chilled boss roots mark/enemy sync (|%.3f - %.3f|)" % [mark_fired_t, boss_active_t])
	# DBG-F080: Player stun & DoT death cancel _chain, shield-only DoT emits health_changed
	var hc_count := [0]
	hero.health_changed.connect(func(_a: int, _b: int): hc_count[0] += 1)
	hero.statuses.clear()
	hero.hp = 100
	hero.max_hp = 100
	hero.apply_status("shield", 6.0, 20.0)
	hero.apply_status("burn", 4.0, 5.0)
	hero.statuses["burn"].tick_timer = 0.01
	var hc_before: int = hc_count[0]
	hero._physics_process(0.05)
	check(hc_count[0] > hc_before and hero.shield_amount() == 15 and hero.hp == 100, "DBG-F080 full shield DoT absorb emits health_changed")
	hero._move = "attack1"
	hero._chain = true
	hero._spec = MoveBook.MOVES["attack1"].duplicate(true)
	hero._frame = 20
	hero.apply_status("stun", 1.2, 0.0)
	for _t in 10:
		hero._physics_process(dt)
	check(hero._move == "", "DBG-F080 stunned player cannot chain attack2")
	hero.statuses.clear()
	hero.hp = 3
	hero._move = "attack1"
	hero._chain = true
	hero._spec = MoveBook.MOVES["attack1"].duplicate(true)
	hero._frame = 20
	hero.apply_status("burn", 4.0, 5.0)
	hero.statuses["burn"].tick_timer = 0.01
	for _t in 10:
		hero._physics_process(dt)
	check(hero.hp == 0 and hero._move == "", "DBG-F080 DoT death interrupts and blocks combo chain")
	# DBG-F084: Flying ember projectile does not leak chill from arcane_tempest
	hero.hp = 100
	hero.statuses.clear()
	var far_e := Enemy.new()
	far_e.setup(0, 0, "normal", 0, "p4-far-ember")
	root.add_child(far_e)
	far_e.global_position = hero.global_position + Vector3(0, 0, -9.0)
	hero._move = "arcane_tempest"
	hero._deal_hit(far_e, Vector3.ZERO, 10.0, 0, Vector3.FORWARD, true, {}, "burn", 4.0)
	check(far_e.statuses.has("burn") and not far_e.statuses.has("chill"), "DBG-F084 projectile hit during arcane_tempest does not leak chill")
	hero._move = ""
	# IMP-F050: pierce=3 lets piercing_arrow/glacial_lance keep 3 extra pierces (4 targets)
	for old_e in [far_e, boss_c, ally_psn, ally_ok, healer_e, scarab, enemy, hero]:
		old_e.queue_free()
	await process_frame
	var lance_hero := Hero.new()
	lance_hero.preview_mode = false
	root.add_child(lance_hero)
	var line_enemies: Array = []
	lance_hero.velocity = Vector3.ZERO
	lance_hero.global_position = Vector3.ZERO
	lance_hero.facing = Vector3.FORWARD
	lance_hero.set_physics_process(false)
	lance_hero._strike_effects = {"pierce": 3, "area": 0.35}
	for li in 4:
		var le := Enemy.new()
		le.setup(0, 0, "normal", 0, "p4-pierce-%d" % li)
		root.add_child(le)
		le.global_position = Vector3(0, 0, -2.5 - float(li) * 1.8)
		le.max_hp = 500
		le.hp = 500
		le.set_physics_process(false)
		line_enemies.append(le)
	await physics_frame
	await physics_frame
	lance_hero._move = "glacial_lance"
	lance_hero._spec = MoveBook.MOVES["glacial_lance"].duplicate(true)
	lance_hero._strike_power = 10.0
	lance_hero._strike_critical = 0
	lance_hero._strike_effects = {"pierce": 3, "area": 0.35}
	lance_hero._release_projectiles()
	for _f in 60:
		for ch in lance_hero.get_children():
			if is_instance_valid(ch) and not ch.is_queued_for_deletion() and ch.has_method("advance") and ch.get("_pierce_remaining") != null:
				ch.advance(dt)
	var hit_cnt := 0
	for le in line_enemies:
		if le.hp < 500:
			hit_cnt += 1
		le.queue_free()
	check(hit_cnt == 4, "IMP-F050 glacial_lance with pierce=3 hits 4/4 enemies (got %d)" % hit_cnt)
	# IMP-F050: ember area scales blast radius
	var ember_e := Enemy.new()
	ember_e.setup(0, 0, "normal", 0, "p4-ember-area")
	root.add_child(ember_e)
	ember_e.global_position = Vector3(3.1, 0, 0)
	ember_e.max_hp = 500
	ember_e.hp = 500
	lance_hero._ember_impact(Vector3.ZERO, 10.0, 0, Vector3.FORWARD, {"area": 0.35})
	check(ember_e.hp < 500, "IMP-F050 ember blast radius expands with area (+35%)")
	# Cleanup
	for n in [ember_e, lance_hero]:
		n.queue_free()
	await process_frame

func _test_main_scene_sec_f013_and_dbg_f076() -> void:
	var prev_save := OS.get_environment("GARBAGEHERO_SAVE_DIR")
	var prev_cfg := OS.get_environment("GARBAGEHERO_SETTINGS_PATH")
	var prev_auto = ProjectSettings.get_setting("garbage_hero/test_auto_start", false)
	var tmp := DirAccess.create_temp("garbagehero-p4-sec13")
	OS.set_environment("GARBAGEHERO_SAVE_DIR", tmp.get_current_dir().path_join("save"))
	OS.set_environment("GARBAGEHERO_SETTINGS_PATH", tmp.get_current_dir().path_join("settings.cfg"))
	ProjectSettings.set_setting("garbage_hero/test_auto_start", true)
	var main_node = load("res://scenes/main.tscn").instantiate()
	root.add_child(main_node)
	for _i in 6:
		await process_frame
	var prep: Dictionary = main_node.session._begin()
	prep.coins = 200
	Potions.set_count(prep, "return_scroll", 5)
	main_node.session._commit(prep)
	main_node.session.act("depart", {"region": 0, "difficulty": 0})
	main_node._enter(0, 0)
	for _i in 6:
		await process_frame
	# SEC-F013: 4 Fail-Closed conditions
	var threat_enemy := Enemy.new()
	threat_enemy.setup(0, 0, "normal", 0, "sec13-chaser")
	main_node.stage.add_child(threat_enemy)
	var wp_list: Array = main_node.world.waypoint_points()
	var svc_pts: Dictionary = main_node.world.service_points()
	var spots := [svc_pts.get("healer", Vector3.ZERO), svc_pts.get("field_merchant", Vector3.ZERO)]
	for wp: Dictionary in wp_list:
		if str(wp.id).ends_with("wp_entry") or str(wp.id).ends_with("wp_west"):
			spots.append(wp.pos)
	for sp: Vector3 in spots:
		main_node.player.global_position = sp + Vector3(1.2, 0, 0)
		threat_enemy.global_position = sp + Vector3(4.0, 0, 0)
		threat_enemy.pursuing_hero = true
		main_node.combat_lock = 0.0
		var before_cnt := Potions.count_of(main_node.session._data, "return_scroll")
		var ctx: Dictionary = main_node._service_context()
		check(not ctx.is_empty() and str(ctx.id) == "" and bool(ctx.in_combat), "SEC-F013 threat near service returns id='' in_combat=true")
		main_node._command("use_consumable", {"item": "return_scroll"})
		check(int(main_node.session._data.active_route) >= 0 and Potions.count_of(main_node.session._data, "return_scroll") == before_cnt, "SEC-F013 return_scroll blocked during threat near service")
	threat_enemy.pursuing_hero = false
	threat_enemy.queue_free()
	main_node.combat_lock = 2.5
	var c_lock := Potions.count_of(main_node.session._data, "return_scroll")
	main_node._command("use_consumable", {"item": "return_scroll"})
	check(int(main_node.session._data.active_route) >= 0 and Potions.count_of(main_node.session._data, "return_scroll") == c_lock, "SEC-F013 return_scroll blocked during combat_lock > 0")
	main_node.combat_lock = 0.0
	main_node._show_retry(func(): return true)
	check(main_node._service_context().is_empty(), "SEC-F013 error_layer yields empty context")
	check(not main_node.session.act("use_consumable", {"item": "return_scroll"}), "SEC-F013 return_scroll refused under error_layer")
	if is_instance_valid(main_node.error_layer):
		main_node.error_layer.queue_free()
		main_node.error_layer = null
		self.paused = false
	# DBG-F076: Atomic single-commit return_scroll flushes rest, persists fog, halts director, rolls back on SAVE_FAILED
	var d_prep: Dictionary = main_node.session._begin()
	d_prep.routes[0].phase = "rest"
	d_prep.routes[0].rest = 30
	main_node.session._commit(d_prep)
	main_node.director.state = main_node.session.world_state(0, 0)
	main_node.director.rest_clock = 3.2
	main_node.world.fog.reveal_circle(Vector2(40, 40), 20.0)
	var expected_fog: PackedByteArray = main_node.world.fog_bytes()
	var obs: String = main_node.session._slot._path(1 - main_node.session._slot.active_bank) + ".tmp"
	DirAccess.make_dir_absolute(obs)
	var scroll_before := Potions.count_of(main_node.session._data, "return_scroll")
	main_node._command("use_consumable", {"item": "return_scroll"})
	check(int(main_node.session._data.active_route) == 0 and Potions.count_of(main_node.session._data, "return_scroll") == scroll_before and not main_node.director.halted, "DBG-F076 SAVE_FAILED rolls back return_scroll atomically")
	DirAccess.remove_absolute(obs)
	var emits := [0]
	var count_emit := func(): emits[0] += 1
	main_node.session.changed.connect(count_emit)
	main_node._command("use_consumable", {"item": "return_scroll"})
	main_node.session.changed.disconnect(count_emit)
	check(emits[0] == 1, "DBG-F076 return_scroll emits changed exactly once (got %d)" % emits[0])
	check(main_node.director.halted and int(main_node.session._data.routes[0].rest) == 27, "DBG-F076 return_scroll halts director & flushes rest (%d)" % int(main_node.session._data.routes[0].rest))
	check(main_node.session.fog_bytes(0) == expected_fog, "DBG-F076 return_scroll persists fog_of_war in same commit")
	await main_node.prepare_shutdown()
	main_node.queue_free()
	self.paused = false
	await process_frame
	ProjectSettings.set_setting("garbage_hero/test_auto_start", prev_auto)
	OS.set_environment("GARBAGEHERO_SAVE_DIR", prev_save)
	OS.set_environment("GARBAGEHERO_SETTINGS_PATH", prev_cfg)

func _test_v5_roundtrip_and_fow_and_bridge() -> void:
	# DBG-F073: BRIDGE_DECK_HALF_Z shared constant
	var br: Dictionary = VillageLayout.bridges()[0]
	var bp: Vector2 = br.pos
	check(VillageLayout.bridge_height_at(Vector2(bp.x, bp.y + 1.65)) > 0.1, "DBG-F073 inside 1.70 half_z returns arch height")
	check(is_zero_approx(VillageLayout.bridge_height_at(Vector2(bp.x, bp.y + 1.75))), "DBG-F073 outside 1.70 half_z returns 0.0")
	# IMP-F037: set_active_waypoints reveals 24m FoW on restored non-entry waypoints
	var w := World.new()
	root.add_child(w)
	w.build(0)
	w.fog.reset()
	var wp_list: Array[Dictionary] = w.waypoint_points()
	var west_pos := Vector3.ZERO
	var west_id := "0:wp_west"
	for wp: Dictionary in wp_list:
		if str(wp.id) == west_id:
			west_pos = wp.pos
			break
	check(not w.is_fog_revealed(west_pos), "west waypoint initially shrouded after fog reset")
	w.set_active_waypoints(["0:wp_entry", west_id])
	check(w.is_fog_revealed(west_pos), "IMP-F037 restored active waypoint reveals FoW at waypoint")
	var sample_bytes := w.fog_bytes()
	w.free()
	# Save Schema v5 full round-trip: waypoints + fog_of_war + inn_buff
	var temp := DirAccess.create_temp("garbagehero-p4-v5rt")
	var s := Session.new()
	s.start_slot(temp.get_current_dir(), "auto", "archer")
	check(s.activate_waypoint(0, west_id, sample_bytes), "persist waypoint + fog_of_war")
	s._data.coins = 50
	var hero := Hero.new()
	root.add_child(hero)
	s.service_query = func() -> Dictionary: return {"id": "inn", "route": -1, "hero": hero}
	check(s.act("inn_buff", {"buff": "focus"}), "persist inn_buff in town")
	s.free()
	var s2 := Session.new()
	check(s2.start_slot(temp.get_current_dir(), "continue", "archer"), "reload v5 save")
	check(s2.active_waypoints(0).has(west_id), "active waypoint persisted across reload")
	check(s2.fog_bytes(0) == sample_bytes, "fog_of_war bytes persisted across reload")
	check(str(s2.ui_state().inn_buff.get("id", "")) == "focus", "inn_buff persisted across town reload")
	s2.free()
	hero.free()
