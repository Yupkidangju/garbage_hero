extends SceneTree

const Session = preload("res://scripts/session.gd")
const Hero = preload("res://scripts/player.gd")
const World = preload("res://scripts/world.gd")
const Map = preload("res://scripts/area_map.gd")
const Slot = preload("res://scripts/slot_store.gd")
var checks := 0
var failures := 0

func _initialize() -> void:
	run.call_deferred()

func check(value: bool, message: String) -> void:
	checks += 1
	if not value:
		failures += 1
		push_error(message)

func required_args(script: GDScript, method: String) -> int:
	for entry: Dictionary in script.get_script_method_list():
		if entry.name == method:
			return entry.args.size() - entry.default_args.size()
	return -1

func run() -> void:
	var repo := ProjectSettings.globalize_path("res://").path_join("..").simplify_path()
	var text := FileAccess.get_file_as_string(repo.path_join("IMPLEMENTATION_SUMMARY.md")).replace("\r\n","\n")
	var section := text.get_slice("## 모듈 간 계약 · 0.4.1 개발본", 1)
	var source := section.get_slice("```gdscript\n", 1).get_slice("\n```", 0)
	var example_script := GDScript.new()
	example_script.source_code = "extends RefCounted\n" + source
	if source.is_empty() or example_script.reload() != OK:
		push_error("문서의 GDScript 예제를 불러올 수 없습니다.")
		quit(1)
		return
	var example = example_script.new()
	var args_discover := required_args(Session, "discover")
	var args_build := required_args(Hero, "configure_build")
	check(args_discover == 3 and args_build == 4, "required argument counts")
	print("required args: discover=", args_discover, ", configure_build=", args_build)

	var temp := DirAccess.create_temp("audit3-handoff")
	var base := temp.get_current_dir()
	var hero = Hero.new()
	root.add_child(hero)
	var jobs := ["warrior","mage","archer"]
	var weapons := [0,8,7]
	var armor := [11,88,89]
	for i in 3:
		var path := Slot.profile_path(base, i+1)
		check(path == (base if i == 0 else base.path_join("profile-%d" % (i+1))), "profile path")
		var session = Session.new()
		check(session.start_slot(path, "new", jobs[i]), "create new job")
		var ui: Dictionary = session.ui_state()
		var repeating := 0
		for q: Dictionary in ui.quests:
			repeating += int(q.repeatable)
		check(ui.quests.size() - repeating == 24 and repeating == 6 and ui.cleared.size() == 24, "24 fixed + 6 repeating, 24 routes")
		check(ui.equipped.design == weapons[i] and ui.equipment.armor.design == armor[i], "correct new gear")
		example.refresh_hero_build(session, hero)
		check(hero._gear == ui.equipped and hero._equipment == ui.equipment and hero.max_hp == ui.stats.max_hp and hero._loadout == ui.progression.loadout, "real build applied")
		check(not example.record_forest_mill(session), "landmark rejected while in village")
		check(session.act("depart", {"region":0,"difficulty":0}), "enter easy forest")
		check(example.record_forest_mill(session) and session._data.quest_history.landmarks["0"].has("0:mill"), "real discover saved landmark")
		check(not session.discover(0,1,"0:mill"), "wrong difficulty rejected")
		session.free()
		session = Session.new()
		check(session.start_slot(path, "continue") and session.ui_state().progression.job == jobs[i] and session._data.quest_history.landmarks["0"].has("0:mill"), "round-trip in chosen slot")
		print("profile ", i+1, ": ", jobs[i], ", gear=", weapons[i], "/", armor[i], ", quests=24+6, confirmed after reopen")
		session.free()
	var world = World.new()
	root.add_child(world)
	var sets := [["coach","elder","shop","chest","traveler"],["return","healer","field_merchant"]]
	var radii := {"coach":2.05, "elder":2.35, "shop":2.05, "chest":1.85, "traveler":1.95, "return":2.5, "healer":2.5, "field_merchant":2.5}
	check(World.RADII == radii, "documented radii")
	for area in [-1,0]:
		world.build(area)
		world.set_traveler_visible(true)
		var anchors: Dictionary = world.service_points()
		check(anchors.size() == sets[area+1].size(), "live anchor count")
		for key: String in sets[area+1]:
			check(anchors.has(key) and world.service_near(anchors[key]) == key, "reachable anchor " + key)
		var points: Dictionary = Map.snapshot(world, hero, null).points
		if area == -1:
			check(points.has("traveler"), "map with visiting traveler")
			world.set_traveler_visible(false)
			check(not Map.snapshot(world,hero,null).points.has("traveler"), "map after village traveler leaves")
		else:
			check(points.has("healer") and points.has("return") and not points.has("field_merchant"), "unexplored field map")
			world.merchant_discovered = true
			check(Map.snapshot(world,hero,null).points.has("field_merchant"), "discovered field map")
		print("world ", area, ": ", anchors.keys(), " and map filters verified")
	# 실제 앵커가 겹쳐 다른 서비스가 더 가까운 경우를 제외하고 반경 경계를 단독 측정한다.
	world.set_traveler_visible(true)
	for key: String in radii:
		world.anchors = {key:Vector3.ZERO}
		check(world.service_near(Vector3(radii[key]-.01,0,0)) == key and world.service_near(Vector3(radii[key]+.01,0,0)).is_empty(), "radius +/- 1 cm: " + key)
	print("service radii +/- 1 cm: ", World.RADII)
	world.free()
	hero.free()
	print("IMP-F001: ", checks, " checks, ", failures, " failures")
	quit(1 if failures else 0)
