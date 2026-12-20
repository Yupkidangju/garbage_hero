extends SceneTree

const Hero = preload("res://scripts/player.gd")
const Growth = preload("res://data/progression.gd")
const Loot = preload("res://data/loot_rules.gd")

class Target extends StaticBody3D:
	var hit_radius := 0.45
	var hits: Array[int] = []

	func _ready() -> void:
		collision_layer = 4
		collision_mask = 0
		add_to_group("enemies")
		var collision := CollisionShape3D.new()
		var shape := CapsuleShape3D.new()
		shape.radius = hit_radius
		shape.height = 2.0
		collision.shape = shape
		collision.position.y = 1.0
		add_child(collision)

	func take_hit(amount: int, _pull: Vector3, _heading: Vector3 = Vector3.ZERO) -> int:
		hits.append(amount)
		return amount

var failures := 0
var hero
var targets: Array[Target] = []

func _initialize() -> void:
	run.call_deferred()

func check(condition: bool, label: String) -> void:
	if not condition:
		failures += 1
		push_error("JOBS_COMBAT "+label)

func frames(n: int) -> void:
	for i in n:
		await physics_frame

func equip_job(job: String, design: int) -> void:
	var p := Growth.fresh(job)
	var weapon := Loot.design_view(design,0)
	hero.configure_build(weapon, Growth.stats(p, {"atk":10,"weapon_family": Loot.kind(design)}), Growth.describe(p), {})
	hero._turn_to(Vector3.FORWARD)

func cast() -> void:
	var press := InputEventAction.new()
	press.action = "spin"
	press.pressed = true
	Input.parse_input_event(press)
	await frames(2)
	var release := InputEventAction.new()
	release.action = "spin"
	Input.parse_input_event(release)

func run() -> void:
	var legacy := Growth.from_legacy(true,false)
	legacy.erase("job")
	legacy.attributes.erase("intelligence")
	for skill_id in legacy.ranks.keys():
		if skill_id not in Growth.LEGACY_SHARED_IDS:
			legacy.ranks.erase(skill_id)
	legacy.loadout.resize(3)
	var expected_loadout: Array = legacy.loadout.duplicate()
	expected_loadout.append("")
	check(Growth.valid(legacy,true,3),"legacy valid")
	Growth.migrate_class(legacy,"mage")
	Growth.migrate_v5(legacy)
	check(Growth.valid(legacy) and legacy.loadout==expected_loadout and legacy.ranks.ember==1,"migrated ranks and loadout")
	for job in Growth.JOB_SKILLS:
		var fresh := Growth.fresh(job)
		check(Growth.valid(fresh) and fresh.loadout[1]==Growth.JOB_SKILLS[job],"new loadout "+job)
		check(not Growth.equip(fresh,1,"brace" if job!="warrior" else "ember"),"foreign class skill")
	var floor_body := StaticBody3D.new()
	var floor_hit := CollisionShape3D.new()
	floor_hit.shape = WorldBoundaryShape3D.new()
	floor_body.add_child(floor_hit)
	root.add_child(floor_body)
	hero = Hero.new()
	root.add_child(hero)
	await frames(3)
	equip_job("warrior",0)
	await cast()
	await frames(5)
	check(hero.take_damage(10) and hero.hp==100 and hero.shield_amount()==6 and hero._timers.brace>11, "warrior E mitigates and absorbs with shield")
	hero.hp = 93
	hero.tick_recovery(4.99,true,false)
	check(hero.hp==93,"before five seconds")
	hero.tick_recovery(0.01,true,false)
	hero.tick_recovery(1.0,true,false)
	check(hero.hp==94,"safe healing rate")
	hero.tick_recovery(20.0,true,true)
	check(hero.hp==94,"hostile stops healing")
	hero.max_hp=200
	hero.tick_recovery(6.0,true,false)
	check(hero.hp==96,"maximum HP scaling")
	await frames(36)
	for pos in [Vector3(0,0,-3),Vector3(0,0,-5),Vector3(0,0,-7),Vector3(0,0,-9)]:
		var target := Target.new()
		target.position = pos
		root.add_child(target)
		targets.append(target)
	await frames(2)
	equip_job("archer",7)
	await cast()
	await frames(70)
	check(targets[0].hits==[14] and targets[1].hits==[14] and targets[2].hits==[14] and targets[3].hits.is_empty(),"archer pierces three "+str(targets.map(func(t): return t.hits)))
	for target in targets:
		target.hits.clear()
	equip_job("mage",8)
	hero.mp = 10.0
	await cast()
	check(hero._move=="" and hero._timers.ember==0 and hero.mp==10.0, "no mana no cast")
	hero.tick_recovery(2.0,true,true)
	check(hero.mp==12.0, "combat mana")
	await cast()
	await frames(60)
	check(hero.mp==0 and hero._timers.ember>0,"mage mana and cooldown")
	check(targets[0].hits==[16] and targets[1].hits==[16] and targets[2].hits.is_empty(),"impact AoE")
	hero.tick_recovery(6.0,true,false)
	check(is_equal_approx(hero.mp,8.0),"mana switches to safe rate")
	print("JOBS_COMBAT failures=",failures)
	quit(int(failures>0))
