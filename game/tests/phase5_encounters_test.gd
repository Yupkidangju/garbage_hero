extends SceneTree

const Encounters = preload("res://data/encounters.gd")
const Book = preload("res://data/monsters.gd")
const StatusEffects = preload("res://data/status_effects.gd")
const Loot = preload("res://data/loot_rules.gd")
const Difficulty = preload("res://data/difficulty_rules.gd")
const Enemy = preload("res://scripts/enemy.gd")
const Mark = preload("res://scripts/monster_attack.gd")
const Hero = preload("res://scripts/player.gd")

var checks := 0
var failures := 0

class DummyHero extends Node3D:
	var hits := 0
	var last_status := ""
	var hp := 200
	var max_hp := 200
	func take_damage(_val: int, _src = null) -> bool:
		hits += 1
		return true
	func apply_status(kind: String, _dur: float = -1.0, _pow: float = -1.0) -> bool:
		last_status = kind
		return true
	func apply_knockback(_m: Vector3) -> void:
		pass

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("PHASE5_ENCOUNTERS " + label)

func _zones(actor: Node) -> Array:
	return actor.get_children().filter(func(x): return x is Mark and not x.is_queued_for_deletion())

func run() -> void:
	_test_named_catalog_and_visuals()
	_test_elite_affixes()
	_test_new_telegraphs_and_chill_sync()
	_test_boss_phase2_all_regions()
	await _test_named_combat_and_geometry()
	_test_encounter_rates_and_cooldowns()
	await _test_main_integration()
	print("PHASE5_ENCOUNTERS %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)

func _test_named_catalog_and_visuals() -> void:
	var stage := Node3D.new()
	root.add_child(stage)
	var all := Encounters.all_named()
	check(all.size() == 18, "all_named has exactly 18 entries (%d)" % all.size())
	var seen_ids := {}
	var region_counts := [0, 0, 0, 0, 0, 0]
	for spec: Dictionary in all:
		var nid := str(spec.get("id", ""))
		var r := int(spec.get("region", -1))
		check(not nid.is_empty() and not seen_ids.has(nid), "unique named id: " + nid)
		seen_ids[nid] = true
		check(r >= 0 and r <= 5, "valid named region: " + nid)
		region_counts[r] += 1
		var lbl := Encounters.named_label(nid)
		check(not lbl.is_empty() and lbl != nid and not lbl.begins_with("NAMED_"), "named Korean label: " + nid)
		var escorts: Array = spec.get("escorts", [])
		check(escorts.size() >= 3, "named escort species pool >= 3: " + nid)
		var enemy = Enemy.new()
		enemy.setup_named(r, 1, spec, "t-named-" + nid)
		enemy.set_meta("safe_point", Vector3(50, 0, 50))
		stage.add_child(enemy)
		enemy.set_physics_process(false)
		check(enemy.is_named and enemy.is_elite and enemy.display_name == lbl, "named setup flags/name: " + nid)
		check(enemy.visual.body.get_child_count() > 0, "named GLB visual built: " + nid)
		check(enemy.visual.get_node_or_null("NamedCrown") != null, "named has NamedCrown: " + nid)
		check(enemy.visual.get_node_or_null("NamedAura") != null, "named has NamedAura: " + nid)
		# Mini-tier stun cap (0.50s) + 3.0s stun immunity
		check(enemy.apply_status("stun", 1.5), "named accepts first stun: " + nid)
		check(float(enemy.statuses["stun"].remaining) <= 0.501, "named stun capped at 0.50s: " + nid)
		StatusEffects.tick(enemy.statuses, 0.55)
		check(not StatusEffects.is_stunned(enemy.statuses) and float(enemy.statuses.get("_stun_immune", 0.0)) >= 2.8, "named enters 3s stun immunity: " + nid)
		check(not enemy.apply_status("stun", 1.5), "named rejects immediate re-stun: " + nid)
		enemy.free()
	for r in 6:
		check(region_counts[r] == 3, "region %d has exactly 3 named bosses" % r)
	for d in 5:
		var ec := Encounters.named_escort_count(d)
		check(ec >= 3 and ec <= 5, "named_escort_count(%d) in 3..5 (%d)" % [d, ec])
	# IMP-F058: all 18 named bosses x cast_index 0..2 produce marks & hit at reach - 0.1
	var reach_hero := DummyHero.new()
	stage.add_child(reach_hero)
	for spec: Dictionary in all:
		var nid := str(spec.get("id", ""))
		var r := int(spec.get("region", 0))
		var enemy = Enemy.new()
		enemy.setup_named(r, 1, spec, "seq-named-" + nid)
		enemy.set_meta("safe_point", Vector3(50, 0, 50))
		enemy.position = Vector3.ZERO
		stage.add_child(enemy)
		enemy.set_physics_process(false)
		enemy.hero = reach_hero
		enemy.turn(Vector3.FORWARD)
		for ci in 3:
			enemy.cast_index = ci
			enemy.queued.clear()
			enemy.build_sequence()
			var acts: Array = enemy.queued.duplicate()
			for act in acts:
				enemy.begin(str(act))
				var zlist := _zones(enemy)
				check(not zlist.is_empty(), "IMP-F058 %s ci=%d act=%s spawns mark" % [nid, ci, str(act)])
				for z in zlist:
					z.free()
		reach_hero.position = Vector3(0.0, 0.0, -(enemy.reach - 0.1))
		enemy.cast_index = 0
		enemy.queued.clear()
		enemy.build_sequence()
		enemy.begin(str(enemy.queued[0]))
		var hit_any := false
		for z in _zones(enemy):
			if z.contains_point(reach_hero.global_position):
				hit_any = true
			elif str(enemy.queued[0]) in ["branch_shear", "crosswind"]:
				# Twin diverging scissor lanes intentionally leave a center gap; verify full lane reach along each blade axis.
				var lane_tip: Vector3 = z.global_position + (-z.global_basis.z).normalized() * (enemy.reach - 0.1)
				if z.contains_point(lane_tip):
					hit_any = true
			z.free()
		check(hit_any, "IMP-F058 %s hits at reach-0.1 (%.2fm)" % [nid, enemy.reach - 0.1])
		enemy.free()
	reach_hero.free()
	stage.free()

func _test_elite_affixes() -> void:
	var stage := Node3D.new()
	root.add_child(stage)
	var dummy := DummyHero.new()
	stage.add_child(dummy)
	var ids := Encounters.affix_ids()
	check(ids.size() == 6, "6 elite affixes defined")
	for aff_id in ["fiery", "frost", "venom", "aegis", "frenzied", "vanguard"]:
		var lbl := Encounters.affix_label(aff_id)
		check(not lbl.is_empty() and lbl != aff_id and not lbl.begins_with("AFFIX_"), "affix label: " + aff_id)
		var enemy = Enemy.new()
		enemy.set_meta("is_elite", true)
		enemy.set_meta("elite_affix", aff_id)
		enemy.set_meta("safe_point", Vector3(50, 0, 50))
		enemy.setup(0, 1, "normal", 0, "aff-" + aff_id)
		stage.add_child(enemy)
		enemy.set_physics_process(false)
		enemy.hero = dummy
		check(enemy.affix == aff_id and enemy.display_name.contains(lbl), "elite displays affix: " + aff_id)
		check(enemy.visual.get_node_or_null("EliteCrest") != null, "affixed elite has EliteCrest: " + aff_id)
		check(enemy.visual.get_node_or_null("AffixAura") != null, "IMP-F060 affixed elite has AffixAura: " + aff_id)
		match aff_id:
			"fiery", "frost", "venom":
				var expect_st := str(Encounters.affix_def(aff_id).status)
				dummy.last_status = ""
				dummy.position = Vector3(0, 0, -1.5)
				enemy.turn(Vector3.FORWARD)
				enemy.begin("bite")
				var shots := _zones(enemy)
				check(not shots.is_empty(), aff_id + " spawns mark")
				if not shots.is_empty():
					var sh = shots[0]
					sh.set_physics_process(false)
					sh._physics_process(sh.windup + 0.05)
					check(dummy.last_status == expect_st, "%s applies %s on hit (got %s)" % [aff_id, expect_st, dummy.last_status])
					sh.free()
			"aegis":
				var cues := []
				enemy.cue.connect(func(c: String): cues.append(c))
				check(enemy.shield_amount() > 0, "aegis spawns with shield")
				var hp_before: int = enemy.hp
				var dealt: int = enemy.take_hit(5, Vector3.ZERO, Vector3.ZERO, false)
				check(dealt == 0 and enemy.hp == hp_before and cues.has("impact"), "IMP-F057 aegis full absorb emits impact and deals 0 hp")
				# bypass_guard=true does not emit impact
				cues.clear()
				enemy.take_hit(2, Vector3.ZERO, Vector3.ZERO, true)
				check(not cues.has("impact"), "aegis bypass_guard full absorb stays silent")
				# DBG-F091: breaking opening shield does NOT immediately double-shield on next frame
				var sh_rem: int = enemy.shield_amount()
				enemy.take_hit(sh_rem, Vector3.ZERO, Vector3.ZERO, true)
				check(enemy.shield_amount() == 0 and float(enemy.affix_timer) > 10.0, "DBG-F091 aegis opening shield starts 14s cooldown")
				enemy.pursuing_hero = true
				enemy._physics_process(0.0167)
				check(enemy.shield_amount() == 0, "DBG-F091 no 1-frame double shield after breaking opening shield")
				# DBG-F091: stunned aegis does not refresh shield even with affix_timer == 0
				enemy.affix_timer = 0.0
				check(enemy.apply_status("stun", 1.2), "stun applies to aegis elite")
				enemy._physics_process(0.05)
				check(enemy.shield_amount() == 0, "DBG-F091 stunned aegis does not refresh shield")
			"frenzied":
				enemy.hp = roundi(float(enemy.max_hp) * 0.55)
				enemy._physics_process(0.05)
				check(enemy.frenzy_triggered and enemy.statuses.has("berserk"), "frenzied triggers berserk <=60% HP")
			"vanguard":
				var base_row := Book.species(0, "normal", 0)
				check(enemy.speed > float(base_row[4]) * 1.10, "vanguard moves +15% faster")
				var ally = Enemy.new()
				ally.setup(0, 1, "normal", 0, "aff-vanguard-ally")
				ally.set_meta("safe_point", Vector3(50, 0, 50))
				ally.position = Vector3(2.0, 0, 0)
				stage.add_child(ally)
				ally.set_physics_process(false)
				enemy.pursuing_hero = true
				enemy.affix_timer = 0.0
				enemy._physics_process(0.05)
				check(float(ally.haste) > 1.0, "vanguard hastes nearby ally")
				# DBG-F091: stunned vanguard does not haste allies
				ally.haste = 0.0
				enemy.affix_timer = 0.0
				check(enemy.apply_status("stun", 1.2), "stun applies to vanguard elite")
				enemy._physics_process(0.05)
				check(float(ally.haste) <= 0.001, "DBG-F091 stunned vanguard does not haste ally")
				ally.free()
		enemy.free()
	# Unaffixed elite must not spawn AffixAura
	var plain_elite = Enemy.new()
	plain_elite.set_meta("is_elite", true)
	plain_elite.set_meta("safe_point", Vector3(50, 0, 50))
	plain_elite.setup(0, 1, "normal", 0, "aff-none")
	stage.add_child(plain_elite)
	plain_elite.set_physics_process(false)
	check(plain_elite.visual.get_node_or_null("AffixAura") == null, "IMP-F060 unaffixed elite has no AffixAura")
	plain_elite.free()
	stage.free()

func _test_new_telegraphs_and_chill_sync() -> void:
	var stage := Node3D.new()
	root.add_child(stage)
	var dummy := DummyHero.new()
	stage.add_child(dummy)
	var enemy = Enemy.new()
	enemy.setup(0, 2, "normal", 0, "tel-test")
	enemy.set_meta("safe_point", Vector3(50, 0, 50))
	stage.add_child(enemy)
	enemy.set_physics_process(false)
	enemy.hero = dummy

	# 1. sweep: item == null, carpet stays visible, live rotation, full beam hits
	enemy.turn(Vector3.FORWARD)
	enemy.begin("sweep")
	var sw_shots := _zones(enemy)
	check(sw_shots.size() == 1, "sweep spawns 1 mark")
	if not sw_shots.is_empty():
		var sw = sw_shots[0]
		sw.set_physics_process(false)
		check(sw.item == null and sw.carpet.mesh != null, "sweep keeps full-length beam (item == null)")
		dummy.position = Vector3(100.0, 0.0, 100.0)
		sw._physics_process(sw.windup + 0.02)
		var rot0: float = sw.rotation.y
		sw._physics_process(0.45)
		check(absf(sw.rotation.y - rot0) > 0.3, "sweep rotates live during active phase")
		check(sw.carpet.visible, "sweep carpet remains visible mid-duration")
		# Place dummy along the current beam tip (dist 5.0m along -local_z)
		var beam_dir: Vector3 = -sw.global_basis.z
		dummy.position = sw.global_position + beam_dir * 5.0
		dummy.hits = 0
		sw._physics_process(0.02)
		check(dummy.hits == 1, "sweep hits at 5.0m along full beam")
		sw.free()

	# 2. chain_chase: moves during age < windup * 0.55, locks after
	dummy.position = Vector3(0, 0, 0)
	enemy.begin("chain_chase")
	var cc_shots := _zones(enemy)
	check(cc_shots.size() == 3, "chain_chase spawns 3 marks")
	if not cc_shots.is_empty():
		var cc = cc_shots[0]
		cc.set_physics_process(false)
		check(cc.track_hero, "chain_chase enables track_hero")
		var start_p: Vector3 = cc.position
		dummy.position = Vector3(4.0, 0, -2.0)
		cc._physics_process(0.15)
		var moved_early: float = cc.position.distance_to(start_p)
		check(moved_early > 0.2, "chain_chase tracks hero early in windup (%.2f)" % moved_early)
		cc._physics_process(cc.windup * 0.6)
		var locked_p: Vector3 = cc.position
		dummy.position = Vector3(-6.0, 0, 6.0)
		cc._physics_process(0.15)
		check(cc.position.distance_to(locked_p) < 0.001, "chain_chase locks position after 0.55*windup")
		for s in cc_shots:
			s.free()

	# 3. donut_ring: safe inner core < 2.0m, lethal ring 2.0..5.0m
	enemy.position = Vector3.ZERO
	enemy.begin("donut_ring")
	var dr_shots := _zones(enemy)
	check(dr_shots.size() == 1, "donut_ring spawns 1 arc mark")
	if not dr_shots.is_empty():
		var dr = dr_shots[0]
		dr.set_physics_process(false)
		check(dr.shape == "arc", "donut_ring uses arc shape")
		check(not dr.contains_point(Vector3(0, 0, 1.0)), "donut_ring inner core (<2.0m) is safe")
		check(dr.contains_point(Vector3(0, 0, -3.5)), "donut_ring mid ring (3.5m) hits")
		check(not dr.contains_point(Vector3(0, 0, -6.0)), "donut_ring outside (>5.0m) is safe")
		dr.free()

	# 4. summon_call: emits summon_requested on fire
	var summons := []
	enemy.summon_requested.connect(func(_n, at: Vector3): summons.append(at))
	enemy.begin("summon_call")
	var sm_shots := _zones(enemy)
	check(sm_shots.size() == 1, "summon_call spawns 1 circle mark")
	if not sm_shots.is_empty():
		var sm = sm_shots[0]
		sm.set_physics_process(false)
		check(sm.effect == "summon" and sm.carpet.mesh != null, "summon_call renders summon circle")
		sm._physics_process(sm.windup + 0.05)
		check(summons.size() == 1, "summon_call emits summon_requested on fire")
		sm.free()

	# 5. Chill cadence synchronization (|fired_t - expected_t| < 0.04s)
	enemy.apply_status("chill", 10.0)
	var cadence := StatusEffects.attack_cadence_mult(enemy.statuses)
	enemy.begin("donut_ring")
	var ch_shots := _zones(enemy)
	if not ch_shots.is_empty():
		var ch = ch_shots[0]
		ch.set_physics_process(false)
		var expected_t: float = ch.windup / cadence
		var t_sim := 0.0
		var fired_t := -1.0
		for _step in 200:
			t_sim += 0.02
			ch._physics_process(0.02)
			if ch.fired and fired_t < 0.0:
				fired_t = t_sim
				break
		check(fired_t > 0.0 and absf(fired_t - expected_t) < 0.04, "chill telegraph cadence sync (fired=%.3f vs exp=%.3f)" % [fired_t, expected_t])
		ch.free()
	enemy.free()
	stage.free()

func _test_boss_phase2_all_regions() -> void:
	var stage := Node3D.new()
	root.add_child(stage)
	var dummy := DummyHero.new()
	stage.add_child(dummy)
	var sigs := ["treant_p2_sweep","camel_p2_chase","coachman_p2_ring","gatekeeper_p2_surge","seamstress_p2_loom","furnace_p2_meltdown"]
	for r in 6:
		var boss = Enemy.new()
		boss.setup(r, 2, "boss", 0, "p2-boss-%d" % r)
		boss.set_meta("safe_point", Vector3(50, 0, 50))
		stage.add_child(boss)
		boss.set_physics_process(false)
		boss.hero = dummy
		var phase_events := []
		boss.phase_changed.connect(func(_n, pnum: int): phase_events.append(pnum))
		var drop_hp := int(boss.max_hp * 0.55)
		boss.take_hit(drop_hp)
		check(boss.phase2 and phase_events.size() == 1 and int(phase_events[0]) == 2, "region %d boss enters Phase 2 once" % r)
		check(boss.shield_amount() > 0, "region %d boss gains Phase 2 shield" % r)
		check(boss.statuses.has("berserk"), "region %d boss gains Phase 2 berserk" % r)
		check(boss.visual.get_node_or_null("Phase2Aura") != null, "region %d boss gets Phase2Aura" % r)
		# Subsequent hit does NOT re-trigger Phase 2
		boss.take_hit(5, Vector3.ZERO, Vector3.ZERO, true)
		check(phase_events.size() == 1, "region %d boss Phase 2 triggers strictly once" % r)
		# Phase 2 sequence includes signature move and D2+ "follow" tail
		boss.cast_index = 0
		boss.build_sequence()
		check(boss.queued.has(sigs[r]) and boss.queued.back() == "follow", "region %d boss P2 sequence includes %s + follow" % [r, sigs[r]])
		boss.begin(sigs[r])
		var shots := _zones(boss)
		check(not shots.is_empty(), "region %d boss P2 signature spawns marks" % r)
		for sh in shots:
			sh.set_physics_process(false)
			check(sh.carpet.mesh != null, "region %d P2 mark has mesh" % r)
			sh.free()
		boss.free()
	stage.free()

func _test_named_combat_and_geometry() -> void:
	# IMP-F061 & DBG-F094: boss_damage +30%, hook/flinch immunity, _safe_summon_pos, shield snipe aggro & combat flag
	var stage := Node3D.new()
	root.add_child(stage)
	var hero = Hero.new()
	hero.name = "ProbeHero"
	hero.set_physics_process(false)
	hero.max_hp = 100
	hero.hp = 60
	hero.max_mp = 50
	hero.mp = 10.0
	stage.add_child(hero)
	var tusk_spec: Dictionary = Encounters.named_by_id("forest_tusk")
	var tusk = Enemy.new()
	tusk.setup_named(0, 0, tusk_spec, "imp61-tusk")
	tusk.set_meta("safe_point", Vector3(50, 0, 50))
	tusk.position = Vector3.ZERO
	stage.add_child(tusk)
	tusk.set_physics_process(false)
	tusk.hero = hero
	tusk.max_hp = 500
	tusk.hp = 500
	var hp_pre: int = tusk.hp
	hero._deal_hit(tusk, Vector3(0, 0, 2.0), 100.0, 0, Vector3.FORWARD, false, {"boss_damage": 0.30})
	check(hp_pre - tusk.hp == 130, "IMP-F061 named receives boss_damage +30%% (dealt %d)" % (hp_pre - tusk.hp))
	check(tusk.position.length() < 0.01, "IMP-F061 named resists hook pull (pos=%s)" % str(tusk.position))
	check(is_equal_approx(tusk.hurt_pose, 0.0), "IMP-F061 named resists hit flinch")
	var safe_res: Vector3 = tusk._safe_summon_pos(Vector3(50.5, 0, 50.0))
	check(not tusk.is_safe(safe_res), "IMP-F061 _safe_summon_pos excludes safe_point")
	tusk.free()

	# DBG-F094: sniping aegis named at 10m wakes named + pack + hero.combat_recent(), keeps spec.md:10 block
	var bastion_spec: Dictionary = Encounters.named_by_id("forest_bastion")
	var nb = Enemy.new()
	nb.setup_named(0, 0, bastion_spec, "dbg94-bastion")
	nb.set_meta("safe_point", Vector3(50, 0, 50))
	nb.position = Vector3.ZERO
	nb.pack_id = "dbg94-pack"
	stage.add_child(nb)
	nb.set_physics_process(false)
	var esc = Enemy.new()
	esc.setup(0, 0, "normal", 0, "dbg94-esc")
	esc.set_meta("safe_point", Vector3(50, 0, 50))
	esc.position = Vector3(2.5, 0, 0)
	esc.pack_id = "dbg94-pack"
	stage.add_child(esc)
	esc.set_physics_process(false)
	hero.position = Vector3(0, 0, -10.0)
	hero._peace_time = 5.0
	hero._recent_combat = false
	var hero_hp_pre: int = hero.hp
	var hero_mp_pre: float = hero.mp
	hero._deal_hit(nb, Vector3.ZERO, 10.0, 0, Vector3.BACK, true, {"lifesteal": 0.12, "mana_on_hit": 4}, "burn", 4.0)
	check(nb.pack_alert_timer >= 5.0 and esc.pack_alert_timer >= 5.0, "DBG-F094 shield snipe wakes named and pack")
	check(hero.combat_recent(), "DBG-F094 shield absorb triggers hero mark_combat()")
	check(hero.hp == hero_hp_pre and is_equal_approx(hero.mp, hero_mp_pre) and not nb.statuses.has("burn"), "spec.md:10 shield absorb blocks lifesteal, mana_on_hit, and status")
	nb.free()
	esc.free()
	hero.free()
	stage.free()

	# DBG-F092: rotating sweep behind layer 1 wall & track_hero wall clamp
	var wstage := Node3D.new()
	root.add_child(wstage)
	var wall := StaticBody3D.new()
	wall.collision_layer = 1
	wall.collision_mask = 0
	var wshape := CollisionShape3D.new()
	var wbox := BoxShape3D.new()
	wbox.size = Vector3(8.0, 3.0, 0.8)
	wshape.shape = wbox
	wall.add_child(wshape)
	wall.position = Vector3(0, 1.5, -2.0)
	wstage.add_child(wall)
	var wall_hero := DummyHero.new()
	wall_hero.hp = 100
	wall_hero.position = Vector3(0, 0, -4.5)
	wstage.add_child(wall_hero)
	var w_enemy = Enemy.new()
	w_enemy.setup(0, 2, "normal", 0, "dbg92-wall")
	w_enemy.set_meta("safe_point", Vector3(50, 0, 50))
	w_enemy.position = Vector3.ZERO
	wstage.add_child(w_enemy)
	w_enemy.set_physics_process(false)
	w_enemy.hero = wall_hero
	w_enemy.turn(Vector3.FORWARD)
	await physics_frame
	await physics_frame
	w_enemy.begin("sweep")
	var sw = _zones(w_enemy)[0]
	sw.set_physics_process(false)
	wall_hero.hits = 0
	sw._physics_process(sw.windup + 0.05)
	for _s in 10:
		sw._physics_process(0.02)
	check(wall_hero.hits == 0, "DBG-F092 rotating sweep blocked by layer 1 wall")
	sw.free()
	w_enemy.begin("chain_chase")
	var cc = _zones(w_enemy)[0]
	cc.set_physics_process(false)
	for _s in 10:
		cc._physics_process(0.04)
	check(cc.position.z > -2.0, "DBG-F092 track_hero clamped before layer 1 wall (z=%.2f)" % cc.position.z)
	for z in _zones(w_enemy):
		z.free()
	w_enemy.free()
	wall_hero.free()
	wall.free()
	wstage.free()

	# DBG-F092: real Region 0 shoreline rotating sweep preserves full beam mesh length
	var sstage := Node3D.new()
	root.add_child(sstage)
	var wnode = load("res://scripts/world.gd").new()
	wnode.add_to_group("world")
	sstage.add_child(wnode)
	wnode.build(0)
	var shore_pos := Vector3.INF
	var water_dir := Vector3.FORWARD
	var search_pts: Array = wnode.spawn_points()
	for sp: Vector3 in search_pts:
		if not wnode.walkable_at(sp):
			continue
		for deg in [0, 45, 90, 135, 180, 225, 270, 315]:
			var dir := Vector3.FORWARD.rotated(Vector3.UP, deg_to_rad(float(deg)))
			var hits_water := false
			for step in [2.0, 3.5, 5.0, 6.2]:
				if not wnode.walkable_at(sp + dir * step):
					hits_water = true
					break
			var dry_dir := dir.rotated(Vector3.UP, deg_to_rad(135.0))
			if hits_water and wnode.walkable_at(sp + dry_dir * 4.5):
				shore_pos = sp
				water_dir = dir
				break
		if shore_pos.is_finite():
			break
	if shore_pos.is_finite():
		var sh_hero := DummyHero.new()
		sh_hero.position = shore_pos + water_dir * 3.0
		sstage.add_child(sh_hero)
		var sh_enemy = Enemy.new()
		sh_enemy.setup(0, 2, "normal", 0, "dbg92-shore")
		sh_enemy.set_meta("safe_point", wnode.entry_point())
		sh_enemy.position = shore_pos
		sstage.add_child(sh_enemy)
		sh_enemy.set_physics_process(false)
		sh_enemy.hero = sh_hero
		sh_enemy.turn(water_dir)
		sh_enemy.begin("sweep")
		var sh_sw = _zones(sh_enemy)[0]
		sh_sw.set_physics_process(false)
		var arr: Array = sh_sw.carpet.mesh.surface_get_arrays(0)
		var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var max_len := 0.0
		for v: Vector3 in verts:
			max_len = maxf(max_len, Vector2(v.x, v.z).length())
		check(max_len >= 6.8 - 0.1, "DBG-F092 shoreline sweep bakes full mesh length (%.2f >= 6.70)" % max_len)
		sh_sw.free()
		sh_enemy.free()
		sh_hero.free()
	else:
		check(false, "DBG-F092 found Region 0 shoreline spot")
	sstage.free()

func _test_encounter_rates_and_cooldowns() -> void:
	check(is_equal_approx(Encounters.WAVE_COOLDOWN, 45.0), "WAVE_COOLDOWN == 45.0")
	check(is_equal_approx(Encounters.NAMED_COOLDOWN, 60.0), "NAMED_COOLDOWN == 60.0")
	var rng := RandomNumberGenerator.new()
	rng.seed = 50505
	var n_trials := 2000
	for kind in ["mixed_pack", "wave", "named", "boss_escort"]:
		var prev_rate := -1.0
		for d in 5:
			var target := Encounters.rate(d, kind)
			check(target >= prev_rate, "rate(%s) monotonic at d=%d" % [kind, d])
			prev_rate = target
			var hits := 0
			for _t in n_trials:
				if rng.randf() < target:
					hits += 1
			var emp := float(hits) / float(n_trials)
			check(absf(emp - target) <= 0.035, "rate(%d, %s) empirical %.3f within ±0.035 of %.3f" % [d, kind, emp, target])

func _test_main_integration() -> void:
	var slot := DirAccess.create_temp("garbagehero-phase5-enc")
	ProjectSettings.set_setting("garbage_hero/test_auto_start", true)
	OS.set_environment("GARBAGEHERO_SAVE_DIR", slot.get_current_dir())
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	var prep: Dictionary = main.session._begin()
	for route: Dictionary in prep.routes:
		route.cleared = true
	check(main.session._commit(prep), "prepare unlocked routes")
	# Check is_encounter_safe exclusions across all 6 regions
	for r in 6:
		main._enter(r, 1)
		main.director.set_physics_process(false)
		check(not main.director.is_encounter_safe(main.world.entry_point()), "region %d entry excluded" % r)
		for svc_k in ["healer", "field_merchant"]:
			if main.world.anchors.has(svc_k):
				check(not main.director.is_encounter_safe(main.world.anchors[svc_k]), "region %d %s excluded" % [r, svc_k])
		for wp: Dictionary in main.world.waypoint_points():
			check(not main.director.is_encounter_safe(wp.pos), "region %d waypoint %s excluded" % [r, str(wp.id)])
		await process_frame
	# Named pack + pack aggro + SEC-F013 + reward dedup
	check(main.session.act("depart", {"region": 0, "difficulty": 1}), "depart R0 D1 for named/wave tests")
	main._enter(0, 1)
	var d = main.director
	d.set_physics_process(false)
	main.player.set_physics_process(false)
	var safe_spot := Vector3.INF
	for cand: Vector3 in d.candidates:
		if d.is_encounter_safe(cand) and d._flat_dist(cand, main.world.entry_point()) >= Encounters.NAMED_MIN_ENTRY_DIST:
			safe_spot = cand
			break
	check(safe_spot.is_finite(), "found safe spot >=28m from entry in R0")
	main.player.position = safe_spot
	var anchor := Vector3.INF
	var spots: Array = d._find_safe_spots(safe_spot, 1, 10.0, 20.0, true, Encounters.NAMED_MIN_ENTRY_DIST)
	if not spots.is_empty(): anchor = spots[0]
	check(d.trigger_named(0, anchor), "trigger_named(0) succeeds")
	check(is_instance_valid(d.named_boss), "named_boss spawned")
	var nb = d.named_boss
	var nb_pack := str(nb.pack_id)
	var esc_count := 0
	var first_escort = null
	for ev in d.event_enemies:
		if is_instance_valid(ev) and str(ev.pack_id) == nb_pack:
			esc_count += 1
			if first_escort == null: first_escort = ev
	check(esc_count == Encounters.named_escort_count(1), "named spawns %d escorts (got %d)" % [Encounters.named_escort_count(1), esc_count])
	# Shared pack aggro
	nb.alert_pack(6.0)
	check(is_instance_valid(first_escort) and float(first_escort.pack_alert_timer) >= 5.0, "shared pack_id alerts escort")
	# SEC-F013 threat check on pursuing named boss
	nb.pursuing_hero = true
	check(main.has_field_threat(), "SEC-F013 pursuing named boss triggers has_field_threat()")
	# Named kill reward dedup (6 * coin_mult, guaranteed drop, +2 trace)
	var coins_before: int = main.session._data.coins
	var trace_before: int = int(d.state.trace)
	var drops_before: int = d.state.drops.size()
	nb.take_hit(100000, Vector3.ZERO, Vector3.ZERO, true)
	nb.take_hit(100000, Vector3.ZERO, Vector3.ZERO, true)
	var coin_mult: float = Difficulty.COIN_MULTIPLIERS[1]
	check(main.session._data.coins == coins_before + roundi(6 * coin_mult), "named kill gives 6x coins once")
	check(d.state.drops.size() == drops_before + 1, "named kill guarantees 1 item drop")
	check(int(d.state.trace) == mini(12, trace_before + 2), "named kill grants +2 trace")
	# Wave ambush (D1 = 2 waves) + clear reward dedup + SAVE_FAILED retry
	d.event_enemies.clear()
	d.named_boss = null
	check(d.trigger_wave(safe_spot), "trigger_wave succeeds")
	check(not d.wave_markers.is_empty(), "wave spawns warning markers")
	d.elapsed += 2.0
	d._tick_wave(0.1)
	check(int(d.wave_state.current) == 1 and d.wave_state.active_ids.size() > 0, "wave 1 spawns enemies")
	for ev in d.event_enemies.duplicate():
		if is_instance_valid(ev) and not str(ev.wave_id).is_empty():
			ev.take_hit(100000, Vector3.ZERO, Vector3.ZERO, true)
	check(not d.wave_state.is_empty() and float(d.wave_state.pending_spawn_at) > d.elapsed, "clearing wave 1 schedules wave 2")
	# Test SAVE_FAILED preservation on wave 2 clear
	var obs: String = main.session._slot._path(1 - main.session._slot.active_bank) + ".tmp"
	d.elapsed += 2.0
	d._tick_wave(0.1)
	check(int(d.wave_state.current) == 2 and d.wave_state.active_ids.size() > 0, "wave 2 spawns enemies")
	var w2_id := str(d.wave_state.id)
	var last_ev_list := []
	for ev in d.event_enemies.duplicate():
		if is_instance_valid(ev) and not str(ev.wave_id).is_empty():
			last_ev_list.append(ev)
	check(DirAccess.make_dir_absolute(obs) == OK, "block save for wave clear SAVE_FAILED")
	for ev in last_ev_list:
		ev.take_hit(100000, Vector3.ZERO, Vector3.ZERO, true)
	check(d.halted and not d.pending_wave_clears.is_empty(), "SAVE_FAILED retains pending_wave_clears for retry")
	DirAccess.remove_absolute(obs)
	check(d._drain_kills() and not d.halted and d.pending_wave_clears.is_empty(), "wave clear retry drains cleanly")
	# Duplicate wave clear receipt is rejected
	var coins_after_w := int(main.session._data.coins)
	check(not main.session.record_wave_clear(0, 1, w2_id, safe_spot, ""), "duplicate record_wave_clear rejected")
	check(int(main.session._data.coins) == coins_after_w, "duplicate wave clear grants 0 coins")
	# Boss escorts (D1 = 1, D2 = 2, suppressed in benchmark_mode)
	d.boss = Enemy.new()
	d.boss.setup(0, 1, "boss", 0, "esc-boss-1")
	d.boss.position = main.world.boss_point()
	d.boss.set_meta("safe_point", main.world.entry_point())
	d.add_child(d.boss)
	d.boss.set_physics_process(false)
	d.benchmark_mode = true
	check(d.spawn_boss_escorts() == 0, "benchmark_mode suppresses boss escorts")
	d.benchmark_mode = false
	check(d.spawn_boss_escorts() == 1, "D1 boss spawns 1 escort")
	# D2 boss escort count check & summon overflow cap + SEC-F015 + DBG-F090 + IMP-F059 + DBG-F093
	check(main.session.act("return", {}), "return before D2 depart")
	check(main.session.act("depart", {"region": 0, "difficulty": 2}), "depart R0 D2 for boss escort test")
	main._enter(0, 2)
	var d2 = main.director
	d2.set_physics_process(false)
	main.player.set_physics_process(false)
	d2.boss_key = "0/1/boss/1"
	d2.state = {"phase": "boss", "minis": 2, "trace": 0, "rest": 0, "drops": [], "potion_drops": [], "opened_caches": []}
	main.player.position = main.world.boss_point() + Vector3(0.0, 0.0, 6.0)
	d2.boss = d2._spawn("boss", 0, d2.boss_key, main.world.boss_point(), -1)
	d2.boss.set_physics_process(false)
	check(d2.spawn_boss_escorts() == 2, "D2 boss spawns 2 escorts")
	for _s in 10:
		d2._on_summon_requested(d2.boss, d2.boss.global_position)
	check(d2._live_event_count() == Encounters.MAX_EVENT_OVERFLOW, "summon_requested fills up to MAX_EVENT_OVERFLOW (%d)" % d2._live_event_count())
	# SEC-F015: kill 10 summons -> 0 coins, 0 xp, 0 drops, 0 potion_drops, 0 forest_kills, normal_runs unchanged
	var s_coins := int(main.session._data.coins)
	var s_xp := int(main.session._data.progression.xp)
	var s_lvl := int(main.session._data.progression.level)
	var s_drops: int = main.session._data.routes[12].drops.size()
	var s_pdrops: int = main.session._data.routes[12].get("potion_drops", []).size()
	var s_fk := int(main.session._data.forest_kills)
	var s_runs_pre: String = JSON.stringify(main.session._data.get("normal_runs", {}))
	for _k in 10:
		var target_sum = null
		for ev in d2.event_enemies:
			if is_instance_valid(ev) and not ev.is_queued_for_deletion() and bool(ev.is_summon):
				target_sum = ev
				break
		if target_sum == null:
			d2._on_summon_requested(d2.boss, d2.boss.global_position)
			for ev in d2.event_enemies:
				if is_instance_valid(ev) and not ev.is_queued_for_deletion() and bool(ev.is_summon):
					target_sum = ev
					break
		if target_sum != null:
			target_sum.take_hit(100000, Vector3.ZERO, Vector3.ZERO, true)
	check(int(main.session._data.coins) == s_coins and int(main.session._data.progression.xp) == s_xp and int(main.session._data.progression.level) == s_lvl, "SEC-F015 10 summons give 0 coins/xp")
	check(main.session._data.routes[12].drops.size() == s_drops and main.session._data.routes[12].get("potion_drops", []).size() == s_pdrops and int(main.session._data.forest_kills) == s_fk, "SEC-F015 10 summons give 0 drops/potions/forest_kills")
	check(JSON.stringify(main.session._data.get("normal_runs", {})) == s_runs_pre, "SEC-F015 summons do not pollute normal_runs")
	# DBG-F090: boss + 2 escorts + 4 summons -> kill boss -> summons gone immediately, 150m prune frees orphan escorts -> wave unblocked
	for _s in 4:
		d2._on_summon_requested(d2.boss, d2.boss.global_position)
	check(d2._live_event_count() == 6, "DBG-F090 setup boss+2esc+4sum == 6")
	d2.boss.take_hit(100000, Vector3.ZERO, Vector3.ZERO, true)
	check(d2._live_event_count() == 2 and d2.boss_escorts.is_empty(), "DBG-F090 boss death clears summons and boss_escorts immediately (%d)" % d2._live_event_count())
	main.player.position = main.world.boss_point() + Vector3(150.0, 0.0, 0.0)
	d2._prune_events()
	check(d2._live_event_count() == 0, "DBG-F090 150m prune clears orphan boss escorts")
	# Next cycle boss escorts work cleanly
	d2.boss_key = "12/2/boss/1"
	d2.boss = d2._spawn("boss", 0, d2.boss_key, main.world.boss_point(), -1)
	d2.boss.set_physics_process(false)
	check(d2.spawn_boss_escorts() > 0, "DBG-F090 next boss cycle spawns escorts")
	# SEC-F015: deterministic boss_key escort prevents re-entry duplicate farming
	var first_esc = d2.boss_escorts[0]
	var esc_coins_pre := int(main.session._data.coins)
	first_esc.take_hit(100000, Vector3.ZERO, Vector3.ZERO, true)
	var esc_coins_once := int(main.session._data.coins)
	check(esc_coins_once > esc_coins_pre, "SEC-F015 first boss escort grants reward")
	check(main.session.act("return", {}), "return without killing boss")
	check(main.session.act("depart", {"region": 0, "difficulty": 2}), "re-depart same boss_key")
	main._enter(0, 2)
	var d3 = main.director
	d3.set_physics_process(false)
	main.player.set_physics_process(false)
	d3.boss_key = "12/2/boss/1"
	d3.boss = d3._spawn("boss", 0, d3.boss_key, main.world.boss_point(), -1)
	d3.boss.set_physics_process(false)
	check(d3.spawn_boss_escorts() == 2, "re-entry boss spawns combat escorts")
	var re_esc = d3.boss_escorts[0]
	re_esc.take_hit(100000, Vector3.ZERO, Vector3.ZERO, true)
	check(int(main.session._data.coins) == esc_coins_once, "SEC-F015 re-entry duplicate boss escort grants 0 coins")
	# DBG-F090: cleanup & verify subsequent wave spawns wave 1 cleanly
	d3.boss.take_hit(100000, Vector3.ZERO, Vector3.ZERO, true)
	main.player.position = main.world.boss_point() + Vector3(150.0, 0.0, 0.0)
	d3._prune_events()
	# DBG-F096: solo field boss without spawn_boss_escorts() gets unique pack_id and frees summons immediately on death
	main.player.position = main.world.boss_point() + Vector3(0.0, 0.0, 6.0)
	d3.boss_key = "12/3/boss/1"
	var solo_boss = d3._spawn("boss", 0, d3.boss_key, main.world.boss_point(), -1)
	solo_boss.set_physics_process(false)
	d3.boss = solo_boss
	check(not str(solo_boss.pack_id).is_empty(), "DBG-F096 solo boss initializes non-empty pack_id")
	for _sb in 3:
		d3._on_summon_requested(solo_boss, solo_boss.global_position)
	check(d3._live_event_count() == 3, "DBG-F096 solo boss spawned 3 phase2 summons (%d)" % d3._live_event_count())
	solo_boss.take_hit(100000, Vector3.ZERO, Vector3.ZERO, true)
	check(d3._live_event_count() == 0, "DBG-F096 solo boss death clears summons immediately (%d)" % d3._live_event_count())
	var w_safe := Vector3.INF
	for cand: Vector3 in d3.candidates:
		if d3.is_encounter_safe(cand) and d3._flat_dist(cand, main.world.entry_point()) >= 30.0 and d3._flat_dist(cand, main.world.entry_point()) <= 45.0:
			w_safe = cand
			break
	if not w_safe.is_finite(): w_safe = safe_spot
	main.player.position = w_safe
	check(d3.trigger_wave(w_safe), "DBG-F090 wave triggers cleanly after boss orphan cleanup")
	d3.elapsed += 2.0
	d3._tick_wave(0.1)
	check(int(d3.wave_state.get("current", 0)) == 1, "DBG-F090 follow-up wave 1 spawns cleanly")
	d3._retire_wave()
	# IMP-F059: trigger_named obeys MAX_EVENT_OVERFLOW == 6 and NAMED_MIN_ENTRY_DIST == 28.0m
	for _i in 3:
		d3._spawn_event_enemy(_i, w_safe, false, "", "pre-ev", false, "")
	var near_entry: Vector3 = main.world.entry_point() + Vector3(20.0, 0.0, 0.0)
	main.player.position = near_entry
	check(not d3.trigger_named(), "IMP-F059 trigger_named rejects hero at 20m from entry")
	check(not d3.trigger_named(0, near_entry), "IMP-F059 trigger_named rejects explicit anchor at 20m")
	main.player.position = w_safe
	check(d3.trigger_named(0), "IMP-F059 trigger_named succeeds with 3 pre-events")
	check(d3._live_event_count() <= Encounters.MAX_EVENT_OVERFLOW, "IMP-F059 named + escorts + pre-events <= 6 (%d)" % d3._live_event_count())
	check(d3._flat_dist(d3.named_boss.global_position, main.world.entry_point()) >= Encounters.NAMED_MIN_ENTRY_DIST, "IMP-F059 named anchor >= 28.0m from entry")
	# DBG-F093: named 56m retire sets cooldown & safe summon exclusion & wave headroom marker retention & session _slot null guard
	var n_boss = d3.named_boss
	d3._on_summon_requested(n_boss, main.world.entry_point())
	var sum_in_safe := false
	for ev in d3.event_enemies:
		if is_instance_valid(ev) and bool(ev.is_summon) and d3._flat_dist(ev.global_position, main.world.entry_point()) < Encounters.SAFE_ENTRY_DIST:
			sum_in_safe = true
	check(not sum_in_safe, "DBG-F093 summon rejected inside safe entry zone")
	d3.elapsed = 100.0
	n_boss.pursuing_hero = false
	main.player.position = n_boss.global_position + Vector3(60.0, 0.0, 0.0)
	d3._prune_events()
	check(not is_instance_valid(d3.named_boss) and float(d3.next_named_at) > d3.elapsed, "DBG-F093 56m named retire updates next_named_at")
	# Wave headroom<=0 retains markers
	for _i in 6:
		d3._spawn_event_enemy(_i % 4, w_safe, false, "", "fill-ev", false, "")
	check(not d3.trigger_wave(w_safe), "DBG-F093 trigger_wave rejects when event overflow is full")
	d3.wave_state = {"id": "w-test", "current": 0, "total": 2, "pending_spawn_at": d3.elapsed - 0.1, "center": w_safe, "active_ids": {}, "away_timer": 0.0, "district": "district_0"}
	d3._place_wave_markers(w_safe)
	d3._tick_wave(0.1)
	check(not d3.wave_markers.is_empty(), "DBG-F093 headroom<=0 keeps wave_markers visible")
	d3._retire_wave()
	# _drain_kills single-entry drop preserves pending_wave_clears
	d3.pending_kills.clear()
	d3.pending_wave_clears.clear()
	d3.pending_kills.append({"kind": "normal", "id": "12/2/boss/1-esc-0", "pos": w_safe, "elite": false, "district": "", "species": 0, "kill_district": "", "named": false, "boss_escort": true})
	d3.pending_wave_clears.append({"wave_id": "single-drop-wave-ok", "pos": w_safe, "district": ""})
	var coins_sd := int(main.session._data.coins)
	check(d3._drain_kills() and d3.pending_wave_clears.is_empty() and int(main.session._data.coins) > coins_sd, "DBG-F093 duplicate kill pop does not wipe pending_wave_clears")
	# session _slot == null guard
	var saved_slot = main.session._slot
	main.session._slot = null
	check(not main.session.record_kill(0, 2, "normal", "null-slot-test", w_safe), "DBG-F093 record_kill rejects null _slot")
	check(not main.session.record_wave_clear(0, 2, "null-slot-wave", w_safe), "DBG-F093 record_wave_clear rejects null _slot")
	main.session._slot = saved_slot
	await main.prepare_shutdown()
	main.free()
