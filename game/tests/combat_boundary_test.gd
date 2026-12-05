extends "res://tests/combat_expansion_test.gd"

const Growth = preload("res://data/progression.gd")

class FlatField extends TerrainFixture:
	var region := 0
	func entry_point() -> Vector3:
		return Vector3.ZERO

class HitRecorder extends Target:
	var caster: Node3D
	var caster_radii: Array[float] = []
	func take_hit(amount: int, pull: Vector3, incoming := Vector3.ZERO) -> int:
		caster_radii.append(Vector2(caster.position.x,caster.position.z).length())
		return super.take_hit(amount,pull,incoming)

var field := FlatField.new()
var dummy := HitRecorder.new()
var folder: DirAccess
var job_progress := {}
var action_used := ""
var post_launch := Vector3.ZERO
var launch_radii: Array[float] = []

func _run() -> void:
	root.add_child(stage)
	stage.add_child(field)
	box(Vector3(0,-0.2,0),Vector3(60,0.4,60))
	stage.add_child(hero)
	hero.bind_terrain(field)
	dummy.caster=hero
	stage.add_child(dummy)
	hero.cue.connect(_launch_observed)
	for job: String in Growth.JOB_SKILLS:
		var p := Growth.fresh(job)
		p.level=20
		p.skill_points=19
		p.stat_points=57
		for skill in ["spin","slam","volley","nova","rush"]:
			Growth.learn(p,skill)
		check(Growth.valid(p),"valid "+job+" caster")
		job_progress[job]=p
	for action in ["nova","spin","slam","hook","attack","spear","mace","bow","staff","volley","ember","piercing_arrow"]:
		for radius: float in [3.6,4.0,4.25]:
			await cast_at(action,radius,Vector3(5.05,0,0))
			check(dummy.hits.is_empty()==(radius<=4.0), "%s radius %.2f target hit count %d"%[action,radius,dummy.hits.size()])
	await cast_at("rush",3.15,Vector3(4.75,0,0))
	check(dummy.hits.size()==1 and dummy.caster_radii[0]>4.0,"rush starting inside can hit only after leaving")
	for radius: float in [3.55,4.55]:
		var shift := Vector3.RIGHT if radius<4.0 else Vector3.LEFT
		await cast_at("spin",radius,Vector3(5.5,0,0),shift,14)
		check(dummy.hits==[8] and dummy.caster_radii[0]>4.0,"only the unprotected spin sweep hits")
		await cast_at("nova",radius,Vector3(5.5,0,0),shift,6)
		check(dummy.hits.size()==(1 if radius<4.0 else 0),"nova uses impact position after windup knockback")
	for action in ["volley","piercing_arrow","ember","bow","staff"]:
		post_launch=Vector3(-1.0,0,0)
		await cast_at(action,4.55,Vector3(8.0,0,0))
		check(not launch_radii.is_empty() and launch_radii[0]>4.0 and not dummy.hits.is_empty() and dummy.caster_radii.all(func(r): return r<=4.0),"legal "+action+" in flight resolves after re-entry")
		post_launch=Vector3(1.0,0,0)
		await cast_at(action,3.55,Vector3(8.0,0,0))
		check(launch_radii.is_empty() and dummy.hits.is_empty(),"no "+action+" shot from safety even when leaving immediately")
	post_launch=Vector3.ZERO
	var splash := target(Vector3(7.8,0,1.3),1000)
	for radius: float in [3.6,4.25]:
		splash.hits.clear()
		await cast_at("ember",radius,Vector3(7.8,0,0))
		check(splash.hits.is_empty()==(radius<=4.0),"secondary ember enemy radius "+str(radius))
		print("EMBER secondary origin=",radius," damage=",splash.hits)
	splash.queue_free()
	var barrier:=box(Vector3(8,1,0),Vector3(0.18,2,6))
	# 폭발은 벽 앞의 옆 표적에 닿고 벽 안쪽의 표적은 차폐된다.
	var sheltered:=target(Vector3(8.65,0,0.7),1000)
	for radius: float in [3.6,4.25]:
		await cast_at("ember",radius,Vector3(7.1,0,1.2))
		check(dummy.hits.size()==(1 if radius>4.0 else 0) and sheltered.hits.is_empty(),"ember wall impact and occlusion")
		print("EMBER wall origin=",radius," exposed=",dummy.hits," sheltered=",sheltered.hits)
	barrier.queue_free()
	sheltered.queue_free()
	for radius: float in [3.6,4.25]:
		await cast_at("ember",radius,Vector3(radius+9.8,0,1.25))
		check(dummy.hits.size()==(1 if radius>4.0 else 0),"ember maximum range burst")
	stage.queue_free()
	await ticks(2)
	await critical_growth()
	print("COMBAT_BOUNDARY checks=",checks," failures=",failures)
	quit(int(failures>0))

