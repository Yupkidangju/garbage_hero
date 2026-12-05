extends Node

# Godot MCP의 배경 창 검수용 시작 씬. 실제 사용자 슬롯을 열기 전에 격리 경로를 설정한다.
const Session = preload("res://scripts/session.gd")
const Slot = preload("res://scripts/slot_store.gd")
const Growth = preload("res://data/progression.gd")
const Items = preload("res://data/loot_rules.gd")
var sandbox: DirAccess

func _ready() -> void:
	sandbox = DirAccess.create_temp("garbagehero-menu-review")
	ProjectSettings.set_setting("garbage_hero/test_auto_start", true)
	OS.set_environment("GARBAGEHERO_SAVE_DIR",sandbox.get_current_dir().path_join("save"))
	OS.set_environment("GARBAGEHERO_SETTINGS_PATH",sandbox.get_current_dir().path_join("settings.cfg"))
	get_window().size = Vector2i(1280,720)
	var setup := Session.new()
	var data: Dictionary = setup._new_slot()
	setup.free()
	data.coins = 20000
	data.auto = false
	while data.progression.level<8: Growth.gain(data.progression,1,"normal")
	var rng := RandomNumberGenerator.new()
	rng.seed = 3088
	for design in [0,0,0,7,11,12,13,14,15,16,30,47,63,80]:
		data.bag.append(Items.weapon(data.next_id,design,0,rng))
		data.next_id += 1
	data.traveler = {"available":true,"sold":false,"region":0,"price":18}
	for route in data.routes: route.cleared = true
	if not Slot.new(OS.get_environment("GARBAGEHERO_SAVE_DIR")).commit(data):
		push_error("Could not prepare isolated MCP menu review")
		get_tree().quit(2)
		return
	var main: Node = load("res://scenes/main.tscn").instantiate()
	main.name = "Main"
	add_child(main)
