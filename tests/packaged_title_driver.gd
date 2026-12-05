extends Node

# 압축을 푼 임시 패키지에만 주입한다. 실행 파일과 PCK의 실제 타이틀 버튼에 키 입력을 보낸다.
func _ready() -> void:
	run.call_deferred()

func activate(title: Control, id: String) -> bool:
	var button := title.find_child(id, true, false) as Button
	if not button or button.disabled:
		return false
	button.grab_focus()
	for pressed in [true, false]:
		var key := InputEventKey.new()
		key.keycode = KEY_ENTER
		key.physical_keycode = KEY_ENTER
		key.pressed = pressed
		get_viewport().push_input(key, true)
		await get_tree().process_frame
	return true

func run() -> void:
	for i in 8:
		await get_tree().process_frame
	var game = get_tree().current_scene
	var mode := OS.get_environment("GH_TITLE_PROBE")
	var title: Control = game.get_node_or_null("TitleScreen") if game else null
	if title == null or game.player != null:
		get_tree().quit(1)
		return
	var actions := ["NewGame", "Slot1", "ClassMage", "StartDifficulty3"] if mode == "new" else ["ContinueGame", "Slot1"]
	for action in actions:
		if not await activate(title, action):
			get_tree().quit(2)
			return
	if game.player == null or game.session._data.progression.job != "mage" or game.snapshot.difficulty_selected != 3 or game.region != -1:
		get_tree().quit(3)
		return
	game.hud.open_panel("inventory")
	await get_tree().process_frame
	var search := game.hud.find_child("CatalogSearch", true, false) as LineEdit
	if not search or search.custom_minimum_size.y < 44:
		push_error("Packaged inventory search did not retain its 44px input target.")
		get_tree().quit(5)
		return
	game.hud.close_panel()
	var file := FileAccess.open(OS.get_environment("GH_TITLE_RESULT"), FileAccess.WRITE)
	if file == null:
		get_tree().quit(4)
		return
	file.store_string(mode)
	file.close()
	await game.prepare_shutdown()
	get_tree().quit()