func _launch_observed(cue: String) -> void:
	if cue!=action_used or cue not in ["bow","staff","volley","ember","piercing_arrow"]: return
	if hero.get_children().any(func(child): return child is Missile):
		launch_radii.append(Vector2(hero.position.x,hero.position.z).length())
	if not post_launch.is_zero_approx():
		hero.apply_knockback(post_launch)

func cast_at(action: String, radius: float, target_position: Vector3, shift := Vector3.ZERO, frame := 0) -> void:
	action_used=action
	var job := "mage" if action=="ember" else ("archer" if action=="piercing_arrow" else "warrior")
	var p: Dictionary=job_progress[job].duplicate(true)
	var family := action if action in Moves.WEAPON_ATTACKS else "sword"
	var button := "attack" if action=="attack" or action in Moves.WEAPON_ATTACKS else "hook"
	if button=="hook":
		check(Growth.equip(p,0,action),"equip "+action)
	hero.configure_build({"weapon_type":family,"grade":0},Growth.stats(p,{"atk":10}),Growth.describe(p),{})
	hero.mp=hero.max_mp
	hero._timers[action]=0.0
	hero.position=Vector3(radius,0,0)
	hero.velocity=Vector3.ZERO
	hero._turn_to(Vector3.RIGHT)
	dummy.position=target_position
	dummy.hp=1000
	dummy.hits.clear()
	dummy.caster_radii.clear()
	launch_radii.clear()
	await ticks(3)
	await tap(button)
	if not shift.is_zero_approx():
		while hero._move==action and hero._frame<frame:
			await ticks(1)
		check(hero._move==action and hero._frame==frame,"knockback occurs on chosen cast frame")
		hero.apply_knockback(shift)
	await ticks(105)
	print("BOUNDARY ",action," origin=",radius," release=",launch_radii," impact_caster=",dummy.caster_radii," damage=",dummy.hits)

func tap(action: String) -> void:
	var input:=InputEventAction.new()
	input.action=action
	input.pressed=true
	Input.parse_input_event(input)
	await ticks(2)
	input=input.duplicate()
	input.pressed=false
	Input.parse_input_event(input)

func critical_growth() -> void:
	folder=DirAccess.create_temp("garbagehero-crit-audit")
	OS.set_environment("GARBAGEHERO_SAVE_DIR",folder.get_current_dir().path_join("save"))
	OS.set_environment("GARBAGEHERO_SETTINGS_PATH",folder.get_current_dir().path_join("settings.cfg"))
	ProjectSettings.set_setting("garbage_hero/test_auto_start",true)
	change_scene_to_file("res://scenes/main.tscn")
	await scene_changed
	var game=current_scene
	var p:=Growth.fresh("warrior")
	p.level=70
	p.skill_points=69
	p.attributes.strength=45
	p.attributes.agility=97
	p.stat_points=65
	game.session._data.progression=p
	check(Growth.valid(p) and game.session.act("auto",{"enabled":true}),"valid level 70 build saved")
	var body:=Target.new()
	body.hp=1000
	body.position=game.player.position+Vector3.FORWARD*1.1
	root.add_child(body)
	await ticks(3)
	game.player._turn_to(Vector3.FORWARD)
	await tap("attack")
	await ticks(45)
	for point in 40:
		game._command("allocate_stat",{"stat":"agility"})
	await tap("attack")
	await ticks(45)
	var after: Dictionary=game.session._data.progression
	check(after.attributes.agility==137 and after.stat_points==25 and Growth.valid(after),"forty saved agility commands")
	print("CRITICAL agility=97->",after.attributes.agility," power=",game.snapshot.stats.atk," chance=",game.snapshot.stats.crit," hit_damage=",body.hits)
	check(game.snapshot.stats.atk==100 and game.snapshot.stats.crit==100 and body.hits==[150,190],"same power 100 critical immediately changes 150 to 190")
	body.queue_free()
	await game.prepare_shutdown()
